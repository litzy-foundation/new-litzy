/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:core/core.dart';
import 'package:protocol/protocol.dart';

import 'local_mail_parser.dart';
import 'mailbox_port.dart';
import 'message_headers.dart';
import 'public_inbox_client.dart';

/// Reports a failed IMAP command or a local violation of the transport rules.
final class ImapException implements MailboxException {
  /// Creates an exception with a stable [code] and a readable [message].
  const ImapException(this.code, this.message);

  /// Stable failure code such as `authentication_failed`.
  @override
  final String code;

  /// Explanation that never contains credential material.
  @override
  final String message;

  @override
  String toString() => 'IMAP error $code: $message';
}

/// One message fetched from an IMAP mailbox with its envelope identifier.
final class ImapMessage {
  /// Creates a fetched message with its mailbox and message identifiers.
  const ImapMessage({
    required this.uid,
    required this.rawMessage,
    required this.inboxMessage,
  });

  /// Mailbox unique identifier used by subsequent mailbox actions.
  final String uid;

  /// Parsed RFC 5322 message with its content digest.
  final RawMessage rawMessage;

  /// Read-only snapshot entry for the audit verb.
  final InboxMessage inboxMessage;
}

final class _ImapResponse {
  const _ImapResponse(this.line, this.literal);

  final String line;
  final List<int>? literal;
}

final class _CommandResult {
  const _CommandResult(this.ok, this.responses);

  final bool ok;
  final List<_ImapResponse> responses;
}

final class _PendingCommand {
  _PendingCommand(this.tag, this.failureCode, this.allowFailure);

  final String tag;
  final String failureCode;
  final bool allowFailure;
  void Function()? onContinuation;
  final Completer<_CommandResult> completer = Completer<_CommandResult>();
  final List<_ImapResponse> responses = <_ImapResponse>[];
}

String _xoauth2InitialResponse(String username, String token) {
  final resources = SeparatorResources.current;
  if (username.isEmpty ||
      token.isEmpty ||
      TextTokens.containsControlCharacter(username) ||
      TextTokens.containsControlCharacter(token)) {
    throw ImapException(
      resources.text(SeparatorKeys.imapErrorUnsafeCredential),
      'the OAuth bearer credential is not safe to send',
    );
  }
  final separator = TextTokens.unitSeparator;
  return '${resources.text(SeparatorKeys.imapXoauth2UserMarker)}$username'
      '$separator'
      '${resources.text(SeparatorKeys.imapXoauth2BearerMarker)}$token'
      '$separator$separator';
}

/// A small RFC-compliant IMAP client for Mode B mailbox ingestion.
///
/// The client owns one command at a time and derives its authentication
/// mechanism from the credential kind. A password uses RFC LOGIN and a bearer
/// token uses XOAUTH2. The connection uses implicit TLS unless it is explicitly
/// pointed at a loopback fixture. It implements `MailboxPort` so the purge
/// coordinator can act on a real mailbox through the same boundary used by its
/// tests.
final class ImapClient implements MailboxPort {
  /// Creates a client for [host], using the declarative IMAPS port when [port]
  /// is omitted.
  ImapClient({
    required this.host,
    int? port,
    required this.username,
    required this.credential,
    this.mailbox = 'INBOX',
    this.security = ImapTransportSecurity.tls,
    Duration? timeout,
  }) : port =
           port ??
           SeparatorResources.current.integer(
             SeparatorKeys.networkImapsDefaultPort,
           ),
       timeout =
           timeout ??
           SeparatorResources.current.duration(
             SeparatorKeys.engineImapTimeoutSeconds,
           );

  /// Host name of the IMAP server.
  final String host;

  /// Port on which the IMAP server listens.
  final int port;

  /// Login name supplied to the server.
  final String username;

  /// Credential supplied by the front-end from the operating system keychain.
  final AccountCredential credential;

