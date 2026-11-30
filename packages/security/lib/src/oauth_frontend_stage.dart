/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Step reached by one provider-agnostic OAuth front-end session.
///
/// The enum is internal to the client process. Stable codes published to a
/// front-end come from the versioned separator resource, as required by R57.
library;

/// Step reached by a shared OAuth authorization-code session.
enum OAuthFrontendStage {
  /// A client is being registered at the discovered issuer.
  registering,

  /// The browser has been opened and the redirect is pending.
  awaitingBrowser,

  /// The authorization code is being redeemed.
  redeeming,

  /// The token was written to the operating system keychain.
  stored,

  /// The user cancelled the authorization.
  cancelled,

  /// The session failed with a deterministic code.
  failed,
}
