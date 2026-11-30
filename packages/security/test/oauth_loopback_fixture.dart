/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Loopback OAuth issuer used by compiled-binary acceptance tests.
///
/// The fixture publishes public discovery and registration documents, answers
/// the token exchange and issues opaque tokens at run time. No credential is
/// versioned, passed through an argument or written to a log, as required by
/// R35, R37 and ADR-0044.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:core/core.dart';

/// Serves one provider-agnostic OAuth issuer on a loopback port.
final class OAuthLoopbackFixture {
  OAuthLoopbackFixture._(this._server)
    : token = _opaqueValue(),
      host = SeparatorResources.current.text(SeparatorKeys.textLoopbackIpv4),
      email = _fixtureEmail();

  /// Starts a fixture on an ephemeral loopback port.
  static Future<OAuthLoopbackFixture> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final fixture = OAuthLoopbackFixture._(server);
    server.listen(fixture._handle);
    return fixture;
  }

  final HttpServer _server;

  /// Host name published by the fixture.
  final String host;

  /// Email address whose domain resolves to this fixture.
  final String email;

  /// Opaque access token issued for one acceptance run.
  final String token;

  /// Port on which the fixture listens.
  int get port => _server.port;

  /// Origin of every document served by the fixture.
  Uri get origin => Uri.http('$host:$port');

  /// Closes the fixture listener.
  Future<void> close() => _server.close();

  Future<void> _handle(HttpRequest request) async {
    final resources = SeparatorResources.current;
    final autoconfigPaths = <String>{
      resources.text(SeparatorKeys.discoveryAutoconfigWellKnownPath),
      resources.text(SeparatorKeys.discoveryAutoconfigMailPath),
    };
    final metadataPath = resources.template(
      SeparatorKeys.oauthRfc8414PathTemplate,
      <String, Object>{
        resources.text(SeparatorKeys.oauthPathPlaceholder): origin.path,
      },
    );
    try {
      if (request.method == 'GET' &&
          autoconfigPaths.contains(request.uri.path)) {
        await request.drain<void>();
        _write(
          request,
          HttpStatus.ok,
          resources.text(SeparatorKeys.oauthFrontendAutoconfigContentType),
          resources.template(
            SeparatorKeys.oauthFrontendAutoconfigTemplate,
            <String, Object>{
              resources.text(
                SeparatorKeys.oauthFrontendAutoconfigHostPlaceholder,
              ): host,
              resources.text(
                SeparatorKeys.oauthFrontendAutoconfigPortPlaceholder,
              ): port,
              resources.text(
                SeparatorKeys.oauthFrontendAutoconfigAuthenticationPlaceholder,
              ): resources.text(
                SeparatorKeys.oauthFrontendFixtureAuthentication,
              ),
            },
          ),
        );
        return;
      }
      if (request.method == 'GET' && request.uri.path == metadataPath) {
        await request.drain<void>();
        _writeJson(request, HttpStatus.ok, <String, Object>{
          resources.text(SeparatorKeys.oauthIssuerField): origin.toString(),
          resources.text(SeparatorKeys.oauthAuthorizationEndpointField): origin
              .replace(
                path: resources.text(
                  SeparatorKeys.oauthAuthorizationFixturePath,
                ),
              )
              .toString(),
          resources.text(SeparatorKeys.oauthTokenEndpointField): origin
              .replace(
                path: resources.text(SeparatorKeys.oauthTokenFixturePath),
              )
              .toString(),
          resources.text(SeparatorKeys.oauthRegistrationEndpointField): origin
              .replace(
                path: resources.text(
                  SeparatorKeys.oauthRegistrationFixturePath,
                ),
              )
              .toString(),
          resources.text(SeparatorKeys.oauthScopesField): <String>[
            resources.text(SeparatorKeys.oauthFixtureScope),
          ],
          resources.text(SeparatorKeys.oauthPkceMethodsField): <String>[
            resources.text(SeparatorKeys.oauthPkceMethodS256),
          ],
        });
        return;
      }
      if (request.method == 'POST' &&
          request.uri.path ==
              resources.text(SeparatorKeys.oauthRegistrationFixturePath)) {
        await request.drain<void>();
        _writeJson(request, HttpStatus.ok, <String, Object>{
          resources.text(SeparatorKeys.oauthRegistrationClientIdField):
              resources.text(SeparatorKeys.oauthFrontendFixtureClientId),
        });
        return;
      }
      if (request.method == 'POST' &&
          request.uri.path ==
              resources.text(SeparatorKeys.oauthTokenFixturePath)) {
        await request.drain<void>();
        _writeJson(request, HttpStatus.ok, <String, Object>{
          resources.text(SeparatorKeys.oauthTokenAccessTokenField): token,
        });
        return;
      }
      await request.drain<void>();
      _write(request, HttpStatus.notFound, _contentType(request), '');
    } on Object {
      await request.drain<void>();
      _write(
        request,
        HttpStatus.internalServerError,
        _contentType(request),
        '',
      );
    }
  }

  String _contentType(HttpRequest request) =>
      request.headers.contentType?.toString() ??
      SeparatorResources.current.text(
        SeparatorKeys.oauthFrontendAutoconfigContentType,
      );

  void _writeJson(HttpRequest request, int status, Object document) => _write(
    request,
    status,
    SeparatorResources.current.text(SeparatorKeys.oauthRegistrationContentType),
    jsonEncode(document),
  );

  void _write(
    HttpRequest request,
    int status,
    String contentType,
    String body,
  ) {
    request.response.statusCode = status;
    request.response.headers.contentType = ContentType.parse(contentType);
    request.response.write(body);
    unawaited(request.response.close());
  }

  static String _fixtureEmail() {
    final resources = SeparatorResources.current;
    return '${resources.text(SeparatorKeys.oauthFrontendFixtureEmailLocalPart)}'
        '${resources.text(SeparatorKeys.textAtSign)}'
        '${resources.text(SeparatorKeys.textLoopbackIpv4)}';
  }

  static String _opaqueValue() {
    final bytes = List<int>.generate(
      SeparatorResources.current.integer(
        SeparatorKeys.oauthFrontendFixtureCodeBytes,
      ),
      (_) => Random.secure().nextInt(256),
    );
    return base64Url
        .encode(bytes)
        .replaceAll(
          SeparatorResources.current.text(SeparatorKeys.oauthPkcePaddingMarker),
          '',
        );
  }
}
