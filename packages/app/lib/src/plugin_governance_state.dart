/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Immutable state published by the GUI plugin governance controller.
library;

import 'package:protocol/protocol.dart';

/// Snapshot of one read of the governed plugin surface.
typedef PluginGovernanceState = ({
  List<PluginDeclaration> declarations,
  List<PluginCapability> permittedCapabilities,
  String message,
  bool busy,
});
