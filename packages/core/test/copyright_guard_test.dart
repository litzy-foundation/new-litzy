/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Verifies that every Dart source file starts with the copyright notice as a
/// doc comment and that a non-part file declares its library, as required by
/// R61 and R66.
library;

import 'dart:io';

import 'package:core/core.dart';
import 'package:test/test.dart';

const String _expected =
    '/// Copyright (c) 2026 Alessio Attilio and the litzy contributors';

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
  test('every Dart source starts with the copyright doc comment', () {
    final root = _workspaceRoot();
    final packages = Directory.fromUri(root.uri.resolve('packages'));
    final files = _dartFiles(packages);
    expect(files, isNotEmpty);
    final violations = <String>[];
    for (final file in files) {
      final firstLine = file.readAsLinesSync().firstWhere(
        (line) => line.trim().isNotEmpty,
        orElse: () => '',
      );
      if (firstLine != _expected) violations.add(file.path);
    }
    expect(violations, isEmpty, reason: violations.join(', '));
    for (final file in files) {
      final lines = file.readAsLinesSync();
      if (lines.length < 2 || lines[1].startsWith('part of ')) continue;
      final head = lines.take(20).join('\n');
      expect(
        head.contains('library;'),
        isTrue,
        reason: '${file.path} has no library directive',
      );
    }
  });
}
