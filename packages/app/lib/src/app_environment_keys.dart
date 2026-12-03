/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Environment keys used only for binary acceptance and local profile
/// injection.
///
/// These values are identifiers, not secrets. The normal client ignores them
/// and resolves its profile through the platform support directory.
library;

import 'package:core/core.dart';

/// Names of environment variables understood by the client entry point.
final class AppEnvironmentKeys {
  const AppEnvironmentKeys._();

  /// Overrides the profile path with a path owned by an acceptance harness.
  static const String profilePath = 'LITZY_PROFILE_PATH';

  /// Enables machine-readable acceptance output.
  static const String acceptance = 'LITZY_ACCEPTANCE';

  /// Value that enables acceptance output.
  static const String enabled = '1';

  /// Runs one OAuth setup with this address during acceptance startup.
  static String get oauthEmail => SeparatorResources.current.text(
    SeparatorKeys.oauthFrontendAcceptanceEmailEnvironment,
  );

  /// Runs one declarative transfer trigger during acceptance startup.
  static const String transferTrigger = 'LITZY_ACCEPTANCE_TRANSFER_TRIGGER';

  /// Value that selects folder-triggered rules during acceptance.
  static const String transferFolder = 'folder';

  /// Value that selects sync-triggered rules during acceptance.
  static const String transferSync = 'sync';

  /// Reports the settings baseline from the compiled client.
  static const String settings = 'LITZY_ACCEPTANCE_SETTINGS';

  /// Reports the governed plugin surface from the compiled client.
  static const String plugins = 'LITZY_ACCEPTANCE_PLUGINS';
}
