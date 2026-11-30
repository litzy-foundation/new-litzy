/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Named keys of the declarative plugin governance vocabulary.
///
/// Code passes one of these paths to [PluginSchema], never the behavioural
/// value itself, as required by R57 and ADR-0028.
library;

/// Paths into `data/plugins/schema.yaml`.
final class PluginSchemaKeys {
  const PluginSchemaKeys._();

  /// Version of the plugin schema resource.
  static const List<String> version = <String>['version'];

  /// Field name of a catalogue version.
  static const List<String> fieldVersion = <String>['fields', 'version'];

  /// Field name of the declaration list.
  static const List<String> fieldDeclarations = <String>[
    'fields',
    'declarations',
  ];

  /// Field name of a declaration identifier.
  static const List<String> fieldIdentifier = <String>['fields', 'identifier'];

  /// Field name of a declaration kind.
  static const List<String> fieldKind = <String>['fields', 'kind'];

  /// Field name of a declaration capability list.
  static const List<String> fieldCapabilities = <String>[
    'fields',
    'capabilities',
  ];

  /// Field name of a declaration trust mode.
  static const List<String> fieldTrustMode = <String>['fields', 'trust_mode'];

  /// Field name of a declaration rule reference.
  static const List<String> fieldRuleReference = <String>[
    'fields',
    'rule_reference',
  ];

  /// Accepted kind values.
  static const List<String> kindValues = <String>['kinds'];

  /// Accepted trust mode values.
  static const List<String> trustModeValues = <String>['trust_modes'];

  /// Capability values governance may grant.
  static const List<String> capabilityValues = <String>['capabilities'];

  /// Capability values that must never be granted.
  static const List<String> forbiddenCapabilityValues = <String>[
    'forbidden_capabilities',
  ];

  /// Error code for a malformed declaration.
  static const List<String> errorInvalidDeclaration = <String>[
    'errors',
    'invalid_declaration',
  ];

  /// Error code for a capability outside the versioned vocabulary.
  static const List<String> errorUnknownCapability = <String>[
    'errors',
    'unknown_capability',
  ];

  /// Error code for a forbidden direct write capability.
  static const List<String> errorForbiddenCapability = <String>[
    'errors',
    'forbidden_capability',
  ];

  /// Error code for two declarations with one identifier.
  static const List<String> errorDuplicateDeclaration = <String>[
    'errors',
    'duplicate_declaration',
  ];
}
