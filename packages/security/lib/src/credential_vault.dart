/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:convert';

import 'package:core/core.dart';

import 'oauth_code_flow.dart';
import 'oauth_provider.dart';
import 'secret_store.dart';

/// Reports a credential that cannot be obtained, stored or read.
final class CredentialException implements Exception {
  /// Creates an exception with a stable [code] and a readable [message].
  const CredentialException(this.code, this.message);

  /// Stable failure code such as `oauth_failed` or `storage_failed`.
  final String code;

  /// Explanation that never contains secret material.
  final String message;

  @override
  String toString() => 'credential error ($code): $message';
}

/// Manages credentials acquired inside the application.
///
/// OAuth tokens and provider passwords pass through this vault on their way
/// to the keychain. R37 forbids a `.env` file, and R35 requires the operating
/// system to hold the secret, so the vault never writes one to a local file
/// or to a log.
final class CredentialVault {
  /// Creates a vault over a keychain port and the supported providers.
  const CredentialVault({required this.store, required this.providers})
    : _configurationFlow = null;

  /// Creates a vault over one flow built from discovery and registration.
  factory CredentialVault.forConfiguration({
    required SecretStore store,
    required OAuthCodeFlow flow,
  }) => CredentialVault._(store: store, flow: flow);

  CredentialVault._({required this.store, OAuthCodeFlow? flow})
    : _configurationFlow = flow,
      providers = const <OAuthProvider>[];

  /// Keychain port that holds all secret material.
  final SecretStore store;

  /// Providers whose OAuth flow the application supports.
  final List<OAuthProvider> providers;

  final OAuthCodeFlow? _configurationFlow;

  /// Identifiers of the supported providers.
  Iterable<String> get providerIds => providers.map((provider) => provider.id);

  /// Builds the browser URL from a configuration-driven flow.
  Uri configuredAuthorizationUri({
    required Uri redirectUri,
    required String state,
  }) =>
      _configuredFlow.authorizationUri(redirectUri: redirectUri, state: state);

  /// Exchanges a code through the configuration-driven flow and stores tokens.
  Future<OAuthToken> signInWithConfiguration({
    required String code,
    required String state,
    required Uri redirectUri,
  }) async {
    final flow = _configuredFlow;
    final OAuthToken token;
    try {
      token = await flow.redeemCode(
        code: code,
        state: state,
        redirectUri: redirectUri,
      );
    } on OAuthException catch (error) {
      throw CredentialException(
        _code(SeparatorKeys.oauthErrorCodeOAuthFailed),
        error.message,
      );
    }
    await _put(_configuredTokenKey(flow.accountKey), _encode(token));
    return token;
  }

  /// Reads the token obtained through the configuration-driven flow.
  Future<OAuthToken?> configuredToken() async {
    final value = await _get(_configuredTokenKey(_configuredFlow.accountKey));
    if (value == null) return null;
    try {
      return _decode(value);
    } catch (_) {
      throw CredentialException(
        _code(SeparatorKeys.oauthErrorCodeCorruptCredential),
        'the stored token is not valid',
      );
    }
  }

  /// Stores a registration secret, when present, directly in the keychain.
  Future<void> storeClientSecret() async {
    final flow = _configuredFlow;
    final secret = flow.clientSecret;
    if (secret == null) return;
    await _put(_clientSecretKey(flow.accountKey), secret);
  }

  /// Reads the registration secret for the configuration-driven flow.
  Future<String?> clientSecret() =>
      _get(_clientSecretKey(_configuredFlow.accountKey));

  /// Removes the configured token and client secret from the keychain.
  Future<void> forgetConfiguration() async {
    final accountKey = _configuredFlow.accountKey;
    await _removeKey(_configuredTokenKey(accountKey));
    await _removeKey(_clientSecretKey(accountKey));
  }

  /// Builds the browser URL for [providerId] without storing anything.
  Uri authorizationUri(
    String providerId, {
    required String redirectUri,
    required String state,
  }) =>
      _provider(providerId)
          .authorizationUri(redirectUri: redirectUri, state: state);

  /// Exchanges an OAuth code and stores the resulting token.
  Future<OAuthToken> signInWithOAuth(
    String providerId, {
    required String code,
    required String redirectUri,
  }) async {
    final provider = _provider(providerId);
    final OAuthToken token;
    try {
      token = await provider.redeemCode(code: code, redirectUri: redirectUri);
    } on OAuthException catch (error) {
      throw CredentialException(
        _code(SeparatorKeys.oauthErrorCodeOAuthFailed),
        error.message,
      );
    }
    try {
      await store.put('oauth.$providerId', _encode(token));
    } on SecretStoreException catch (error) {
      throw CredentialException(
        _code(SeparatorKeys.oauthErrorCodeVaultStorageFailed),
        error.message,
      );
    }
    return token;
  }

  /// Reads the stored token for [providerId], or null when absent.
  Future<OAuthToken?> oauthToken(String providerId) async {
    final String? value;
    try {
      value = await store.get('oauth.$providerId');
    } on SecretStoreException catch (error) {
      throw CredentialException(
        _code(SeparatorKeys.oauthErrorCodeVaultStorageFailed),
        error.message,
      );
    }
    if (value == null) return null;
    try {
      return _decode(value);
    } catch (_) {
      throw CredentialException(
        _code(SeparatorKeys.oauthErrorCodeCorruptCredential),
        'the stored token is not valid',
      );
    }
  }

