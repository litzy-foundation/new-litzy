/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:convert';
import 'dart:math';

import 'package:core/core.dart';
import 'package:engine/src/access/access_policy.dart';
import 'package:engine/src/access/oauth_registration_exception.dart';
import 'package:engine/src/access/oauth_registration_http_client.dart';
import 'package:engine/src/access/oauth_registration_request_factory.dart';
import 'package:engine/src/access/oauth_registration_service.dart';
import 'package:protocol/protocol.dart';
import 'package:test/test.dart';

import 'account_discovery_test.dart' as discovery;

const Object _omitted = Object();

String _domain() =>
    SeparatorResources.current.text(SeparatorKeys.oauthFixtureDomain);

String _alternateDomain() =>
    SeparatorResources.current.text(SeparatorKeys.oauthAlternateDomain);

final class FakeRegistrationHttpClient implements OAuthRegistrationHttpClient {
  final List<Uri> requested = <Uri>[];
  final List<Map<String, Object?>> bodies = <Map<String, Object?>>[];
  late RegistrationDocument response;
  Object? thrown;

  @override
  Future<RegistrationDocument> post(
    Uri uri, {
    required String body,
    required Duration timeout,
    required int maxBytes,
    required int redirectBudget,
  }) async {
    requested.add(uri);
    bodies.add(jsonDecode(body) as Map<String, Object?>);
    if (thrown != null) throw thrown!;
    return response;
  }
}

List<int> _randomBytes(int length) =>
    List<int>.generate(length, (_) => Random.secure().nextInt(256));

String _opaqueValue(String prefix) {
  final resources = SeparatorResources.current;
  final bytes = _randomBytes(
    resources.integer(SeparatorKeys.oauthPkceVerifierBytes),
  );
  return '$prefix${base64Url.encode(bytes).replaceAll(resources.text(SeparatorKeys.oauthPkcePaddingMarker), '')}';
}

String _registrationDocument({
  Object clientId = _omitted,
  Object clientSecret = _omitted,
  Object authMethod = _omitted,
}) {
  final resources = SeparatorResources.current;
  final fields = <String, Object>{};
  void include(List<String> key, Object value) {
    if (!identical(value, _omitted)) fields[resources.text(key)] = value;
  }

  include(SeparatorKeys.oauthRegistrationClientIdField, clientId);
  include(SeparatorKeys.oauthRegistrationClientSecretField, clientSecret);
  if (!identical(authMethod, _omitted)) {
    include(SeparatorKeys.oauthRegistrationAuthMethodField, authMethod);
  }
  return jsonEncode(fields);
}

Future<void> _expectFailure(Future<Object?> operation, List<String> codeKey) =>
    expectLater(
      operation,
      throwsA(
        isA<OAuthRegistrationException>().having(
          (error) => error.code,
          'code',
          SeparatorResources.current.text(codeKey),
        ),
      ),
    );

