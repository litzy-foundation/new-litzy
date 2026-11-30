/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Verifies that the shared OAuth session binds state and rejects hostile
/// redirects without publishing secret material, as required by R35 and ADR-0044.
library;

import 'dart:convert';
import 'dart:math';

import 'package:core/core.dart';
import 'package:protocol/protocol.dart';
import 'package:security/security.dart';
import 'package:test/test.dart';

final class _FakeStateFactory implements OAuthStateFactory {
  _FakeStateFactory(this.states);

  final List<String> states;
  final List<int> calls = <int>[];

  @override
  String create() {
    calls.add(states.length);
    return states.removeAt(0);
  }
}

final class _FakeBrowser implements OAuthBrowserLauncher {
  Uri? launched;
  Object? failure;

  @override
  Future<void> launch(Uri uri) async {
    launched = uri;
    if (failure != null) throw failure!;
  }
}

final class _FakeRedirect implements OAuthRedirectBinding {
  _FakeRedirect(this.redirectUri, this.result);

  @override
  final Uri redirectUri;
  final OAuthRedirect result;
  bool closed = false;

  @override
  Future<OAuthRedirect> receive() async => result;

  @override
  Future<void> close() async => closed = true;
}

final class _FakeRedirectListener implements OAuthRedirectListener {
  _FakeRedirectListener(this.binding);

  final _FakeRedirect binding;

  @override
  Future<OAuthRedirectBinding> bind() async => binding;
}

final class _FakeRegistration implements OAuthRegistrationPort {
  _FakeRegistration(this.result);

  final OAuthRegistrationResult result;
  OAuthRegistrationRequest? request;

  @override
  Future<OAuthRegistrationResult> register(
    OAuthRegistrationRequest value,
  ) async {
    request = value;
    return result;
  }
}

final class OAuthFixtureRegistrationFactory
    implements OAuthRegistrationRequestFactoryPort {
  const OAuthFixtureRegistrationFactory();

  @override
  OAuthRegistrationRequest create({
    required OAuthConfiguration configuration,
    required Uri redirectUri,
  }) => OAuthRegistrationRequest(
    issuer: configuration.issuer,
    registrationEndpoint: configuration.registrationEndpoint,
    redirectUri: redirectUri,
    scopes: configuration.scopes,
    profile: OAuthClientProfile(
      grantTypes: <String>[
        SeparatorResources.current.text(
          SeparatorKeys.oauthRegistrationGrantTypeCode,
        ),
      ],
      responseTypes: <String>[
        SeparatorResources.current.text(
          SeparatorKeys.oauthRegistrationResponseTypeCode,
        ),
      ],
      tokenEndpointAuthMethod: SeparatorResources.current.text(
        SeparatorKeys.oauthRegistrationAuthMethodNone,
      ),
    ),
  );
}

final class _FakeTokenHttpClient implements OAuthTokenHttpClient {
  final List<String> bodies = <String>[];
  late String accessToken;

  @override
  Future<OAuthTokenDocument> post(
    Uri uri, {
    required String body,
    required Duration timeout,
    required int maxBytes,
    required int redirectBudget,
  }) async {
    bodies.add(body);
    return (
      finalUri: uri,
      body: jsonEncode(<String, Object>{
        SeparatorResources.current.text(
          SeparatorKeys.oauthTokenAccessTokenField,
        ): accessToken,
      }),
    );
  }
}

final class _MemoryStore implements SecretStore {
  final Map<String, String> entries = <String, String>{};
  String? failingKey;

  @override
  Future<void> put(String key, String secret) async {
    if (key == failingKey) throw const SecretStoreException('denied');
    entries[key] = secret;
  }

  @override
  Future<String?> get(String key) async => entries[key];

  @override
  Future<void> remove(String key) async => entries.remove(key);
}

String _randomValue() {
  final bytes = List<int>.generate(12, (_) => Random.secure().nextInt(256));
  return base64Url
      .encode(bytes)
      .replaceAll(
        SeparatorResources.current.text(SeparatorKeys.oauthPkcePaddingMarker),
        '',
      );
}

