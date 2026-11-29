/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Shared helpers for compiled CLI acceptance tests.
///
/// The helpers locate the workspace, build the shipped binary, seed a real
/// profile from the recorded Git fixture and decode the typed JSON output that
/// the binary prints. They keep binary paths and runtime state outside Dart
/// source, as required by R47 and ADR-0023.
library;

import 'dart:convert';
import 'dart:io';

import 'package:engine/engine.dart';

/// Operations shared by the compiled CLI acceptance tests.
final class CliBinarySupport {
  const CliBinarySupport._();

  /// Finds the workspace root that declares the CLI package.
  static Directory findRoot() {
    var directory = Directory.current;
    while (true) {
      final manifest = File(
        '${directory.path}${Platform.pathSeparator}pubspec.yaml',
      );
      if (manifest.existsSync() &&
          manifest.readAsStringSync().contains('- packages/cli')) {
        return directory;
      }
      final parent = directory.parent;
      if (parent.path == directory.path) {
        throw StateError('the Litzy root was not found');
      }
      directory = parent;
    }
  }

  /// Reads a declarative fixture from the workspace data directory.
  static String fixture(Directory root, String name) => File(
    '${root.path}${Platform.pathSeparator}data${Platform.pathSeparator}'
    'fixtures${Platform.pathSeparator}$name',
  ).readAsStringSync();

  /// Builds the CLI binary into a temporary directory.
  static Future<File> compile(Directory root, Directory directory) async {
    final output = Directory('${directory.path}${Platform.pathSeparator}build');
    final result = await Process.run(Platform.resolvedExecutable, [
      'build',
      'cli',
      '-o',
      output.path,
      '-t',
      'packages/cli/bin/litzy.dart',
      '--root-package',
      'cli',
    ], workingDirectory: root.path);
    expectExitCode(result);
    final name = Platform.isWindows ? 'litzy.exe' : 'litzy';
    return File(
      '${output.path}${Platform.pathSeparator}bundle${Platform.pathSeparator}'
      'bin${Platform.pathSeparator}$name',
    );
  }

  /// Seeds a real SQLite profile and content addressed blobs from the fixture.
  static void seedProfile(Directory directory, Directory root) {
    final catalogue = File(
      '${root.path}${Platform.pathSeparator}data${Platform.pathSeparator}'
      'fixtures${Platform.pathSeparator}catalog.yaml',
    ).path;
    final source = CatalogLoader.load(catalogue)
        .singleWhere((candidate) => candidate.id == 'git');
    final channel = ChannelMapper.fromSource(source);
    final database = LocalDatabase.open(
      '${directory.path}${Platform.pathSeparator}litzy.db',
    );
    ListMessageIngestor(
      database: database,
      blobs: LocalBlobStore(
        Directory('${directory.path}${Platform.pathSeparator}blobs'),
      ),
    ).ingest(
      channel,
      LocalMailParser.parseMbox(fixture(root, 'git_public_inbox_thread.mbox')),
    );
    database.close();
  }

  /// Decodes one JSON object printed by the compiled binary.
  static Map<String, Object?> jsonObject(Object? text) =>
      jsonDecode(text! as String) as Map<String, Object?>;

  /// Decodes one named list from a JSON object printed by the binary.
  static List<Object?> jsonList(Object? text, String key) =>
      jsonObject(text)[key] as List<Object?>;

  /// Runs the compiled binary once with the supplied arguments.
  static Future<ProcessResult> run(
    File executable,
    Directory root,
    List<String> arguments, {
    Map<String, String>? environment,
  }) => Process.run(
    executable.path,
    arguments,
    workingDirectory: root.path,
    environment: environment,
  );

  /// Fails with the compiler or process error when a build does not succeed.
  static void expectExitCode(ProcessResult result) {
    if (result.exitCode != 0) {
      throw StateError(result.stderr as String);
    }
  }
}
