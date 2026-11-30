/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:convert';

import 'package:core/core.dart';
import 'package:engine/src/access/access_policy.dart';
import 'package:engine/src/access/account_discovery_service.dart';
import 'package:engine/src/access/discovery_exception.dart';
import 'package:engine/src/access/discovery_http_client.dart';
import 'package:engine/src/access/oauth_discovery_exception.dart';
import 'package:engine/src/access/oauth_metadata_discovery_service.dart';
import 'package:protocol/protocol.dart';
import 'package:test/test.dart';

import 'account_discovery_test.dart' as discovery;

const Object _omitted = Object();
const String _domain = 'example.com';

final class FakeMetadataHttpClient implements DiscoveryHttpClient {
  final Map<String, DiscoveryDocument> documents = {};
  final Map<String, Uri> finalUris = {};
  final List<Uri> requested = <Uri>[];

  @override
  Future<DiscoveryDocument> get(
    Uri uri, {
    required Duration timeout,
    required int maxBytes,
    required int redirectBudget,
  }) async {
    requested.add(uri);
    final document = documents[uri.path];
    if (document == null) {
      throw DiscoveryException(
        SeparatorResources.current.text(
          SeparatorKeys.oauthErrorCodeDiscoveryFailed,
        ),
        'no document for this path',
      );
    }
    final override = finalUris[uri.path];
    return override == null
        ? document
        : (finalUri: override, body: document.body);
  }
}

String _metadata({
  Object issuer = _omitted,
  Object authorizationEndpoint = _omitted,
  Object tokenEndpoint = _omitted,
  Object registrationEndpoint = _omitted,
  Object scopes = _omitted,
  Object pkceMethods = _omitted,
}) {
  final resources = SeparatorResources.current;
  final fields = <String, Object>{};
  void include(List<String> key, Object value) {
    if (!identical(value, _omitted)) fields[resources.text(key)] = value;
  }

  include(SeparatorKeys.oauthIssuerField, issuer);
  include(SeparatorKeys.oauthAuthorizationEndpointField, authorizationEndpoint);
  include(SeparatorKeys.oauthTokenEndpointField, tokenEndpoint);
  include(SeparatorKeys.oauthRegistrationEndpointField, registrationEndpoint);
  include(SeparatorKeys.oauthScopesField, scopes);
  include(SeparatorKeys.oauthPkceMethodsField, pkceMethods);
  return jsonEncode(fields);
}

String _validDocument({
  Object? issuer,
  Object? authorizationEndpoint,
  Object? tokenEndpoint,
  Object? registrationEndpoint,
  Object? scopes,
  Object? pkceMethods,
}) => _metadata(
  issuer: issuer ?? Uri.https(_domain).toString(),
  authorizationEndpoint:
      authorizationEndpoint ?? Uri.https(_domain, '/authorize').toString(),
  tokenEndpoint: tokenEndpoint ?? Uri.https(_domain, '/token').toString(),
  registrationEndpoint: registrationEndpoint ?? _omitted,
  scopes: scopes ?? <String>['mail.read'],
  pkceMethods:
      pkceMethods ??
      <String>[
        SeparatorResources.current.text(SeparatorKeys.oauthPkceMethodS256),
      ],
);

String _wellKnownPath(List<String> key) {
  final resources = SeparatorResources.current;
  return resources.template(key, <String, Object>{
    resources.text(SeparatorKeys.oauthPathPlaceholder): '',
  });
}

Future<void> _expectFailure(Future<Object?> operation, List<String> codeKey) =>
    expectLater(
      operation,
      throwsA(
        isA<OAuthDiscoveryException>().having(
          (error) => error.code,
          'code',
          SeparatorResources.current.text(codeKey),
        ),
      ),
    );

