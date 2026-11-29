/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Typed failure raised when a declarative transfer rule is invalid or unsafe.
library;

/// Reports a rule that cannot be loaded or must not be executed.
final class TransferRuleException implements Exception {
  /// Creates an exception with a stable [code] and readable [message].
  const TransferRuleException(this.code, this.message);

  /// Stable failure code such as `transfer_action_forbidden`.
  final String code;

  /// Explanation suitable for diagnostics.
  final String message;

  @override
  String toString() => '$code: $message';
}
