/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// HTTPS implementation of the dynamic client registration port.
///
/// Body limits, redirect checks and failure codes come from versioned data, as
/// required by ADR-0042 and R57. Plaintext is limited to loopback fixtures.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:core/core.dart';
import 'package:http/http.dart' as http;

import 'oauth_registration_exception.dart';
import 'oauth_registration_http_client.dart';

/// Posts RFC 7591 registration documents through a bounded HTTP transport.
final class HttpOAuthRegistrationClient implements OAuthRegistrationHttpClient {
  /// Creates a client over an injected transport, or over a fresh one.
  const HttpOAuthRegistrationClient({this.client});

  /// Injected transport used by tests, or null for a fresh client.
  final http.Client? client;

  @override
  Future<RegistrationDocument> post(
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
              .text(SeparatorKeys.oauthRegistrationContentType)
          ..body = body
          ..followRedirects = false
          ..maxRedirects = 0;
        final response = await transport.send(request).timeout(timeout);
        if (_isRedirect(response.statusCode)) {
          final location = response.headers['location'];
          if (location == null || location.isEmpty) {
            throw _failure(
              SeparatorKeys.oauthErrorCodeRegistrationUnsafeRedirect,
            );
          }
          final next = current.resolve(location);
          if (next.origin != current.origin) {
            throw _failure(
              SeparatorKeys.oauthErrorCodeRegistrationUnsafeRedirect,
            );
          }
          await response.stream.drain<void>();
          current = next;
          continue;
        }
        if (response.statusCode != 200) {
          await response.stream.drain<void>();
          throw _failure(
            SeparatorKeys.oauthErrorCodeRegistrationTransportFailed,
          );
        }
        final builder = BytesBuilder(copy: false);
        await for (final chunk in response.stream) {
          builder.add(chunk);
          if (builder.length > maxBytes) {
            throw _failure(
              SeparatorKeys.oauthErrorCodeRegistrationOversizedDocument,
            );
          }
        }
        try {
          return (
            finalUri: current,
            body: utf8.decode(builder.takeBytes(), allowMalformed: false),
          );
        } on FormatException {
          throw _failure(
            SeparatorKeys.oauthErrorCodeRegistrationInvalidDocument,
          );
        }
      }
      throw _failure(SeparatorKeys.oauthErrorCodeRegistrationUnsafeRedirect);
    } on TimeoutException {
      throw _failure(SeparatorKeys.oauthErrorCodeRegistrationTransportFailed);
    } on http.ClientException {
      throw _failure(SeparatorKeys.oauthErrorCodeRegistrationTransportFailed);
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
      throw _failure(SeparatorKeys.oauthErrorCodeRegistrationInsecureTransport);
    }
    final host = uri.host.toLowerCase();
    if (host == resources.text(SeparatorKeys.textLocalhost) ||
        host == resources.text(SeparatorKeys.textLoopbackIpv4) ||
        host == resources.text(SeparatorKeys.textLoopbackIpv6)) {
      return;
    }
    throw _failure(SeparatorKeys.oauthErrorCodeRegistrationInsecureTransport);
  }

  static bool _isRedirect(int status) =>
      status == 301 ||
      status == 302 ||
      status == 303 ||
      status == 307 ||
      status == 308;

  OAuthRegistrationException _failure(List<String> key) =>
      OAuthRegistrationException(SeparatorResources.current.text(key), '');
}