  /// Mailbox read by fetches and changed by mailbox actions.
  final String mailbox;

  /// Transport used for the connection.
  final ImapTransportSecurity security;

  /// Deadline applied to connection and command completion.
  final Duration timeout;

  Socket? _socket;
  final List<int> _buffer = <int>[];
  String? _pendingLiteralLine;
  int _pendingLiteralLength = 0;
  final Completer<_ImapResponse> _greeting = Completer<_ImapResponse>();
  _PendingCommand? _active;
  Set<String> _capabilities = <String>{};
  int _tag = 0;

  List<int> get _literalSuffix =>
      SeparatorResources.current.bytes(SeparatorKeys.imapLiteralSuffixBytes);

  /// Opens the connection, negotiates capabilities and authenticates.
  Future<void> connect() async {
    if (_socket != null) {
      throw const ImapException('already_connected', 'the client is connected');
    }
    if (host.trim().isEmpty || port < 1 || port > 65535) {
      throw const ImapException('invalid_argument', 'invalid server address');
    }
    if (security == ImapTransportSecurity.loopbackPlain && !_isLoopback(host)) {
      throw const ImapException(
        'insecure_transport',
        'plain IMAP is only allowed for a loopback host',
      );
    }
    final bearerResponse = credential.kind == AccountAuthentication.oauthBearer
        ? _xoauth2InitialResponse(username, credential.reveal)
        : null;
    try {
      _socket = security == ImapTransportSecurity.tls
          ? await SecureSocket.connect(host, port).timeout(timeout)
          : await Socket.connect(host, port).timeout(timeout);
    } on TimeoutException {
      throw const ImapException('connection_failed', 'connection timed out');
    } on SocketException catch (error) {
      throw ImapException(
        'connection_failed',
        'the IMAP server could not be reached: ${error.message}',
      );
    }
    _socket!.listen(
      _onBytes,
      onError: (Object error) =>
          _fail('connection_failed', 'the IMAP connection failed'),
      onDone: () => _fail('connection_failed', 'the IMAP connection closed'),
    );
    final greeting = await _greeting.future.timeout(
      timeout,
      onTimeout: () =>
          throw const ImapException('timeout', 'the server sent no greeting'),
    );
    final resources = SeparatorResources.current;
    final upper = greeting.line.toUpperCase();
    if (!upper.startsWith(resources.text(SeparatorKeys.imapGreetingOk)) &&
        !upper.startsWith(resources.text(SeparatorKeys.imapGreetingPreauth))) {
      throw const ImapException(
        'connection_failed',
        'the greeting was rejected',
      );
    }
    _capabilities = _capabilitiesFrom(greeting.line);
    final capability = await _send(
      resources.text(SeparatorKeys.imapCommandCapability),
    );
    for (final response in capability.responses) {
      _capabilities.addAll(_capabilitiesFrom(response.line));
    }
    if (!upper.startsWith(resources.text(SeparatorKeys.imapGreetingPreauth))) {
      if (bearerResponse == null) {
        await _send(
          resources.template(SeparatorKeys.imapCommandLogin, {
            'username': _quote(username, 'invalid_credential'),
            'password': _quote(credential.reveal, 'invalid_credential'),
          }),
          failureCode: 'authentication_failed',
        );
      } else {
        final encoded = base64.encode(utf8.encode(bearerResponse));
        await _send(
          resources.text(SeparatorKeys.imapCommandAuthenticateXoauth2),
          failureCode: 'authentication_failed',
          onContinuation: () {
            final socket = _socket;
            if (socket != null) {
              socket.write('$encoded${TextTokens.protocolLineEnding}');
            }
          },
        );
      }
    }
  }

