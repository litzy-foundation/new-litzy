/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Installs an SQL resource snapshot into every isolate that opens a profile.
///
/// The engine keeps a filesystem fallback for CLI and package tests, while a
/// packaged client installs the same texts through this boundary before any
/// database access, as required by R51 and ADR-0024.
library;

import 'schema_file.dart';
import 'sql_resource_set.dart';
import 'sql_resources.dart';

/// Applies an [SqlResourceSet] to the static resource loaders.
final class SqlResourceInstaller {
  const SqlResourceInstaller._();

  /// Makes [resources] the source of schema and statement text.
  static void install(SqlResourceSet resources) {
    SqlResources.install(resources);
    SchemaFile.install(resources.schema);
  }
}
