/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Verifies that the CLI keeps password access first and starts OAuth only
/// when discovery advertises bearer authentication, as required by R13 and R55.
library;

import 'dart:async';
import 'dart:convert';

import 'package:cli/cli.dart';
import 'package:core/core.dart';
import 'package:l10n/l10n.dart';
import 'package:protocol/protocol.dart';
import 'package:security/security.dart';
import 'package:test/test.dart';

import 'cli_test_helpers.dart';

final class _MemoryStore implements SecretStore {
  final Map<String, String> entries = <String, String>{};

  @override
  Future<void> put(String key, String secret) async => entries[key] = secret;

  @override
  Future<String?> get(String key) async => entries[key];

  @override
  Future<void> remove(String key) async => entries.remove(key);
}

final class _FakeEngine implements LmlpEngine {
  _FakeEngine(this.account);

  final DiscoveredAccount account;
  final List<LmlpRequest> requests = <LmlpRequest>[];

  @override
  Future<LmlpResponse> send(LmlpRequest request) async {
    requests.add(request);
    return switch (request) {
      OpenProfileRequest() => const AckResponse('open'),
      DiscoverAccountRequest() => DiscoverAccountResponse('discover', account),
      ConnectAccountRequest() => ConnectAccountResponse(
        'connect',
        'account',
        account.emailAddress,
        AccountAuthentication.password,
      ),
      _ => throw StateError('unexpected request $request'),
    };
  }

  @override
  Stream<LmlpEvent> get events => const Stream<LmlpEvent>.empty();

  @override
  Future<void> close() async {}
}

final class _NoPasswordReader implements PasswordReader {
  bool called = false;

  @override
  Future<String> read(String prompt) async {
    called = true;
    throw StateError('a password should not be requested');
  }
}

final class _FixedPasswordReader implements PasswordReader {
  @override
  Future<String> read(String prompt) async => 'probe-password';
}

final class _FakeOAuthStarter implements OAuthFrontendStarter {
  _FakeOAuthStarter(this.status);

  final OAuthFrontendStatus status;
  OAuthConfiguration? configuration;

  @override
  Future<OAuthFrontendStatus> start(OAuthConfiguration value) async {
    configuration = value;
    return status;
  }
}

DiscoveredAccount _account({OAuthConfiguration? oauth}) => DiscoveredAccount(
  emailAddress: 'user@example.com',
  imap: const AccountEndpoint(
    host: '127.0.0.1',
    port: 993,
    transport: AccountTransport.imap,
    security: AccountSecurity.implicitTls,
    authentication: AccountAuthentication.password,
    source: AccountEndpointSource.autoconfigWellKnown,
    verified: true,
  ),
  smtp: const AccountEndpoint(
    host: '127.0.0.1',
    port: 465,
    transport: AccountTransport.smtp,
    security: AccountSecurity.implicitTls,
    authentication: AccountAuthentication.password,
    source: AccountEndpointSource.autoconfigWellKnown,
    verified: true,
  ),
  oauth: oauth,
);

OAuthConfiguration _configuration() {
  final resources = SeparatorResources.current;
  final issuer = Uri.https(resources.text(SeparatorKeys.oauthFixtureDomain));
  return OAuthConfiguration(
    issuer: issuer,
    authorizationEndpoint: issuer.replace(
      path: resources.text(SeparatorKeys.oauthAuthorizationFixturePath),
    ),
    tokenEndpoint: issuer.replace(
      path: resources.text(SeparatorKeys.oauthTokenFixturePath),
    ),
    registrationEndpoint: issuer.replace(
      path: resources.text(SeparatorKeys.oauthRegistrationFixturePath),
    ),
    scopes: <String>[resources.text(SeparatorKeys.oauthFixtureScope)],
    supportsPkce: true,
  );
}

ParsedCliCommand _connect() => const ParsedCliCommand(
  databasePath: 'profile.db',
  command: ConnectCommand('user@example.com'),
);

void main() {
  final messages = AppMessages(
    FluentCatalog.parse(cliResourceText('data/l10n/en.ftl')),
  );

  test(
    'bearer metadata starts the OAuth flow without reading a password',
    () async {
      final resources = SeparatorResources.current;
      final configuration = _configuration();
      final engine = _FakeEngine(_account(oauth: configuration));
      final store = _MemoryStore();
      final reader = _NoPasswordReader();
      final starter = _FakeOAuthStarter(
        OAuthFrontendStatus(
          stage: OAuthFrontendStage.stored,
          code: resources.text(SeparatorKeys.oauthFrontendStageStored),
        ),
      );

      final result = await runCommand(
        _connect(),
        secretStore: store,
        passwordReader: reader,
        messages: messages,
        engine: engine,
        oauthStarter: starter,
      );

      expect(result.exitCode, 0);
      expect(starter.configuration, configuration);
      expect(reader.called, isFalse);
      expect(
        jsonDecode(result.output) as Map<String, Object?>,
        <String, Object?>{
          resources.text(SeparatorKeys.oauthFrontendOutputStage): resources
              .text(SeparatorKeys.oauthFrontendStageStored),
        },
      );
      expect(store.entries, isEmpty);
      expect(result.output, isNot(contains('access-token')));
    },
  );

  test(
    'password access remains unchanged when no bearer metadata is present',
    () async {
      final engine = _FakeEngine(_account());
      final store = _MemoryStore();

      final result = await runCommand(
        _connect(),
        secretStore: store,
        passwordReader: _FixedPasswordReader(),
        messages: messages,
        engine: engine,
      );

      expect(result.exitCode, 0);
      expect(store.entries.values, contains('probe-password'));
      expect(result.output, contains('account'));
      expect(engine.requests.whereType<ConnectAccountRequest>(), hasLength(1));
    },
  );
}
