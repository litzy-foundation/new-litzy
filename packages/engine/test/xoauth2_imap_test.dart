/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:core/core.dart';
import 'package:engine/engine.dart';
import 'package:protocol/protocol.dart';
import 'package:test/test.dart';

import 'imap_fixture.dart';

const String _username = 'user@example.invalid';

String _runtimeToken() => DateTime.now().microsecondsSinceEpoch.toString();

AccountEndpoint _endpoint(int port, AccountAuthentication authentication) =>
    AccountEndpoint(
      host: '127.0.0.1',
      port: port,
      transport: AccountTransport.imap,
      security: AccountSecurity.implicitTls,
      authentication: authentication,
      source: AccountEndpointSource.autoconfigWellKnown,
      verified: true,
    );

void main() {
  test('an OAuth bearer credential authenticates with XOAUTH2', () async {
    final resources = SeparatorResources.current;
    final token = _runtimeToken();
    final fixture = ImapFixture(
      messages: const [],
      capabilities: [resources.text(SeparatorKeys.imapCapabilityXoauth2)],
      expectedUsername: _username,
      expectedBearerToken: token,
    );
    await fixture.start();
    addTearDown(fixture.close);
    final client = ImapClient(
      host: '127.0.0.1',
      port: fixture.port,
      username: _username,
      credential: AccountCredential.oauthBearer(token),
      security: ImapTransportSecurity.loopbackPlain,
    );

    await client.connect();
    await client.close();

    expect(fixture.xoauth2Attempts, 1);
    expect(fixture.rejectedXoauth2, 0);
    expect(
      fixture.actions,
      contains(resources.text(SeparatorKeys.imapCommandAuthenticateXoauth2)),
    );
    expect(
      fixture.actions,
      isNot(contains(resources.text(SeparatorKeys.imapCommandLoginVerb))),
    );
  });

  test('a password credential keeps RFC LOGIN as the default', () async {
    final resources = SeparatorResources.current;
    final fixture = ImapFixture(messages: const []);
    await fixture.start();
    addTearDown(fixture.close);
    final client = ImapClient(
      host: '127.0.0.1',
      port: fixture.port,
      username: _username,
      credential: AccountCredential.password(_runtimeToken()),
      security: ImapTransportSecurity.loopbackPlain,
    );

    await client.connect();
    await client.close();

    expect(fixture.xoauth2Attempts, 0);
    final loginVerb = resources.text(SeparatorKeys.imapCommandLoginVerb);
    expect(
      fixture.actions.any((action) => action.startsWith(loginVerb)),
      isTrue,
    );
    expect(
      fixture.actions.any(
        (action) => action.startsWith(
          resources.text(SeparatorKeys.imapCommandAuthenticateXoauth2),
        ),
      ),
      isFalse,
    );
  });

  test(
    'the login verifier accepts bearer only from a declaring endpoint',
    () async {
      final resources = SeparatorResources.current;
      final token = _runtimeToken();
      final fixture = ImapFixture(
        messages: const [],
        capabilities: [resources.text(SeparatorKeys.imapCapabilityXoauth2)],
        expectedUsername: _username,
        expectedBearerToken: token,
      );
      await fixture.start();
      addTearDown(fixture.close);
      final verifier = const ImapLoginVerifier(
        allowLoopbackPlaintextFixtures: true,
      );

      await verifier.verify(
        endpoint: _endpoint(fixture.port, AccountAuthentication.oauthBearer),
        username: _username,
        credential: AccountCredential.oauthBearer(token),
      );

      expect(fixture.xoauth2Attempts, 1);
      expect(fixture.rejectedXoauth2, 0);
    },
  );

  test('a bearer credential is refused without a declaring endpoint', () async {
    final resources = SeparatorResources.current;
    final fixture = ImapFixture(messages: const []);
    await fixture.start();
    addTearDown(fixture.close);
    final verifier = const ImapLoginVerifier(
      allowLoopbackPlaintextFixtures: true,
    );

    await expectLater(
      verifier.verify(
        endpoint: _endpoint(fixture.port, AccountAuthentication.password),
        username: _username,
        credential: AccountCredential.oauthBearer(_runtimeToken()),
      ),
      throwsA(
        isA<SetupException>().having(
          (error) => error.code,
          'code',
          resources.text(SeparatorKeys.oauthErrorXoauth2NotDeclared),
        ),
      ),
    );
    expect(fixture.xoauth2Attempts, 0);
    expect(fixture.actions, isEmpty);
  });

  test('an unsafe bearer credential fails before any socket write', () async {
    final resources = SeparatorResources.current;
    final fixture = ImapFixture(messages: const []);
    await fixture.start();
    addTearDown(fixture.close);
    final client = ImapClient(
      host: '127.0.0.1',
      port: fixture.port,
      username: _username,
      credential: AccountCredential.oauthBearer(
        'unsafe${TextTokens.lineFeed}value',
      ),
      security: ImapTransportSecurity.loopbackPlain,
    );

    await expectLater(
      client.connect(),
      throwsA(
        isA<ImapException>().having(
          (error) => error.code,
          'code',
          resources.text(SeparatorKeys.imapErrorUnsafeCredential),
        ),
      ),
    );
    expect(fixture.actions, isEmpty);
  });
}
