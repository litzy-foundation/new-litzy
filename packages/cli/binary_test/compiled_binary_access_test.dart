/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cli/cli.dart';
import 'package:core/core.dart';
import 'package:engine/engine.dart';
import 'package:security/security.dart';
import 'package:test/test.dart';

import '../../engine/test/imap_fixture.dart';
import '../../security/test/oauth_loopback_fixture.dart';
import 'cli_binary_support.dart';

String _option(String name) =>
    '${SeparatorResources.current.text(SeparatorKeys.cliOptionPrefix)}$name';

String _autoconfig(int imapPort) {
  final resources = SeparatorResources.current;
  final smtpPort = resources.integer(
    SeparatorKeys.networkSmtpSubmissionDefaultPort,
  );
  return '''
<?xml version="1.0"?>
<clientConfig version="1.1">
  <emailProvider id="loopback.invalid">
    <incomingServer type="imap">
      <hostname>127.0.0.1</hostname>
      <port>$imapPort</port>
      <socketType>starttls</socketType>
      <authentication>password-cleartext</authentication>
    </incomingServer>
    <outgoingServer type="smtp">
      <hostname>127.0.0.1</hostname>
      <port>$smtpPort</port>
      <socketType>ssl</socketType>
      <authentication>password-cleartext</authentication>
    </outgoingServer>
  </emailProvider>
</clientConfig>
''';
}

String _fixturePolicy({required int httpPort, required int imapPort}) {
  final resources = SeparatorResources.current;
  final httpTimeout = resources.integer(
    SeparatorKeys.fixtureHttpTimeoutMilliseconds,
  );
  final maxDocumentBytes = resources.integer(
    SeparatorKeys.fixtureMaxDocumentBytes,
  );
  final redirectBudget = resources.integer(SeparatorKeys.fixtureRedirectBudget);
  final dnsTimeout = resources.integer(
    SeparatorKeys.fixtureDnsTimeoutMilliseconds,
  );
  final imapPlainPort = resources.integer(SeparatorKeys.networkImapDefaultPort);
  final imapsPort = resources.integer(SeparatorKeys.networkImapsDefaultPort);
  final smtpPort = resources.integer(
    SeparatorKeys.networkSmtpSubmissionDefaultPort,
  );
  final smtpStarttlsPort = resources.integer(
    SeparatorKeys.networkSmtpSubmissionStarttlsPort,
  );
  final listId = resources.text(SeparatorKeys.fixtureDefaultListId);
  return '''
version: 1
http_timeout_ms: $httpTimeout
max_document_bytes: $maxDocumentBytes
redirect_budget: $redirectBudget
dns_timeout_ms: $dnsTimeout
allowed_imap_ports: [$imapPlainPort, $imapsPort, $imapPort]
allowed_smtp_ports: [$smtpPort, $smtpStarttlsPort, $imapPort]
allow_loopback_plaintext_fixtures: true
default_list_id: $listId
loopback_fixture_http_port: $httpPort
''';
}

