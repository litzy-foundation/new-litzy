/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Stable failure reported by an engine-backed list source.
library;

/// Carries the engine error code from a list management request.
final class SourceSourceException implements Exception {
  /// Creates a failure with an engine [code] and a readable [message].
  const SourceSourceException(this.code, this.message);

  /// Stable machine-readable cause.
  final String code;

  /// Explanation supplied by the engine.
  final String message;

  @override
  String toString() => '$code: $message';
}
