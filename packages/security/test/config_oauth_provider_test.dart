/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:convert';
import 'dart:math';

import 'package:core/core.dart';
import 'package:crypto/crypto.dart';
import 'package:protocol/protocol.dart';
import 'package:security/security.dart';
import 'package:test/test.dart';

String _domain() =>
    SeparatorResources.current.text(SeparatorKeys.oauthFixtureDomain);

String _alternateDomain() =>
    SeparatorResources.current.text(SeparatorKeys.oauthAlternateDomain);

final class FakeTokenHttpClient implements OAuthTokenHttpClient {
  final List<Uri> requested = <Uri>[];
  final List<Map<String, Object?>> bodies = <Map<String, Object?>>[];
  late OAuthTokenDocument response;
  Object? thrown;

  @override
  Future<OAuthTokenDocument> post(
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

String _challenge(String verifier) {
  final resources = SeparatorResources.current;
  return base64Url
      .encode(sha256.convert(utf8.encode(verifier)).bytes)
      .replaceAll(resources.text(SeparatorKeys.oauthPkcePaddingMarker), '');
}

String _tokenDocument(Object accessToken, {Object? refreshToken, Object? age}) {
  final resources = SeparatorResources.current;
  final fields = <String, Object>{
    resources.text(SeparatorKeys.oauthTokenAccessTokenField): accessToken,
  };
  if (refreshToken != null) {
    fields[resources.text(SeparatorKeys.oauthTokenRefreshTokenField)] =
        refreshToken;
  }
  if (age != null) {
    fields[resources.text(SeparatorKeys.oauthTokenExpiresInField)] = age;
  }
  return jsonEncode(fields);
}

Future<void> _expectFailure(Future<Object?> operation, List<String> codeKey) =>
    expectLater(
      operation,
      throwsA(
        isA<OAuthException>().having(
          (error) => error.message,
          'message',
          SeparatorResources.current.text(codeKey),
        ),
      ),
    );

void main() {
  late Uri redirectUri;
  late OAuthConfiguration configuration;
  late OAuthRegistrationResult registration;
  late FakeTokenHttpClient http;
  late ConfiguredOAuthProvider provider;
  late String clientId;

  setUp(() {
    final resources = SeparatorResources.current;
    redirectUri = Uri.parse(
      resources.text(SeparatorKeys.oauthFixtureRedirectUri),
    );
    configuration = OAuthConfiguration(
      issuer: Uri.https(_domain()),
      authorizationEndpoint: Uri.https(
        _domain(),
        resources.text(SeparatorKeys.oauthAuthorizationFixturePath),
      ),
      tokenEndpoint: Uri.https(
        _domain(),
        resources.text(SeparatorKeys.oauthTokenFixturePath),
      ),
      registrationEndpoint: Uri.https(
        _domain(),
        resources.text(SeparatorKeys.oauthRegistrationFixturePath),
      ),
      scopes: <String>[resources.text(SeparatorKeys.oauthFixtureScope)],
      supportsPkce: true,
    );
    clientId = _opaqueValue('identifier');
    registration = OAuthRegistrationResult(
      issuer: configuration.issuer,
      registrationEndpoint: configuration.registrationEndpoint!,
      clientId: clientId,
      clientSecret: null,
      tokenEndpointAuthMethod: resources.text(
        SeparatorKeys.oauthRegistrationAuthMethodNone,
      ),
    );
    http = FakeTokenHttpClient();
    provider = ConfiguredOAuthProvider(
      configuration: configuration,
      registration: registration,
      http: http,
    );
    final accessToken = _opaqueValue('access');
    http.response = (
      finalUri: configuration.tokenEndpoint,
      body: _tokenDocument(accessToken),
    );
  });

  test('the authorization URI carries state and an S256 challenge', () {
    final resources = SeparatorResources.current;
    final state = _opaqueValue('state');

    final uri = provider.authorizationUri(
      redirectUri: redirectUri,
      state: state,
    );

    expect(uri.origin, configuration.authorizationEndpoint.origin);
    expect(uri.path, configuration.authorizationEndpoint.path);
    expect(
      uri.queryParameters[resources.text(
        SeparatorKeys.oauthAuthorizationResponseTypeField,
      )],
      resources.text(SeparatorKeys.oauthRegistrationResponseTypeCode),
    );
    expect(
      uri.queryParameters[resources.text(
        SeparatorKeys.oauthAuthorizationClientIdField,
      )],
      clientId,
    );
    expect(
      uri.queryParameters[resources.text(
        SeparatorKeys.oauthAuthorizationRedirectUriField,
      )],
      redirectUri.toString(),
    );
    expect(
      uri.queryParameters[resources.text(
        SeparatorKeys.oauthAuthorizationScopeField,
      )],
      configuration.scopes.join(
        resources.text(SeparatorKeys.oauthScopeSeparator),
      ),
    );
    expect(
      uri.queryParameters[resources.text(
        SeparatorKeys.oauthAuthorizationStateField,
      )],
      state,
    );
    expect(
      uri.queryParameters[resources.text(
        SeparatorKeys.oauthAuthorizationChallengeMethodField,
      )],
      resources.text(SeparatorKeys.oauthPkceMethodS256),
    );
    final challenge =
        uri.queryParameters[resources.text(
          SeparatorKeys.oauthAuthorizationChallengeField,
        )];
    expect(challenge, isNotEmpty);
    expect(
      challenge!.contains(resources.text(SeparatorKeys.oauthPkcePaddingMarker)),
      isFalse,
    );
  });

  test('code redemption posts the verifier bound to the state', () async {
    final resources = SeparatorResources.current;
    final state = _opaqueValue('state');
    final code = _opaqueValue('code');
    final authorization = provider.authorizationUri(
      redirectUri: redirectUri,
      state: state,
    );
    final challenge =
        authorization.queryParameters[resources.text(
          SeparatorKeys.oauthAuthorizationChallengeField,
        )];
    final accessToken = _opaqueValue('access');
    final refreshToken = _opaqueValue('refresh');
    http.response = (
      finalUri: configuration.tokenEndpoint,
      body: _tokenDocument(accessToken, refreshToken: refreshToken, age: 3600),
    );

    final token = await provider.redeemCode(
      code: code,
      state: state,
      redirectUri: redirectUri,
    );

    expect(token.accessToken, accessToken);
    expect(token.refreshToken, refreshToken);
    expect(http.requested, <Uri>[configuration.tokenEndpoint]);
    final body = http.bodies.single;
    expect(
      body[resources.text(SeparatorKeys.oauthTokenGrantTypeField)],
      resources.text(SeparatorKeys.oauthRegistrationGrantTypeCode),
    );
    expect(body[resources.text(SeparatorKeys.oauthTokenCodeField)], code);
    expect(
      body[resources.text(SeparatorKeys.oauthTokenClientIdField)],
      clientId,
    );
    expect(
      body[resources.text(SeparatorKeys.oauthTokenVerifierField)],
      isNotEmpty,
    );
    expect(
      _challenge(
        body[resources.text(SeparatorKeys.oauthTokenVerifierField)]! as String,
      ),
      challenge,
    );
    expect(
      body.containsKey(
        resources.text(SeparatorKeys.oauthTokenClientSecretField),
      ),
      isFalse,
    );
  });

  test('a returned client secret is sent only on the token request', () async {
    final resources = SeparatorResources.current;
    final secret = _opaqueValue('secret');
    provider = ConfiguredOAuthProvider(
      configuration: configuration,
      registration: OAuthRegistrationResult(
        issuer: registration.issuer,
        registrationEndpoint: registration.registrationEndpoint,
        clientId: clientId,
        clientSecret: secret,
        tokenEndpointAuthMethod: registration.tokenEndpointAuthMethod,
      ),
      http: http,
    );
    final state = _opaqueValue('state');
    final authorization = provider.authorizationUri(
      redirectUri: redirectUri,
      state: state,
    );

    expect(authorization.toString().contains(secret), isFalse);

    await provider.redeemCode(
      code: _opaqueValue('code'),
      state: state,
      redirectUri: redirectUri,
    );

    expect(
      http.bodies.single[resources.text(
        SeparatorKeys.oauthTokenClientSecretField,
      )],
      secret,
    );
  });

  test('a redemption without a matching verifier fails closed', () async {
    await _expectFailure(
      provider.redeemCode(
        code: _opaqueValue('code'),
        state: _opaqueValue('state'),
        redirectUri: redirectUri,
      ),
      SeparatorKeys.oauthErrorCodeTokenMissingVerifier,
    );
    expect(http.requested, isEmpty);
  });

  test('a plaintext token endpoint fails closed', () async {
    final resources = SeparatorResources.current;
    final plaintext = OAuthConfiguration(
      issuer: configuration.issuer,
      authorizationEndpoint: configuration.authorizationEndpoint,
      tokenEndpoint: Uri.parse(
        '${resources.text(SeparatorKeys.oauthInsecureScheme)}://${_domain()}'
        '${resources.text(SeparatorKeys.oauthTokenFixturePath)}',
      ),
      registrationEndpoint: configuration.registrationEndpoint,
      scopes: configuration.scopes,
      supportsPkce: true,
    );
    final hostile = ConfiguredOAuthProvider(
      configuration: plaintext,
      registration: registration,
      http: http,
    );
    final state = _opaqueValue('state');
    hostile.authorizationUri(redirectUri: redirectUri, state: state);

    await _expectFailure(
      hostile.redeemCode(
        code: _opaqueValue('code'),
        state: state,
        redirectUri: redirectUri,
      ),
      SeparatorKeys.oauthErrorCodeTokenInsecureTransport,
    );
    expect(http.requested, isEmpty);
  });

  test('a token response without an access token fails closed', () async {
    final resources = SeparatorResources.current;
    http.response = (
      finalUri: configuration.tokenEndpoint,
      body: jsonEncode(<String, Object>{}),
    );
    final state = _opaqueValue('state');
    provider.authorizationUri(redirectUri: redirectUri, state: state);

    await _expectFailure(
      provider.redeemCode(
        code: _opaqueValue('code'),
        state: state,
        redirectUri: redirectUri,
      ),
      SeparatorKeys.oauthErrorCodeTokenMissingAccessToken,
    );
    expect(
      resources.text(SeparatorKeys.oauthErrorCodeTokenMissingAccessToken),
      isNotEmpty,
    );
  });

  test('a plaintext authorization endpoint fails closed', () {
    final resources = SeparatorResources.current;
    final plaintext = OAuthConfiguration(
      issuer: configuration.issuer,
      authorizationEndpoint: Uri.parse(
        '${resources.text(SeparatorKeys.oauthInsecureScheme)}://${_domain()}'
        '${resources.text(SeparatorKeys.oauthAuthorizationFixturePath)}',
      ),
      tokenEndpoint: configuration.tokenEndpoint,
      registrationEndpoint: configuration.registrationEndpoint,
      scopes: configuration.scopes,
      supportsPkce: true,
    );
    final hostile = ConfiguredOAuthProvider(
      configuration: plaintext,
      registration: registration,
      http: http,
    );

    expect(
      () => hostile.authorizationUri(
        redirectUri: redirectUri,
        state: _opaqueValue('state'),
      ),
      throwsA(
        isA<OAuthException>().having(
          (error) => error.message,
          'message',
          resources.text(SeparatorKeys.oauthErrorCodeTokenInsecureTransport),
        ),
      ),
    );
  });

  test('a cross-origin token response fails closed', () async {
    http.response = (
      finalUri: Uri.https(_alternateDomain(), configuration.tokenEndpoint.path),
      body: http.response.body,
    );
    final state = _opaqueValue('state');
    provider.authorizationUri(redirectUri: redirectUri, state: state);

    await _expectFailure(
      provider.redeemCode(
        code: _opaqueValue('code'),
        state: state,
        redirectUri: redirectUri,
      ),
      SeparatorKeys.oauthErrorCodeTokenUnsafeRedirect,
    );
  });

  test('an oversized token document fails closed', () async {
    final limit = SeparatorResources.current.integer(
      SeparatorKeys.oauthTokenMaxDocumentBytes,
    );
    http.response = (
      finalUri: configuration.tokenEndpoint,
      body: 'x' * (limit + 1),
    );
    final state = _opaqueValue('state');
    provider.authorizationUri(redirectUri: redirectUri, state: state);

    await _expectFailure(
      provider.redeemCode(
        code: _opaqueValue('code'),
        state: state,
        redirectUri: redirectUri,
      ),
      SeparatorKeys.oauthErrorCodeTokenOversizedDocument,
    );
  });

  test('a multibyte token document is measured in bytes', () async {
    final limit = SeparatorResources.current.integer(
      SeparatorKeys.oauthTokenMaxDocumentBytes,
    );
    http.response = (
      finalUri: configuration.tokenEndpoint,
      body: 'é' * ((limit ~/ 2) + 1),
    );
    final state = _opaqueValue('state');
    provider.authorizationUri(redirectUri: redirectUri, state: state);

    await _expectFailure(
      provider.redeemCode(
        code: _opaqueValue('code'),
        state: state,
        redirectUri: redirectUri,
      ),
      SeparatorKeys.oauthErrorCodeTokenOversizedDocument,
    );
  });

  test('a control character in a token field fails closed', () async {
    final resources = SeparatorResources.current;
    final control = String.fromCharCode(
      resources.integer(SeparatorKeys.controlNullCodeUnit),
    );
    http.response = (
      finalUri: configuration.tokenEndpoint,
      body: _tokenDocument('${_opaqueValue('access')}$control'),
    );
    final state = _opaqueValue('state');
    provider.authorizationUri(redirectUri: redirectUri, state: state);

    await _expectFailure(
      provider.redeemCode(
        code: _opaqueValue('code'),
        state: state,
        redirectUri: redirectUri,
      ),
      SeparatorKeys.oauthErrorCodeTokenControlCharacter,
    );
  });
}
