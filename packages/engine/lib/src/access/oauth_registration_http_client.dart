/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Port for posting RFC 7591 registration documents over HTTPS.
///
/// The injected client owns transport policy so registration code can validate
/// the response without knowing how a socket is opened, as required by R6 and
/// ADR-0042.
library;

/// One registration response with the address that actually served it.
typedef RegistrationDocument = ({Uri finalUri, String body});

/// Posts one registration document while applying the caller's limits.
abstract interface class OAuthRegistrationHttpClient {
  /// Posts [body] to [uri] with the given [timeout], [maxBytes] and
  /// [redirectBudget].
  Future<RegistrationDocument> post(
    Uri uri, {
    required String body,
    required Duration timeout,
    required int maxBytes,
    required int redirectBudget,
  });
}