  /// Fetches every message in the selected mailbox with a content digest.
  Future<List<ImapMessage>> fetchMessages() async {
    final resources = SeparatorResources.current;
    await _select();
    final search = await _send(
      resources.text(SeparatorKeys.imapCommandUidSearchAll),
    );
    final searchLine = _find(
      search,
      resources.text(SeparatorKeys.imapSearchPrefix),
      'malformed_response',
    );
    final uids = searchLine.line
        .split(resources.pattern(SeparatorKeys.regexWhitespace))
        .skip(2)
        .toList();
    if (uids.isEmpty) return <ImapMessage>[];
    final fetch = await _send(
      resources.template(SeparatorKeys.imapCommandUidFetch, {
        'uids': uids.join(resources.text(SeparatorKeys.imapUidListSeparator)),
      }),
    );
    final rawByUid = <String, RawMessage>{};
    for (final response in fetch.responses) {
      final bytes = response.literal;
      if (bytes == null) continue;
      final uid = resources
          .pattern(SeparatorKeys.regexImapUid)
          .firstMatch(response.line)
          ?.group(1);
      if (uid == null || !uids.contains(uid)) continue;
      try {
        rawByUid[uid] = LocalMailParser.parseMessage(
          utf8.decode(bytes, allowMalformed: true),
        );
      } on ImportException catch (error) {
        throw ImapException('malformed_message', error.message);
      }
    }
    if (rawByUid.length != uids.length) {
      throw const ImapException(
        'malformed_response',
        'the server did not return every requested message',
      );
    }
    return uids
        .map(
          (uid) => ImapMessage(
            uid: uid,
            rawMessage: rawByUid[uid]!,
            inboxMessage: _snapshotOf(uid, rawByUid[uid]!),
          ),
        )
        .toList(growable: false);
  }

  /// Returns a read-only snapshot of the selected mailbox for the audit verb.
  Future<List<InboxMessage>> inboxSnapshot() async {
    final messages = await fetchMessages();
    return messages
        .map((message) => message.inboxMessage)
        .toList(growable: false);
  }

  @override
  Future<void> moveToFolder(List<String> uids, String folder) async {
    final resources = SeparatorResources.current;
    final list = _uidList(uids);
    final quoted = _quote(folder, 'invalid_mailbox');
    final canMove = _capabilities.contains(
      resources.text(SeparatorKeys.imapCapabilityMove),
    );
    if (!canMove &&
        !_capabilities.contains(
          resources.text(SeparatorKeys.imapCapabilityUidplus),
        )) {
      throw const ImapException(
        'missing_capability',
        'the server supports neither MOVE nor UIDPLUS',
      );
    }
    await _select();
    await _send(
      resources.template(SeparatorKeys.imapCommandCreate, {'mailbox': quoted}),
      allowFailure: true,
    );
    if (canMove) {
      await _send(
        resources.template(SeparatorKeys.imapCommandUidMove, {
          'uids': list,
          'mailbox': quoted,
        }),
      );
      return;
    }
    await _send(
      resources.template(SeparatorKeys.imapCommandUidCopy, {
        'uids': list,
        'mailbox': quoted,
      }),
    );
    await _send(
      resources.template(SeparatorKeys.imapCommandUidStoreDeleted, {
        'uids': list,
      }),
    );
    await _send(
      resources.template(SeparatorKeys.imapCommandUidExpunge, {'uids': list}),
    );
  }

  @override
  Future<void> markSeen(List<String> uids) async {
    final list = _uidList(uids);
    await _select();
    await _send(
      SeparatorResources.current.template(
        SeparatorKeys.imapCommandUidStoreSeen,
        {'uids': list},
      ),
    );
  }

  @override
  Future<void> expunge(List<String> uids) async {
    final list = _uidList(uids);
    if (!_capabilities.contains(
      SeparatorResources.current.text(SeparatorKeys.imapCapabilityUidplus),
    )) {
      throw const ImapException(
        'missing_capability',
        'the server does not support UID EXPUNGE',
      );
    }
    await _select();
    await _send(
      SeparatorResources.current.template(SeparatorKeys.imapCommandUidExpunge, {
        'uids': list,
      }),
    );
  }

