/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Port that creates the state bound to one authorization session.
///
/// A deterministic factory is used in tests, while the application factory
/// draws bytes from a secure random source, as required by ADR-0044.
library;

/// Creates one opaque state value for an authorization request.
abstract interface class OAuthStateFactory {
  /// Returns a state that has not been used by another session.
  String create();
}
