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

int _codeUnit(YamlMap parsed, String name) {
  final units = parsed['wildcard_code_units'] as YamlMap;
  final value = units[name];
  if (value is! int) throw StateError('the guard has no code unit for $name');
  return value;
}

void main() {
  final root = _workspaceRoot();
  final guard = File.fromUri(
    root.uri.resolve('data/quality/marker_guard.yaml'),
  );
  final parsed = loadYaml(guard.readAsStringSync()) as YamlMap;
  final wildcard = String.fromCharCode(_codeUnit(parsed, 'asterisk'));
  final substitution =
      String.fromCharCode(_codeUnit(parsed, 'substitution_open')) +
      wildcard +
      String.fromCharCode(_codeUnit(parsed, 'substitution_close'));

  test('source contains no wildcard marker literal', () {
    final forbidden = <String>{
      "'$wildcard'",
      '"$wildcard"',
      "r'$wildcard'",
      'r"$wildcard"',
    };
    final violations = <String>[];
    for (final file in _dartFiles(
      Directory.fromUri(root.uri.resolve('packages')),
    )) {
      if (file.path.endsWith('wildcard_marker_guard_test.dart')) continue;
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

  test('versioned documents contain no catch-all substitution marker', () {
    final data = Directory.fromUri(root.uri.resolve('data'));
    final violations = <String>[];
    for (final file in data.listSync(recursive: true).whereType<File>()) {
      if (!file.path.endsWith('.yaml') &&
          !file.path.endsWith('.ftl') &&
          !file.path.endsWith('.mbox')) {
        continue;
      }
      if (file.path.endsWith('marker_guard.yaml')) continue;
      final lines = file.readAsLinesSync();
      for (var index = 0; index < lines.length; index++) {
        if (!lines[index].contains(substitution)) continue;
        final relative = file.path.replaceFirst(
          '${root.path}${Platform.pathSeparator}',
          '',
        );
        violations.add('$relative:${index + 1}');
      }
    }
    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}