  /// Stores a password entered in the secure credential form.
  Future<void> storePassword({
    required Uri server,
    required String username,
    required String password,
  }) async {
    if (username.isEmpty || password.isEmpty || server.host.isEmpty) {
      throw const CredentialException(
        'invalid_account',
        'server, username and password must not be empty',
      );
    }
    try {
      await store.put(_passwordKey(server, username), password);
    } on SecretStoreException catch (error) {
      throw CredentialException(
        _code(SeparatorKeys.oauthErrorCodeVaultStorageFailed),
        error.message,
      );
    }
  }

  /// Reads the stored password for one account, or null when absent.
  Future<String?> password({
    required Uri server,
    required String username,
  }) async {
    try {
      return await store.get(_passwordKey(server, username));
    } on SecretStoreException catch (error) {
      throw CredentialException(
        _code(SeparatorKeys.oauthErrorCodeVaultStorageFailed),
        error.message,
      );
    }
  }

  /// Removes the stored token for [providerId].
  Future<void> forgetOAuth(String providerId) => _remove('oauth.$providerId');

  /// Removes the stored password for one account.
  Future<void> forgetPassword({
    required Uri server,
    required String username,
  }) => _remove(_passwordKey(server, username));

  Future<void> _remove(String key) async {
    try {
      await store.remove(key);
    } on SecretStoreException catch (error) {
      throw CredentialException(
        _code(SeparatorKeys.oauthErrorCodeVaultStorageFailed),
        error.message,
      );
    }
  }

  OAuthCodeFlow get _configuredFlow {
    final configured = _configurationFlow;
    if (configured == null) {
      throw CredentialException(
        _code(SeparatorKeys.oauthErrorCodeNoConfiguredFlow),
        'no configuration-driven OAuth flow is available',
      );
    }
    return configured;
  }

  Future<void> _put(String key, String value) async {
    try {
      await store.put(key, value);
    } on SecretStoreException catch (error) {
      throw CredentialException(
        _code(SeparatorKeys.oauthErrorCodeVaultStorageFailed),
        error.message,
      );
    }
  }

  Future<String?> _get(String key) async {
    try {
      return await store.get(key);
    } on SecretStoreException catch (error) {
      throw CredentialException(
        _code(SeparatorKeys.oauthErrorCodeVaultStorageFailed),
        error.message,
      );
    }
  }

  Future<void> _removeKey(String key) async {
    try {
      await store.remove(key);
    } on SecretStoreException catch (error) {
      throw CredentialException(
        _code(SeparatorKeys.oauthErrorCodeVaultStorageFailed),
        error.message,
      );
    }
  }

  String _configuredTokenKey(String accountKey) =>
      _keyTemplate(SeparatorKeys.oauthConfiguredTokenKeyTemplate, accountKey);

  String _clientSecretKey(String accountKey) =>
      _keyTemplate(SeparatorKeys.oauthClientSecretKeyTemplate, accountKey);

  String _keyTemplate(List<String> key, String accountKey) =>
      SeparatorResources.current.template(key, <String, Object>{
        SeparatorResources.current.text(
          SeparatorKeys.oauthTemplateIssuerPlaceholder,
        ): accountKey,
      });

  String _code(List<String> key) => SeparatorResources.current.text(key);

  OAuthProvider _provider(String providerId) {
    for (final provider in providers) {
      if (provider.id == providerId) return provider;
    }
    throw CredentialException(
      'unknown_provider',
      'provider $providerId is not supported',
    );
  }

  static String _passwordKey(Uri server, String username) =>
      'password.${server.host}.$username';

  String _encode(OAuthToken token) => jsonEncode(<String, Object?>{
    SeparatorResources.current.text(SeparatorKeys.oauthTokenAccessTokenField):
        token.accessToken,
    SeparatorResources.current.text(SeparatorKeys.oauthTokenRefreshTokenField):
        token.refreshToken,
    SeparatorResources.current.text(SeparatorKeys.oauthStoredTokenExpiryField):
        token.expiresAt?.millisecondsSinceEpoch,
  });

  OAuthToken _decode(String value) {
    final decoded = jsonDecode(value);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('token is not an object');
    }
    final resources = SeparatorResources.current;
    final access =
        decoded[resources.text(SeparatorKeys.oauthTokenAccessTokenField)];
    if (access is! String || access.isEmpty) {
      throw const FormatException('token has no access token');
    }
    final refresh =
        decoded[resources.text(SeparatorKeys.oauthTokenRefreshTokenField)];
    final Object? rawExpiry =
        decoded[resources.text(SeparatorKeys.oauthStoredTokenExpiryField)];
    if (refresh != null && refresh is! String) {
      throw const FormatException('token has an invalid refresh token');
    }
    if (rawExpiry != null && rawExpiry is! int) {
      throw const FormatException('token has an invalid expiry');
    }
    final expiry = rawExpiry is int ? rawExpiry : null;
    return OAuthToken(
      accessToken: access,
      refreshToken: refresh as String?,
      expiresAt: expiry == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(expiry, isUtc: true),
    );
  }
}
