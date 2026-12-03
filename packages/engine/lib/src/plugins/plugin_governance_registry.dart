/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Read-only governance registry for typed plugin declarations.
///
/// R19 and R22 put sources, filters and agents behind one surface. The registry
/// only loads metadata and answers capability queries: it has no message,
/// blob, export or SQLite dependency, so R48 and ADR-0033 stay intact.
library;

import 'package:protocol/protocol.dart';

import 'plugin_catalogue.dart';
import 'plugin_exception.dart';
import 'plugin_schema.dart';
import 'plugin_schema_keys.dart';

/// Immutable registry that gates declared plugin capabilities.
final class PluginGovernanceRegistry {
  /// Builds a registry from a validated [catalogue] and its [schema].
  factory PluginGovernanceRegistry.fromCatalogue(
    PluginCatalogue catalogue, {
    required PluginSchema schema,
  }) {
    final identifiers = <String>{};
    for (final declaration in catalogue.declarations) {
      if (!identifiers.add(declaration.identifier)) {
        throw PluginException(
          schema.text(PluginSchemaKeys.errorDuplicateDeclaration),
          'declaration ${declaration.identifier} appears more than once',
        );
      }
    }
    return PluginGovernanceRegistry._(
      catalogue.declarations,
      schema.strings(PluginSchemaKeys.forbiddenCapabilityValues).toSet(),
      schema
          .valuesOf(PluginSchemaKeys.capabilityValues)
          .where(
            (value) => !schema
                .strings(PluginSchemaKeys.forbiddenCapabilityValues)
                .contains(value),
          )
          .map<PluginCapability>((value) => PluginCapability(value))
          .toList(growable: false),
    );
  }

  const PluginGovernanceRegistry._(
    this._declarations,
    this._forbiddenCapabilities,
    this._permittedCapabilities,
  );

  final List<PluginDeclaration> _declarations;
  final Set<String> _forbiddenCapabilities;
  final List<PluginCapability> _permittedCapabilities;

  /// Every validated declaration in catalogue order.
  List<PluginDeclaration> get declarations =>
      List<PluginDeclaration>.unmodifiable(_declarations);

  /// Capabilities this installation permits after the forbidden writes.
  List<PluginCapability> get permittedCapabilities =>
      List<PluginCapability>.unmodifiable(_permittedCapabilities);

  /// Returns the granted capabilities for [identifier] in catalogue order.
  ///
  /// The returned list is unmodifiable and empty for an unknown identifier.
  List<PluginCapability> capabilitiesFor(String identifier) {
    final granted = <PluginCapability>[
      for (final declaration in _declarations)
        if (declaration.identifier == identifier) ...declaration.capabilities,
    ];
    return List<PluginCapability>.unmodifiable(granted);
  }

  /// Whether [identifier] grants [capability] and the capability is allowed.
  bool permits(String identifier, PluginCapability capability) =>
      !_forbiddenCapabilities.contains(capability.value) &&
      capabilitiesFor(identifier).contains(capability);
}
