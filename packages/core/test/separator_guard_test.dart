/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:io';

import 'package:core/core.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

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

List<File> _dartFiles(Directory directory) {
  final files = <File>[];
  final skipped = <String>{
    'build',
    '.dart_tool',
    '.flutter-plugins-dependencies',
    'ephemeral',
    '.plugin_symlinks',
  };
  for (final entity in directory.listSync()) {
    if (entity is Directory) {
      final name = entity.uri.pathSegments
          .where((segment) => segment.isNotEmpty)
          .last;
      if (skipped.contains(name)) continue;
      files.addAll(_dartFiles(entity));
      continue;
    }
    if (entity is File && entity.path.endsWith('.dart')) files.add(entity);
  }
  return files;
}

void main() {
  test('source contains no forbidden structural literal', () {
    final root = _workspaceRoot();
    final guard = File.fromUri(
      root.uri.resolve('data/quality/separator_guard.yaml'),
    );
    final parsed = loadYaml(guard.readAsStringSync()) as YamlMap;
    final values = (parsed['forbidden_literals'] as YamlList).nodes
        .map((node) => node.value)
        .whereType<String>();
    final forbidden = <String>{};
    for (final value in values) {
      forbidden.addAll(<String>[
        "'$value'",
        '"$value"',
        "r'$value'",
        'r"$value"',
      ]);
    }
    final violations = <String>[];
    for (final file in _dartFiles(
      Directory.fromUri(root.uri.resolve('packages')),
    )) {
      if (file.path.endsWith('separator_guard_test.dart')) continue;
      final lines = file.readAsLinesSync();
      for (var index = 0; index < lines.length; index++) {
        final line = lines[index];
        if (line.trimLeft().startsWith('//')) continue;
        for (final literal in forbidden) {
          if (line.contains(literal)) {
            final relative = file.path.replaceFirst(
              '${root.path}${Platform.pathSeparator}',
              '',
            );
            violations.add('$relative:${index + 1} contains $literal');
          }
        }
      }
    }

    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}
