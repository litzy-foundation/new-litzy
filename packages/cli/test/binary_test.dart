/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:convert';
import 'dart:io';

import 'package:core/core.dart';
import 'package:engine/engine.dart';
import 'package:test/test.dart';

Directory _litzyRoot() {
  final resources = SeparatorResources.current;
  final manifestName = resources.text(SeparatorKeys.resourceWorkspaceManifest);
  final cliMarker = resources.text(SeparatorKeys.resourceWorkspaceCliMarker);
  var directory = Directory.current;
  while (true) {
    final manifest = File(
      '${directory.path}${Platform.pathSeparator}$manifestName',
    );
    if (manifest.existsSync()) {
      final workspace = manifest.readAsStringSync();
      if (workspace.contains(cliMarker)) return directory;
    }
    final parent = directory.parent;
    if (parent.path == directory.path) break;
    directory = parent;
  }
  throw StateError('Litzy root not found from ${Directory.current.path}');
}

Future<ProcessResult> _run(Directory root, List<String> arguments) =>
    Process.run(Platform.resolvedExecutable, [
      'run',
      'cli:litzy',
      ...arguments,
    ], workingDirectory: root.path);

Map<String, Object?> _jsonObject(Object? text) =>
    jsonDecode(text! as String) as Map<String, Object?>;

void _expectHits(Object? stdout, List<String> ids) {
  final hits = _jsonObject(stdout)['hits'] as List<Object?>;
  expect(hits.map((hit) => (hit as Map<String, Object?>)['id']).toList(), ids);
  for (final hit in hits) {
    final entry = hit as Map<String, Object?>;
    expect(entry['rank'], isA<num>());
    expect(entry['snippet'], isA<String>());
  }
}

Future<ServerSocket> _startNntpServer() async {
  final resources = SeparatorResources.current;
  final terminator = resources.text(SeparatorKeys.nntpTerminator);
  final groupCommand = resources
      .template(SeparatorKeys.nntpCommandGroup, <String, Object>{'name': ''})
      .trim()
      .split(TextTokens.space)
      .first;
  final overviewCommand = resources
      .template(SeparatorKeys.nntpCommandOverview, <String, Object>{
        'range': '',
      })
      .trim()
      .split(TextTokens.space)
      .first;
  final articleCommand = resources
      .template(SeparatorKeys.nntpCommandArticle, <String, Object>{
        'message_id': '',
      })
      .trim()
      .split(TextTokens.space)
      .first;
  final server = await ServerSocket.bind('127.0.0.1', 0);
  server.listen((socket) {
    void send(String line) =>
        socket.write('$line${TextTokens.protocolLineEnding}');
    send('200 fake news server ready');
    var buffer = '';
    socket.listen((bytes) {
      buffer += utf8.decode(bytes);
      while (buffer.contains(TextTokens.lineFeed)) {
        final index = buffer.indexOf(TextTokens.lineFeed);
        final line = buffer.substring(0, index).trim();
        buffer = buffer.substring(index + 1);
        if (line.isEmpty) continue;
        if (line.startsWith(groupCommand)) {
          send('211 1 1 1 lore.git');
        } else if (line.startsWith(overviewCommand)) {
          send(
            SeparatorResources.current.text(
              SeparatorKeys.statusNntpOverviewLine,
            ),
          );
          send(
            '1${TextTokens.horizontalTab}subject${TextTokens.horizontalTab}author${TextTokens.horizontalTab}date${TextTokens.horizontalTab}<m1@example.invalid>${TextTokens.horizontalTab}${TextTokens.horizontalTab}',
          );
          send(terminator);
        } else if (line.startsWith(articleCommand)) {
          send(
            SeparatorResources.current.text(
              SeparatorKeys.statusNntpArticleLine,
            ),
          );
          send('Message-ID: <m1@example.invalid>');
          send('List-Id: <git@vger.kernel.org>');
          send('Subject: cover letter');
          send('From: Author <author@example.invalid>');
          send('');
          send('first body line');
          send(terminator);
        } else {
          send('500 unknown command');
        }
      }
    });
  });
  return server;
}

