/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:io';

import 'package:core/core.dart';
import 'package:test/test.dart';

Directory _workspaceRoot() {
  var directory = Directory.current;
  while (true) {
    final resource = File.fromUri(
      directory.uri.resolve(SeparatorResources.workspaceResourcePath),
    );
    if (resource.existsSync()) return directory;
    final parent = directory.parent;
    if (parent.path == directory.path) {
      throw StateError('the workspace root is missing');
    }
    directory = parent;
  }
}

void main() {
  final root = _workspaceRoot();

  test('the version closeout documents and template are versioned', () {
    for (final relative in <String>[
      'CHANGELOG.md',
      'docs/changelog-template.md',
      'docs/version-closeout.md',
      'docs/adr/adr-0036-version-closeout-and-changelog.md',
      'docs/adr/adr-0037-named-markers-instead-of-wildcards.md',
    ]) {
      expect(File.fromUri(root.uri.resolve(relative)).existsSync(), isTrue);
    }
    final workflow = File.fromUri(
      root.uri.resolve('.github/workflows/release.yml'),
    ).readAsStringSync();
    expect(workflow, contains('body_path: release-news.md'));
    expect(workflow, isNot(contains('generate_release_notes')));
  });

  test('the release news tool declares no hardcoded values in source', () {
    final source = File.fromUri(root.uri.resolve('tool/version_news.dart'))
        .readAsStringSync();
    final declaration = RegExp(r"const String \w+ = '[^']*';");

    expect(
      declaration.hasMatch(source),
      isFalse,
      reason: 'R72 requires behavioural values in versioned YAML',
    );
  });

  test('the declarative resource supplies every release news value', () {
    final resources = SeparatorResources.current;
    for (final key in <List<String>>[
      SeparatorKeys.versionNewsVersionOption,
      SeparatorKeys.versionNewsChangelogOption,
      SeparatorKeys.versionNewsDefaultChangelog,
      SeparatorKeys.versionNewsVersionHeadingPrefix,
      SeparatorKeys.versionNewsSectionHeadingPrefix,
      SeparatorKeys.versionNewsTagPrefix,
    ]) {
      expect(resources.text(key), isNotEmpty, reason: '$key is missing');
    }
  });

  test('the news extractor publishes only the requested version', () async {
    final directory = Directory.systemTemp.createTempSync('litzy-news');
    addTearDown(() => directory.deleteSync(recursive: true));
    final changelog = File(
      '${directory.path}${Platform.pathSeparator}CHANGELOG.md',
    );
    changelog.writeAsStringSync(
      '# Changelog\n\n'
      '## Unreleased\n\nNothing released.\n\n'
      '## Version 1.0.0 — 2026-12-01\n\nFirst release.\n\n'
      '## Version 0.9.0 — 2026-11-01\n\nPreview release.\n',
    );
    final result = await Process.run(Platform.resolvedExecutable, <String>[
      'tool/version_news.dart',
      '--version',
      '1.0.0',
      '--changelog',
      changelog.path,
    ], workingDirectory: root.path);

    expect(result.exitCode, 0, reason: result.stderr as String);
    expect(result.stdout, contains('## Version 1.0.0 — 2026-12-01'));
    expect(result.stdout, contains('First release.'));
    expect(result.stdout, isNot(contains('Preview release.')));
  });

  test('the news extractor accepts the tag form with a leading v', () async {
    final directory = Directory.systemTemp.createTempSync('litzy-news-tag');
    addTearDown(() => directory.deleteSync(recursive: true));
    final changelog = File(
      '${directory.path}${Platform.pathSeparator}CHANGELOG.md',
    );
    changelog.writeAsStringSync(
      '# Changelog\n\n## Version 1.0.0 — 2026-12-01\n\nFirst release.\n',
    );
    final result = await Process.run(Platform.resolvedExecutable, <String>[
      'tool/version_news.dart',
      '--version',
      'v1.0.0',
      '--changelog',
      changelog.path,
    ], workingDirectory: root.path);

    expect(result.exitCode, 0, reason: result.stderr as String);
    expect(result.stdout, contains('## Version 1.0.0 — 2026-12-01'));
  });

  test('the news extractor rejects an unknown version', () async {
    final result = await Process.run(Platform.resolvedExecutable, <String>[
      'tool/version_news.dart',
      '--version',
      '9.9.9',
    ], workingDirectory: root.path);

    expect(result.exitCode, isNot(0));
    expect(result.stderr, contains('no entry for 9.9.9'));
  });
}
