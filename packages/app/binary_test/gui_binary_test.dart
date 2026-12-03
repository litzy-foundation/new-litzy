/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app/app.dart';
import 'package:core/core.dart';
import 'package:engine/engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:security/security.dart';

import '../../security/test/oauth_loopback_fixture.dart';
import 'binary_test_environment.dart';

String _keyValue(String key, Object value) {
  final separator = SeparatorResources.current.text(
    SeparatorKeys.formatKeyValueSeparator,
  );
  return '$key$separator$value';
}

Directory _litzyRoot() {
  var directory = Directory.current;
  while (true) {
    final manifest = File(
      '${directory.path}${Platform.pathSeparator}pubspec.yaml',
    );
    if (manifest.existsSync() &&
        manifest.readAsStringSync().contains('- packages/app')) {
      return directory;
    }
    final parent = directory.parent;
    if (parent.path == directory.path) {
      throw StateError('the Litzy root was not found');
    }
    directory = parent;
  }
}

String _fixture(Directory root, String name) => File(
  '${root.path}${Platform.pathSeparator}data${Platform.pathSeparator}'
  'fixtures${Platform.pathSeparator}$name',
).readAsStringSync();

({String channelId, int topicCount}) _seedProfile(
  Directory directory,
  Directory root,
) {
  final catalogue = File(
    '${root.path}${Platform.pathSeparator}data${Platform.pathSeparator}'
    'fixtures${Platform.pathSeparator}catalog.yaml',
  ).path;
  final source = CatalogLoader.load(catalogue)
      .singleWhere((candidate) => candidate.id == 'git');
  final channel = ChannelMapper.fromSource(source);
  final databasePath = '${directory.path}${Platform.pathSeparator}litzy.db';
  final database = LocalDatabase.open(databasePath);
  ListMessageIngestor(
    database: database,
    blobs: LocalBlobStore(
      Directory('${directory.path}${Platform.pathSeparator}blobs'),
    ),
  ).ingest(
    channel,
    LocalMailParser.parseMbox(_fixture(root, 'git_public_inbox_thread.mbox')),
  );
  final topicCount = database.threadSummaries().length;
  database.close();
  return (channelId: channel.id, topicCount: topicCount);
}

void _createEmptyProfile(Directory directory) {
  final database = LocalDatabase.open(
    '${directory.path}${Platform.pathSeparator}litzy.db',
  );
  database.close();
}

String _oauthFixturePolicy(int port) =>
    '''
version: 1
http_timeout_ms: 5000
max_document_bytes: 262144
redirect_budget: 2
dns_timeout_ms: 3000
allowed_imap_ports: [143, 993, $port]
allowed_smtp_ports: [465, 587, $port]
allow_loopback_plaintext_fixtures: true
default_list_id: git
loopback_fixture_http_port: $port
''';

Future<Process> _launchBinary(
  Directory root,
  Directory directory, [
  Map<String, String> extraEnvironment = const <String, String>{},
]) async {
  final injected = Platform.environment[BinaryTestEnvironment.guiBinaryPath];
  final binary = injected == null
      ? File(
          '${root.path}${Platform.pathSeparator}packages${Platform.pathSeparator}'
          'app${Platform.pathSeparator}build${Platform.pathSeparator}'
          'linux${Platform.pathSeparator}x64${Platform.pathSeparator}debug'
          '${Platform.pathSeparator}bundle${Platform.pathSeparator}litzy_gui',
        )
      : File(injected);
  if (!binary.existsSync()) {
    fail('build the GUI binary before running binary acceptance');
  }
  final environment = Map<String, String>.from(Platform.environment);
  environment[AppEnvironmentKeys.profilePath] =
      '${directory.path}${Platform.pathSeparator}litzy.db';
  environment[AppEnvironmentKeys.acceptance] = AppEnvironmentKeys.enabled;
  environment.addAll(extraEnvironment);
  return Process.start(
    binary.path,
    const <String>[],
    workingDirectory: root.path,
    environment: environment,
  );
}

Future<void> _stopProcess(Process process) async {
  process.kill();
  try {
    await process.exitCode.timeout(const Duration(seconds: 10));
  } on TimeoutException {
    return;
  }
}

