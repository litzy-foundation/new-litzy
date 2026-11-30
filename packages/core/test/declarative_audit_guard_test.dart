/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Verifies that the values audited under R72 stay outside Dart source.
///
/// The guard reads its key paths and audited files from versioned data. It
/// derives the forbidden literal from the declarative resource itself so the
/// guard and production code cannot drift apart. Text values are matched as
/// quoted literals, integers as standalone numeric tokens and durations as
/// literal [Duration] constructors, which keeps the guard from rejecting
/// unrelated words or byte offsets inside the same file.
library;

import 'dart:io';

import 'package:core/core.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

typedef _Audit = ({List<List<String>> keys, String kind, List<String> sources});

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
          keys: (rule['keys'] as YamlList).nodes
              .map(
                (key) => (key.value as YamlList).nodes
                    .map((segment) => segment.value as String)
                    .toList(growable: false),
              )
              .toList(growable: false),
          kind: rule['kind'] as String,
          sources: (rule['sources'] as YamlList).nodes
              .map((source) => source.value as String)
              .toList(growable: false),
        );
      })
      .toList(growable: false);
}

Object _read(SeparatorResources resources, List<String> key, String kind) =>
    switch (kind) {
      'duration_seconds' || 'integer' => resources.integer(key),
      'text' => resources.text(key),
      _ => throw StateError('unknown declarative audit kind $kind'),
    };

RegExp _literalPattern(Object literal, String kind) {
  final value = literal.toString();
  final escaped = RegExp.escape(value);
  return switch (kind) {
    'duration_seconds' => RegExp(r'Duration\(seconds: ' + escaped + r'\)'),
    'integer' => RegExp('(?<![\\w.])$escaped(?![\\w.])'),
    'text' => RegExp("'$escaped'|\"$escaped\""),
    _ => throw StateError('unknown declarative audit kind $kind'),
  };
}

List<String> _violations(
  Directory root,
  SeparatorResources resources,
  List<_Audit> audits,
) {
  final violations = <String>[];
  for (final audit in audits) {
    for (final key in audit.keys) {
      final literal = _read(resources, key, audit.kind).toString();
      final pattern = _literalPattern(literal, audit.kind);
      for (final source in audit.sources) {
        final file = File.fromUri(root.uri.resolve(source));
        if (!file.existsSync()) {
          violations.add('$source is missing');
          continue;
        }
        final lines = file.readAsLinesSync();
        for (var index = 0; index < lines.length; index++) {
          final line = lines[index];
          if (line.trimLeft().startsWith('//')) continue;
          if (pattern.hasMatch(line)) {
            violations.add('$source:${index + 1} contains $literal');
          }
        }
      }
    }
  }
  return violations;
}

void main() {
  final root = _workspaceRoot();
  final guard = File.fromUri(
    root.uri.resolve('data/quality/declarative_audit_guard.yaml'),
  );
  final audits = _audits(guard);
  final resources = SeparatorResources.current;

  test('every audited value resolves from the declarative resource', () {
    for (final audit in audits) {
      for (final key in audit.keys) {
        expect(
          () => _read(resources, key, audit.kind),
          returnsNormally,
          reason: '$key is missing from the separator resource',
        );
      }
    }
  });

  test('a missing audited value is an explicit error', () {
    final empty = SeparatorResources.fromYaml('version: 1\n');
    for (final audit in audits) {
      for (final key in audit.keys) {
        expect(
          () => _read(empty, key, audit.kind),
          throwsStateError,
          reason: '$key must fail when absent',
        );
      }
    }
  });

  test('audited Dart source and tests contain no migrated literal', () {
    final violations = _violations(root, resources, audits);
    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('a reintroduced literal is reported in audited source', () {
    final directory = Directory.systemTemp.createTempSync('litzy-audit');
    addTearDown(() => directory.deleteSync(recursive: true));
    final requestKey = SeparatorKeys.appRequestOpenProfile;
    final timeoutKey = SeparatorKeys.engineTransportTimeoutSeconds;
    final statusKey = SeparatorKeys.statusHttpOk;
    final request = resources.text(requestKey);
    final timeout = resources.integer(timeoutKey);
    final status = resources.integer(statusKey);
    final file = File.fromUri(directory.uri.resolve('reintroduced.dart'))
      ..writeAsStringSync(
        "const marker = '$request';\n"
        'final deadline = Duration(seconds: $timeout);\n'
        'final accepted = status == $status;\n',
      );
    final reintroduced = <_Audit>[
      (keys: [requestKey], kind: 'text', sources: [file.uri.toString()]),
      (
        keys: [timeoutKey],
        kind: 'duration_seconds',
        sources: [file.uri.toString()],
      ),
      (keys: [statusKey], kind: 'integer', sources: [file.uri.toString()]),
    ];
    final violations = _violations(directory, resources, reintroduced);
    expect(violations, contains(endsWith('contains $request')));
    expect(violations, contains(endsWith('contains $timeout')));
    expect(violations, contains(endsWith('contains $status')));
  });

  test('a missing audited source is reported', () {
    final missing = <_Audit>[
      (
        keys: [SeparatorKeys.cliCommandPing],
        kind: 'text',
        sources: ['does/not/exist.dart'],
      ),
    ];
    expect(
      _violations(root, resources, missing),
      contains('does/not/exist.dart is missing'),
    );
  });
}
