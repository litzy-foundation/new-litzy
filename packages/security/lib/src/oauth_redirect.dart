/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// One response delivered to the local authorization redirect listener.
///
/// The value may carry an authorization code in memory only. The session
/// validates it before redemption and never publishes it in a status, as
/// required by R35 and ADR-0044.
library;

/// Result received from a loopback authorization redirect.
final class OAuthRedirect {
  /// Creates a received result carrying [uri].
  const OAuthRedirect.received(this.uri) : cancelled = false;

  /// Creates a result that reports a cancelled authorization.
  const OAuthRedirect.cancelled() : uri = null, cancelled = true;

  /// Address that delivered the redirect, or null when it was cancelled.
  final Uri? uri;

  /// Whether the user cancelled the authorization.
  final bool cancelled;
}
