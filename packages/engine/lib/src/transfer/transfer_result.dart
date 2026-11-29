/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// The immutable outcome of one declarative transfer pass.
library;

/// Counts what one pass imported and exported.
final class TransferResult {
  /// Creates a result from the two counts.
  const TransferResult(this.imported, this.exported);

  /// Number of newly persisted messages.
  final int imported;

  /// Number of messages included in verified exports.
  final int exported;
}
