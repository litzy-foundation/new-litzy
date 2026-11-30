/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// One loopback listener bound to a single authorization session.
///
/// The binding exposes only the public redirect address to the front-end; the
/// response remains in memory until the shared session validates it.
library;

import 'oauth_redirect.dart';

/// A redirect address and the one response expected at that address.
abstract interface class OAuthRedirectBinding {
  /// Address registered for the authorization request.
  Uri get redirectUri;

  /// Waits for the first response accepted by the listener.
  Future<OAuthRedirect> receive();

  /// Releases the listener without waiting for a response.
  Future<void> close();
}
