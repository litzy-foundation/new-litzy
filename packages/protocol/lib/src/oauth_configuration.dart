/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Non-secret OAuth endpoints and capabilities discovered from a provider.
///
/// R10 forbids a provider table and R37 forbids a versioned secret, so this
/// value carries only public metadata across the in-process bus.
final class OAuthConfiguration {
  /// Creates a configuration whose scope list cannot be changed afterwards.
  factory OAuthConfiguration({
    required Uri issuer,
    required Uri authorizationEndpoint,
    required Uri tokenEndpoint,
    Uri? registrationEndpoint,
    required List<String> scopes,
    required bool supportsPkce,
  }) => OAuthConfiguration._(
    issuer: issuer,
    authorizationEndpoint: authorizationEndpoint,
    tokenEndpoint: tokenEndpoint,
    registrationEndpoint: registrationEndpoint,
    scopes: List<String>.unmodifiable(scopes),
    supportsPkce: supportsPkce,
  );

  const OAuthConfiguration._({
    required this.issuer,
    required this.authorizationEndpoint,
    required this.tokenEndpoint,
    this.registrationEndpoint,
    required this._scopes,
    required this.supportsPkce,
  });

  /// Issuer advertised by the metadata document.
  final Uri issuer;

  /// Endpoint that starts the authorization flow.
  final Uri authorizationEndpoint;

  /// Endpoint that exchanges an authorization grant.
  final Uri tokenEndpoint;

  /// Optional dynamic registration endpoint, or null when none was published.
  final Uri? registrationEndpoint;

  final List<String> _scopes;

  /// Whether the provider advertises the PKCE method this client requires.
  final bool supportsPkce;

  /// Scopes published by the provider in document order.
  List<String> get scopes => _scopes;

  /// Compares every field so a discovered configuration can be asserted by value.
  @override
  bool operator ==(Object other) =>
      other is OAuthConfiguration &&
      other.issuer == issuer &&
      other.authorizationEndpoint == authorizationEndpoint &&
      other.tokenEndpoint == tokenEndpoint &&
      other.registrationEndpoint == registrationEndpoint &&
      other.supportsPkce == supportsPkce &&
      _sameScopes(other._scopes, _scopes);

  /// Hashes the same fields as [operator ==].
  @override
  int get hashCode => Object.hash(
    issuer,
    authorizationEndpoint,
    tokenEndpoint,
    registrationEndpoint,
    Object.hashAll(_scopes),
    supportsPkce,
  );

  static bool _sameScopes(List<String> first, List<String> second) {
    if (first.length != second.length) return false;
    for (var index = 0; index < first.length; index++) {
      if (first[index] != second[index]) return false;
    }
    return true;
  }
}
