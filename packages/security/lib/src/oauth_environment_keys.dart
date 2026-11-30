/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Names of non-secret environment switches used by OAuth acceptance runs.
///
/// The values are identifiers read from versioned data. No credential, token,
/// code or secret is ever carried by an environment variable, as required by
/// R35, R37 and R56.
library;

import 'package:core/core.dart';

/// Environment switches understood by the compiled front-ends.
final class OAuthEnvironmentKeys {
  const OAuthEnvironmentKeys._();

  /// Name of the variable that selects an acceptance browser launcher.
  static String get acceptanceBrowser => SeparatorResources.current.text(
    SeparatorKeys.oauthFrontendAcceptanceBrowserEnvironment,
  );

  /// Value that selects the loopback acceptance browser launcher.
  static String get loopbackBrowser => SeparatorResources.current.text(
    SeparatorKeys.oauthFrontendAcceptanceBrowserLoopback,
  );
}