  /// Sends LOGOUT and closes the socket.
  Future<void> close() async {
    final socket = _socket;
    if (socket == null) return;
    try {
      await _send(
        SeparatorResources.current.text(SeparatorKeys.imapCommandLogout),
        allowFailure: true,
      ).timeout(timeout);
    } catch (_) {
      _active = null;
    }
    socket.destroy();
    _socket = null;
  }

  Future<_CommandResult> _send(
    String command, {
    String failureCode = 'command_failed',
    bool allowFailure = false,
    void Function()? onContinuation,
  }) {
    final active = _active;
    if (active != null && !active.completer.isCompleted) {
      throw const ImapException('busy', 'an IMAP command is already in flight');
    }
    final resources = SeparatorResources.current;
    final tag = '${resources.text(SeparatorKeys.imapTagPrefix)}${++_tag}';
    final pending = _PendingCommand(tag, failureCode, allowFailure)
      ..onContinuation = onContinuation;
    _active = pending;
    final socket = _socket;
    if (socket == null) {
      _active = null;
      throw const ImapException('not_connected', 'connect before sending');
    }
    socket.write(
      '$tag${resources.text(SeparatorKeys.imapCommandSeparator)}$command'
      '${TextTokens.protocolLineEnding}',
    );
    return pending.completer.future.timeout(
      timeout,
      onTimeout: () {
        if (_active == pending) _active = null;
        throw const ImapException('timeout', 'the IMAP command timed out');
      },
    );
  }

  Future<void> _select() async {
    final resources = SeparatorResources.current;
    final result = await _send(
      resources.template(SeparatorKeys.imapCommandSelect, {
        'mailbox': _quote(mailbox, 'invalid_mailbox'),
      }),
    );
    _find(
      result,
      resources.text(SeparatorKeys.imapUntaggedPrefix),
      'select_failed',
    );
  }

  InboxMessage _snapshotOf(String uid, RawMessage message) => InboxMessage(
    uid: uid,
    messageId: headerIdentifier(message.headers['message-id']),
    listId: message.headers.containsKey('list-id')
        ? headerIdentifier(message.headers['list-id'])
        : null,
  );

  _ImapResponse _find(_CommandResult result, String prefix, String code) {
    for (final response in result.responses) {
      if (response.line.toUpperCase().startsWith(prefix.toUpperCase())) {
        return response;
      }
    }
    throw ImapException(code, 'the server omitted an expected response');
  }

  void _onBytes(List<int> bytes) {
    _buffer.addAll(bytes);
    while (true) {
      final length = _pendingLiteralLength;
      if (_pendingLiteralLine != null) {
        final suffixBytes = _literalSuffix;
        if (_buffer.length < length + suffixBytes.length) return;
        final literal = List<int>.unmodifiable(_buffer.sublist(0, length));
        final suffix = _buffer.sublist(length, length + suffixBytes.length);
        var matched = true;
        for (var index = 0; index < suffixBytes.length; index++) {
          if (suffix[index] != suffixBytes[index]) {
            matched = false;
            break;
          }
        }
        if (!matched) {
          _fail('malformed_response', 'a message literal was not terminated');
          return;
        }
        _buffer.removeRange(0, length + suffixBytes.length);
        final line = _pendingLiteralLine!;
        _pendingLiteralLine = null;
        _pendingLiteralLength = 0;
        _handleResponse(_ImapResponse(line, literal));
        continue;
      }
      final end = _crlfIndex();
      if (end < 0) return;
      final line = utf8.decode(_buffer.sublist(0, end), allowMalformed: true);
      _buffer.removeRange(0, end + TextTokens.protocolLineEnding.length);
      final match = SeparatorResources.current
          .pattern(SeparatorKeys.regexImapLiteralLength)
          .firstMatch(line);
      if (match == null) {
        _handleResponse(_ImapResponse(line, null));
        continue;
      }
      _pendingLiteralLine = line;
      _pendingLiteralLength = int.parse(match.group(1)!);
    }
  }

