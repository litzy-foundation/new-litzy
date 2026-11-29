/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:io';

/// Finds the workspace root from the current test working directory.
Directory litzyRoot() {
  var directory = Directory.current;
  while (true) {
    final catalogue =
        '${directory.path}${Platform.pathSeparator}data'
        '${Platform.pathSeparator}fixtures${Platform.pathSeparator}catalog.yaml';
    if (File(catalogue).existsSync()) return directory;
    final parent = directory.parent;
    if (parent.path == directory.path) break;
    directory = parent;
  }
  throw StateError('the Litzy root was not found');
}

/// Path of the concrete lists retained only as test fixtures.
String fixtureCataloguePath() =>
    '${litzyRoot().path}${Platform.pathSeparator}data'
    '${Platform.pathSeparator}fixtures${Platform.pathSeparator}catalog.yaml';

/// Reads a versioned fixture by its file name under `data/fixtures`.
String fixtureText(String name) => File(
  '${litzyRoot().path}${Platform.pathSeparator}data'
  '${Platform.pathSeparator}fixtures${Platform.pathSeparator}$name',
).readAsStringSync();
