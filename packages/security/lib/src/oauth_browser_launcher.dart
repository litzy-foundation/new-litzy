/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Port that opens an authorization URI in the user's browser.
///
/// A front-end injects its launcher so the shared session never depends on a
/// platform UI, as required by R13 and ADR-0044.
library;

/// Opens [uri] outside the application.
abstract interface class OAuthBrowserLauncher {
  /// Opens the browser at [uri] or throws when no browser can be started.
  Future<void> launch(Uri uri);
}
