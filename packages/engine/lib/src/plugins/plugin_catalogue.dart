/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Loads and validates declarative plugin declarations from versioned YAML.
///
/// ADR-0011 requires versioned, typed declarations that cannot bypass storage
/// policy. The loader admits only capabilities named in the schema and rejects
/// every direct write capability before a declaration reaches governance.
library;

import 'dart:io';

import 'package:protocol/protocol.dart';
import 'package:yaml/yaml.dart';

import 'plugin_exception.dart';
import 'plugin_schema.dart';
import 'plugin_schema_keys.dart';

/// Immutable set of validated plugin declarations.
final class PluginCatalogue {
  /// Parses [source] into declarations validated against [schema].
  factory PluginCatalogue.fromYaml({
    required PluginSchema schema,
    required String source,
  }) {
    final parsed = loadYaml(source);
    final versionField = schema.text(PluginSchemaKeys.fieldVersion);
    if (parsed is! YamlMap || parsed[versionField] != 1) {
      throw _invalid(schema, 'a plugin catalogue has an unsupported version');
    }
    final declarationsField = schema.text(PluginSchemaKeys.fieldDeclarations);
    final entries = parsed[declarationsField];
    if (entries is! YamlList) {
      throw _invalid(schema, 'a plugin catalogue has no declarations list');
    }
    final declarations = <PluginDeclaration>[
      for (final entry in entries) _parse(schema, entry),
    ];
    return PluginCatalogue._(declarations);
  }

  /// Reads and validates the shipped plugin catalogue from the workspace.
  factory PluginCatalogue.loadFromWorkspace() {
    final schema = PluginSchema.loadFromWorkspace();
    final source = _readWorkspace(workspaceCataloguePath);
    return PluginCatalogue.fromYaml(schema: schema, source: source);
  }

  const PluginCatalogue._(this._declarations);

  /// Workspace-relative path of the shipped plugin catalogue.
  static const String workspaceCataloguePath = 'data/plugins/catalogue.yaml';

  final List<PluginDeclaration> _declarations;

  /// Every validated declaration in catalogue order.
  List<PluginDeclaration> get declarations =>
      List<PluginDeclaration>.unmodifiable(_declarations);

  static PluginDeclaration _parse(PluginSchema schema, Object? value) {
    if (value is! YamlMap) {
      throw _invalid(schema, 'a plugin declaration must be a mapping');
    }
    final identifier = _requiredText(
      schema,
      value,
      PluginSchemaKeys.fieldIdentifier,
    );
    final kindValue = _requiredText(schema, value, PluginSchemaKeys.fieldKind);
    if (!schema.valuesOf(PluginSchemaKeys.kindValues).contains(kindValue)) {
      throw _invalid(schema, 'declaration $identifier has an unknown kind');
    }
    final capabilities = <PluginCapability>[
      for (final capability in _requiredStrings(
        schema,
        value,
        PluginSchemaKeys.fieldCapabilities,
      ))
        _capability(schema, identifier, capability),
    ];
    final trustValue = _requiredText(
      schema,
      value,
      PluginSchemaKeys.fieldTrustMode,
    );
    if (!schema
        .valuesOf(PluginSchemaKeys.trustModeValues)
        .contains(trustValue)) {
      throw _invalid(
        schema,
        'declaration $identifier has an unknown trust mode',
      );
    }
    final ruleReference = _requiredText(
      schema,
      value,
      PluginSchemaKeys.fieldRuleReference,
    );
    return PluginDeclaration(
      identifier: identifier,
      kind: PluginKind(kindValue),
      capabilities: capabilities,
      trustMode: PluginTrustMode(trustValue),
      ruleReference: ruleReference,
    );
  }

  static PluginCapability _capability(
    PluginSchema schema,
    String identifier,
    String value,
  ) {
    if (schema
        .strings(PluginSchemaKeys.forbiddenCapabilityValues)
        .contains(value)) {
      throw PluginException(
        schema.text(PluginSchemaKeys.errorForbiddenCapability),
        'declaration $identifier requested the forbidden capability $value',
      );
    }
    if (!schema.valuesOf(PluginSchemaKeys.capabilityValues).contains(value)) {
      throw PluginException(
        schema.text(PluginSchemaKeys.errorUnknownCapability),
        'declaration $identifier has an unknown capability $value',
      );
    }
    return PluginCapability(value);
  }

  static String _requiredText(
    PluginSchema schema,
    YamlMap value,
    List<String> fieldKey,
  ) {
    final field = schema.text(fieldKey);
    final result = value[field];
    if (result is! String || result.isEmpty) {
      throw _invalid(schema, 'a plugin declaration needs a non-empty $field');
    }
    return result;
  }

  static List<String> _requiredStrings(
    PluginSchema schema,
    YamlMap value,
    List<String> fieldKey,
  ) {
    final field = schema.text(fieldKey);
    final result = value[field];
    if (result is! YamlList || result.isEmpty) {
      throw _invalid(schema, 'a plugin declaration needs a $field list');
    }
    final values = <String>[];
    for (final item in result) {
      if (item is! String || item.isEmpty) {
        throw _invalid(schema, 'a plugin $field list needs non-empty values');
      }
      values.add(item);
    }
    return values;
  }

  static PluginException _invalid(PluginSchema schema, String message) =>
      PluginException(
        schema.text(PluginSchemaKeys.errorInvalidDeclaration),
        message,
      );

  static String _readWorkspace(String path) {
    var directory = Directory.current;
    while (true) {
      final candidate = File.fromUri(directory.uri.resolve(path));
      if (candidate.existsSync()) return candidate.readAsStringSync();
      final parent = directory.parent;
      if (parent.path == directory.path) break;
      directory = parent;
    }
    throw StateError('$path is missing from the workspace');
  }
}
