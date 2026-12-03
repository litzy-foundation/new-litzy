/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Failure raised when the governed plugin surface cannot be read.
library;

/// Typed failure of one plugin governance request.
final class PluginGovernanceSourceException implements Exception {
  /// Creates a failure with a stable [code] and a diagnostic [message].
  const PluginGovernanceSourceException(this.code, this.message);

  /// Stable code reported by the engine or by the client.
  final String code;

  /// Diagnostic text that never contains a secret.
  final String message;

  @override
  String toString() => '$code: $message';
}
