/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Named SQLite connection settings required by ADR-0019.
library;

import 'package:core/core.dart';

/// Concurrency settings applied before every schema access.
final class SqliteSettings {
  const SqliteSettings._();

  /// Write-ahead journal mode shared by the CLI and the GUI.
  static String get journalMode =>
      SeparatorResources.current.text(SeparatorKeys.engineSqliteJournalMode);

  /// Milliseconds SQLite waits for a busy database before failing.
  static int get busyTimeoutMilliseconds => SeparatorResources.current.integer(
    SeparatorKeys.engineSqliteBusyTimeoutMilliseconds,
  );

  /// Pragma that reads or changes the journal mode.
  static String get journalModePragma => SeparatorResources.current.text(
    SeparatorKeys.engineSqliteJournalModePragma,
  );

  /// Pragma that reads or changes the busy timeout.
  static String get busyTimeoutPragma => SeparatorResources.current.text(
    SeparatorKeys.engineSqliteBusyTimeoutPragma,
  );
}
