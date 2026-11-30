/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Builds a registration request from discovered OAuth configuration.
///
/// ADR-0042 keeps every registration parameter and value in versioned data, so
/// this factory reads names and values through typed keys instead of embedding
/// them in the engine.
library;

import 'package:core/core.dart';
import 'package:protocol/protocol.dart';

/// Creates public-client registration requests for discovered issuers.
final class OAuthRegistrationRequestFactory
    implements OAuthRegistrationRequestFactoryPort {
  /// Creates a stateless factory.
  const OAuthRegistrationRequestFactory();

  /// Builds a request for [configuration] and its [redirectUri].
  @override
  OAuthRegistrationRequest create({
    required OAuthConfiguration configuration,
    required Uri redirectUri,
  }) {
    final resources = SeparatorResources.current;
    return OAuthRegistrationRequest(
      issuer: configuration.issuer,
      registrationEndpoint: configuration.registrationEndpoint,
      redirectUri: redirectUri,
      scopes: configuration.scopes,
      profile: OAuthClientProfile(
        grantTypes: <String>[
          resources.text(SeparatorKeys.oauthRegistrationGrantTypeCode),
        ],
        responseTypes: <String>[
          resources.text(SeparatorKeys.oauthRegistrationResponseTypeCode),
        ],
        tokenEndpointAuthMethod: resources.text(
          SeparatorKeys.oauthRegistrationAuthMethodNone,
        ),
      ),
    );
  }
}