void main() {
  late AccessPolicy policy;
  late FakeMetadataHttpClient http;
  late OAuthMetadataDiscoveryService service;

  setUp(() {
    policy = AccessPolicy.fromYaml(discovery.policyYaml);
    http = FakeMetadataHttpClient();
    service = OAuthMetadataDiscoveryService(policy: policy, http: http);
  });

  test('RFC 8414 metadata yields an immutable configuration', () async {
    http.documents[_wellKnownPath(SeparatorKeys.oauthRfc8414PathTemplate)] = (
      finalUri: Uri.https(
        _domain,
        _wellKnownPath(SeparatorKeys.oauthRfc8414PathTemplate),
      ),
      body: _validDocument(
        registrationEndpoint: Uri.https(_domain, '/register').toString(),
        scopes: <String>['mail.read', 'mail.write'],
      ),
    );

    final configuration = await service.discover(_domain);

    expect(configuration.issuer, Uri.https(_domain));
    expect(
      configuration.authorizationEndpoint,
      Uri.https(_domain, '/authorize'),
    );
    expect(configuration.tokenEndpoint, Uri.https(_domain, '/token'));
    expect(configuration.registrationEndpoint, Uri.https(_domain, '/register'));
    expect(configuration.scopes, <String>['mail.read', 'mail.write']);
    expect(configuration.supportsPkce, isTrue);
    expect(http.requested, hasLength(1));
    expect(
      http.requested.single.path,
      _wellKnownPath(SeparatorKeys.oauthRfc8414PathTemplate),
    );
  });

  test('loopback fixtures are discovered over the policy HTTP port', () async {
    final resources = SeparatorResources.current;
    final host = resources.text(SeparatorKeys.textLoopbackIpv4);
    final origin = Uri.http('$host:8877');
    policy = AccessPolicy.fromYaml(
      discovery.policyYaml.replaceFirst(
        'loopback_fixture_http_port: 0',
        'loopback_fixture_http_port: 8877',
      ),
    );
    service = OAuthMetadataDiscoveryService(policy: policy, http: http);
    final path = _wellKnownPath(SeparatorKeys.oauthRfc8414PathTemplate);
    http.documents[path] = (
      finalUri: origin.replace(path: path),
      body: _metadata(
        issuer: origin.toString(),
        authorizationEndpoint: origin
            .replace(
              path: resources.text(SeparatorKeys.oauthAuthorizationFixturePath),
            )
            .toString(),
        tokenEndpoint: origin
            .replace(path: resources.text(SeparatorKeys.oauthTokenFixturePath))
            .toString(),
        registrationEndpoint: origin
            .replace(
              path: resources.text(SeparatorKeys.oauthRegistrationFixturePath),
            )
            .toString(),
        scopes: <String>[resources.text(SeparatorKeys.oauthFixtureScope)],
        pkceMethods: <String>[
          resources.text(SeparatorKeys.oauthPkceMethodS256),
        ],
      ),
    );

    final configuration = await service.discover(host);

    expect(configuration.issuer, origin);
    expect(
      configuration.authorizationEndpoint,
      origin.replace(
        path: resources.text(SeparatorKeys.oauthAuthorizationFixturePath),
      ),
    );
    expect(http.requested.single, origin.replace(path: path));
  });

  test(
    'OpenID Connect metadata is read when RFC 8414 metadata is malformed',
    () async {
      final rfcPath = _wellKnownPath(SeparatorKeys.oauthRfc8414PathTemplate);
      final openIdPath = _wellKnownPath(SeparatorKeys.oauthOpenIdPathTemplate);
      http.documents[rfcPath] = (
        finalUri: Uri.https(_domain, rfcPath),
        body: 'not JSON',
      );
      http.documents[openIdPath] = (
        finalUri: Uri.https(_domain, openIdPath),
        body: _validDocument(),
      );

      final configuration = await service.discover(_domain);

      expect(
        configuration.authorizationEndpoint,
        Uri.https(_domain, '/authorize'),
      );
      expect(http.requested.map((uri) => uri.path), <String>[
        rfcPath,
        openIdPath,
      ]);
    },
  );

  test('a missing authorization endpoint fails closed', () async {
    final path = _wellKnownPath(SeparatorKeys.oauthRfc8414PathTemplate);
    http.documents[path] = (
      finalUri: Uri.https(_domain, path),
      body: _validDocument(authorizationEndpoint: _omitted),
    );
    await _expectFailure(
      service.discover(_domain),
      SeparatorKeys.oauthErrorCodeDiscoveryIncomplete,
    );
  });

  test('a missing token endpoint fails closed', () async {
    final path = _wellKnownPath(SeparatorKeys.oauthRfc8414PathTemplate);
    http.documents[path] = (
      finalUri: Uri.https(_domain, path),
      body: _validDocument(tokenEndpoint: _omitted),
    );
    await _expectFailure(
      service.discover(_domain),
      SeparatorKeys.oauthErrorCodeDiscoveryIncomplete,
    );
  });

  test('a missing registration endpoint is accepted as null', () async {
    final path = _wellKnownPath(SeparatorKeys.oauthRfc8414PathTemplate);
    http.documents[path] = (
      finalUri: Uri.https(_domain, path),
      body: _validDocument(),
    );

    final configuration = await service.discover(_domain);

    expect(configuration.registrationEndpoint, isNull);
  });

  test('a missing PKCE method list fails closed', () async {
    final path = _wellKnownPath(SeparatorKeys.oauthRfc8414PathTemplate);
    http.documents[path] = (
      finalUri: Uri.https(_domain, path),
      body: _validDocument(pkceMethods: _omitted),
    );
    await _expectFailure(
      service.discover(_domain),
      SeparatorKeys.oauthErrorCodeUnsupportedPkce,
    );
  });

  test('an unsupported PKCE method list fails closed', () async {
    final path = _wellKnownPath(SeparatorKeys.oauthRfc8414PathTemplate);
    final unsupported =
        '${SeparatorResources.current.text(SeparatorKeys.oauthPkceMethodS256)}x';
    http.documents[path] = (
      finalUri: Uri.https(_domain, path),
      body: _validDocument(pkceMethods: <String>[unsupported]),
    );
    await _expectFailure(
      service.discover(_domain),
      SeparatorKeys.oauthErrorCodeUnsupportedPkce,
    );
  });

  test('a plaintext endpoint fails closed', () async {
    final path = _wellKnownPath(SeparatorKeys.oauthRfc8414PathTemplate);
    http.documents[path] = (
      finalUri: Uri.https(_domain, path),
      body: _validDocument(authorizationEndpoint: 'http://$_domain/authorize'),
    );
    await _expectFailure(
      service.discover(_domain),
      SeparatorKeys.oauthErrorCodeInsecureTransport,
    );
  });

  test('a cross-origin redirect fails closed', () async {
    final path = _wellKnownPath(SeparatorKeys.oauthRfc8414PathTemplate);
    http.documents[path] = (
      finalUri: Uri.https('attacker.invalid', path),
      body: _validDocument(),
    );
    await _expectFailure(
      service.discover(_domain),
      SeparatorKeys.oauthErrorCodeUnsafeRedirect,
    );
  });

  test('an oversized document fails closed', () async {
    final path = _wellKnownPath(SeparatorKeys.oauthRfc8414PathTemplate);
    http.documents[path] = (
      finalUri: Uri.https(_domain, path),
      body: _validDocument() + 'x' * policy.maxDocumentBytes,
    );
    await _expectFailure(
      service.discover(_domain),
      SeparatorKeys.oauthErrorCodeOversizedDocument,
    );
  });

  test('a control character in the issuer fails closed', () async {
    final path = _wellKnownPath(SeparatorKeys.oauthRfc8414PathTemplate);
    http.documents[path] = (
      finalUri: Uri.https(_domain, path),
      body: _validDocument(
        issuer: '${Uri.https(_domain)}${TextTokens.lineFeed}',
      ),
    );
    await _expectFailure(
      service.discover(_domain),
      SeparatorKeys.oauthErrorCodeUnsafeControlCharacter,
    );
  });

  test('a control character in an endpoint fails closed', () async {
    final path = _wellKnownPath(SeparatorKeys.oauthRfc8414PathTemplate);
    http.documents[path] = (
      finalUri: Uri.https(_domain, path),
      body: _validDocument(
        tokenEndpoint:
            '${Uri.https(_domain, '/token')}${TextTokens.horizontalTab}',
      ),
    );
    await _expectFailure(
      service.discover(_domain),
      SeparatorKeys.oauthErrorCodeUnsafeControlCharacter,
    );
  });

  test('an issuer from another origin fails closed', () async {
    final path = _wellKnownPath(SeparatorKeys.oauthRfc8414PathTemplate);
    http.documents[path] = (
      finalUri: Uri.https(_domain, path),
      body: _validDocument(issuer: Uri.https('attacker.invalid').toString()),
    );
    await _expectFailure(
      service.discover(_domain),
      SeparatorKeys.oauthErrorCodeIssuerMismatch,
    );
  });

  test('malformed metadata from both documents fails closed', () async {
    for (final key in const [
      SeparatorKeys.oauthRfc8414PathTemplate,
      SeparatorKeys.oauthOpenIdPathTemplate,
    ]) {
      final path = _wellKnownPath(key);
      http.documents[path] = (
        finalUri: Uri.https(_domain, path),
        body: 'not JSON',
      );
    }

    await _expectFailure(
      service.discover(_domain),
      SeparatorKeys.oauthErrorCodeInvalidDocument,
    );
  });

  test('an OAuth bearer account carries validated metadata', () async {
    final path = _wellKnownPath(SeparatorKeys.oauthRfc8414PathTemplate);
    http.documents[path] = (
      finalUri: Uri.https(_domain, path),
      body: _validDocument(),
    );
    final accountHttp = discovery.FakeDiscoveryHttpClient();
    accountHttp.documents[_domain] = (
      finalUri: Uri.https(_domain, '/config.xml'),
      body: discovery.autoconfig(),
    );
    final service = AccountDiscoveryService(
      policy: policy,
      http: accountHttp,
      dns: discovery.FakeDnsSrvResolver(),
      oauth: OAuthMetadataDiscoveryService(policy: policy, http: http),
    );

    final account = await service.discover('user@$_domain');

    expect(account.smtp.authentication, AccountAuthentication.oauthBearer);
    expect(account.oauth, isNotNull);
    expect(account.oauth?.issuer, Uri.https(_domain));
    expect(
      account.oauth?.authorizationEndpoint,
      Uri.https(_domain, '/authorize'),
    );
    expect(http.requested, hasLength(1));
  });

  test('a password account does not request metadata', () async {
    final accountHttp = discovery.FakeDiscoveryHttpClient();
    accountHttp.documents[_domain] = (
      finalUri: Uri.https(_domain, '/config.xml'),
      body: discovery.autoconfig(smtpAuthentication: 'password-cleartext'),
    );
    final service = AccountDiscoveryService(
      policy: policy,
      http: accountHttp,
      dns: discovery.FakeDnsSrvResolver(),
      oauth: OAuthMetadataDiscoveryService(policy: policy, http: http),
    );

    final account = await service.discover('user@$_domain');

    expect(account.oauth, isNull);
    expect(account.imap.authentication, AccountAuthentication.password);
    expect(http.requested, isEmpty);
  });

  test('a failed OAuth discovery leaves the mail endpoints intact', () async {
    final accountHttp = discovery.FakeDiscoveryHttpClient();
    accountHttp.documents[_domain] = (
      finalUri: Uri.https(_domain, '/config.xml'),
      body: discovery.autoconfig(),
    );
    final service = AccountDiscoveryService(
      policy: policy,
      http: accountHttp,
      dns: discovery.FakeDnsSrvResolver(),
      oauth: OAuthMetadataDiscoveryService(policy: policy, http: http),
    );

    final account = await service.discover('user@$_domain');

    expect(account.imap.authentication, AccountAuthentication.password);
    expect(account.smtp.authentication, AccountAuthentication.oauthBearer);
    expect(account.oauth, isNull);
    expect(http.requested, hasLength(2));
  });
}
