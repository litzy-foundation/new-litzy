/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// An immutable snapshot of SQL resources supplied by a packaged client.
///
/// A mobile bundle has no developer workspace for the filesystem loader to
/// search, so the front-end reads the standalone `.sql` files as assets and
/// passes their text to the engine. The schema and statements remain in their
/// own files, as required by R51 and ADR-0024.
library;

import 'package:core/core.dart';

import 'sql_keys.dart';

/// Schema text and named statements loaded from versioned SQL resources.
final class SqlResourceSet {
  /// Creates a snapshot from text already read from SQL resource files.
  factory SqlResourceSet.fromTexts({
    required String schema,
    required Map<String, String> statements,
  }) {
    for (final key in statements.keys) {
      validateKey(key);
    }
    return SqlResourceSet._(
      schema,
      Map<String, String>.unmodifiable(statements),
    );
  }

  const SqlResourceSet._(this._schema, this._statements);

  final String _schema;
  final Map<String, String> _statements;

  /// Text of the versioned schema file.
  String get schema => _schema;

  /// Returns the statement stored under [key].
  String statement(String key) {
    validateKey(key);
    final value = _statements[key];
    if (value == null) {
      throw StateError('the SQL resource $key is missing from the snapshot');
    }
    return value;
  }

  /// Reports whether every key declared by [SqlKeys] is present.
  bool get containsEveryDeclaredKey =>
      SqlKeys.values.every(_statements.containsKey);

  /// Rejects a key that cannot name a standalone SQL resource file.
  static void validateKey(String key) {
    final resources = SeparatorResources.current;
    final invalid = resources.strings(SeparatorKeys.sqlInvalidKeySeparators);
    if (key.isEmpty ||
        invalid.any((separator) => key.contains(separator)) ||
        !key.endsWith(resources.text(SeparatorKeys.sqlExtension))) {
      throw StateError('invalid SQL resource key: $key');
    }
  }
}
