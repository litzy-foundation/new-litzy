/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Named phases and statuses of compiled-client acceptance output.
///
/// Values live in the versioned separator resource so a hosted log can name a
/// stalled boundary without depending on a literal in Dart source, as required
/// by R57 and ADR-0045.
library;

import 'package:core/core.dart';

/// Names printed when a compiled client crosses an acceptance boundary.
final class AppAcceptancePhases {
  const AppAcceptancePhases._();

  /// Phase that creates the temporary acceptance directory.
  static String get acceptanceDirectory =>
      _text(SeparatorKeys.appAcceptancePhaseAcceptanceDirectory);

  /// Phase that initialises the widget binding.
  static String get binding => _text(SeparatorKeys.appAcceptancePhaseBinding);

  /// Phase that reads the declarative startup resources.
  static String get startupResources =>
      _text(SeparatorKeys.appAcceptancePhaseStartupResources);

  /// Phase that reads the asset bundle.
  static String get assetBundle =>
      _text(SeparatorKeys.appAcceptancePhaseAssetBundle);

  /// Phase that seeds the local profile from a fixture.
  static String get seedProfile =>
      _text(SeparatorKeys.appAcceptancePhaseSeedProfile);

  /// Phase that starts the real engine isolate.
  static String get engineStart =>
      _text(SeparatorKeys.appAcceptancePhaseEngineStart);

  /// Phase that opens the local profile in the engine.
  static String get profileOpen =>
      _text(SeparatorKeys.appAcceptancePhaseProfileOpen);

  /// Phase that runs a declarative transfer rule.
  static String get transfer => _text(SeparatorKeys.appAcceptancePhaseTransfer);

  /// Phase that reads the settings baseline.
  static String get settings => _text(SeparatorKeys.appAcceptancePhaseSettings);

  /// Phase that reads the governed plugin surface.
  static String get plugins => _text(SeparatorKeys.appAcceptancePhasePlugins);

  /// Phase that pumps and loads the client widget tree.
  static String get widgetLoad =>
      _text(SeparatorKeys.appAcceptancePhaseWidgetLoad);

  /// Phase that closes the engine and removes temporary files.
  static String get teardown => _text(SeparatorKeys.appAcceptancePhaseTeardown);

  /// Status written when a phase begins.
  static String get starting =>
      _text(SeparatorKeys.appAcceptanceStatusStarting);

  /// Status written when a phase finishes successfully.
  static String get completed =>
      _text(SeparatorKeys.appAcceptanceStatusCompleted);

  /// Status written when a phase fails.
  static String get failed => _text(SeparatorKeys.appAcceptanceStatusFailed);

  static String _text(List<String> key) => SeparatorResources.current.text(key);
}
