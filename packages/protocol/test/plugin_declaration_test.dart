/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Verifies deterministic equality and an immutable capability view for the
/// typed plugin governance values required by R19 and R22.
library;

import 'dart:io';

import 'package:protocol/protocol.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

const String _schemaPath = 'data/plugins/schema.yaml';

YamlMap _schema() {
  var directory = Directory.current;
  while (true) {
    final file = File.fromUri(directory.uri.resolve(_schemaPath));
    if (file.existsSync()) return loadYaml(file.readAsStringSync()) as YamlMap;
    final parent = directory.parent;
    if (parent.path == directory.path) break;
    directory = parent;
  }
  throw StateError('the plugin schema is missing from the workspace');
}

String _text(YamlMap root, List<String> key) {
  var node = root;
  for (final segment in key) {
    final value = node[segment];
    if (value is YamlMap) {
      node = value;
      continue;
    }
    if (value is String) return value;
    break;
  }
  throw StateError('plugin schema key $key is not text');
}

void main() {
  final schema = _schema();

  test('governance values compare by their declarative value', () {
    final kindValue = _text(schema, <String>['kinds', 'source']);
    final capabilityValue = _text(schema, <String>[
      'capabilities',
      'read_local_source',
    ]);
    final trustValue = _text(schema, <String>['trust_modes', 'local_only']);

    expect(PluginKind(kindValue), PluginKind(kindValue));
    expect(PluginKind(kindValue).hashCode, PluginKind(kindValue).hashCode);
    expect(PluginKind(kindValue).toString(), kindValue);
    expect(
      PluginCapability(capabilityValue),
      PluginCapability(capabilityValue),
    );
    expect(PluginTrustMode(trustValue), PluginTrustMode(trustValue));
    expect(PluginTrustMode(trustValue).toString(), trustValue);
  });

  test('a declaration ignores mutation of the supplied capability list', () {
    final capabilityValue = _text(schema, <String>[
      'capabilities',
      'read_local_source',
    ]);
    final otherCapabilityValue = _text(schema, <String>[
      'capabilities',
      'filter_threads',
    ]);
    final supplied = <PluginCapability>[PluginCapability(capabilityValue)];
    final declaration = PluginDeclaration(
      identifier: 'mutation-probe',
      kind: PluginKind(_text(schema, <String>['kinds', 'source'])),
      capabilities: supplied,
      trustMode: PluginTrustMode(
        _text(schema, <String>['trust_modes', 'local_only']),
      ),
      ruleReference: 'rulesets/transfer.yaml',
    );
    final originalHash = declaration.hashCode;

    supplied.add(PluginCapability(otherCapabilityValue));

    expect(declaration.capabilities, <PluginCapability>[
      PluginCapability(capabilityValue),
    ]);
    expect(declaration.hashCode, originalHash);
  });

  test('a declaration is immutable and compares deterministically', () {
    final kindValue = _text(schema, <String>['kinds', 'source']);
    final capabilityValue = _text(schema, <String>[
      'capabilities',
      'read_local_source',
    ]);
    final otherCapabilityValue = _text(schema, <String>[
      'capabilities',
      'filter_threads',
    ]);
    final trustValue = _text(schema, <String>['trust_modes', 'local_only']);
    final first = PluginDeclaration(
      identifier: kindValue,
      kind: PluginKind(kindValue),
      capabilities: <PluginCapability>[PluginCapability(capabilityValue)],
      trustMode: PluginTrustMode(trustValue),
      ruleReference: trustValue,
    );
    final second = PluginDeclaration(
      identifier: kindValue,
      kind: PluginKind(kindValue),
      capabilities: <PluginCapability>[PluginCapability(capabilityValue)],
      trustMode: PluginTrustMode(trustValue),
      ruleReference: trustValue,
    );

    expect(first, second);
    expect(first.hashCode, second.hashCode);
    expect(
      () => first.capabilities.add(PluginCapability(otherCapabilityValue)),
      throwsUnsupportedError,
    );
  });
}
