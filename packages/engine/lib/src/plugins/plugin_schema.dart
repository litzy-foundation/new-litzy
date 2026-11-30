/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Typed view of the declarative plugin governance vocabulary.
///
/// R57 and R72 require every capability name, declaration field name and
/// governance value to live in versioned YAML. This loader exposes them by
/// named key so no behavioural literal enters Dart logic.
library;

import 'dart:io';

import 'package:yaml/yaml.dart';

import 'plugin_schema_keys.dart';

/// Immutable snapshot of `data/plugins/schema.yaml`.
final class PluginSchema {
  /// Parses and validates [source] as a plugin governance schema.
  factory PluginSchema.fromYaml(String source) {
    final parsed = loadYaml(source);
    if (parsed is! YamlMap || _valueAt(parsed, PluginSchemaKeys.version) != 1) {
      throw StateError('the plugin schema has an unsupported version');
    }
    return PluginSchema._(parsed);
  }

  /// Reads the plugin schema from the current workspace.
  factory PluginSchema.loadFromWorkspace() {
    var directory = Directory.current;
    while (true) {
      final candidate = File.fromUri(
        directory.uri.resolve(workspaceSchemaPath),
      );
      if (candidate.existsSync()) {
        return PluginSchema.fromYaml(candidate.readAsStringSync());
      }
      final parent = directory.parent;
      if (parent.path == directory.path) break;
      directory = parent;
    }
    throw StateError('the plugin schema is missing from the workspace');
  }

  const PluginSchema._(this._root);

  /// Workspace-relative path of the plugin schema resource.
  static const String workspaceSchemaPath = 'data/plugins/schema.yaml';

  final YamlMap _root;

  /// Returns the text stored under [key].
  String text(List<String> key) {
    final value = _valueAt(_root, key);
    if (value is! String || value.isEmpty) {
      throw StateError('plugin schema key $key is not non-empty text');
    }
    return value;
  }

  /// Returns the string list stored under [key].
  List<String> strings(List<String> key) {
    final value = _valueAt(_root, key);
    if (value is! YamlList) {
      throw StateError('plugin schema key $key is not a list');
    }
    final values = value.nodes.map((node) => node.value).toList();
    _checkStrings(key, values);
    return List<String>.from(values);
  }

  /// Returns the accepted values of the mapping stored under [key].
  List<String> valuesOf(List<String> key) {
    final value = _valueAt(_root, key);
    if (value is! YamlMap) {
      throw StateError('plugin schema key $key is not a mapping');
    }
    final values = value.values.toList();
    _checkStrings(key, values);
    return List<String>.from(values);
  }

  static void _checkStrings(List<String> key, List<Object?> values) {
    if (values.isEmpty ||
        values.any((item) => item is! String || item.isEmpty)) {
      throw StateError('plugin schema key $key has an invalid string value');
    }
  }

  static Object? _valueAt(YamlMap root, List<String> key) {
    if (key.isEmpty) throw StateError('a plugin schema key cannot be empty');
    var node = root;
    for (var index = 0; index < key.length; index++) {
      final value = node[key[index]];
      if (value == null) {
        throw StateError('plugin schema key $key is missing');
      }
      if (index == key.length - 1) return value;
      if (value is! YamlMap) {
        throw StateError('plugin schema key $key does not name a mapping');
      }
      node = value;
    }
    throw StateError('plugin schema key $key is unresolved');
  }
}
