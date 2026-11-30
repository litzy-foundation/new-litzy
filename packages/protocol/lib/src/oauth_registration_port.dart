/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Registers a public OAuth client at a discovered issuer.
///
/// R40 keeps the in-process contract free of serialisation and remote framing,
/// so the port exchanges immutable Dart values only.
abstract interface class OAuthRegistrationPort {
  /// Performs RFC 7591 registration for [request].
  Future<OAuthRegistrationResult> register(OAuthRegistrationRequest request);
}
