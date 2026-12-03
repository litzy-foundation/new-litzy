/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Answers plugin governance requests from the engine isolate.
///
/// R19 and R22 require sources, filters and local agents on one governed
/// surface, and ADR-0048 serves that surface through the engine instead of
/// calling the read-only registry from a front-end.
library;

import 'plugin_catalogue.dart';
import 'plugin_governance_registry.dart';
import 'plugin_schema.dart';

/// Builds the governed plugin surface from the active declarative resources.
final class PluginGovernanceService {
  /// Creates a service over the installed or workspace plugin resources.
  const PluginGovernanceService();

  /// Loads and validates the registry a front-end may read.
  PluginGovernanceRegistry registry() {
    final schema = PluginSchema.loadFromWorkspace();
    return PluginGovernanceRegistry.fromCatalogue(
      PluginCatalogue.loadFromWorkspace(),
      schema: schema,
    );
  }
}
