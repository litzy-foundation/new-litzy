/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Verifies that a fresh profile owns no lists and that Mode C sync resolves
/// only sources the user added, as required by R60.
library;

import 'dart:convert';
import 'dart:io';

import 'package:core/core.dart';
import 'package:engine/engine.dart';
import 'package:protocol/protocol.dart';
import 'package:test/test.dart';

final class _Harness {
  _Harness() {
    directory = Directory.systemTemp.createTempSync('litzy-sources');
  }

  late final Directory directory;
  late final EngineClient client;

  String get databasePath =>
      '${directory.path}${Platform.pathSeparator}litzy.db';

  String get blobsPath => '${directory.path}${Platform.pathSeparator}blobs';

  Future<void> start() async {
    client = await EngineClient.start();
    final opened = await client.sendRequest(
      OpenProfileRequest('open', databasePath, blobsDirectory: blobsPath),
    );
    expect(opened, isA<AckResponse>());
  }

  void close() {
    directory.deleteSync(recursive: true);
  }
}

SourceDefinition _source({
  String id = 'git',
  String inboxBaseUrl = 'https://mirror.example.invalid/git/',
}) => SourceDefinition(
  id: id,
  label: 'Git',
  listId: 'git@vger.kernel.org',
  nntpHost: '',
  nntpPort: 119,
  newsgroup: '',
  inboxBaseUrl: inboxBaseUrl,
);

const String _atom = '''<?xml version="1.0" encoding="UTF-8"?>
<feed xmlns="http://www.w3.org/2005/Atom">
  <title>git</title>
  <entry>
    <id>m1@example.invalid</id>
    <title>cover letter</title>
  </entry>
</feed>''';

const String _mbox =
    '''From <author@example.invalid> Mon Nov 28 00:00:00 2026 +0000
Message-ID: <m1@example.invalid>
List-Id: <git@vger.kernel.org>
Subject: cover letter
From: Author <author@example.invalid>

first body line''';

Future<HttpServer> _startServer() async {
  final host = SeparatorResources.current.text(SeparatorKeys.textLocalhost);
  final server = await HttpServer.bind(host, 0);
  server.listen((request) async {
    if (request.uri.path == '/new.atom') {
      request.response.headers.contentType = ContentType(
        'application',
        'atom+xml',
      );
      request.response.write(_atom);
    } else if (request.uri.path == '/m1@example.invalid/t.mbox.gz') {
      request.response.headers.contentType = ContentType('application', 'gzip');
      request.response.add(gzip.encode(utf8.encode(_mbox)));
    } else {
      request.response.statusCode = HttpStatus.notFound;
    }
    await request.response.close();
  });
  return server;
}

void main() {
  test('a new profile lists no mailing lists', () async {
    final harness = _Harness();
    addTearDown(() async {
      await harness.client.close();
      harness.close();
    });
    await harness.start();

    final listed = await harness.client.sendRequest(
      const ListSourcesRequest('list'),
    );

    expect(listed, isA<SourceListResponse>());
    expect((listed as SourceListResponse).sources, isEmpty);
  });

  test('source verbs persist and remove user-owned definitions', () async {
    final harness = _Harness();
    addTearDown(() async {
      await harness.client.close();
      harness.close();
    });
    await harness.start();
    final definition = _source();

    final added = await harness.client.sendRequest(
      AddSourceRequest('add', definition),
    );
    final listed = await harness.client.sendRequest(
      const ListSourcesRequest('list'),
    );
    final removed = await harness.client.sendRequest(
      const RemoveSourceRequest('remove', 'git'),
    );
    final empty = await harness.client.sendRequest(
      const ListSourcesRequest('after'),
    );

    expect(added, isA<AckResponse>());
    expect((listed as SourceListResponse).sources, [definition]);
    expect(removed, isA<AckResponse>());
    expect((empty as SourceListResponse).sources, isEmpty);
  });

  test('an incomplete source definition is rejected', () async {
    final harness = _Harness();
    addTearDown(() async {
      await harness.client.close();
      harness.close();
    });
    await harness.start();

    final added = await harness.client.sendRequest(
      AddSourceRequest('add', _source(id: '', inboxBaseUrl: '')),
    );

    expect(added, isA<ErrorResponse>());
    expect((added as ErrorResponse).code, 'invalid_source');
  });

  test(
    'sync requires an explicit source and reads it from the profile',
    () async {
      final server = await _startServer();
      addTearDown(() => server.close());
      final harness = _Harness();
      addTearDown(() async {
        await harness.client.close();
        harness.close();
      });
      await harness.start();
      final host = SeparatorResources.current.text(SeparatorKeys.textLocalhost);
      final base = Uri(
        scheme: 'http',
        host: host,
        port: server.port,
        path: SeparatorResources.current.text(SeparatorKeys.uriPathSeparator),
      ).toString();

      final missing = await harness.client.sendRequest(
        const SyncRequest('missing', null, null),
      );
      final unknown = await harness.client.sendRequest(
        const SyncRequest('unknown', null, 'absent'),
      );
      final added = await harness.client.sendRequest(
        AddSourceRequest('add', _source(inboxBaseUrl: base)),
      );
      final synced = await harness.client.sendRequest(
        const SyncRequest('sync', null, 'git'),
      );
      final channels = await harness.client.sendRequest(
        const ListChannelsRequest('channels'),
      );

      expect(missing, isA<ErrorResponse>());
      expect(unknown, isA<ErrorResponse>());
      expect(added, isA<AckResponse>());
      expect(synced, isA<SyncResponse>());
      expect((synced as SyncResponse).count, 1);
      expect((channels as ChannelListResponse).channels, hasLength(1));
    },
  );
}