Future<void> _deleteDirectory(Directory directory) async {
  const delays = <Duration>[
    Duration.zero,
    Duration(milliseconds: 100),
    Duration(milliseconds: 250),
    Duration(milliseconds: 500),
  ];
  for (final delay in delays) {
    try {
      directory.deleteSync(recursive: true);
      return;
    } on PathAccessException {
      await Future<void>.delayed(delay);
    }
  }
  directory.deleteSync(recursive: true);
}

void main() {
  test('the compiled GUI binary loads a real Git profile', () async {
    final root = _litzyRoot();
    final directory = Directory.systemTemp.createTempSync('litzy-gui-binary');
    addTearDown(() => _deleteDirectory(directory));
    final profile = _seedProfile(directory, root);
    final process = await _launchBinary(root, directory);
    final lines = <String>[];
    final reported = Completer<void>();
    final stderr = StringBuffer();
    process.stderr.transform(utf8.decoder).listen(stderr.write);
    final subscription = process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((line) {
          lines.add(line);
          if (!reported.isCompleted &&
              line.startsWith(_keyValue(AppRequestKeys.topics, ''))) {
            reported.complete();
          }
        });
    try {
      await reported.future.timeout(
        const Duration(seconds: 30),
        onTimeout: () =>
            fail('the GUI binary did not report a loaded profile: $stderr'),
      );
      expect(lines, contains(AppRequestKeys.ready));
      expect(
        lines,
        contains(_keyValue(AppRequestKeys.channel, profile.channelId)),
      );
      expect(
        lines,
        contains(_keyValue(AppRequestKeys.topics, profile.topicCount)),
      );
    } finally {
      await subscription.cancel();
      process.kill();
    }
  });

  test(
    'the compiled GUI binary opens account setup without an account',
    () async {
      final root = _litzyRoot();
      final directory = Directory.systemTemp.createTempSync('litzy-gui-setup');
      addTearDown(() => _deleteDirectory(directory));
      _createEmptyProfile(directory);
      final process = await _launchBinary(root, directory);
      final lines = <String>[];
      final reported = Completer<void>();
      final stderr = StringBuffer();
      process.stderr.transform(utf8.decoder).listen(stderr.write);
      final subscription = process.stdout
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen((line) {
            lines.add(line);
            if (!reported.isCompleted &&
                lines.contains(AppRequestKeys.ready) &&
                lines.contains(AppRequestKeys.setupRequired)) {
              reported.complete();
            }
          });
      try {
        await reported.future.timeout(
          const Duration(seconds: 30),
          onTimeout: () => fail('the GUI binary did not open setup: $stderr'),
        );
        expect(lines, contains(AppRequestKeys.ready));
        expect(lines, contains(AppRequestKeys.setupRequired));
        expect(
          lines.where(
            (line) => line.startsWith(_keyValue(AppRequestKeys.failure, '')),
          ),
          isEmpty,
        );
      } finally {
        await subscription.cancel();
        await _stopProcess(process);
      }
    },
  );

  test('the compiled GUI binary runs declarative transfer rules', () async {
    final root = _litzyRoot();
    final directory = Directory.systemTemp.createTempSync('litzy-gui-transfer');
    addTearDown(() => _deleteDirectory(directory));
    _createEmptyProfile(directory);
    final incoming = Directory(
      '${directory.path}${Platform.pathSeparator}incoming',
    )..createSync();
    Directory('${directory.path}${Platform.pathSeparator}exported')
        .createSync();
    File('${incoming.path}${Platform.pathSeparator}watched.mbox')
        .writeAsStringSync(
          'From author@example.invalid Mon Nov 28 00:00:00 2026 +0000\n'
          'Message-ID: <watch1@example.invalid>\n'
          'List-Id: <git@vger.kernel.org>\n'
          'Subject: watched thread\n'
          'From: Author <author@example.invalid>\n'
          '\n'
          'first watched body\n'
          '\n'
          'From author@example.invalid Mon Nov 28 00:01:00 2026 +0000\n'
          'Message-ID: <watch2@example.invalid>\n'
          'List-Id: <git@vger.kernel.org>\n'
          'In-Reply-To: <watch1@example.invalid>\n'
          'Subject: Re: watched thread\n'
          'From: Author <author@example.invalid>\n'
          '\n'
          'second watched body\n',
        );

    final process = await _launchBinary(root, directory, <String, String>{
      AppEnvironmentKeys.transferTrigger: AppEnvironmentKeys.transferFolder,
    });
    final lines = <String>[];
    final reported = Completer<void>();
    final stderr = StringBuffer();
    process.stderr.transform(utf8.decoder).listen(stderr.write);
    final subscription = process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((line) {
          lines.add(line);
          if (!reported.isCompleted &&
              line.startsWith(_keyValue(AppRequestKeys.transferExported, ''))) {
            reported.complete();
          }
        });
    try {
      await reported.future.timeout(
        const Duration(seconds: 30),
        onTimeout: () => fail('the GUI binary did not run a transfer: $stderr'),
      );
      expect(lines, contains(_keyValue(AppRequestKeys.transferImported, 2)));
      expect(lines, contains(_keyValue(AppRequestKeys.transferExported, 2)));
      final exported = File(
        '${directory.path}${Platform.pathSeparator}exported'
        '${Platform.pathSeparator}local-mbox-1.mbox',
      );
      expect(exported.existsSync(), isTrue);
      expect(
        exported.readAsStringSync(),
        contains('Message-ID: <watch1@example.invalid>'),
      );
    } finally {
      await subscription.cancel();
      await _stopProcess(process);
    }
  });

  test('the compiled GUI binary reports the empty settings baseline', () async {
    final root = _litzyRoot();
    final directory = Directory.systemTemp.createTempSync('litzy-gui-settings');
    addTearDown(() => _deleteDirectory(directory));
    _createEmptyProfile(directory);
    final process = await _launchBinary(root, directory, <String, String>{
      AppEnvironmentKeys.settings: AppEnvironmentKeys.enabled,
    });
    final lines = <String>[];
    final reported = Completer<void>();
    final stderr = StringBuffer();
    process.stderr.transform(utf8.decoder).listen(stderr.write);
    final subscription = process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((line) {
          lines.add(line);
          if (!reported.isCompleted &&
              line.startsWith(_keyValue(AppRequestKeys.settingsSync, ''))) {
            reported.complete();
          }
        });
    try {
      await reported.future.timeout(
        const Duration(seconds: 30),
        onTimeout: () =>
            fail('the GUI binary did not report settings: $stderr'),
      );
      expect(lines, contains(AppRequestKeys.settings));
      expect(
        lines.any(
          (line) =>
              line.startsWith(_keyValue(AppRequestKeys.settingsStyle, '')),
        ),
        isTrue,
      );
      expect(lines, contains(_keyValue(AppRequestKeys.settingsAccounts, 0)));
      expect(lines, contains(_keyValue(AppRequestKeys.settingsLists, 0)));
      expect(lines, contains(_keyValue(AppRequestKeys.settingsChannels, 0)));
      expect(
        lines,
        contains(_keyValue(AppRequestKeys.settingsSync, SyncStage.idle.name)),
      );
    } finally {
      await subscription.cancel();
      await _stopProcess(process);
    }
  });

  test('the compiled GUI binary completes a loopback OAuth session', () async {
    final root = _litzyRoot();
    final directory = Directory.systemTemp.createTempSync('litzy-gui-oauth');
    addTearDown(() => _deleteDirectory(directory));
    _createEmptyProfile(directory);
    final fixture = await OAuthLoopbackFixture.start();
    addTearDown(fixture.close);
    final resources = SeparatorResources.current;
    final policy = File('${directory.path}${Platform.pathSeparator}policy.yaml')
      ..writeAsStringSync(_oauthFixturePolicy(fixture.port));
    final process = await _launchBinary(root, directory, <String, String>{
      AccessPolicyEnvironmentKeys.policyPath: policy.path,
      OAuthEnvironmentKeys.acceptanceBrowser: resources.text(
        SeparatorKeys.oauthFrontendAcceptanceBrowserLoopback,
      ),
      AppEnvironmentKeys.oauthEmail: fixture.email,
    });
    final lines = <String>[];
    final reported = Completer<void>();
    final failed = Completer<void>();
    final stderr = StringBuffer();
    final stagePrefix = _keyValue(AppRequestKeys.oauthStage, '');
    final failurePrefix = _keyValue(AppRequestKeys.oauthFailure, '');
    final expectedStage = _keyValue(
      AppRequestKeys.oauthStage,
      resources.text(SeparatorKeys.oauthFrontendStageStored),
    );
    process.stderr.transform(utf8.decoder).listen(stderr.write);
    final subscription = process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((line) {
          lines.add(line);
          if (!reported.isCompleted && line == expectedStage) {
            reported.complete();
          }
          if (!failed.isCompleted && line.startsWith(failurePrefix)) {
            failed.complete();
          }
        });
    try {
      final completed = await Future.any<bool?>(<Future<bool?>>[
        reported.future.then((_) => true),
        failed.future.then((_) => false),
      ]).timeout(const Duration(seconds: 30), onTimeout: () => null);
      if (completed != true) {
        final status = lines
            .where(
              (line) =>
                  line.startsWith(stagePrefix) ||
                  line.startsWith(failurePrefix),
            )
            .join('\n');
        fail(
          'the GUI binary did not complete OAuth: $status ${stderr.toString()}',
        );
      }
      expect(
        lines,
        contains(
          _keyValue(
            AppRequestKeys.oauthStage,
            resources.text(SeparatorKeys.oauthFrontendStageRegistering),
          ),
        ),
      );
      expect(
        lines,
        contains(
          _keyValue(
            AppRequestKeys.oauthStage,
            resources.text(SeparatorKeys.oauthFrontendStageAwaitingBrowser),
          ),
        ),
      );
      expect(
        lines.where(
          (line) => line.startsWith(_keyValue(AppRequestKeys.oauthFailure, '')),
        ),
        isEmpty,
      );
      expect(lines.join(), isNot(contains(fixture.token)));
      expect(stderr.toString(), isNot(contains(fixture.token)));
    } finally {
      await subscription.cancel();
      await _stopProcess(process);
    }
  });

  test('the compiled GUI binary reports the governed plugin surface', () async {
    final root = _litzyRoot();
    final directory = Directory.systemTemp.createTempSync('litzy-gui-plugins');
    addTearDown(() => _deleteDirectory(directory));
    _createEmptyProfile(directory);
    final process = await _launchBinary(root, directory, <String, String>{
      AppEnvironmentKeys.plugins: AppEnvironmentKeys.enabled,
    });
    final lines = <String>[];
    final reported = Completer<void>();
    final stderr = StringBuffer();
    process.stderr.transform(utf8.decoder).listen(stderr.write);
    final subscription = process.stdout
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((line) {
          lines.add(line);
          if (!reported.isCompleted &&
              line.startsWith(
                _keyValue(AppRequestKeys.pluginDeclarationCount, ''),
              )) {
            reported.complete();
          }
        });
    try {
      await reported.future.timeout(
        const Duration(seconds: 30),
        onTimeout: () =>
            fail('the GUI binary did not report plugin governance: $stderr'),
      );
      expect(lines, contains(AppRequestKeys.pluginGovernance));
      expect(
        lines,
        contains(_keyValue(AppRequestKeys.pluginDeclarationCount, 3)),
      );
      expect(
        lines,
        contains(_keyValue(AppRequestKeys.pluginDeclaration, 'subject-filter')),
      );
      expect(
        lines,
        contains(
          _keyValue(AppRequestKeys.pluginDeclaration, 'local-feed-source'),
        ),
      );
      expect(
        lines,
        contains(
          _keyValue(AppRequestKeys.pluginCapability, 'summarize-locally'),
        ),
      );
      expect(
        lines.where(
          (line) => line.startsWith(_keyValue(AppRequestKeys.failure, '')),
        ),
        isEmpty,
      );
    } finally {
      await subscription.cancel();
      await _stopProcess(process);
    }
  });
}
