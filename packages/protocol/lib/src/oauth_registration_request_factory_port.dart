/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Builds a public registration request from discovered OAuth metadata.
///
/// R40 keeps the port free of serialisation and remote framing, so both
/// front-ends can use the same engine-backed factory.
abstract interface class OAuthRegistrationRequestFactoryPort {
  /// Builds a request for [configuration] and its [redirectUri].
  OAuthRegistrationRequest create({
    required OAuthConfiguration configuration,
    required Uri redirectUri,
  });
}
