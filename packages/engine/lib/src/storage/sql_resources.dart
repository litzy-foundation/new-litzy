/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Loads SQL statements from standalone resources beside the engine package.
///
/// Code selects a statement only by a key from `SqlKeys`, as required by R51.
/// The search order covers source runs, package tests and a compiled client
/// launched from the workspace root or from a bundle beside its SQL folder.
library;

import 'dart:io';

import 'package:core/core.dart';

import 'sql_keys.dart';
import 'sql_resource_set.dart';

/// Reads one SQL statement by resource key.
final class SqlResources {
  const SqlResources._();

  /// Folder that holds the standalone statement resources.
  static String get directoryName =>
      SeparatorResources.current.text(SeparatorKeys.sqlDirectoryName);

  /// Package-relative location used from the workspace root.
  static String get packageLocation => SeparatorResources.current.template(
    SeparatorKeys.sqlPackageLocationTemplate,
    {'directory': directoryName},
  );

  /// Sibling package location used when another package owns the working
  /// directory.
  static String get siblingLocation => SeparatorResources.current.template(
    SeparatorKeys.sqlSiblingLocationTemplate,
    {'directory': directoryName},
  );

  static SqlResourceSet? _installed;

  /// Makes [resources] the source of statement text in this isolate.
  static void install(SqlResourceSet resources) => _installed = resources;

  /// Restores filesystem lookup of statement text in this isolate.
  static void clear() => _installed = null;

  /// Marker replaced by the escaped backup path in the vacuum statement.
  static String get destinationMarker =>
      SeparatorResources.current.text(SeparatorKeys.sqlDestinationMarker);

  /// Quote used to wrap the backup path in the vacuum statement.
  static String get quote =>
      SeparatorResources.current.text(SeparatorKeys.sqlQuote);

  /// Escaped quote used inside the backup path.
  static String get escapedQuote =>
      SeparatorResources.current.text(SeparatorKeys.sqlEscapedQuote);

  /// Marker replaced by a channel identifier in a statement.
  static String get channelIdMarker =>
      SeparatorResources.current.text(SeparatorKeys.sqlChannelIdMarker);

  /// Marker replaced by a stored cursor value in a statement.
  static String get cursorValueMarker =>
      SeparatorResources.current.text(SeparatorKeys.sqlCursorValueMarker);

  /// Returns the trimmed statement stored under [key].
  static String statement(String key) {
    SqlResourceSet.validateKey(key);
    final installed = _installed;
    if (installed != null) return installed.statement(key).trim();
    return _locate(key).readAsStringSync().trim();
  }

  /// Returns the vacuum statement with [destination] safely quoted.
  static String vacuumInto(String destination) =>
      _withValue(SqlKeys.vacuumInto, destinationMarker, destination);

  /// Returns the invalid-cursor statement for one named channel and value.
  static String writeInvalidCursor(String channelId, String cursorValue) =>
      _withValue(
        SqlKeys.writeInvalidCursor,
        cursorValueMarker,
        cursorValue,
      ).replaceAll(channelIdMarker, _escape(channelId));

  static String _withValue(String key, String marker, String value) =>
      statement(key).replaceAll(marker, _escape(value));

  static String _escape(String value) => value.replaceAll(quote, escapedQuote);

  static File _locate(String key) {
    final separator = SeparatorResources.current.text(
      SeparatorKeys.resourcePathPosixSeparator,
    );
    final relative = '$directoryName$separator$key';
    final parents = SeparatorResources.current.strings(
      SeparatorKeys.resourceParents,
    );
    final candidates = <File>[
      for (final parent in parents.take(2))
        File.fromUri(Platform.script.resolve('$parent$relative')),
      File(relative),
      File('$packageLocation$separator$key'),
      File('$siblingLocation$separator$key'),
    ];
    for (final candidate in candidates) {
      if (candidate.existsSync()) return candidate;
    }
    throw StateError('the SQL resource $key is missing');
  }
}
