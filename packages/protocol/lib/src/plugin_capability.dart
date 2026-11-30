/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Immutable capability name of a governed plugin declaration.
///
/// Capability values are parsed from versioned YAML, so a capability cannot be
/// introduced by a Dart literal under R57 and R72.
library;

/// One declared capability that governance may grant to a plugin.
final class PluginCapability {
  /// Creates a capability from its declarative value.
  const PluginCapability(this.value);

  /// Versioned value that names this capability.
  final String value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginCapability && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
