/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:io';

import 'package:core/core.dart';
import 'package:engine/engine.dart';
import 'package:protocol/protocol.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

import 'fixture_paths.dart';

YamlMap _fixture() => loadYaml(fixtureText('search_ranking.yaml')) as YamlMap;

List<String> _strings(YamlList values) =>
    values.map((value) => value as String).toList(growable: false);

List<MessageRecord> _records(YamlMap fixture) {
  final messages = fixture['messages'] as YamlList;
  return messages
      .map((entry) {
        final message = entry as YamlMap;
        final body = message['body'] as String;
        return MessageRecord(
          id: message['id'] as String,
          listId: fixture['list_id'] as String,
          subject: message['subject'] as String,
          fromAddress: fixture['from_address'] as String,
          dateEpoch: fixture['date_epoch'] as int,
          parentId: null,
          threadRootId: message['id'] as String,
          body: body,
          checksum: checksumOfBytes(body.codeUnits),
        );
      })
      .toList(growable: false);
}

void main() {
  test('full-text hits are ranked and snippets use declarative markers', () {
    final fixture = _fixture();
    final database = LocalDatabase.inMemory();
    addTearDown(database.close);
    database.insertMessages(_records(fixture));

    final resources = SeparatorResources.current;
    final open = resources.text(SeparatorKeys.searchSnippetOpen);
    final close = resources.text(SeparatorKeys.searchSnippetClose);
    final ellipsis = resources.text(SeparatorKeys.searchSnippetEllipsis);
    final hits = database.search(fixture['terms'] as String);
    final ranks = hits.map((hit) => hit.rank).toList();
    final sortedRanks = ranks.toList()..sort();

    expect(
      hits.map((hit) => hit.id).toList(),
      _strings(fixture['expected_order'] as YamlList),
    );
    expect(ranks, everyElement(isA<double>()));
    expect(ranks, orderedEquals(sortedRanks));
    expect(hits.first.snippet, contains(open));
    expect(hits.first.snippet, contains(close));
    expect(hits.first.snippet, contains(ellipsis));
  });

  test('a malformed full-text query returns a typed failure', () async {
    final fixture = _fixture();
    final directory = Directory.systemTemp.createTempSync('litzy-search-error');
    addTearDown(() => directory.deleteSync(recursive: true));
    final client = await EngineClient.start();
    addTearDown(client.close);
    final path = '${directory.path}${Platform.pathSeparator}search.db';
    await client.sendRequest(OpenProfileRequest('open', path));

    final response = await client.sendRequest(
      SearchRequest('search', fixture['invalid_terms'] as String),
    );

    expect(response, isA<ErrorResponse>());
    expect((response as ErrorResponse).code, 'search_failed');
  });
}
