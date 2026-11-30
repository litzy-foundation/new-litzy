/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:convert';
import 'dart:io';

import 'package:core/core.dart';

String _commandPrefix(List<String> key) {
  final resources = SeparatorResources.current;
  final template = resources.text(key);
  final placeholder = resources.text(SeparatorKeys.formatTemplateOpen);
  final separator = resources.text(SeparatorKeys.imapCommandSeparator);
  final index = template.indexOf(placeholder);
  final prefix = index < 0 ? template : template.substring(0, index);
  return prefix.endsWith(separator)
      ? prefix.substring(0, prefix.length - separator.length)
      : prefix;
}

/// One message served by [ImapFixture].
final class FixtureMessage {
  /// Creates a message with its unique identifier and raw RFC 5322 text.
  const FixtureMessage(this.uid, this.raw);

  /// Mailbox unique identifier.
  final String uid;

  /// Raw message text including headers and body.
  final String raw;
}

/// A minimal in-process IMAP server for client tests.
///
/// It implements only the commands Litzy uses and records them so tests can
/// prove which mailbox operations were issued. A bearer token is passed as a
/// runtime value and is never written to the recorded command list.
final class ImapFixture {
  /// Creates a fixture over [messages].
  ImapFixture({
    required this.messages,
    this.rejectLogin = false,
    this.omitFetchUid = false,
    this.expectedPassword,
    this.expectedUsername,
    this.expectedBearerToken,
    this.capabilities = const ['IMAP4REV1', 'UIDPLUS', 'MOVE'],
  });

  /// Messages returned by SEARCH and FETCH.
  final List<FixtureMessage> messages;

  /// Whether LOGIN must fail.
  final bool rejectLogin;

  /// Whether FETCH responses omit the unique identifier.
  final bool omitFetchUid;

  /// Password accepted by LOGIN when login correctness is under test.
  final String? expectedPassword;

  /// Username accepted by XOAUTH2 when bearer login is under test.
  final String? expectedUsername;

  /// Runtime bearer value accepted by XOAUTH2 when bearer login is under test.
  final String? expectedBearerToken;

  /// Capabilities advertised in the greeting.
  final List<String> capabilities;

  ServerSocket? _server;

  /// Commands received from the client, in order.
  ///
  /// When [expectedPassword] is set, LOGIN is recorded by name so the secret
  /// never appears in the recorded commands.
  final List<String> actions = <String>[];

  /// Number of login attempts rejected by [expectedPassword].
  int rejectedLogins = 0;

  /// Number of XOAUTH2 responses received by the fixture.
  int xoauth2Attempts = 0;

  /// Number of XOAUTH2 responses that failed the fixture validation.
  int rejectedXoauth2 = 0;

  /// Starts listening on a loopback port.
  Future<void> start() async {
    _server = await ServerSocket.bind('127.0.0.1', 0);
    _server!.listen(_accept);
  }

  /// Port on which the fixture listens.
  int get port => _server!.port;

  /// Stops the fixture.
  Future<void> close() async {
    await _server?.close();
    _server = null;
  }

