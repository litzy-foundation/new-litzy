/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Reports a deterministic failure while reading OAuth metadata.
///
/// ADR-0041 requires account discovery to keep the password path intact when a
/// metadata document is hostile or incomplete, so a failure is a typed value
/// with a stable code rather than an untyped error.
library;

/// An OAuth metadata failure with a stable code safe for a message key.
final class OAuthDiscoveryException implements Exception {
  /// Creates a failure with [code] and a readable [message].
  const OAuthDiscoveryException(this.code, this.message);

  /// Stable failure code such as `issuer_mismatch` or `unsupported_pkce`.
  final String code;

  /// Explanation that never contains a credential.
  final String message;

  @override
  String toString() => 'OAuth discovery failed ($code): $message';
}
