/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:async';
import 'dart:io';

import 'package:app/app.dart';
import 'package:engine/engine.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:protocol/protocol.dart';
import 'package:security/security.dart';

Future<Directory> _acceptanceDirectory() async {
  final support = await getApplicationSupportDirectory();
  final directory = Directory(
    '${support.path}${Platform.pathSeparator}litzy_acceptance_'
    '${DateTime.now().microsecondsSinceEpoch}',
  );
  return directory.create(recursive: true);
}

Future<({String channelId, int topicCount})> _seedProfile(
  Directory directory,
) async {
  final catalogueFile =
      File('${directory.path}${Platform.pathSeparator}lists.yaml')
        ..writeAsStringSync(
          await rootBundle.loadString('data/fixtures/catalog.yaml'),
        );
  final source = CatalogLoader.load(catalogueFile.path)
      .singleWhere((candidate) => candidate.id == 'git');
  final channel = ChannelMapper.fromSource(source);
  final databasePath = '${directory.path}${Platform.pathSeparator}litzy.db';
  final database = LocalDatabase.open(databasePath);
  ListMessageIngestor(
    database: database,
    blobs: LocalBlobStore(
      Directory('${directory.path}${Platform.pathSeparator}blobs'),
    ),
  ).ingest(
    channel,
    LocalMailParser.parseMbox(
      await rootBundle.loadString('data/fixtures/git_public_inbox_thread.mbox'),
    ),
  );
  final topicCount = database.threadSummaries().length;
  database.close();
  return (channelId: channel.id, topicCount: topicCount);
}

Future<EngineClient> _openEngine(
  String databasePath,
  AppStartupResources startup,
) async {
  final engine = await EngineClient.start(
    sqlResources: startup.sqlResources,
    separatorSource: startup.separatorSource,
  );
  final opened = await engine.send(
    OpenProfileRequest(AppRequestKeys.openProfile, databasePath),
  );
  if (opened is ErrorResponse) {
    await engine.close();
    throw StateError('${opened.code}: ${opened.message}');
  }
  if (opened is! AckResponse) {
    await engine.close();
    throw StateError(AppRequestKeys.unexpectedResponse);
  }
  return engine;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the compiled mobile client loads a real Git profile', (
    tester,
  ) async {
    final startup = await AppStartupResources.load();
    final directory = await _acceptanceDirectory();
    addTearDown(() => directory.deleteSync(recursive: true));
    final profile = await _seedProfile(directory);
    final databasePath = '${directory.path}${Platform.pathSeparator}litzy.db';
    final engine = await _openEngine(databasePath, startup);
    addTearDown(() => engine.close());
    final loaded = Completer<ReadingState>();
    final bundle = await AppBundle.load();

    await tester.pumpWidget(
      LitzyApp(
        engine: engine,
        source: EngineReadingSource(engine),
        bundle: bundle,
        onLoaded: (state) => loaded.complete(state),
      ),
    );
    final state =
        await tester.runAsync(
          () => loaded.future.timeout(const Duration(seconds: 30)),
        ) ??
        (throw StateError(
          'the compiled client did not publish a loaded state',
        ));
    await tester.pumpAndSettle();

    expect(
      state.channels.map((channel) => channel.id),
      contains(profile.channelId),
    );
    expect(state.threads, hasLength(profile.topicCount));
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
  });

  testWidgets(
    'the compiled mobile client opens account setup without an account',
    (tester) async {
      final startup = await AppStartupResources.load();
      final directory = await _acceptanceDirectory();
      addTearDown(() => directory.deleteSync(recursive: true));
      final databasePath = '${directory.path}${Platform.pathSeparator}litzy.db';
      LocalDatabase.open(databasePath).close();
      final engine = await _openEngine(databasePath, startup);
      addTearDown(() => engine.close());
      final setup = Completer<void>();
      final bundle = await AppBundle.load();

      await tester.pumpWidget(
        LitzyApp(
          engine: engine,
          source: EngineReadingSource(engine),
          accountSource: EngineAccountSource(engine),
          vault: const CredentialVault(
            store: FlutterSecureStorageStore(),
            providers: [],
          ),
          bundle: bundle,
          onSetupRequired: () => setup.complete(),
        ),
      );
      await tester.runAsync(
        () => setup.future.timeout(const Duration(seconds: 30)),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    },
  );
}