void main() {
  late AccessPolicy policy;
  late FakeRegistrationHttpClient http;
  late OAuthRegistrationService service;
  late Uri registrationEndpoint;
  late Uri redirectUri;
  late OAuthConfiguration configuration;
  late OAuthRegistrationRequest request;

  setUp(() {
    policy = AccessPolicy.fromYaml(discovery.policyYaml);
    http = FakeRegistrationHttpClient();
    service = OAuthRegistrationService(policy: policy, http: http);
    registrationEndpoint = Uri.https(
      _domain(),
      SeparatorResources.current.text(
        SeparatorKeys.oauthRegistrationFixturePath,
      ),
    );
    redirectUri = Uri.parse(
      SeparatorResources.current.text(SeparatorKeys.oauthFixtureRedirectUri),
    );
    configuration = OAuthConfiguration(
      issuer: Uri.https(_domain()),
      authorizationEndpoint: Uri.https(
        _domain(),
        SeparatorResources.current.text(
          SeparatorKeys.oauthAuthorizationFixturePath,
        ),
      ),
      tokenEndpoint: Uri.https(
        _domain(),
        SeparatorResources.current.text(SeparatorKeys.oauthTokenFixturePath),
      ),
      registrationEndpoint: registrationEndpoint,
      scopes: <String>[
        SeparatorResources.current.text(SeparatorKeys.oauthFixtureScope),
      ],
      supportsPkce: true,
    );
    request = const OAuthRegistrationRequestFactory().create(
      configuration: configuration,
      redirectUri: redirectUri,
    );
    final clientId = _opaqueValue('identifier');
    http.response = (
      finalUri: registrationEndpoint,
      body: _registrationDocument(clientId: clientId),
    );
  });

  test('a public-client registration produces an immutable result', () async {
    final resources = SeparatorResources.current;
    final clientId = _opaqueValue('identifier');

    expect(request.issuer, Uri.https(_domain()));
    expect(request.registrationEndpoint, registrationEndpoint);
    expect(request.redirectUri, redirectUri);
    expect(request.scopes, configuration.scopes);
    expect(
      request.profile.tokenEndpointAuthMethod,
      resources.text(SeparatorKeys.oauthRegistrationAuthMethodNone),
    );
    expect(request.profile.grantTypes, <String>[
      resources.text(SeparatorKeys.oauthRegistrationGrantTypeCode),
    ]);
    expect(request.profile.responseTypes, <String>[
      resources.text(SeparatorKeys.oauthRegistrationResponseTypeCode),
    ]);

    http.response = (
      finalUri: registrationEndpoint,
      body: _registrationDocument(clientId: clientId),
    );
    final result = await service.register(request);

    expect(result.issuer, request.issuer);
    expect(result.registrationEndpoint, registrationEndpoint);
    expect(result.clientId, clientId);
    expect(result.clientSecret, isNull);
    expect(
      result.tokenEndpointAuthMethod,
      resources.text(SeparatorKeys.oauthRegistrationAuthMethodNone),
    );
    expect(http.requested, <Uri>[registrationEndpoint]);
    expect(
      http.bodies.single[resources.text(
        SeparatorKeys.oauthRegistrationRedirectUrisField,
      )],
      <Object?>[redirectUri.toString()],
    );
    expect(
      http.bodies.single[resources.text(
        SeparatorKeys.oauthRegistrationAuthMethodField,
      )],
      resources.text(SeparatorKeys.oauthRegistrationAuthMethodNone),
    );
    expect(
      http.bodies.single[resources.text(
        SeparatorKeys.oauthRegistrationScopeField,
      )],
      configuration.scopes.join(
        resources.text(SeparatorKeys.oauthScopeSeparator),
      ),
    );
  });

  test('a returned client secret stays only in the result', () async {
    final secret = _opaqueValue('secret');
    http.response = (
      finalUri: registrationEndpoint,
      body: _registrationDocument(
        clientId: _opaqueValue('identifier'),
        clientSecret: secret,
      ),
    );

    final result = await service.register(request);

    expect(result.clientSecret, secret);
  });

  test('a missing registration endpoint fails closed', () async {
    final missing = OAuthRegistrationRequest(
      issuer: request.issuer,
      registrationEndpoint: null,
      redirectUri: request.redirectUri,
      scopes: request.scopes,
      profile: request.profile,
    );

    await _expectFailure(
      service.register(missing),
      SeparatorKeys.oauthErrorCodeRegistrationMissingEndpoint,
    );
    expect(http.requested, isEmpty);
  });

  test('a plaintext registration endpoint fails closed', () async {
    final resources = SeparatorResources.current;
    final plaintext = Uri.parse(
      '${resources.text(SeparatorKeys.oauthInsecureScheme)}://${_domain()}'
      '${resources.text(SeparatorKeys.oauthRegistrationFixturePath)}',
    );
    final hostile = OAuthRegistrationRequest(
      issuer: request.issuer,
      registrationEndpoint: plaintext,
      redirectUri: request.redirectUri,
      scopes: request.scopes,
      profile: request.profile,
    );

    await _expectFailure(
      service.register(hostile),
      SeparatorKeys.oauthErrorCodeRegistrationInsecureTransport,
    );
    expect(http.requested, isEmpty);
  });

  test(
    'a registration endpoint outside the issuer origin fails closed',
    () async {
      final hostile = OAuthRegistrationRequest(
        issuer: request.issuer,
        registrationEndpoint: Uri.https(
          _alternateDomain(),
          registrationEndpoint.path,
        ),
        redirectUri: request.redirectUri,
        scopes: request.scopes,
        profile: request.profile,
      );

      await _expectFailure(
        service.register(hostile),
        SeparatorKeys.oauthErrorCodeRegistrationOriginMismatch,
      );
      expect(http.requested, isEmpty);
    },
  );

  test('a cross-origin redirect fails closed', () async {
    http.response = (
      finalUri: Uri.https(_alternateDomain(), registrationEndpoint.path),
      body: http.response.body,
    );

    await _expectFailure(
      service.register(request),
      SeparatorKeys.oauthErrorCodeRegistrationUnsafeRedirect,
    );
  });

  test('an oversized registration document fails closed', () async {
    http.response = (
      finalUri: registrationEndpoint,
      body: 'x' * (policy.maxDocumentBytes + 1),
    );

    await _expectFailure(
      service.register(request),
      SeparatorKeys.oauthErrorCodeRegistrationOversizedDocument,
    );
  });

  test('a multibyte registration document is measured in bytes', () async {
    http.response = (
      finalUri: registrationEndpoint,
      body: 'é' * ((policy.maxDocumentBytes ~/ 2) + 1),
    );

    await _expectFailure(
      service.register(request),
      SeparatorKeys.oauthErrorCodeRegistrationOversizedDocument,
    );
  });

  test('a control character in a registration field fails closed', () async {
    final resources = SeparatorResources.current;
    final control = String.fromCharCode(
      resources.integer(SeparatorKeys.controlNullCodeUnit),
    );
    http.response = (
      finalUri: registrationEndpoint,
      body: _registrationDocument(clientId: 'identifier$control'),
    );

    await _expectFailure(
      service.register(request),
      SeparatorKeys.oauthErrorCodeRegistrationControlCharacter,
    );
  });

  test('a control character in a registration field name fails closed', () async {
    final resources = SeparatorResources.current;
    final control = String.fromCharCode(
      resources.integer(SeparatorKeys.controlNullCodeUnit),
    );
    final field =
        '${resources.text(SeparatorKeys.oauthRegistrationClientIdField)}$control';
    http.response = (
      finalUri: registrationEndpoint,
      body: jsonEncode(<String, Object>{field: _opaqueValue('identifier')}),
    );

    await _expectFailure(
      service.register(request),
      SeparatorKeys.oauthErrorCodeRegistrationControlCharacter,
    );
  });

  test('malformed registration JSON fails closed', () async {
    http.response = (finalUri: registrationEndpoint, body: 'not JSON');

    await _expectFailure(
      service.register(request),
      SeparatorKeys.oauthErrorCodeRegistrationInvalidDocument,
    );
  });

  test(
    'a registration response without a client identifier fails closed',
    () async {
      http.response = (
        finalUri: registrationEndpoint,
        body: _registrationDocument(clientId: _omitted),
      );

      await _expectFailure(
        service.register(request),
        SeparatorKeys.oauthErrorCodeRegistrationMissingClientId,
      );
    },
  );

  test('an unsupported token endpoint auth method fails closed', () async {
    final resources = SeparatorResources.current;
    http.response = (
      finalUri: registrationEndpoint,
      body: _registrationDocument(
        clientId: _opaqueValue('identifier'),
        authMethod: resources.text(
          SeparatorKeys.oauthRegistrationAuthMethodConfidential,
        ),
      ),
    );

    await _expectFailure(
      service.register(request),
      SeparatorKeys.oauthErrorCodeRegistrationUnsupportedAuthMethod,
    );
  });

  test('a transport failure becomes a deterministic error', () async {
    http.thrown = StateError('transport down');

    await _expectFailure(
      service.register(request),
      SeparatorKeys.oauthErrorCodeRegistrationTransportFailed,
    );
  });
}
