/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Verifies that the values audited under R72 stay outside Dart source.
///
/// The guard reads its key paths and audited files from versioned data. It
/// derives the forbidden literal from the declarative resource itself so the
/// guard and production code cannot drift apart.
library;

import 'dart:io';

import 'package:core/core.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

typedef _Audit = ({List<String> key, String kind, String source});

Directory _workspaceRoot() {
  var directory = Directory.current;
  while (true) {
    final resource = File.fromUri(
      directory.uri.resolve(SeparatorResources.workspaceResourcePath),
    );
    if (resource.existsSync()) return directory;
    final parent = directory.parent;
    if (parent.path == directory.path) {
      throw StateError('the workspace root is missing');
    }
    directory = parent;
  }
}

List<_Audit> _audits(File guard) {
  final parsed = loadYaml(guard.readAsStringSync()) as YamlMap;
  final audits = parsed['audits'] as YamlList;
  return audits.nodes
      .map((node) {
        final rule = node.value as YamlMap;
        return (
          key: (rule['key'] as YamlList).nodes
              .map((segment) => segment.value as String)
              .toList(growable: false),
          kind: rule['kind'] as String,
          source: rule['source'] as String,
        );
      })
      .toList(growable: false);
}

Object _read(SeparatorResources resources, _Audit audit) =>
    switch (audit.kind) {
      'integer' => resources.integer(audit.key),
      'text' => resources.text(audit.key),
      _ => throw StateError('unknown declarative audit kind ${audit.kind}'),
    };

void main() {
  final root = _workspaceRoot();
  final guard = File.fromUri(
    root.uri.resolve('data/quality/declarative_audit_guard.yaml'),
  );
  final audits = _audits(guard);
  final resources = SeparatorResources.current;

  test('every audited value resolves from the declarative resource', () {
    for (final audit in audits) {
      expect(
        () => _read(resources, audit),
        returnsNormally,
        reason: '${audit.key} is missing from the separator resource',
      );
    }
  });

  test('a missing audited value is an explicit error', () {
    final empty = SeparatorResources.fromYaml('version: 1\n');
    for (final audit in audits) {
      expect(
        () => _read(empty, audit),
        throwsStateError,
        reason: '${audit.key} must fail when absent',
      );
    }
  });

  test('audited Dart source contains no migrated literal', () {
    final violations = <String>[];
    for (final audit in audits) {
      final file = File.fromUri(root.uri.resolve(audit.source));
      if (!file.existsSync()) {
        violations.add('${audit.source} is missing');
        continue;
      }
      final literal = _read(resources, audit).toString();
      final lines = file.readAsLinesSync();
      for (var index = 0; index < lines.length; index++) {
        final line = lines[index];
        if (line.trimLeft().startsWith('//')) continue;
        if (line.contains(literal)) {
          violations.add('${audit.source}:${index + 1} contains $literal');
        }
      }
    }
    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}
