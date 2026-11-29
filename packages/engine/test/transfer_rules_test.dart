/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Verifies that declarative rules read watched folders, export verified mail
/// to their declared destination and never perform a destructive mailbox
/// action, as required by R48, R64 and ADR-0033.
library;

import 'dart:io';

import 'package:engine/engine.dart';
import 'package:protocol/protocol.dart';
import 'package:test/test.dart';

const String _rules = '''
version: 1
rules:
  - id: local-mbox
    trigger: folder
    import_format: mbox
    export_format: mbox
    watched: incoming
    destination: exported
  - id: sync-maildir
    trigger: sync
    import_format: maildir
    export_format: patch
    watched: incoming-maildir
    destination: patched
''';

const String _mbox = '''
From author@example.invalid Mon Nov 28 00:00:00 2026 +0000
Message-ID: <t1@example.invalid>
List-Id: <git@vger.kernel.org>
Subject: watched thread
From: Author <author@example.invalid>

first watched body

From author@example.invalid Mon Nov 28 00:01:00 2026 +0000
Message-ID: <t2@example.invalid>
List-Id: <git@vger.kernel.org>
In-Reply-To: <t1@example.invalid>
Subject: Re: watched thread
From: Author <author@example.invalid>

diff --git a/file.txt b/file.txt
--- a/file.txt
+++ b/file.txt
@@ -1 +1 @@
-old
+new
''';

final class _Harness {
  _Harness() {
    directory = Directory.systemTemp.createTempSync('litzy-transfer');
    database = LocalDatabase.open(databasePath);
    blobs = LocalBlobStore(Directory(blobsPath));
    for (final name in <String>[
      'incoming',
      'exported',
      'incoming-maildir',
      'patched',
    ]) {
      Directory(_path(name)).createSync(recursive: true);
    }
  }

  late final Directory directory;
  late final LocalDatabase database;
  late final LocalBlobStore blobs;

  String _path(String name) =>
      '${directory.path}${Platform.pathSeparator}$name';

  String get databasePath => _path('litzy.db');
  String get blobsPath => _path('blobs');
  String get incomingPath => _path('incoming');
  String get exportedPath => _path('exported');
  String get maildirPath => _path('incoming-maildir');

  TransferResult run(TransferTrigger trigger, String source) => TransferService(
    database: database,
    blobs: blobs,
    rules: TransferRuleSet.fromYaml(source),
    rootPath: directory.path,
  ).run(trigger);

  void close() {
    database.close();
    directory.deleteSync(recursive: true);
  }
}

void main() {
  test('a folder rule imports and exports a verified thread once', () {
    final harness = _Harness();
    addTearDown(harness.close);
    File('${harness.incomingPath}${Platform.pathSeparator}thread.mbox')
        .writeAsStringSync(_mbox);

    final first = harness.run(TransferTrigger.folder, _rules);
    final second = harness.run(TransferTrigger.folder, _rules);

    expect(first.imported, 2);
    expect(first.exported, 2);
    expect(second.imported, 0);
    expect(second.exported, 0);
    final exports = Directory(harness.exportedPath).listSync();
    expect(exports, hasLength(1));
    expect(
      (exports.single as File).readAsStringSync(),
      contains('Message-ID: <t1@example.invalid>'),
    );
  });

  test('a malformed message fails with a typed code', () {
    final harness = _Harness();
    addTearDown(harness.close);
    File('${harness.incomingPath}${Platform.pathSeparator}broken.mbox')
        .writeAsStringSync('Subject: no identifier\n\nbody without headers\n');

    expect(
      () => harness.run(TransferTrigger.folder, _rules),
      throwsA(
        isA<TransferException>().having(
          (error) => error.code,
          'code',
          'transfer_import_failed',
        ),
      ),
    );
    expect(harness.database.count, 0);
    expect(Directory(harness.exportedPath).listSync(), isEmpty);
  });

  test('a rule cannot ask for a destructive action', () {
    expect(
      () => TransferRuleSet.fromYaml('''
version: 1
rules:
  - id: purge
    action: delete
    trigger: folder
    watched: incoming
    destination: exported
'''),
      throwsA(
        isA<TransferRuleException>().having(
          (error) => error.code,
          'code',
          'transfer_action_forbidden',
        ),
      ),
    );
  });

  test('a missing destination folder is rejected before import', () {
    final harness = _Harness();
    addTearDown(harness.close);
    File('${harness.incomingPath}${Platform.pathSeparator}thread.mbox')
        .writeAsStringSync(_mbox);
    final missingDestination = _rules.replaceFirst(
      'destination: exported',
      'destination: absent',
    );

    expect(
      () => harness.run(TransferTrigger.folder, missingDestination),
      throwsA(
        isA<TransferException>().having(
          (error) => error.code,
          'code',
          'transfer_destination_missing',
        ),
      ),
    );
    expect(harness.database.count, 0);
  });

  test('a sync rule exports a patch from a watched Maildir', () {
    final harness = _Harness();
    addTearDown(harness.close);
    final message =
        'Message-ID: <maildir@example.invalid>\n'
        'Subject: maildir patch\n'
        'From: Author <author@example.invalid>\n'
        '\n'
        'diff --git a/file.txt b/file.txt\n'
        '--- a/file.txt\n'
        '+++ b/file.txt\n'
        '@@ -1 +1 @@\n'
        '-old\n'
        '+new\n';
    final cur = Directory('${harness.maildirPath}${Platform.pathSeparator}cur')
      ..createSync(recursive: true);
    File('${cur.path}${Platform.pathSeparator}patch')
        .writeAsStringSync(message);

    final result = harness.run(TransferTrigger.sync, _rules);

    expect(result.imported, 1);
    expect(result.exported, 1);
    final exports = Directory(
      '${harness.directory.path}${Platform.pathSeparator}patched',
    ).listSync();
    expect(exports, hasLength(1));
    expect((exports.single as File).readAsStringSync(), contains('+new'));
  });

  test('the engine answers a typed transfer request', () async {
    final harness = _Harness();
    addTearDown(harness.close);
    File('${harness.incomingPath}${Platform.pathSeparator}thread.mbox')
        .writeAsStringSync(_mbox);
    harness.database.close();
    final client = await EngineClient.start();
    addTearDown(client.close);
    final opened = await client.sendRequest(
      OpenProfileRequest(
        'open',
        harness.databasePath,
        blobsDirectory: harness.blobsPath,
      ),
    );
    expect(opened, isA<AckResponse>());

    final response = await client.sendRequest(
      RunTransferRulesRequest(
        'transfer',
        harness.directory.path,
        TransferTrigger.folder,
      ),
    );

    expect(response, isA<TransferRulesResponse>());
    final result = response as TransferRulesResponse;
    expect(result.imported, 2);
    expect(result.exported, 2);
  });
}
