/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:convert';
import 'dart:math';

import 'package:core/core.dart';
import 'package:test/test.dart';
import 'package:security/security.dart';

final class FakeKeychain implements SecretStore {
  final Map<String, String> entries = <String, String>{};

  bool failWrites = false;
  bool failReads = false;

  @override
  Future<void> put(String key, String secret) async {
    if (failWrites) throw const SecretStoreException('keychain is locked');
    entries[key] = secret;
  }

  @override
  Future<String?> get(String key) async {
    if (failReads) throw const SecretStoreException('keychain is locked');
    return entries[key];
  }

  @override
  Future<void> remove(String key) async {
    entries.remove(key);
  }
}

final class FakeOAuthProvider implements OAuthProvider {
  FakeOAuthProvider()
    : _goodCode = _opaqueValue('code'),
      _accessToken = _opaqueValue('access'),
      _refreshToken = _opaqueValue('refresh');

  @override
  String get id => 'example';

  String get goodCode => _goodCode;
  String get accessToken => _accessToken;

  final String _goodCode;
  final String _accessToken;
  final String _refreshToken;

  int redemptions = 0;

  @override
  Uri authorizationUri({required String redirectUri, required String state}) =>
      Uri.https('auth.example.invalid', '/authorize', {
        'redirect_uri': redirectUri,
        'state': state,
      });

  @override
  Future<OAuthToken> redeemCode({
    required String code,
    required String redirectUri,
  }) async {
    redemptions++;
    if (code != _goodCode) throw const OAuthException('code rejected');
    return OAuthToken(
      accessToken: _accessToken,
      refreshToken: _refreshToken,
      expiresAt: DateTime.utc(2026, 11, 28),
    );
  }
}

final class _Harness {
  _Harness() {
    keychain = FakeKeychain();
    provider = FakeOAuthProvider();
    vault = CredentialVault(store: keychain, providers: [provider]);
  }

  late final FakeKeychain keychain;
  late final FakeOAuthProvider provider;
  late final CredentialVault vault;
}

void main() {
  test('the authorization URI carries the redirect and the state', () {
    final harness = _Harness();

    final uri = harness.vault.authorizationUri(
      'example',
      redirectUri: 'litzy://oauth',
      state: 'state-1',
    );

    expect(uri.host, 'auth.example.invalid');
    expect(uri.queryParameters['redirect_uri'], 'litzy://oauth');
    expect(uri.queryParameters['state'], 'state-1');
  });

  test('an OAuth sign-in stores the token in the keychain', () async {
    final harness = _Harness();

    final token = await harness.vault.signInWithOAuth(
      'example',
      code: harness.provider.goodCode,
      redirectUri: 'litzy://oauth',
    );
    final stored = await harness.vault.oauthToken('example');

    expect(harness.provider.redemptions, 1);
    expect(token.accessToken, harness.provider.accessToken);
    expect(stored, token);
    expect(harness.keychain.entries.keys, ['oauth.example']);
  });

  test('a rejected code produces a typed error and no stored secret', () async {
    final harness = _Harness();

    await expectLater(
      harness.vault.signInWithOAuth(
        'example',
        code: _opaqueValue('code'),
        redirectUri: 'litzy://oauth',
      ),
      throwsA(
        isA<CredentialException>().having(
          (error) => error.code,
          'code',
          'oauth_failed',
        ),
      ),
    );
    expect(harness.keychain.entries, isEmpty);
  });

  test(
    'a secure credential form stores a password per server and account',
    () async {
      final harness = _Harness();
      final server = Uri.parse('imap://imap.example.invalid');
      final password = _opaqueValue('password');

      await harness.vault.storePassword(
        server: server,
        username: 'alice',
        password: password,
      );
      final stored = await harness.vault.password(
        server: server,
        username: 'alice',
      );
      final other = await harness.vault.password(
        server: server,
        username: 'bob',
      );

      expect(stored, password);
      expect(other, isNull);
      expect(harness.keychain.entries.keys, [
        'password.imap.example.invalid.alice',
      ]);
    },
  );

  test('forgetting a credential removes it from the keychain', () async {
    final harness = _Harness();
    final server = Uri.parse('smtp://smtp.example.invalid');
    final password = _opaqueValue('password');
    await harness.vault.signInWithOAuth(
      'example',
      code: harness.provider.goodCode,
      redirectUri: 'litzy://oauth',
    );
    await harness.vault.storePassword(
      server: server,
      username: 'alice',
      password: password,
    );

    await harness.vault.forgetOAuth('example');
    await harness.vault.forgetPassword(server: server, username: 'alice');

    expect(await harness.vault.oauthToken('example'), isNull);
    expect(
      await harness.vault.password(server: server, username: 'alice'),
      isNull,
    );
    expect(harness.keychain.entries, isEmpty);
  });

  test('an unknown provider is rejected before any request', () async {
    final harness = _Harness();

    await expectLater(
      harness.vault.signInWithOAuth(
        'missing',
        code: harness.provider.goodCode,
        redirectUri: 'litzy://oauth',
      ),
      throwsA(
        isA<CredentialException>().having(
          (error) => error.code,
          'code',
          'unknown_provider',
        ),
      ),
    );
    expect(harness.provider.redemptions, 0);
  });

  test('a corrupt stored token is reported explicitly', () async {
    final harness = _Harness();
    await harness.keychain.put('oauth.example', 'not a token');

    await expectLater(
      harness.vault.oauthToken('example'),
      throwsA(
        isA<CredentialException>().having(
          (error) => error.code,
          'code',
          'corrupt_credential',
        ),
      ),
    );
  });

  test('a keychain write failure becomes a deterministic error', () async {
    final harness = _Harness();
    harness.keychain.failWrites = true;
    final password = _opaqueValue('password');

    await expectLater(
      harness.vault.storePassword(
        server: Uri.parse('imap://imap.example.invalid'),
        username: 'alice',
        password: password,
      ),
      throwsA(
        isA<CredentialException>().having(
          (error) => error.code,
          'code',
          'storage_failed',
        ),
      ),
    );
    expect(harness.keychain.entries, isEmpty);
  });

  test('a keychain read failure becomes a deterministic error', () async {
    final harness = _Harness();
    harness.keychain.failReads = true;

    await expectLater(
      harness.vault.password(
        server: Uri.parse('imap://imap.example.invalid'),
        username: 'alice',
      ),
      throwsA(
        isA<CredentialException>().having(
          (error) => error.code,
          'code',
          'storage_failed',
        ),
      ),
    );
  });

  _configuredCredentialTests();
}

