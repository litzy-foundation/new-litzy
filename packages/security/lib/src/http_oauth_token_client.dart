/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// HTTPS implementation of the OAuth token exchange port.
///
/// Every redirect is checked before it is followed and the response body is
/// bounded while it is read. Failure codes and transport values are named keys
/// in the versioned separator resource, as required by ADR-0042 and R57.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:http/http.dart' as http;

import 'oauth_provider.dart';
import 'oauth_token_http_client.dart';

/// Posts token requests through a bounded HTTP transport.
final class HttpOAuthTokenClient implements OAuthTokenHttpClient {
  /// Creates a client over an injected transport, or over a fresh one.
  const HttpOAuthTokenClient({this.client});

  /// Injected transport used by tests, or null for a fresh client.
  final http.Client? client;

  @override
  Future<OAuthTokenDocument> post(
    Uri uri, {
    required String body,
    required Duration timeout,
    required int maxBytes,
    required int redirectBudget,
  }) async {
    final transport = client ?? http.Client();
    var current = uri;
    try {
      for (var hop = 0; hop <= redirectBudget; hop++) {
        _checkUri(current);
        final request = http.Request('POST', current)
          ..headers[HttpHeaders.contentTypeHeader] = SeparatorResources.current
              .text(SeparatorKeys.oauthTokenContentType)
          ..body = body
          ..followRedirects = false
          ..maxRedirects = 0;
        final response = await transport.send(request).timeout(timeout);
        if (_isRedirect(response.statusCode)) {
          final location = response.headers['location'];
          if (location == null || location.isEmpty) {
            throw _failure(SeparatorKeys.oauthErrorCodeTokenUnsafeRedirect);
          }
          final next = current.resolve(location);
          if (next.origin != current.origin) {
            throw _failure(SeparatorKeys.oauthErrorCodeTokenUnsafeRedirect);
          }
          await response.stream.drain<void>();
          current = next;
          continue;
        }
        if (response.statusCode != 200) {
          await response.stream.drain<void>();
          throw _failure(SeparatorKeys.oauthErrorCodeTokenTransportFailed);
        }
        final builder = BytesBuilder(copy: false);
        await for (final chunk in response.stream) {
          builder.add(chunk);
          if (builder.length > maxBytes) {
            throw _failure(SeparatorKeys.oauthErrorCodeTokenOversizedDocument);
          }
        }
        try {
          return (
            finalUri: current,
            body: utf8.decode(builder.takeBytes(), allowMalformed: false),
          );
        } on FormatException {
          throw _failure(SeparatorKeys.oauthErrorCodeTokenInvalidDocument);
        }
      }
      throw _failure(SeparatorKeys.oauthErrorCodeTokenUnsafeRedirect);
    } on TimeoutException {
      throw _failure(SeparatorKeys.oauthErrorCodeTokenTransportFailed);
    } on http.ClientException {
      throw _failure(SeparatorKeys.oauthErrorCodeTokenTransportFailed);
    } finally {
      if (client == null) transport.close();
    }
  }

  void _checkUri(Uri uri) {
    if (uri.scheme ==
        SeparatorResources.current.text(SeparatorKeys.oauthSecureScheme)) {
      return;
    }
    final resources = SeparatorResources.current;
    if (!resources.boolean(SeparatorKeys.oauthAllowLoopbackPlaintextFixtures)) {
      throw _failure(SeparatorKeys.oauthErrorCodeTokenInsecureTransport);
    }
    final host = uri.host.toLowerCase();
    if (host == resources.text(SeparatorKeys.textLocalhost) ||
        host == resources.text(SeparatorKeys.textLoopbackIpv4) ||
        host == resources.text(SeparatorKeys.textLoopbackIpv6)) {
      return;
    }
    throw _failure(SeparatorKeys.oauthErrorCodeTokenInsecureTransport);
  }

  static bool _isRedirect(int status) =>
      status == 301 ||
      status == 302 ||
      status == 303 ||
      status == 307 ||
      status == 308;

  OAuthException _failure(List<String> key) =>
      OAuthException(SeparatorResources.current.text(key));
}
