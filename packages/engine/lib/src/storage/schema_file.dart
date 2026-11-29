/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Locates and splits the versioned SQLite schema file.
///
/// Keeping the schema outside Dart satisfies R47. The loader checks the
/// locations used by source runs, package tests and a compiled binary next to
/// its schema file, and fails explicitly when none is present.
library;

import 'dart:io';

import 'package:core/core.dart';

/// Reads the statements from `schema.sql` shipped with the engine package.
final class SchemaFile {
  const SchemaFile._();

  /// File name of the schema beside the engine package sources.
  static String get name =>
      SeparatorResources.current.text(SeparatorKeys.sqlSchemaName);

  /// Package-relative location used from the workspace root.
  static String get packageLocation => SeparatorResources.current.template(
    SeparatorKeys.sqlPackageLocationTemplate,
    {'directory': name},
  );

  /// Sibling package location used when another package owns the working
  /// directory.
  static String get siblingLocation => SeparatorResources.current.template(
    SeparatorKeys.sqlSiblingLocationTemplate,
    {'directory': name},
  );

  static String? _installedSchema;

  /// Makes [schema] the source of schema text in this isolate.
  static void install(String schema) => _installedSchema = schema;

  /// Restores filesystem lookup of schema text in this isolate.
  static void clear() => _installedSchema = null;

  /// Separator between statements in the schema file.
  static String get statementSeparator =>
      SeparatorResources.current.text(SeparatorKeys.sqlStatementSeparator);

  /// Returns the schema statements in file order.
  static List<String> statements() {
    final source = _installedSchema ?? _locate().readAsStringSync();
    return source
        .split(statementSeparator)
        .map((statement) => statement.trim())
        .where((statement) => statement.isNotEmpty)
        .toList(growable: false);
  }

  static File _locate() {
    final parents = SeparatorResources.current.strings(
      SeparatorKeys.resourceParents,
    );
    final candidates = <File>[
      for (final parent in parents.take(2))
        File.fromUri(Platform.script.resolve('$parent$name')),
      File(name),
      File(packageLocation),
      File(siblingLocation),
    ];
    for (final candidate in candidates) {
      if (candidate.existsSync()) return candidate;
    }
    throw StateError('the engine schema file is missing');
  }
}
