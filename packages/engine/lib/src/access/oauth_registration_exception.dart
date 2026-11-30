/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Reports a deterministic failure during dynamic client registration.
///
/// ADR-0042 requires a hostile registration document to fail closed with a
/// stable code and a message that never contains a credential.
library;

/// An OAuth registration failure with a stable code safe for a message key.
final class OAuthRegistrationException implements Exception {
  /// Creates a failure with [code] and a readable [message].
  const OAuthRegistrationException(this.code, this.message);

  /// Stable failure code loaded from the declarative separator resource.
  final String code;

  /// Explanation that never contains a credential.
  final String message;

  @override
  String toString() => 'OAuth registration failed ($code): $message';
}