void main() {
  test('the compiled CLI binary connects an account from an address', () async {
    final root = CliBinarySupport.findRoot();
    final directory = Directory.systemTemp.createTempSync('litzy-cli-access');
    addTearDown(() => directory.deleteSync(recursive: true));
    final executable = await CliBinarySupport.compile(root, directory);
    final password =
        'probe${DateTime.now().microsecondsSinceEpoch}'
        '${Random.secure().nextInt(1 << 30)}';
    final fixture = ImapFixture(messages: const [], expectedPassword: password);
    await fixture.start();
    addTearDown(fixture.close);
    final http = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    http.listen((request) {
      request.response.headers.contentType = ContentType(
        'application',
        'xml',
        charset: 'utf-8',
      );
      request.response.write(_autoconfig(fixture.port));
      unawaited(request.response.close());
    });
    addTearDown(http.close);
    final policy = File('${directory.path}${Platform.pathSeparator}policy.yaml')
      ..writeAsStringSync(
        _fixturePolicy(httpPort: http.port, imapPort: fixture.port),
      );
    final environment = Map<String, String>.from(Platform.environment);
    environment[AccessPolicyEnvironmentKeys.policyPath] = policy.path;
    final database = '${directory.path}${Platform.pathSeparator}litzy.db';
    final keychain = LibsecretStore();
    const key = 'password.127.0.0.1.user@127.0.0.1';
    addTearDown(() => keychain.remove(key));

    final discovered = await CliBinarySupport.run(executable, root, [
      CliKeys.discover,
      'user@127.0.0.1',
    ], environment: environment);
    expect(discovered.exitCode, 0, reason: discovered.stderr as String);
    final account = CliBinarySupport.jsonObject(discovered.stdout);
    expect(account['email'], 'user@127.0.0.1');
    expect((account['imap']! as Map<String, Object?>)['port'], fixture.port);

    Future<({int code, String output, String error})> connect(
      String secret,
    ) async {
      final process = await Process.start(
        executable.path,
        [
          _option(CliKeys.database),
          database,
          CliKeys.connect,
          'user@127.0.0.1',
        ],
        workingDirectory: root.path,
        environment: environment,
      );
      final outputBuffer = StringBuffer();
      final errorBuffer = StringBuffer();
      process.stdout.transform(utf8.decoder).listen(outputBuffer.write);
      process.stderr.transform(utf8.decoder).listen(errorBuffer.write);
      process.stdin.writeln(secret);
      await process.stdin.close();
      final code = await process.exitCode;
      return (
        code: code,
        output: outputBuffer.toString(),
        error: errorBuffer.toString(),
      );
    }

    final successful = await connect(password);
    expect(successful.code, 0, reason: successful.error);
    final connected = CliBinarySupport.jsonObject(successful.output);
    expect(connected['email'], 'user@127.0.0.1');
    expect(await keychain.get(key), password);
    expect(fixture.rejectedLogins, 0);
    final separators = SeparatorResources.current;
    expect(
      fixture.actions,
      contains(separators.text(SeparatorKeys.imapCommandLoginVerb)),
    );
    expect(
      fixture.actions.join(separators.text(SeparatorKeys.imapCommandSeparator)),
      isNot(contains(password)),
    );
    expect(successful.error, isNot(contains(password)));

    final accounts = await CliBinarySupport.run(executable, root, [
      _option(CliKeys.database),
      database,
      CliKeys.accounts,
    ], environment: environment);
    expect(accounts.exitCode, 0, reason: accounts.stderr as String);
    final stored =
        CliBinarySupport.jsonList(accounts.stdout, CliKeys.accounts).single
            as Map<String, Object?>;
    expect(stored['email'], 'user@127.0.0.1');
    expect(stored['imapPort'], fixture.port);
    expect(
      stored['listId'],
      SeparatorResources.current.text(SeparatorKeys.fixtureDefaultListId),
    );

    final rejectedPassword = '$password-rejected';
    final rejected = await connect(rejectedPassword);
    expect(rejected.code, 1);
    expect(rejected.error, contains('authentication_failed'));
    expect(await keychain.get(key), isNull);
    expect(fixture.rejectedLogins, 1);
    expect(rejected.error, isNot(contains(rejectedPassword)));
  });

  test('the compiled CLI binary completes a loopback OAuth session', () async {
    final root = CliBinarySupport.findRoot();
    final directory = Directory.systemTemp.createTempSync(
      'litzy-cli-oauth-access',
    );
    addTearDown(() => directory.deleteSync(recursive: true));
    final executable = await CliBinarySupport.compile(root, directory);
    final fixture = await OAuthLoopbackFixture.start();
    addTearDown(fixture.close);
    final policy = File('${directory.path}${Platform.pathSeparator}policy.yaml')
      ..writeAsStringSync(
        _fixturePolicy(httpPort: fixture.port, imapPort: fixture.port),
      );
    final resources = SeparatorResources.current;
    final tokenKey = resources.template(
      SeparatorKeys.oauthConfiguredTokenKeyTemplate,
      <String, Object>{
        resources.text(SeparatorKeys.oauthTemplateIssuerPlaceholder):
            fixture.host,
      },
    );
    final keychain = LibsecretStore();
    addTearDown(() => keychain.remove(tokenKey));
    final environment = Map<String, String>.from(Platform.environment);
    environment[AccessPolicyEnvironmentKeys.policyPath] = policy.path;
    environment[OAuthEnvironmentKeys.acceptanceBrowser] = resources.text(
      SeparatorKeys.oauthFrontendAcceptanceBrowserLoopback,
    );
    final database = '${directory.path}${Platform.pathSeparator}litzy.db';

    final result = await CliBinarySupport.run(executable, root, [
      '--database',
      database,
      CliKeys.connect,
      fixture.email,
    ], environment: environment);

    expect(
      result.exitCode,
      0,
      reason: 'stdout: ${result.stdout}\nstderr: ${result.stderr}',
    );
    final status = CliBinarySupport.jsonObject(result.stdout);
    expect(
      status[resources.text(SeparatorKeys.oauthFrontendOutputStage)],
      resources.text(SeparatorKeys.oauthFrontendStageStored),
    );
    expect(
      status.containsKey(
        resources.text(SeparatorKeys.oauthFrontendOutputFailure),
      ),
      isFalse,
    );
    expect(result.stdout, isNot(contains(fixture.token)));
    expect(result.stderr, isNot(contains(fixture.token)));
    final stored = await keychain.get(tokenKey);
    expect(stored, isNotNull);
    expect(stored, contains(fixture.token));
  });
}
