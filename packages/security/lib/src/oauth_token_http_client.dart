/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Port for posting an authorization code to a discovered token endpoint.
///
/// ADR-0042 keeps transport policy behind an injected port so the configured
/// provider can be tested with loopback fakes and no credential in a file.
library;

/// One token response with the address that actually served it.
typedef OAuthTokenDocument = ({Uri finalUri, String body});

/// Posts one token request while applying the caller's limits.
abstract interface class OAuthTokenHttpClient {
  /// Posts [body] to [uri] with the given [timeout], [maxBytes] and
  /// [redirectBudget].
  Future<OAuthTokenDocument> post(
    Uri uri, {
    required String body,
    required Duration timeout,
    required int maxBytes,
    required int redirectBudget,
  });
}