Map<String, String> _queryOf(Uri uri) => uri.queryParameters;

void main() {
  late Uri issuer;
  late Uri redirectUri;
  late OAuthConfiguration configuration;
  late OAuthRegistrationResult registration;
  late _FakeRegistration registrationPort;
  late _FakeBrowser browser;
  late _FakeRedirect binding;
  late _FakeRedirectListener listener;
  late _FakeTokenHttpClient tokenHttp;
  late _MemoryStore store;
  late String state;
  late String code;
  late String accessToken;

  setUp(() {
    final resources = SeparatorResources.current;
    issuer = Uri.https(
      resources.text(SeparatorKeys.oauthFixtureDomain),
      resources.text(SeparatorKeys.oauthAuthorizationFixturePath),
    );
    configuration = OAuthConfiguration(
      issuer: issuer,
      authorizationEndpoint: Uri.https(
        resources.text(SeparatorKeys.oauthFixtureDomain),
        resources.text(SeparatorKeys.oauthAuthorizationFixturePath),
      ),
      tokenEndpoint: Uri.https(
        resources.text(SeparatorKeys.oauthFixtureDomain),
        resources.text(SeparatorKeys.oauthTokenFixturePath),
      ),
      registrationEndpoint: Uri.https(
        resources.text(SeparatorKeys.oauthFixtureDomain),
        resources.text(SeparatorKeys.oauthRegistrationFixturePath),
      ),
      scopes: <String>[resources.text(SeparatorKeys.oauthFixtureScope)],
      supportsPkce: true,
    );
    registration = OAuthRegistrationResult(
      issuer: issuer,
      registrationEndpoint: configuration.registrationEndpoint!,
      clientId: _randomValue(),
      tokenEndpointAuthMethod: resources.text(
        SeparatorKeys.oauthRegistrationAuthMethodNone,
      ),
    );
    registrationPort = _FakeRegistration(registration);
    browser = _FakeBrowser();
    redirectUri = Uri.parse(
      resources.text(SeparatorKeys.oauthFixtureRedirectUri),
    );
    state = _randomValue();
    code = _randomValue();
    accessToken = _randomValue();
    binding = _FakeRedirect(
      redirectUri,
      OAuthRedirect.received(
        redirectUri.replace(
          queryParameters: <String, String>{
            resources.text(SeparatorKeys.oauthAuthorizationStateField): state,
            resources.text(SeparatorKeys.oauthTokenCodeField): code,
          },
        ),
      ),
    );
    listener = _FakeRedirectListener(binding);
    tokenHttp = _FakeTokenHttpClient()..accessToken = accessToken;
    store = _MemoryStore();
  });

  OAuthFrontendSession makeSession({
    List<OAuthFrontendStatus>? statuses,
    List<String>? states,
  }) => OAuthFrontendSession(
    configuration: configuration,
    registration: registrationPort,
    registrationFactory: const OAuthFixtureRegistrationFactory(),
    browser: browser,
    redirects: listener,
    stateFactory: _FakeStateFactory(states ?? <String>[state]),
    tokenHttp: tokenHttp,
    store: store,
    onStatus: statuses?.add,
  );

  test('a state-bound code is redeemed and stored in the keychain', () async {
    final statuses = <OAuthFrontendStatus>[];

    final status = await makeSession(statuses: statuses).start();

    expect(status.stage, OAuthFrontendStage.stored);
    expect(statuses.first.stage, OAuthFrontendStage.registering);
    expect(
      statuses.map((entry) => entry.code),
      contains(
        SeparatorResources.current.text(
          SeparatorKeys.oauthFrontendStageAwaitingBrowser,
        ),
      ),
    );
    expect(registrationPort.request?.redirectUri, redirectUri);
    expect(browser.launched, isNotNull);
    final published = statuses
        .where((entry) => entry.browserUri != null)
        .single
        .browserUri!;
    expect(
      _queryOf(published).containsKey(
        SeparatorResources.current.text(
          SeparatorKeys.oauthAuthorizationStateField,
        ),
      ),
      isFalse,
    );
    expect('$published', isNot(contains(state)));
    expect('${statuses.first}', isNot(contains(state)));
    final query = _queryOf(browser.launched!);
    expect(
      query[SeparatorResources.current.text(
        SeparatorKeys.oauthAuthorizationStateField,
      )],
      state,
    );
    expect(tokenHttp.bodies.single, contains(code));
    expect(tokenHttp.bodies.single, isNot(contains(accessToken)));
    final key = SeparatorResources.current.template(
      SeparatorKeys.oauthConfiguredTokenKeyTemplate,
      <String, Object>{
        SeparatorResources.current.text(
          SeparatorKeys.oauthTemplateIssuerPlaceholder,
        ): issuer.host,
      },
    );
    expect(store.entries[key], contains(accessToken));
    expect(binding.closed, isTrue);
    expect('$status', isNot(contains(accessToken)));
    expect('$status', isNot(contains(code)));
  });

  test('a redirect with another state is rejected before redemption', () async {
    final otherState = _randomValue();
    final resources = SeparatorResources.current;
    binding = _FakeRedirect(
      redirectUri,
      OAuthRedirect.received(
        redirectUri.replace(
          queryParameters: <String, String>{
            resources.text(SeparatorKeys.oauthAuthorizationStateField):
                otherState,
            resources.text(SeparatorKeys.oauthTokenCodeField): code,
          },
        ),
      ),
    );
    listener = _FakeRedirectListener(binding);

    final status = await makeSession().start();

    expect(status.stage, OAuthFrontendStage.failed);
    expect(
      status.failureCode,
      resources.text(SeparatorKeys.oauthFrontendErrorStateMismatch),
    );
    expect(tokenHttp.bodies, isEmpty);
    expect(store.entries, isEmpty);
  });

  test('a redirect outside the session listener is rejected', () async {
    final resources = SeparatorResources.current;
    binding = _FakeRedirect(
      redirectUri,
      OAuthRedirect.received(
        Uri.https(
          resources.text(SeparatorKeys.oauthAlternateDomain),
          resources.text(SeparatorKeys.oauthAuthorizationFixturePath),
          <String, String>{
            resources.text(SeparatorKeys.oauthAuthorizationStateField): state,
            resources.text(SeparatorKeys.oauthTokenCodeField): code,
          },
        ),
      ),
    );
    listener = _FakeRedirectListener(binding);

    final status = await makeSession().start();

    expect(status.stage, OAuthFrontendStage.failed);
    expect(
      status.failureCode,
      resources.text(SeparatorKeys.oauthFrontendErrorUnsafeRedirect),
    );
    expect(tokenHttp.bodies, isEmpty);
  });

  test('a cancelled authorization stores nothing', () async {
    binding = _FakeRedirect(redirectUri, const OAuthRedirect.cancelled());
    listener = _FakeRedirectListener(binding);

    final status = await makeSession().start();

    expect(status.stage, OAuthFrontendStage.cancelled);
    expect(tokenHttp.bodies, isEmpty);
    expect(store.entries, isEmpty);
  });

  test('a keychain failure becomes a status without secret material', () async {
    final resources = SeparatorResources.current;
    store.failingKey = SeparatorResources.current.template(
      SeparatorKeys.oauthConfiguredTokenKeyTemplate,
      <String, Object>{
        resources.text(SeparatorKeys.oauthTemplateIssuerPlaceholder):
            issuer.host,
      },
    );

    final status = await makeSession().start();

    expect(status.stage, OAuthFrontendStage.failed);
    expect(
      status.failureCode,
      resources.text(SeparatorKeys.oauthErrorCodeVaultStorageFailed),
    );
    expect(store.entries, isEmpty);
    expect('$status', isNot(contains(accessToken)));
  });

  test('a browser failure becomes a deterministic status', () async {
    final resources = SeparatorResources.current;
    browser.failure = StateError('browser unavailable');

    final status = await makeSession().start();

    expect(status.stage, OAuthFrontendStage.failed);
    expect(
      status.failureCode,
      resources.text(SeparatorKeys.oauthFrontendErrorBrowserFailed),
    );
    expect(tokenHttp.bodies, isEmpty);
  });
}
