/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Typed failure raised by the GUI transfer port.
library;

/// Reports a transfer request that the engine refused or could not answer.
final class TransferSourceException implements Exception {
  /// Creates an exception with a stable [code] and readable [message].
  const TransferSourceException(this.code, this.message);

  /// Stable failure code returned by the engine.
  final String code;

  /// Explanation suitable for diagnostics.
  final String message;

  @override
  String toString() => '$code: $message';
}
