/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Port through which a front-end starts one OAuth session.
///
/// The CLI and the GUI depend on this port instead of constructing a session
/// themselves, as required by R13 and ADR-0044.
library;

import 'package:protocol/protocol.dart';

import 'oauth_frontend_status.dart';

/// Starts one provider-agnostic front-end session for discovered metadata.
abstract interface class OAuthFrontendStarter {
  /// Runs a session for [configuration] and returns its non-secret status.
  Future<OAuthFrontendStatus> start(OAuthConfiguration configuration);
}
