/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Port that binds one loopback listener for an authorization redirect.
///
/// Keeping the listener behind a port lets tests supply a deterministic
/// response, while the application binds a real local socket.
library;

import 'oauth_redirect_binding.dart';

/// Creates one binding for a provider-agnostic authorization session.
abstract interface class OAuthRedirectListener {
  /// Binds a listener and returns its public redirect address.
  Future<OAuthRedirectBinding> bind();
}
