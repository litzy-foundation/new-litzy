/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Sends public OAuth registration values through the typed in-process bus.
///
/// Both front-ends use this adapter so registration stays in the engine while
/// the shared session holds no HTTP transport of its own, as required by R13
/// and ADR-0044.
library;

import 'package:core/core.dart';
import 'package:protocol/protocol.dart';

import 'oauth_provider.dart';

/// Registers a public client through an embedded engine.
final class OAuthEngineRegistrationPort implements OAuthRegistrationPort {
  /// Creates an adapter over [engine].
  const OAuthEngineRegistrationPort(this.engine);

  /// Engine that performs the registration verb.
  final LmlpEngine engine;

  @override
  Future<OAuthRegistrationResult> register(
    OAuthRegistrationRequest request,
  ) async {
    final response = await engine.send(
      RegisterOAuthClientRequest(
        SeparatorResources.current.text(
          SeparatorKeys.oauthFrontendEngineRequestId,
        ),
        request,
      ),
    );
    return switch (response) {
      RegisterOAuthClientResponse(:final result) => result,
      ErrorResponse(:final code, :final message) => throw OAuthException(
        '$code: $message',
      ),
      _ => throw const OAuthException('unexpected registration response'),
    };
  }
}
