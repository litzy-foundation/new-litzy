/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Reads structural separators and markers from one versioned YAML resource.
///
/// The loader keeps values outside Dart source, as required by R57. A packaged
/// client installs the resource text read from its asset bundle before any
/// algorithm runs. A source run falls back to the resource in the workspace,
/// so tests and command line tools use the same data.
library;

import 'dart:io';

import 'package:yaml/yaml.dart';

import 'separator_keys.dart';

/// Immutable snapshot of the declarative separator and marker resource.
final class SeparatorResources {
  /// Parses and validates [source] as a separator resource.
  factory SeparatorResources.fromYaml(String source) {
    final parsed = loadYaml(source);
    if (parsed is! YamlMap) {
      throw StateError('the separator resource must be a YAML mapping');
    }
    if (parsed['version'] != 1) {
      throw StateError('the separator resource has an unsupported version');
    }
    return SeparatorResources._(parsed);
  }

  const SeparatorResources._(this._root);

  /// Workspace-relative path used when no bundle has installed the resource.
  static const String workspaceResourcePath = 'data/format/separators.yaml';

  static SeparatorResources? _installed;

  final YamlMap _root;

  /// Returns the installed resource, or loads the workspace resource once.
  ///
  /// Installing a resource before the first read is mandatory on a packaged
  /// client, where no workspace file is available.
  static SeparatorResources get current =>
      _installed ??= SeparatorResources._loadFromWorkspace();

  /// Makes [resources] the source of every separator and marker read.
  static void install(SeparatorResources resources) => _installed = resources;

  /// Restores workspace lookup of the separator resource.
  static void clear() => _installed = null;

  /// Returns the text stored under [key].
  String text(List<String> key) {
    final value = _value(key);
    if (value is! String) {
      throw StateError('separator key $key is not text');
    }
    return value;
  }

  /// Returns the integer stored under [key].
  int integer(List<String> key) {
    final value = _value(key);
    if (value is! int) {
      throw StateError('separator key $key is not an integer');
    }
    return value;
  }

  /// Returns the duration in seconds stored under [key].
  Duration duration(List<String> key) => Duration(seconds: integer(key));

  /// Returns the boolean stored under [key].
  bool boolean(List<String> key) {
    final value = _value(key);
    if (value is! bool) {
      throw StateError('separator key $key is not a boolean');
    }
    return value;
  }

  /// Returns the string list stored under [key].
  List<String> strings(List<String> key) {
    final value = _value(key);
    if (value is! YamlList) {
      throw StateError('separator key $key is not a list');
    }
    return value.nodes
        .map((node) => node.value)
        .whereType<String>()
        .toList(growable: false);
  }

  /// Returns the integer list stored under [key].
  List<int> bytes(List<String> key) {
    final value = _value(key);
    if (value is! YamlList) {
      throw StateError('separator key $key is not a list');
    }
    return value.nodes
        .map((node) => node.value)
        .whereType<int>()
        .toList(growable: false);
  }

  /// Compiles the regular expression stored under [key].
  RegExp pattern(List<String> key) => RegExp(text(key));

  /// Substitutes named placeholders in the template stored under [key].
  ///
  /// The placeholder wrappers are themselves values of the same resource.
  String template(List<String> key, Map<String, Object> values) {
    final open = text(SeparatorKeys.formatTemplateOpen);
    final close = text(SeparatorKeys.formatTemplateClose);
    var result = text(key);
    for (final entry in values.entries) {
      result = result.replaceAll('$open${entry.key}$close', '${entry.value}');
    }
    return result;
  }

  Object? _value(List<String> key) {
    if (key.isEmpty) throw StateError('a separator key cannot be empty');
    var node = _root;
    for (final segment in key) {
      final value = node[segment];
      if (value is YamlMap) {
        node = value;
        continue;
      }
      if (value == null) {
        throw StateError('separator key $key is missing');
      }
      return value;
    }
    throw StateError('separator key $key names a mapping, not a value');
  }

  static SeparatorResources _loadFromWorkspace() {
    var directory = Directory.current;
    while (true) {
      final candidate = File.fromUri(
        directory.uri.resolve(workspaceResourcePath),
      );
      if (candidate.existsSync()) {
        return SeparatorResources.fromYaml(candidate.readAsStringSync());
      }
      final parent = directory.parent;
      if (parent.path == directory.path) break;
      directory = parent;
    }
    throw StateError('the separator resource is missing from the workspace');
  }
}
