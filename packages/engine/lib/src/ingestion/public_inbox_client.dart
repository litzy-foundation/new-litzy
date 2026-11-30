/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:core/core.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import 'local_mail_parser.dart';

/// Reports a failed public-inbox request with its HTTP status, or zero for a
/// local failure such as a malformed document.
final class PublicInboxException implements Exception {
  /// Creates an exception with a status [code] and a readable [message].
  const PublicInboxException(this.code, this.message);

  /// HTTP status returned by the server, or zero for a local failure.
  final int code;

  /// Explanation of the failure.
  final String message;

  @override
  String toString() => 'public-inbox error $code: $message';
}

/// One message extracted from a public-inbox mbox archive.
final class RawMessage {
  /// Creates a message with its headers, body, source and content digest.
  const RawMessage({
    required this.headers,
    required this.body,
    required this.raw,
    required this.checksum,
  });

  /// Lowercase header names mapped to their values.
  final Map<String, String> headers;

  /// Message body without the envelope line or header block.
  final String body;

  /// Full RFC 5322 message without the mbox envelope line.
  final String raw;

  /// SHA-256 digest of [raw].
  final String checksum;
}

/// Reads public threads without an email account, as required by R24.
///
/// The catalogue supplies the base URL and the atom and thread paths. Only
/// plain HTTP reads are performed, and every response is validated before a
/// message enters the local pipeline.
final class PublicInboxClient {
  /// Creates a client with an optional request [timeout].
  PublicInboxClient({Duration? timeout})
    : timeout =
          timeout ??
          SeparatorResources.current.duration(
            SeparatorKeys.enginePublicInboxTimeoutSeconds,
          );

  /// Deadline applied to each HTTP request.
  final Duration timeout;

  /// Returns the thread identifiers listed in the recent atom feed.
  ///
  /// The declarative atom path is used when [atomPath] is omitted.
  Future<List<String>> recentThreadIds(Uri base, {String? atomPath}) async {
    final path =
        atomPath ??
        SeparatorResources.current.text(
          SeparatorKeys.publicInboxDefaultAtomPath,
        );
    final response = await _get(base.resolve(path));
    if (response.statusCode !=
        SeparatorResources.current.integer(SeparatorKeys.statusHttpOk)) {
      throw PublicInboxException(
        response.statusCode,
        'atom feed request failed',
      );
    }
    try {
      final document = XmlDocument.parse(response.body);
      return document
          .findAllElements('id')
          .map((element) => element.innerText.trim())
          .where((identifier) => identifier.isNotEmpty)
          .toList();
    } on XmlException catch (error) {
      throw PublicInboxException(0, 'malformed atom feed: ${error.message}');
    }
  }

  /// Returns the messages of one thread from its compressed mbox archive.
  ///
  /// The declarative thread suffix is used when [suffix] is omitted.
  Future<List<RawMessage>> threadMessages(
    Uri base,
    String threadId, {
    String? suffix,
  }) async {
    final resources = SeparatorResources.current;
    final pathSuffix =
        suffix ?? resources.text(SeparatorKeys.publicInboxThreadPathSuffix);
    if (threadId.contains(resources.text(SeparatorKeys.uriPathSeparator)) ||
        threadId.contains(resources.text(SeparatorKeys.uriParentPathMarker)) ||
        threadId.trim() != threadId ||
        threadId.isEmpty) {
      throw const PublicInboxException(0, 'unsafe thread identifier');
    }
    final response = await _get(base.resolve('$threadId$pathSuffix'));
    if (response.statusCode !=
        SeparatorResources.current.integer(SeparatorKeys.statusHttpOk)) {
      throw PublicInboxException(
        response.statusCode,
        'thread archive request failed',
      );
    }
    List<int> bytes;
    try {
      bytes = GZipDecoder().decodeBytes(response.bodyBytes);
    } on ArchiveException catch (error) {
      throw PublicInboxException(0, 'invalid mbox archive: ${error.message}');
    }
    try {
      return LocalMailParser.parseMbox(
        utf8.decode(bytes, allowMalformed: true),
      );
    } on ImportException catch (error) {
      throw PublicInboxException(0, error.message);
    }
  }

  Future<http.Response> _get(Uri url) => http
      .get(url)
      .timeout(
        timeout,
        onTimeout: () =>
            throw const PublicInboxException(0, 'request timed out'),
      );
}
