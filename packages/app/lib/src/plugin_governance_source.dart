/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Typed port through which the GUI reads the governed plugin surface.
library;

import 'plugin_governance_view.dart';

/// Reads the declarations and permitted capabilities of this installation.
abstract interface class PluginGovernanceSource {
  /// Asks the engine for the governed plugin surface.
  Future<PluginGovernanceView> governance();
}
