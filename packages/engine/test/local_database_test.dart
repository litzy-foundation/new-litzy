/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:io';

import 'package:test/test.dart';
import 'package:engine/engine.dart';

MessageRecord record(
  String id,
  String? parent,
  String subject,
  String body, {
  int dateEpoch = 1000,
}) {
  return MessageRecord(
    id: id,
    listId: 'git@vger.kernel.org',
    subject: subject,
    fromAddress: 'dev@example.invalid',
    dateEpoch: dateEpoch,
    parentId: parent,
    threadRootId: 'root',
    body: body,
    checksum: checksumOfBytes(body.codeUnits),
  );
}

void main() {
  test('a deep thread is read in pre-order by a recursive query', () {
    final db = LocalDatabase.inMemory();
    addTearDown(db.close);
    db.insertMessages([
      record('root', null, 'series', 'cover letter'),
      record('a', 'root', 'patch one', 'first patch'),
      record('b', 'a', 'patch two', 'second patch'),
      record('c', 'b', 'patch three', 'third patch'),
    ]);

    final thread = db.subtree('root');
    expect(thread.map((message) => message.id), ['root', 'a', 'b', 'c']);
  });

  test('recursion is bounded by the caller', () {
    final db = LocalDatabase.inMemory();
    addTearDown(db.close);
    db.insertMessages([
      record('root', null, 'series', 'cover letter'),
      record('a', 'root', 'one', 'first'),
      record('b', 'a', 'two', 'second'),
    ]);

    expect(db.subtree('root', maxDepth: 1).map((message) => message.id), [
      'root',
      'a',
    ]);
  });

  test('sibling branches are contiguous in depth-first order', () {
    final db = LocalDatabase.inMemory();
    addTearDown(db.close);
    db.insertMessages([
      record('root', null, 'series', 'cover letter', dateEpoch: 1000),
      record('a', 'root', 'first branch', 'a', dateEpoch: 2000),
      record('a1', 'a', 'first reply', 'a1', dateEpoch: 4000),
      record('b', 'root', 'second branch', 'b', dateEpoch: 1500),
      record('b1', 'b', 'second reply', 'b1', dateEpoch: 3000),
    ]);

    expect(db.subtree('root').map((message) => message.id), [
      'root',
      'b',
      'b1',
      'a',
      'a1',
    ]);
  });

  test('equal dates use the identifier as a deterministic tie-breaker', () {
    final db = LocalDatabase.inMemory();
    addTearDown(db.close);
    db.insertMessages([
      record('root', null, 'series', 'cover letter'),
      record('b', 'root', 'second branch', 'b', dateEpoch: 2000),
      record('a', 'root', 'first branch', 'a', dateEpoch: 2000),
    ]);

    expect(db.subtree('root').map((message) => message.id), ['root', 'a', 'b']);
  });

  test('the depth bound keeps sibling branches intact', () {
    final db = LocalDatabase.inMemory();
    addTearDown(db.close);
    db.insertMessages([
      record('root', null, 'series', 'cover letter', dateEpoch: 1000),
      record('a', 'root', 'first branch', 'a', dateEpoch: 2000),
      record('a1', 'a', 'first reply', 'a1', dateEpoch: 3000),
      record('b', 'root', 'second branch', 'b', dateEpoch: 4000),
    ]);

    expect(db.subtree('root', maxDepth: 1).map((message) => message.id), [
      'root',
      'a',
      'b',
    ]);
  });

  test('broken and cyclic parent links cannot duplicate a reachable row', () {
    final db = LocalDatabase.inMemory();
    addTearDown(db.close);
    db.insertMessages([
      record('root', 'a', 'series', 'cover letter', dateEpoch: 1000),
      record('a', 'root', 'first branch', 'a', dateEpoch: 2000),
      record('b', 'root', 'second branch', 'b', dateEpoch: 3000),
      record('orphan', 'missing', 'unreachable', 'orphan'),
    ]);

    expect(db.subtree('root').map((message) => message.id), ['root', 'a', 'b']);
  });

  test('full-text search finds words in bodies', () {
    final db = LocalDatabase.inMemory();
    addTearDown(db.close);
    db.insertMessages([
      record('root', null, 'subject', 'a body with zstd compression notes'),
      record('a', 'root', 'other', 'nothing relevant here'),
    ]);

    expect(db.search('compression').map((hit) => hit.id).toList(), ['root']);
  });

  test('a rejected batch leaves no half-persisted message', () {
    final db = LocalDatabase.inMemory();
    addTearDown(db.close);
    final first = record('root', null, 'subject', 'body');
    final duplicate = record('root', null, 'subject', 'body');

    expect(() => db.insertMessages([first, duplicate]), throwsA(anything));
    expect(db.count, 0);
  });

  test('the checksum gate reads the verified digest', () {
    final db = LocalDatabase.inMemory();
    addTearDown(db.close);
    final message = record('root', null, 'subject', 'original');
    db.insertMessages([message]);

    expect(db.checksumOf('root'), message.checksum);
    expect(db.checksumOf('missing'), isNull);
  });

  test('the content-addressed blob store rejects corrupted content', () {
    final directory = Directory.systemTemp.createTempSync('litzy-blobs');
    addTearDown(() => directory.deleteSync(recursive: true));
    final store = LocalBlobStore(directory);

    final digest = store.put('original bytes'.codeUnits);
    expect(store.verify(digest), isTrue);
    final levelLength = LocalBlobStore.directoryLevelLength;
    final file = File(
      '${directory.path}${Platform.pathSeparator}'
      '${digest.substring(0, levelLength)}${Platform.pathSeparator}'
      '${digest.substring(levelLength, levelLength * 2)}'
      '${Platform.pathSeparator}$digest${LocalBlobStore.fileExtension}',
    );
    file.writeAsStringSync('corrupted bytes');
    expect(store.verify(digest), isFalse);
  });
}
