/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:app/app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_test_helpers.dart';
import 'fake_reading_source.dart';
import 'fake_source_source.dart';
import 'fake_transfer_source.dart';
import 'inert_engine.dart';

void main() {
  initializeAppTests();

  testWidgets('the root app loads the fake source and closes its engine', (
    tester,
  ) async {
    final bundle = testBundle();
    final engine = InertEngine();
    final source = FakeReadingSource(
      channelViews: [defaultGitChannel()],
      threadSummaries: fixtureSummaries(),
    );

    await tester.pumpWidget(
      LitzyApp(engine: engine, source: source, bundle: bundle),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ReadingShell), findsOneWidget);
    expect(find.text(bundle.messages.channelsTitle), findsOneWidget);
    expect(find.text(bundle.messages.ownThreads), findsOneWidget);
    expect(find.text(bundle.messages.unreadMail), findsOneWidget);
    expect(find.text(bundle.messages.awaitingReply), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));

    expect(engine.closeCount, 1);
  });

  testWidgets('the root app opens user-owned list management', (tester) async {
    final bundle = testBundle();
    final engine = InertEngine();
    final source = FakeReadingSource(
      channelViews: [defaultGitChannel()],
      threadSummaries: fixtureSummaries(),
    );

    await tester.pumpWidget(
      LitzyApp(
        engine: engine,
        source: source,
        sourceSource: FakeSourceSource(),
        bundle: bundle,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open.sources')));
    await tester.pumpAndSettle();

    expect(find.byType(SourcesScreen), findsOneWidget);
    expect(find.text(bundle.messages.sourcesTitle), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));

    expect(engine.closeCount, 1);
  });

  testWidgets('the root app opens the settings baseline', (tester) async {
    final bundle = testBundle();
    final engine = InertEngine();
    final source = FakeReadingSource(
      channelViews: [defaultGitChannel()],
      threadSummaries: fixtureSummaries(),
    );

    await tester.pumpWidget(
      LitzyApp(
        engine: engine,
        source: source,
        sourceSource: FakeSourceSource(),
        transferSource: FakeTransferSource(),
        bundle: bundle,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open.settings')));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byKey(const Key('settings.sync-retry')), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));

    expect(engine.closeCount, 1);
  });

  testWidgets('the root app opens the local transfer surface', (tester) async {
    final bundle = testBundle();
    final engine = InertEngine();
    final source = FakeReadingSource(
      channelViews: [defaultGitChannel()],
      threadSummaries: fixtureSummaries(),
    );

    await tester.pumpWidget(
      LitzyApp(
        engine: engine,
        source: source,
        transferSource: FakeTransferSource(),
        bundle: bundle,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('open.transfers')));
    await tester.pumpAndSettle();

    expect(find.byType(TransferScreen), findsOneWidget);
    expect(find.text(bundle.messages.transferTitle), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));

    expect(engine.closeCount, 1);
  });
}
