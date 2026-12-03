/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:io';

import 'package:core/core.dart';
import 'package:engine/engine.dart';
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
    final searched = await run(['search', 'first body line']);

    expect(channels.exitCode, 0, reason: channels.stderr as String);
    expect(listed.exitCode, 0, reason: listed.stderr as String);
    expect(shown.exitCode, 0, reason: shown.stderr as String);
    expect(searched.exitCode, 0, reason: searched.stderr as String);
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
    final hits = CliBinarySupport.jsonList(searched.stdout, 'hits');
    expect(hits, hasLength(1));
    final hit = hits.single as Map<String, Object?>;
    expect(hit['id'], 'm1@example.invalid');
    expect(hit['rank'], isA<num>());
    final resources = SeparatorResources.current;
    expect(
      hit['snippet'],
      contains(resources.text(SeparatorKeys.searchSnippetOpen)),
    );
    expect(
      hit['snippet'],
      contains(resources.text(SeparatorKeys.searchSnippetClose)),
    );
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

  test('the compiled CLI binary runs declarative transfer rules', () async {
    final root = CliBinarySupport.findRoot();
    final directory = Directory.systemTemp.createTempSync('litzy-cli-transfer');
    addTearDown(() => directory.deleteSync(recursive: true));
    final executable = await CliBinarySupport.compile(root, directory);
    CliBinarySupport.seedProfile(directory, root);
    final database = '${directory.path}${Platform.pathSeparator}litzy.db';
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

    final result = await CliBinarySupport.run(executable, root, [
      '--database',
      database,
      'transfer',
      '--root',
      directory.path,
      '--trigger',
      'folder',
    ]);

    expect(result.exitCode, 0, reason: result.stderr as String);
    expect(CliBinarySupport.jsonObject(result.stdout), {
      'imported': 2,
      'exported': 2,
    });
    final exported = File(
      '${directory.path}${Platform.pathSeparator}exported'
      '${Platform.pathSeparator}local-mbox-1.mbox',
    ).readAsStringSync();
    expect(exported, contains('Message-ID: <watch1@example.invalid>'));
  });

  test('the compiled CLI binary reports the governed plugin surface', () async {
    final root = CliBinarySupport.findRoot();
    final directory = Directory.systemTemp.createTempSync('litzy-cli-plugins');
    addTearDown(() => directory.deleteSync(recursive: true));
    final executable = await CliBinarySupport.compile(root, directory);

    final result = await CliBinarySupport.run(executable, root, ['plugins']);

    expect(result.exitCode, 0, reason: result.stderr as String);
    final forbidden = PluginSchema.loadFromWorkspace().strings(
      PluginSchemaKeys.forbiddenCapabilityValues,
    );
    final permitted = CliBinarySupport.jsonList(
      result.stdout,
      'permittedCapabilities',
    );
    final declarations = CliBinarySupport.jsonList(
      result.stdout,
      'declarations',
    );

    expect(declarations, isNotEmpty);
    expect(permitted, isNotEmpty);
    expect(permitted, everyElement(isNot(isIn(forbidden))));
    for (final entry in declarations) {
      final declaration = entry! as Map<String, Object?>;
      expect(declaration['id'], isA<String>());
      expect(declaration['kind'], isA<String>());
      expect(declaration['trustMode'], isA<String>());
      expect(declaration['capabilities'], everyElement(isNot(isIn(forbidden))));
    }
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