  void _accept(Socket socket) {
    final resources = SeparatorResources.current;
    final separator = resources.text(SeparatorKeys.imapCommandSeparator);
    final untagged = resources.text(SeparatorKeys.imapUntaggedPrefix);
    final capability = resources.text(SeparatorKeys.imapCommandCapability);
    final ok = resources.text(SeparatorKeys.imapStatusOk);
    final login = _commandPrefix(SeparatorKeys.imapCommandLogin);
    final authenticate = _commandPrefix(
      SeparatorKeys.imapCommandAuthenticateXoauth2,
    );
    final select = _commandPrefix(SeparatorKeys.imapCommandSelect);
    final search = _commandPrefix(SeparatorKeys.imapCommandUidSearchAll);
    final fetch = _commandPrefix(SeparatorKeys.imapCommandUidFetch);
    final store = _commandPrefix(SeparatorKeys.imapCommandUidStoreSeen);
    final move = _commandPrefix(SeparatorKeys.imapCommandUidMove);
    final copy = _commandPrefix(SeparatorKeys.imapCommandUidCopy);
    final expunge = _commandPrefix(SeparatorKeys.imapCommandUidExpunge);
    final create = _commandPrefix(SeparatorKeys.imapCommandCreate);
    final logout = _commandPrefix(SeparatorKeys.imapCommandLogout);
    final wrapper = resources.text(SeparatorKeys.imapQuoteWrapper);
    final literalEnd = String.fromCharCode(
      resources.bytes(SeparatorKeys.imapLiteralSuffixBytes).first,
    );
    socket.write(
      '${resources.text(SeparatorKeys.imapGreetingOk)}$separator'
      '[$capability$separator${capabilities.join(separator)}]$separator'
      'ready'
      '${TextTokens.protocolLineEnding}',
    );
    var buffer = '';
    var awaitingXoauth2 = false;
    String? xoauth2Tag;
    socket.listen((bytes) {
      buffer += utf8.decode(bytes, allowMalformed: true);
      while (buffer.contains(TextTokens.protocolLineEnding)) {
        final end = buffer.indexOf(TextTokens.protocolLineEnding);
        final line = buffer.substring(0, end);
        buffer = buffer.substring(end + TextTokens.protocolLineEnding.length);
        if (line.isEmpty) continue;
        if (awaitingXoauth2) {
          awaitingXoauth2 = false;
          xoauth2Attempts++;
          if (_acceptsXoauth2(line)) {
            socket.write(
              '${xoauth2Tag ?? ''}$separator$ok$separator authenticated'
              '${TextTokens.protocolLineEnding}',
            );
          } else {
            rejectedXoauth2++;
            socket.write(
              '${xoauth2Tag ?? ''}$separator NO authentication failed'
              '${TextTokens.protocolLineEnding}',
            );
          }
          continue;
        }
        final parts = line.split(separator);
        final tag = parts.first;
        final command = parts.skip(1).join(separator).toUpperCase();
        actions.add(
          expectedPassword != null && command.startsWith(login)
              ? login
              : command,
        );
        if (command.startsWith(capability)) {
          socket.write(
            '$untagged$capability$separator${capabilities.join(separator)}'
            '${TextTokens.protocolLineEnding}',
          );
          socket.write(
            '$tag$separator$ok$separator done${TextTokens.protocolLineEnding}',
          );
        } else if (command.startsWith(authenticate)) {
          socket.write(
            '${resources.text(SeparatorKeys.imapContinuationPrefix)}'
            '$separator ready${TextTokens.protocolLineEnding}',
          );
          xoauth2Tag = tag;
          awaitingXoauth2 = true;
        } else if (command.startsWith(login)) {
          final expected = expectedPassword;
          final passwordMatches =
              expected == null || line.contains('$wrapper$expected$wrapper');
          if (rejectLogin || !passwordMatches) {
            if (!passwordMatches) rejectedLogins++;
            socket.write(
              '$tag$separator NO authentication failed${TextTokens.protocolLineEnding}',
            );
          } else {
            socket.write(
              '$tag$separator$ok$separator logged in${TextTokens.protocolLineEnding}',
            );
          }
        } else if (command.startsWith(select)) {
          socket.write(
            '$untagged${messages.length}${separator}EXISTS'
            '${TextTokens.protocolLineEnding}',
          );
          socket.write(
            '$tag$separator$ok$separator [READ-WRITE] selected${TextTokens.protocolLineEnding}',
          );
        } else if (command.startsWith(search)) {
          final uids = messages.map((message) => message.uid).join(separator);
          socket.write(
            '${resources.text(SeparatorKeys.imapSearchPrefix)}$separator$uids'
            '${TextTokens.protocolLineEnding}',
          );
          socket.write(
            '$tag$separator$ok$separator search complete${TextTokens.protocolLineEnding}',
          );
        } else if (command.startsWith(fetch)) {
          for (final message in messages) {
            final bytes = utf8.encode(message.raw);
            final prefix = omitFetchUid
                ? '$untagged${message.uid} FETCH (RFC822 {${bytes.length}}'
                : '$untagged${message.uid} FETCH (UID ${message.uid} RFC822 '
                      '{${bytes.length}}';
            socket.write('$prefix${TextTokens.protocolLineEnding}');
            socket.add(bytes);
            socket.write('$literalEnd${TextTokens.protocolLineEnding}');
          }
          socket.write(
            '$tag$separator$ok$separator fetch complete${TextTokens.protocolLineEnding}',
          );
        } else if (command.startsWith(store)) {
          for (final message in messages) {
            socket.write(
              '$untagged${message.uid} FETCH (UID ${message.uid} '
              'FLAGS$separator${resources.text(SeparatorKeys.imapFlagSeen)})'
              '${TextTokens.protocolLineEnding}',
            );
          }
          socket.write(
            '$tag$separator$ok$separator store complete${TextTokens.protocolLineEnding}',
          );
        } else if (command.startsWith(move) ||
            command.startsWith(copy) ||
            command.startsWith(expunge) ||
            command.startsWith(create)) {
          socket.write(
            '$tag$separator$ok$separator action complete${TextTokens.protocolLineEnding}',
          );
        } else if (command.startsWith(logout)) {
          socket.write(
            '${untagged}BYE closing${TextTokens.protocolLineEnding}',
          );
          socket.write(
            '$tag$separator$ok$separator logout complete${TextTokens.protocolLineEnding}',
          );
        } else {
          socket.write(
            '$tag$separator BAD unknown command${TextTokens.protocolLineEnding}',
          );
        }
      }
    });
  }

  bool _acceptsXoauth2(String line) {
    final username = expectedUsername;
    final token = expectedBearerToken;
    if (username == null || token == null) return false;
    final resources = SeparatorResources.current;
    final separator = TextTokens.unitSeparator;
    final expected =
        '${resources.text(SeparatorKeys.imapXoauth2UserMarker)}$username'
        '$separator'
        '${resources.text(SeparatorKeys.imapXoauth2BearerMarker)}$token'
        '$separator$separator';
    try {
      return utf8.decode(base64.decode(line)) == expected;
    } on FormatException {
      return false;
    }
  }
}
