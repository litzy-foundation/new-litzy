/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Typed failure raised when a plugin declaration is invalid or unsafe.
library;

/// Reports a declaration that cannot be loaded or admitted to governance.
final class PluginException implements Exception {
  /// Creates an exception with a stable [code] and readable [message].
  const PluginException(this.code, this.message);

  /// Stable failure code read from the versioned plugin schema.
  final String code;

  /// Explanation suitable for diagnostics.
  final String message;

  @override
  String toString() => '$code: $message';
}
