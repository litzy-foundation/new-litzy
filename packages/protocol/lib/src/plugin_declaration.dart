/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Immutable governance metadata for one declared plugin.
///
/// ADR-0011 requires a versioned, typed extension surface that cannot bypass
/// storage policy. This value carries metadata only: no executable code and no
/// secret can enter through it, and every write stays behind the verified
/// import and export services of R48 and ADR-0033.
library;

import 'plugin_capability.dart';
import 'plugin_kind.dart';
import 'plugin_trust_mode.dart';

/// Governance metadata shared by sources, filters and local agents.
final class PluginDeclaration {
  /// Creates a declaration from typed values parsed from versioned YAML.
  const PluginDeclaration({
    required this.identifier,
    required this.kind,
    required List<PluginCapability> capabilities,
    required this.trustMode,
    required this.ruleReference,
  }) : _grantedCapabilities = capabilities;

  /// Stable governance identifier of the declaration.
  final String identifier;

  /// Category of plugin declared by this value.
  final PluginKind kind;

  final List<PluginCapability> _grantedCapabilities;

  /// Trust state recorded for the declaration.
  final PluginTrustMode trustMode;

  /// Reference to the declarative rules that govern this plugin.
  final String ruleReference;

  /// Capabilities granted by this declaration, in an unmodifiable view.
  List<PluginCapability> get capabilities =>
      List<PluginCapability>.unmodifiable(_grantedCapabilities);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PluginDeclaration &&
          other.identifier == identifier &&
          other.kind == kind &&
          other.trustMode == trustMode &&
          other.ruleReference == ruleReference &&
          _sameCapabilities(other._grantedCapabilities);

  @override
  int get hashCode => Object.hash(
    identifier,
    kind,
    trustMode,
    ruleReference,
    Object.hashAll(_grantedCapabilities),
  );

  bool _sameCapabilities(List<PluginCapability> otherCapabilities) {
    if (_grantedCapabilities.length != otherCapabilities.length) return false;
    for (var index = 0; index < _grantedCapabilities.length; index++) {
      if (_grantedCapabilities[index] != otherCapabilities[index]) {
        return false;
      }
    }
    return true;
  }
}
