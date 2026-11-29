/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Verifies that explicit export writes verified mail or patch text and never
/// exposes a message whose stored bytes fail their checksum, as required by
/// R48 and R64.
library;

import 'dart:convert';
import 'dart:io';

import 'package:core/core.dart';
import 'package:engine/engine.dart';
import 'package:protocol/protocol.dart';
import 'package:test/test.dart';

final class _Harness {
  _Harness() {
    directory = Directory.systemTemp.createTempSync('litzy-export');
    database = LocalDatabase.open(databasePath);
    blobs = LocalBlobStore(Directory(blobsPath));
  }

  late final Directory directory;
  late final LocalDatabase database;
  late final LocalBlobStore blobs;

  String get databasePath =>
      '${directory.path}${Platform.pathSeparator}litzy.db';
  String get blobsPath => '${directory.path}${Platform.pathSeparator}blobs';

  String get outputPath => '${directory.path}${Platform.pathSeparator}out.txt';

  MessageRecord seed(String id, String body) {
    final raw = <String>[
      'Message-ID: <$id@example.invalid>',
      'Subject: a patch for $id',
      'From: Author <author@example.invalid>',
      'Date: 1764297600',
      'List-Id: <git@vger.kernel.org>',
      '',
      body,
    ].join(TextTokens.lineFeed);
    final bytes = utf8.encode(raw);
    final digest = checksumOfBytes(bytes);
    blobs.put(bytes);
    database.insertMessages([
      MessageRecord(
        id: '<$id@example.invalid>',
        listId: '<git@vger.kernel.org>',
        subject: 'a patch for $id',
        fromAddress: 'author@example.invalid',
        dateEpoch: 1764297600,
        parentId: null,
        threadRootId: '<$id@example.invalid>',
        body: body,
        checksum: digest,
      ),
    ]);
    return database.messageOf('<$id@example.invalid>')!;
  }

  void close() {
    database.close();
    directory.deleteSync(recursive: true);
  }
}

const String _patchBody = '''a prose line
diff --git a/file.txt b/file.txt
--- a/file.txt
+++ b/file.txt
@@ -1 +1 @@
-old
+new''';

void main() {
  test('mbox export writes verified raw messages with envelopes', () {
    final harness = _Harness();
    addTearDown(harness.close);
    final record = harness.seed('one', _patchBody);
    final service = ExportService(
      database: harness.database,
      blobs: harness.blobs,
    );

    final count = service.export(
      record.threadRootId,
      MailExportFormat.mbox,
      harness.outputPath,
    );

    expect(count, 1);
    final written = File(harness.outputPath).readAsStringSync();
    final prefix = SeparatorResources.current.text(
      SeparatorKeys.mailMboxFromPrefix,
    );
    expect(
      written.startsWith(
        '$prefix${record.fromAddress}${TextTokens.space}${record.dateEpoch}',
      ),
      isTrue,
    );
    expect(written, contains('Message-ID: <one@example.invalid>'));
    expect(written, contains(_patchBody));
  });

  test('patch export writes only analysed diff payloads', () {
    final harness = _Harness();
    addTearDown(harness.close);
    final record = harness.seed('one', _patchBody);
    final service = ExportService(
      database: harness.database,
      blobs: harness.blobs,
    );

    final count = service.export(
      record.threadRootId,
      MailExportFormat.patch,
      harness.outputPath,
    );

    expect(count, 1);
    final written = File(harness.outputPath).readAsStringSync();
    expect(written, contains('diff --git a/file.txt b/file.txt'));
    expect(written, contains('+new'));
    expect(written, isNot(contains('a prose line')));
  });

  test('an unknown thread root cannot be exported', () {
    final harness = _Harness();
    addTearDown(harness.close);
    final service = ExportService(
      database: harness.database,
      blobs: harness.blobs,
    );

    expect(
      () => service.export(
        '<absent@example.invalid>',
        MailExportFormat.mbox,
        harness.outputPath,
      ),
      throwsA(
        isA<ExportException>().having(
          (error) => error.code,
          'code',
          'export_thread_missing',
        ),
      ),
    );
    expect(File(harness.outputPath).existsSync(), isFalse);
  });

  test('a message with corrupt stored bytes is not exported', () {
    final harness = _Harness();
    addTearDown(harness.close);
    final record = harness.seed('one', _patchBody);
    final digest = record.checksum;
    final directoryLevel = LocalBlobStore.directoryLevelLength;
    final file = File(
      '${harness.blobsPath}${Platform.pathSeparator}'
      '${digest.substring(0, directoryLevel)}${Platform.pathSeparator}'
      '${digest.substring(directoryLevel, directoryLevel * 2)}'
      '${Platform.pathSeparator}$digest${LocalBlobStore.fileExtension}',
    );
    file.writeAsBytesSync(gzip.encode(utf8.encode('corrupted body')));
    final service = ExportService(
      database: harness.database,
      blobs: harness.blobs,
    );

    expect(
      () => service.export(
        record.threadRootId,
        MailExportFormat.mbox,
        harness.outputPath,
      ),
      throwsA(
        isA<ExportException>().having(
          (error) => error.code,
          'code',
          'export_verification_failed',
        ),
      ),
    );
    expect(File(harness.outputPath).existsSync(), isFalse);
  });

  test('the engine answers an export request with a typed count', () async {
    final harness = _Harness();
    addTearDown(harness.close);
    final record = harness.seed('one', _patchBody);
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
      ExportRequest(
        'export',
        record.threadRootId,
        MailExportFormat.mbox,
        harness.outputPath,
      ),
    );

    expect(response, isA<ExportResponse>());
    expect((response as ExportResponse).count, 1);
    expect(File(harness.outputPath).readAsStringSync(), contains(_patchBody));
  });
}