  int _crlfIndex() {
    final carriageReturn = TextTokens.carriageReturn.codeUnitAt(0);
    final lineFeed = TextTokens.lineFeed.codeUnitAt(0);
    for (var index = 0; index < _buffer.length - 1; index++) {
      if (_buffer[index] == carriageReturn && _buffer[index + 1] == lineFeed) {
        return index;
      }
    }
    return -1;
  }

  void _handleResponse(_ImapResponse response) {
    if (!_greeting.isCompleted) {
      _greeting.complete(response);
      return;
    }
    final active = _active;
    if (active == null) return;
    final resources = SeparatorResources.current;
    final continuation = active.onContinuation;
    if (continuation != null &&
        response.line.toUpperCase().startsWith(
          resources.text(SeparatorKeys.imapContinuationPrefix),
        )) {
      active.onContinuation = null;
      continuation();
      return;
    }
    final prefix =
        '${active.tag}${resources.text(SeparatorKeys.imapCommandSeparator)}';
    if (!response.line.startsWith(prefix)) {
      active.responses.add(response);
      return;
    }
    _active = null;
    final status = response.line.substring(prefix.length).toUpperCase();
    final ok = status.startsWith(resources.text(SeparatorKeys.imapStatusOk));
    if (ok || active.allowFailure) {
      active.completer.complete(_CommandResult(ok, active.responses));
      return;
    }
    active.completer.completeError(
      ImapException(active.failureCode, 'the IMAP command was rejected'),
    );
  }

  void _fail(String code, String message) {
    final active = _active;
    if (active == null || active.completer.isCompleted) return;
    _active = null;
    active.completer.completeError(ImapException(code, message));
  }

  static Set<String> _capabilitiesFrom(String line) {
    final resources = SeparatorResources.current;
    final match = RegExp(
      resources.text(SeparatorKeys.regexImapCapability),
      caseSensitive: false,
    ).firstMatch(line);
    if (match == null) return <String>{};
    return match
        .group(1)!
        .split(resources.pattern(SeparatorKeys.regexWhitespace))
        .map(
          (value) => value
              .replaceAll(
                resources.pattern(SeparatorKeys.regexImapBrackets),
                '',
              )
              .toUpperCase(),
        )
        .where((value) => value.isNotEmpty)
        .toSet();
  }

  static String _uidList(List<String> uids) {
    if (uids.isEmpty) {
      throw const ImapException('invalid_argument', 'no mailbox identifiers');
    }
    for (final uid in uids) {
      if (!SeparatorResources.current
          .pattern(SeparatorKeys.regexNumericUid)
          .hasMatch(uid)) {
        throw const ImapException(
          'invalid_argument',
          'a mailbox identifier is not numeric',
        );
      }
    }
    return uids.join(
      SeparatorResources.current.text(SeparatorKeys.imapUidListSeparator),
    );
  }

  static String _quote(String value, [String code = 'invalid_argument']) {
    if (value.isEmpty || TextTokens.containsControlCharacter(value)) {
      throw ImapException(code, 'an IMAP argument contains control characters');
    }
    final resources = SeparatorResources.current;
    final wrapper = resources.text(SeparatorKeys.imapQuoteWrapper);
    final escaped = value
        .replaceAll(
          resources.text(SeparatorKeys.imapQuoteEscapeSource),
          resources.text(SeparatorKeys.imapQuoteEscapeTarget),
        )
        .replaceAll(
          wrapper,
          resources.text(SeparatorKeys.imapQuoteEscapedWrapper),
        );
    return '$wrapper$escaped$wrapper';
  }

  static bool _isLoopback(String value) {
    final host = value.toLowerCase();
    return host == 'localhost' || host == '127.0.0.1' || host == '::1';
  }
}
