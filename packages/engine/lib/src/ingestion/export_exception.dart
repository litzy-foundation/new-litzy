/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Typed failure raised when a requested local export cannot be produced.
///
/// R48 requires an explicit transfer path that never bypasses content
/// verification, so a missing thread or an unverified blob fails with a code
/// instead of writing a partial file.
library;

/// Reports why an export did not write a file.
final class ExportException implements Exception {
  /// Creates an exception with a stable [code] and a readable [message].
  const ExportException(this.code, this.message);

  /// Stable identifier of the failure.
  final String code;

  /// Explanation suitable for diagnostics.
  final String message;

  @override
  String toString() => '$code: $message';
}
