/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:io';

import 'package:test/test.dart';

import 'cli_binary_support.dart';

void main() {
  test('the compiled CLI binary reads a real Git profile', () async {
    final root = CliBinarySupport.findRoot();
    final directory = Directory.systemTemp.createTempSync('litzy-cli-binary');
    addTearDown(() => directory.deleteSync(recursive: true));
    final executable = await CliBinarySupport.compile(root, directory);
    CliBinarySupport.seedProfile(directory, root);
    final database = '${directory.path}${Platform.pathSeparator}litzy.db';

    Future<ProcessResult> run(List<String> arguments) => CliBinarySupport.run(
      executable,
      root,
      ['--database', database, ...arguments],
    );

    final channels = await run(['channels']);
    final listed = await run(['list']);
    final shown = await run(['show', 'm1@example.invalid']);

    expect(channels.exitCode, 0, reason: channels.stderr as String);
    expect(listed.exitCode, 0, reason: listed.stderr as String);
    expect(shown.exitCode, 0, reason: shown.stderr as String);
    final channel =
        CliBinarySupport.jsonList(channels.stdout, 'channels').single
            as Map<String, Object?>;
    expect(channel['listId'], 'git@vger.kernel.org');
    final summary =
        CliBinarySupport.jsonList(listed.stdout, 'threads').single
            as Map<String, Object?>;
    expect(summary['messageCount'], 2);
    final messages = CliBinarySupport.jsonList(shown.stdout, 'messages');
    expect(messages, hasLength(2));
  });

  test('the compiled CLI binary exports a verified thread', () async {
    final root = CliBinarySupport.findRoot();
    final directory = Directory.systemTemp.createTempSync('litzy-cli-export');
    addTearDown(() => directory.deleteSync(recursive: true));
    final executable = await CliBinarySupport.compile(root, directory);
    CliBinarySupport.seedProfile(directory, root);
    final database = '${directory.path}${Platform.pathSeparator}litzy.db';
    final output = '${directory.path}${Platform.pathSeparator}thread.mbox';

    final result = await CliBinarySupport.run(executable, root, [
      '--database',
      database,
      'export',
      '--root',
      'm1@example.invalid',
      '--format',
      'mbox',
      '--output',
      output,
    ]);

    expect(result.exitCode, 0, reason: result.stderr as String);
    expect(CliBinarySupport.jsonObject(result.stdout), {'count': 2});
    final written = File(output).readAsStringSync();
    expect(written, contains('Message-ID: <m1@example.invalid>'));
    expect(written, contains('Message-ID: <m2@example.invalid>'));
  });

  test(
    'the compiled CLI binary manages user-owned lists on an empty profile',
    () async {
      final root = CliBinarySupport.findRoot();
      final directory = Directory.systemTemp.createTempSync(
        'litzy-cli-sources',
      );
      addTearDown(() => directory.deleteSync(recursive: true));
      final executable = await CliBinarySupport.compile(root, directory);
      final database = '${directory.path}${Platform.pathSeparator}sources.db';

      Future<ProcessResult> run(List<String> arguments) => CliBinarySupport.run(
        executable,
        root,
        ['--database', database, ...arguments],
      );

      final empty = await run(['sources']);
      final added = await run([
        'add-source',
        '--id',
        'git',
        '--label',
        'Git',
        '--list-id',
        'git@vger.kernel.org',
        '--inbox-url',
        'https://mirror.example.invalid/git/',
      ]);
      final listed = await run(['sources']);
      final removed = await run(['remove-source', 'git']);
      final after = await run(['sources']);

      for (final result in [empty, added, listed, removed, after]) {
        expect(result.exitCode, 0, reason: result.stderr as String);
      }
      expect(CliBinarySupport.jsonList(empty.stdout, 'sources'), isEmpty);
      final source =
          CliBinarySupport.jsonList(listed.stdout, 'sources').single
              as Map<String, Object?>;
      expect(source['id'], 'git');
      expect(source['listId'], 'git@vger.kernel.org');
      expect(CliBinarySupport.jsonList(after.stdout, 'sources'), isEmpty);
    },
  );
}