final class _Harness {
  _Harness(this.root) {
    directory = Directory.systemTemp.createTempSync('litzy-cli');
    database = '${directory.path}${Platform.pathSeparator}litzy.db';
  }

  final Directory root;
  late final Directory directory;
  late final String database;

  Future<ProcessResult> run(List<String> arguments) =>
      _run(root, ['--database', database, ...arguments]);

  void close() => directory.deleteSync(recursive: true);
}

void main() {
  final root = _litzyRoot();

  test('the binary answers a ping with structured output', () async {
    final result = await _run(root, ['ping']);

    expect(result.exitCode, 0);
    expect(_jsonObject(result.stdout), {'ok': true});
  });

  test(
    'sync, search and thread work across separate binary invocations',
    () async {
      final harness = _Harness(root);
      addTearDown(harness.close);
      final server = await _startNntpServer();
      addTearDown(() => server.close());
      final catalogue = File(
        '${harness.directory.path}${Platform.pathSeparator}lists.yaml',
      );
      catalogue.writeAsStringSync('''
version: 1
sources:
  - id: git
    label: Git
    list_id: git@vger.kernel.org
    protocols:
      nntp:
        host: 127.0.0.1
        port: ${server.port}
        newsgroup: lore.git
''');

      final empty = await harness.run(['search', 'first body line']);
      final synced = await harness.run([
        'sync',
        '--catalogue',
        catalogue.path,
        '--source',
        'git',
      ]);
      final found = await harness.run(['search', 'first body line']);
      final thread = await harness.run(['thread', 'm1@example.invalid']);

      _expectHits(empty.stdout, const <String>[]);
      expect(_jsonObject(synced.stdout), {'channelId': 'git', 'count': 1});
      _expectHits(found.stdout, ['m1@example.invalid']);
      final messages = _jsonObject(thread.stdout)['messages'] as List<Object?>;
      final message = messages.single as Map<String, Object?>;
      expect(message['body'], 'first body line');
    },
  );

  test('the local blob folder is created by the real binary', () async {
    final harness = _Harness(root);
    addTearDown(harness.close);
    final server = await _startNntpServer();
    addTearDown(() => server.close());
    final catalogue = File(
      '${harness.directory.path}${Platform.pathSeparator}lists.yaml',
    );
    catalogue.writeAsStringSync('''
version: 1
sources:
  - id: git
    label: Git
    list_id: git@vger.kernel.org
    protocols:
      nntp:
        host: 127.0.0.1
        port: ${server.port}
        newsgroup: lore.git
''');

    final synced = await harness.run([
      'sync',
      '--catalogue',
      catalogue.path,
      '--source',
      'git',
    ]);
    final found = await harness.run(['search', 'first body line']);

    expect(_jsonObject(synced.stdout), {'channelId': 'git', 'count': 1});
    _expectHits(found.stdout, ['m1@example.invalid']);
    expect(
      Directory('${harness.directory.path}${Platform.pathSeparator}blobs')
          .existsSync(),
      isTrue,
    );
  });

  test('a failed sync exits nonzero with a stable code', () async {
    final harness = _Harness(root);
    addTearDown(harness.close);
    final catalogue = File(
      '${harness.directory.path}${Platform.pathSeparator}lists.yaml',
    );
    catalogue.writeAsStringSync(
      'version: 1${TextTokens.lineFeed}sources: []${TextTokens.lineFeed}',
    );

    final result = await harness.run([
      'sync',
      '--catalogue',
      catalogue.path,
      '--source',
      'absent',
    ]);

    expect(result.exitCode, 1);
    expect(result.stderr as String, contains('sync_failed'));
  });

  test('reply stores a quoted draft through the real binary', () async {
    final harness = _Harness(root);
    addTearDown(harness.close);
    final setup = LocalDatabase.open(harness.database);
    setup.insertMessages([
      MessageRecord(
        id: 'm1@example.invalid',
        listId: 'git@vger.kernel.org',
        subject: 'binary subject',
        fromAddress: 'author@example.invalid',
        dateEpoch: 1000,
        parentId: null,
        threadRootId: 'm1@example.invalid',
        body: 'binary body',
        checksum: checksumOfBytes('binary body'.codeUnits),
      ),
    ]);
    setup.close();

    final result = await harness.run([
      'reply',
      'm1@example.invalid',
      '--body',
      'my binary reply',
    ]);

    expect(result.exitCode, 0);
    final draft = _jsonObject(result.stdout);
    expect(draft['messageId'], 'm1@example.invalid');
    expect(draft['subject'], 'Re: binary subject');
    expect(draft['body'], contains('> binary body'));
    final reopened = LocalDatabase.open(harness.database);
    addTearDown(reopened.close);
    expect(reopened.draftOf(draft['draftId']! as String), isNotNull);
  });

  test('a local mbox imports through the real binary', () async {
    final harness = _Harness(root);
    addTearDown(harness.close);
    final source = File(
      '${harness.directory.path}${Platform.pathSeparator}inbox.mbox',
    );
    source.writeAsStringSync('''
From author@example.invalid Mon Nov 28 00:00:00 2026 +0000
Message-ID: <imported@example.invalid>
Subject: imported binary subject
From: Author <author@example.invalid>

imported binary body
''');

    final imported = await harness.run([
      'import',
      '--format',
      'mbox',
      source.path,
    ]);
    final found = await harness.run(['search', 'imported binary body']);

    expect(imported.exitCode, 0);
    expect(_jsonObject(imported.stdout), {'count': 1});
    _expectHits(found.stdout, ['imported@example.invalid']);
  });

  test('triage flags persist across binary invocations', () async {
    final harness = _Harness(root);
    addTearDown(harness.close);
    final setup = LocalDatabase.open(harness.database);
    setup.insertMessages([
      MessageRecord(
        id: 'm1@example.invalid',
        listId: 'git@vger.kernel.org',
        subject: 'subject',
        fromAddress: 'author@example.invalid',
        dateEpoch: 1000,
        parentId: null,
        threadRootId: 'm1@example.invalid',
        body: 'body',
        checksum: checksumOfBytes('body'.codeUnits),
      ),
    ]);
    setup.close();

    final first = await harness.run([
      'triage',
      'm1@example.invalid',
      '--read',
      '--star',
    ]);
    final second = await harness.run([
      'triage',
      'm1@example.invalid',
      '--unstar',
    ]);

    expect(first.exitCode, 0);
    expect(_jsonObject(first.stdout), {
      'id': 'm1@example.invalid',
      'read': true,
      'starred': true,
    });
    expect(second.exitCode, 0);
    expect(_jsonObject(second.stdout), {
      'id': 'm1@example.invalid',
      'read': true,
      'starred': false,
    });
  });

  test('audit reports residual mail from a typed snapshot', () async {
    final harness = _Harness(root);
    addTearDown(harness.close);
    final setup = LocalDatabase.open(harness.database);
    setup.setListPolicy('git@vger.kernel.org', 'move_to_ingested');
    setup.close();
    final snapshot = File(
      '${harness.directory.path}${Platform.pathSeparator}inbox.json',
    );
    snapshot.writeAsStringSync('''
[
  {"uid": "1", "messageId": "r@example.invalid", "listId": "git@vger.kernel.org"},
  {"uid": "2", "messageId": "u@example.invalid", "listId": "other@example.invalid"}
]
''');

    final result = await harness.run(['audit', '--snapshot', snapshot.path]);

    expect(result.exitCode, 0);
    expect(_jsonObject(result.stdout), {
      'residual': ['1'],
      'unmanaged': ['2'],
      'quarantined': <Object?>[],
    });
  });

  test('a malformed snapshot exits with a stable code', () async {
    final harness = _Harness(root);
    addTearDown(harness.close);
    final snapshot = File(
      '${harness.directory.path}${Platform.pathSeparator}inbox.json',
    );
    snapshot.writeAsStringSync('not json');

    final result = await harness.run(['audit', '--snapshot', snapshot.path]);

    expect(result.exitCode, 1);
    expect(result.stderr as String, contains('invalid_snapshot'));
  });

  test('an invalid command exits with a usage code', () async {
    final result = await _run(root, ['--database', 'p.db', 'unknown']);

    expect(result.exitCode, 64);
    expect(result.stderr as String, contains('usage error'));
  });
}
