/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Immutable trust mode of a governed plugin declaration.
///
/// The mode is metadata for the shared governance surface of R19 and R22, and
/// its value is parsed from versioned YAML under R72.
library;

/// One trust state that governance records for a declared plugin.
final class PluginTrustMode {
  /// Creates a trust mode from its declarative value.
  const PluginTrustMode(this.value);

  /// Versioned value that names this trust mode.
  final String value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginTrustMode && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
