/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:convert';
import 'dart:io';

import 'package:core/core.dart';
import 'package:test/test.dart';
import 'package:engine/engine.dart';

Directory _litzyRoot() {
  var directory = Directory.current;
  while (true) {
    final catalogue =
        '${directory.path}${Platform.pathSeparator}data'
        '${Platform.pathSeparator}fixtures${Platform.pathSeparator}catalog.yaml';
    if (File(catalogue).existsSync()) return directory;
    final parent = directory.parent;
    if (parent.path == directory.path) break;
    directory = parent;
  }
  throw StateError('Litzy root not found from ${Directory.current.path}');
}

Future<ServerSocket> _startFakeServer() async {
  final resources = SeparatorResources.current;
  final space = resources.text(SeparatorKeys.textSpace);
  final group = resources
      .text(SeparatorKeys.nntpCommandGroup)
      .split(space)
      .first;
  final overview = resources
      .text(SeparatorKeys.nntpCommandOverview)
      .split(space)
      .first;
  final article = resources
      .text(SeparatorKeys.nntpCommandArticle)
      .split(space)
      .first;
  final badRange = resources.template(SeparatorKeys.nntpCommandOverview, {
    'range': 'bad-range',
  });
  final terminator = resources.text(SeparatorKeys.nntpTerminator);
  final blank = resources.text(SeparatorKeys.nntpHeaderBodySeparator);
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
        if (line.startsWith(group)) {
          send('211 2 1 2 lore.git');
        } else if (line.startsWith(badRange)) {
          send('501 range syntax error');
        } else if (line.startsWith(overview)) {
          send(
            SeparatorResources.current.text(
              SeparatorKeys.statusNntpOverviewLine,
            ),
          );
          send(
            '1${TextTokens.horizontalTab}subject${TextTokens.horizontalTab}author${TextTokens.horizontalTab}date${TextTokens.horizontalTab}<m1@example.invalid>${TextTokens.horizontalTab}${TextTokens.horizontalTab}',
          );
          send(
            '2${TextTokens.horizontalTab}subject${TextTokens.horizontalTab}author${TextTokens.horizontalTab}date${TextTokens.horizontalTab}<m2@example.invalid>${TextTokens.horizontalTab}${TextTokens.horizontalTab}',
          );
          send(terminator);
        } else if (line.startsWith(article)) {
          send(
            SeparatorResources.current.text(
              SeparatorKeys.statusNntpArticleLine,
            ),
          );
          send('Message-ID: <m1@example.invalid>');
          send('List-Id: git@vger.kernel.org');
          send(blank);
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

void main() {
  test('the NNTP client reads a group, an overview and an article', () async {
    final server = await _startFakeServer();
    addTearDown(() => server.close());
    final client = NntpClient('127.0.0.1', server.port);
    await client.connect();
    addTearDown(client.close);

    expect(await client.group('lore.git'), 2);
    final overview = await client.overview('1-');
    expect(overview.map((row) => row.messageId), [
      '<m1@example.invalid>',
      '<m2@example.invalid>',
    ]);
    final article = await client.article('<m1@example.invalid>');
    expect(article.headers, contains('List-Id: git@vger.kernel.org'));
    expect(article.body, ['first body line']);
  });

  test('an unexpected NNTP status is reported explicitly', () async {
    final server = await _startFakeServer();
    addTearDown(() => server.close());
    final client = NntpClient('127.0.0.1', server.port);
    await client.connect();
    addTearDown(client.close);

    await expectLater(
      client.overview('bad-range'),
      throwsA(isA<NntpException>().having((error) => error.code, 'code', 501)),
    );
  });

  test('the versioned YAML catalogue lists Mode C sources', () {
    final root = _litzyRoot();
    final sources = CatalogLoader.load(
      '${root.path}/data/fixtures/catalog.yaml',
    );
    final git = sources.firstWhere((source) => source.id == 'git');
    expect(git.listId, 'git@vger.kernel.org');
    expect(git.nntpHost, 'nntp.lore.kernel.org');
    expect(git.newsgroup, 'lore.git');
    expect(git.inboxBaseUrl, contains('lore.kernel.org'));
    expect(sources.map((source) => source.id), contains('linux-kernel'));
  });

  test('a missing catalogue fails with an explicit error', () {
    final root = _litzyRoot();
    expect(
      () => CatalogLoader.load('${root.path}/data/catalog/missing.yaml'),
      throwsA(isA<CatalogException>()),
    );
  });
}
