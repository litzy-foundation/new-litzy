/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Typed failure raised while a declarative transfer pass is running.
library;

/// Reports why a transfer pass did not complete.
final class TransferException implements Exception {
  /// Creates an exception with a stable [code] and readable [message].
  const TransferException(this.code, this.message);

  /// Stable failure code such as `transfer_destination_missing`.
  final String code;

  /// Explanation suitable for diagnostics.
  final String message;

  @override
  String toString() => '$code: $message';
}
