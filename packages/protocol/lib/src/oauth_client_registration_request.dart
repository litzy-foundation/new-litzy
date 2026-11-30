/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Asks the engine to register a public OAuth client at a discovered issuer.
///
/// The request crosses the in-process boundary with public values only.
final class RegisterOAuthClientRequest extends LmlpRequest {
  /// Creates a registration request carrying [request].
  const RegisterOAuthClientRequest(super.id, this.request);

  /// Public registration values derived from discovery and the redirect URI.
  final OAuthRegistrationRequest request;
}
