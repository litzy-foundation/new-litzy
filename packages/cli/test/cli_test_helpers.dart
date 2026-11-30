/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Locates versioned resources for command-line tests.
///
/// Tests read the same Fluent catalog as the compiled client, as required by
/// R11 and the single-source rule in ADR-0044.
library;

import 'dart:io';

/// Finds the workspace root from the current test working directory.
Directory cliTestRoot() {
  var directory = Directory.current;
  while (true) {
    final manifest = File(
      '${directory.path}${Platform.pathSeparator}pubspec.yaml',
    );
    if (manifest.existsSync() &&
        manifest.readAsStringSync().contains('- packages/cli')) {
      return directory;
    }
    final parent = directory.parent;
    if (parent.path == directory.path) break;
    directory = parent;
  }
  throw StateError('the Litzy root was not found');
}

/// Reads a versioned resource by its path under the workspace root.
String cliResourceText(String relativePath) =>
    File('${cliTestRoot().path}${Platform.pathSeparator}$relativePath')
        .readAsStringSync();
