/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// A transfer file format named by a declarative separator key.
library;

/// Format of a file observed or written by a declarative transfer rule.
enum TransferFormat {
  /// An mbox file with envelope lines.
  mbox,

  /// A maildir directory with one message per file.
  maildir,

  /// A unified patch produced by verified export.
  patch,
}
