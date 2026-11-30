/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Non-secret progress view of one OAuth front-end session.
///
/// A status carries a browser URI with the state field removed and a failure
/// code, but never the state, authorization code, PKCE verifier, client secret
/// or token, as required by R35 and ADR-0044.
library;

import 'oauth_frontend_stage.dart';

/// One observable step of a provider-agnostic OAuth session.
final class OAuthFrontendStatus {
  /// Creates a status for [stage] with its versioned [code].
  const OAuthFrontendStatus({
    required this.stage,
    required this.code,
    this.browserUri,
    this.failureCode,
  });

  /// Step reached by the session.
  final OAuthFrontendStage stage;

  /// Versioned code published to the front-end.
  final String code;

  /// Public URI opened in the browser with its state field removed.
  final Uri? browserUri;

  /// Versioned failure code, when the session failed.
  final String? failureCode;
}
