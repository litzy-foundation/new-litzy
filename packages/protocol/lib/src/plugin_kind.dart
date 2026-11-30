/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Immutable kind of a governed plugin declaration.
///
/// R19 and R22 require sources, filters and agents to share one typed surface.
/// The kind value comes from versioned YAML and never from Dart logic, as
/// required by R57 and R72.
library;

/// One category of plugin declaration admitted by the governance surface.
final class PluginKind {
  /// Creates a kind from its declarative value.
  const PluginKind(this.value);

  /// Versioned value that names this kind.
  final String value;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is PluginKind && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
