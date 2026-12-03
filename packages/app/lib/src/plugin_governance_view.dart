/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Immutable governance snapshot returned by the GUI plugin port.
///
/// The graphical client reads the surface of ADR-0048 through this value and
/// never from engine internals, as required by R13.
library;

import 'package:protocol/protocol.dart';

/// Declarations and permitted capabilities of one installation.
typedef PluginGovernanceView = ({
  List<PluginDeclaration> declarations,
  List<PluginCapability> permittedCapabilities,
});
