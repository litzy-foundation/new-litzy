/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Public values needed to register one OAuth client at a discovered issuer.
///
/// The value crosses the in-process boundary from a front-end to the engine
/// and contains only discovered public values, as required by R10 and R37.
final class OAuthRegistrationRequest {
  /// Creates a request whose scope list cannot be changed afterwards.
  factory OAuthRegistrationRequest({
    required Uri issuer,
    Uri? registrationEndpoint,
    required Uri redirectUri,
    required List<String> scopes,
    required OAuthClientProfile profile,
  }) => OAuthRegistrationRequest._(
    issuer: issuer,
    registrationEndpoint: registrationEndpoint,
    redirectUri: redirectUri,
    scopes: List<String>.unmodifiable(scopes),
    profile: profile,
  );

  const OAuthRegistrationRequest._({
    required this.issuer,
    this.registrationEndpoint,
    required this.redirectUri,
    required this._scopes,
    required this.profile,
  });

  /// Issuer discovered from provider metadata.
  final Uri issuer;

  /// Registration endpoint published by the issuer, when one was found.
  final Uri? registrationEndpoint;

  /// Loopback or custom-scheme URI that receives the authorization response.
  final Uri redirectUri;

  final List<String> _scopes;

  /// Public-client parameters requested for the generated client.
  final OAuthClientProfile profile;

  /// Scopes requested in document order.
  List<String> get scopes => _scopes;

  @override
  bool operator ==(Object other) =>
      other is OAuthRegistrationRequest &&
      other.issuer == issuer &&
      other.registrationEndpoint == registrationEndpoint &&
      other.redirectUri == redirectUri &&
      other.profile == profile &&
      _sameScopes(other._scopes, _scopes);

  @override
  int get hashCode => Object.hash(
    issuer,
    registrationEndpoint,
    redirectUri,
    profile,
    Object.hashAll(_scopes),
  );

  static bool _sameScopes(List<String> first, List<String> second) {
    if (first.length != second.length) return false;
    for (var index = 0; index < first.length; index++) {
      if (first[index] != second[index]) return false;
    }
    return true;
  }
}
