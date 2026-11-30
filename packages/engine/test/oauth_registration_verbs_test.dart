/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Verifies that dynamic registration crosses the typed engine boundary and
/// returns deterministic errors, as required by R40 and ADR-0042.
library;

import 'package:core/core.dart';
import 'package:engine/src/access/access_policy.dart';
import 'package:engine/src/access/oauth_registration_exception.dart';
import 'package:engine/src/request_handler.dart';
import 'package:protocol/protocol.dart';
import 'package:test/test.dart';

import 'account_discovery_test.dart' as discovery;

final class _FakeRegistrationPort implements OAuthRegistrationPort {
  _FakeRegistrationPort(this.result);

  final OAuthRegistrationResult result;
  OAuthRegistrationRequest? received;
  Object? failure;

  @override
  Future<OAuthRegistrationResult> register(
    OAuthRegistrationRequest request,
  ) async {
    received = request;
    if (failure != null) throw failure!;
    return result;
  }
}

void main() {
  late _FakeRegistrationPort port;
  late EngineRequestHandler handler;
  late OAuthRegistrationRequest request;

  setUp(() {
    final resources = SeparatorResources.current;
    final endpoint = Uri.https(
      resources.text(SeparatorKeys.oauthFixtureDomain),
      resources.text(SeparatorKeys.oauthRegistrationFixturePath),
    );
    port = _FakeRegistrationPort(
      OAuthRegistrationResult(
        issuer: Uri.https(resources.text(SeparatorKeys.oauthFixtureDomain)),
        registrationEndpoint: endpoint,
        clientId: 'client-value',
        tokenEndpointAuthMethod: resources.text(
          SeparatorKeys.oauthRegistrationAuthMethodNone,
        ),
      ),
    );
    handler = EngineRequestHandler(
      accessPolicy: AccessPolicy.fromYaml(discovery.policyYaml),
      registration: port,
    );
    request = OAuthRegistrationRequest(
      issuer: Uri.https(resources.text(SeparatorKeys.oauthFixtureDomain)),
      registrationEndpoint: endpoint,
      redirectUri: Uri.parse(
        resources.text(SeparatorKeys.oauthFixtureRedirectUri),
      ),
      scopes: <String>[resources.text(SeparatorKeys.oauthFixtureScope)],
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
  });

  test('a registration verb crosses the typed engine boundary', () async {
    final response = await handler.handle(
      RegisterOAuthClientRequest(
        SeparatorResources.current.text(
          SeparatorKeys.oauthFrontendEngineRequestId,
        ),
        request,
      ),
    );

    expect(port.received, request);
    expect(
      response,
      isA<RegisterOAuthClientResponse>().having(
        (reply) => reply.result.clientId,
        'client identifier',
        'client-value',
      ),
    );
    await handler.handle(const ShutdownRequest('shutdown'));
  });

  test('a registration failure becomes a typed error', () async {
    final resources = SeparatorResources.current;
    final code = resources.text(
      SeparatorKeys.oauthErrorCodeRegistrationTransportFailed,
    );
    port.failure = OAuthRegistrationException(code, 'no transport');

    final response = await handler.handle(
      RegisterOAuthClientRequest(
        SeparatorResources.current.text(
          SeparatorKeys.oauthFrontendEngineRequestId,
        ),
        request,
      ),
    );

    expect(
      response,
      isA<ErrorResponse>().having((error) => error.code, 'code', code),
    );
    await handler.handle(const ShutdownRequest('shutdown'));
  });
}