final class FakeOAuthCodeFlow implements OAuthCodeFlow {
  FakeOAuthCodeFlow({String? clientId, String? accessToken, this.clientSecret})
    : _clientId = clientId ?? _opaqueValue('identifier'),
      _accessToken = accessToken ?? _opaqueValue('access');

  @override
  final String? clientSecret;
  final Uri endpoint = Uri.https(
    SeparatorResources.current.text(SeparatorKeys.oauthFixtureDomain),
    SeparatorResources.current.text(
      SeparatorKeys.oauthAuthorizationFixturePath,
    ),
  );

  @override
  final String accountKey = SeparatorResources.current.text(
    SeparatorKeys.oauthFixtureDomain,
  );
  final String _clientId;
  final String _accessToken;

  int redemptions = 0;

  String get accessToken => _accessToken;

  @override
  String get clientId => _clientId;

  @override
  Uri authorizationUri({required Uri redirectUri, required String state}) =>
      endpoint.replace(
        queryParameters: <String, String>{
          SeparatorResources.current.text(
            SeparatorKeys.oauthAuthorizationStateField,
          ): state,
          SeparatorResources.current.text(
            SeparatorKeys.oauthAuthorizationRedirectUriField,
          ): redirectUri
              .toString(),
        },
      );

  @override
  Future<OAuthToken> redeemCode({
    required String code,
    required String state,
    required Uri redirectUri,
  }) async {
    redemptions++;
    return OAuthToken(accessToken: _accessToken);
  }
}

String _opaqueValue(String prefix) {
  final bytes = List<int>.generate(16, (_) => Random.secure().nextInt(256));
  return '$prefix${base64Url.encode(bytes).replaceAll(SeparatorResources.current.text(SeparatorKeys.oauthPkcePaddingMarker), '')}';
}

String _secretKey(String accountKey) => SeparatorResources.current.template(
  SeparatorKeys.oauthClientSecretKeyTemplate,
  <String, Object>{
    SeparatorResources.current.text(
      SeparatorKeys.oauthTemplateIssuerPlaceholder,
    ): accountKey,
  },
);

String _tokenKey(String accountKey) => SeparatorResources.current.template(
  SeparatorKeys.oauthConfiguredTokenKeyTemplate,
  <String, Object>{
    SeparatorResources.current.text(
      SeparatorKeys.oauthTemplateIssuerPlaceholder,
    ): accountKey,
  },
);

void _configuredCredentialTests() {
  group('configuration-driven credentials', () {
    test('a returned client secret reaches only the keychain', () async {
      final keychain = FakeKeychain();
      final secret = _opaqueValue('secret');
      final flow = FakeOAuthCodeFlow(clientSecret: secret);
      final vault = CredentialVault.forConfiguration(
        store: keychain,
        flow: flow,
      );

      await vault.storeClientSecret();

      expect(keychain.entries[_secretKey(flow.accountKey)], secret);
      expect(await vault.clientSecret(), secret);
      expect(keychain.entries, hasLength(1));
    });

    test('a public client stores no client secret', () async {
      final keychain = FakeKeychain();
      final vault = CredentialVault.forConfiguration(
        store: keychain,
        flow: FakeOAuthCodeFlow(),
      );

      await vault.storeClientSecret();

      expect(keychain.entries, isEmpty);
      expect(await vault.clientSecret(), isNull);
    });

    test('a configured sign-in stores the token through the vault', () async {
      final keychain = FakeKeychain();
      final flow = FakeOAuthCodeFlow();
      final vault = CredentialVault.forConfiguration(
        store: keychain,
        flow: flow,
      );
      final state = _opaqueValue('state');
      final code = _opaqueValue('code');
      final redirect = Uri.parse(
        SeparatorResources.current.text(SeparatorKeys.oauthFixtureRedirectUri),
      );

      final token = await vault.signInWithConfiguration(
        code: code,
        state: state,
        redirectUri: redirect,
      );

      expect(flow.redemptions, 1);
      expect(token.accessToken, flow.accessToken);
      expect(keychain.entries.keys, [_tokenKey(flow.accountKey)]);
      expect(await vault.configuredToken(), token);

      await vault.forgetConfiguration();
      expect(keychain.entries, isEmpty);
    });
  });
}
