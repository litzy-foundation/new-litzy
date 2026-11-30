/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Generated client values returned by a registration endpoint.
///
/// A returned client secret stays in memory until the vault writes it to the
/// operating system keychain, as required by R35 and ADR-0042.
final class OAuthRegistrationResult {
  /// Creates a result bound to the issuer and endpoint that produced it.
  const OAuthRegistrationResult({
    required this.issuer,
    required this.registrationEndpoint,
    required this.clientId,
    this.clientSecret,
    required this.tokenEndpointAuthMethod,
  });

  /// Issuer that accepted the registration request.
  final Uri issuer;

  /// Endpoint that generated the client values.
  final Uri registrationEndpoint;

  /// Client identifier assigned by the registration endpoint.
  final String clientId;

  /// Optional client secret held only in memory until the vault stores it.
  final String? clientSecret;

  /// Token endpoint auth method confirmed by the registration response.
  final String tokenEndpointAuthMethod;

  @override
  bool operator ==(Object other) =>
      other is OAuthRegistrationResult &&
      other.issuer == issuer &&
      other.registrationEndpoint == registrationEndpoint &&
      other.clientId == clientId &&
      other.clientSecret == clientSecret &&
      other.tokenEndpointAuthMethod == tokenEndpointAuthMethod;

  @override
  int get hashCode => Object.hash(
    issuer,
    registrationEndpoint,
    clientId,
    clientSecret,
    tokenEndpointAuthMethod,
  );
}
