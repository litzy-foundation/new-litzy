/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:app/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:protocol/protocol.dart';

import 'app_test_helpers.dart';
import 'fake_transfer_source.dart';

void main() {
  initializeAppTests();

  testWidgets('settings shows declarative tokens and empty profile states', (
    tester,
  ) async {
    final bundle = testBundle();
    final controller = SettingsController(messages: bundle.messages);
    addTearDown(controller.dispose);
    await controller.refresh();

    await tester.pumpWidget(
      MaterialApp(
        home: SettingsScreen(controller: controller, theme: bundle.theme),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text(bundle.messages.settingsTitle), findsOneWidget);
    expect(find.text(bundle.messages.settingsAccountsCount(0)), findsOneWidget);
    expect(find.text(bundle.messages.settingsListsCount(0)), findsOneWidget);
    expect(find.text(bundle.messages.settingsChannelsCount(0)), findsOneWidget);
    expect(find.byKey(const Key('settings.lists-empty')), findsOneWidget);
    expect(find.byKey(const Key('settings.channels-empty')), findsOneWidget);
    expect(
      find.text(
        bundle.messages.settingsTokens(
          style: bundle.theme.styleName,
          spacing: bundle.theme.spacingUnit.toStringAsFixed(1),
          radius: bundle.theme.cardRadius.toStringAsFixed(1),
          scale: bundle.theme.bodyTextScale.toString(),
        ),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('settings.sync-retry')), findsNothing);
  });

  testWidgets('the sync card retries through the typed port', (tester) async {
    final bundle = testBundle();
    final controller = SettingsController(messages: bundle.messages);
    final source = FakeTransferSource(imported: 2, exported: 3);
    final sync = SyncStatusController(source, bundle.messages);
    addTearDown(controller.dispose);
    addTearDown(sync.dispose);
    await controller.refresh(channelCount: 1);

    await tester.pumpWidget(
      MaterialApp(
        home: SettingsScreen(
          controller: controller,
          theme: bundle.theme,
          sync: sync,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(bundle.messages.syncIdle), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings.sync-retry')));
    await tester.pumpAndSettle();

    expect(find.text(bundle.messages.syncSucceeded(2, 3)), findsOneWidget);
    expect(source.triggers, <TransferTrigger>[TransferTrigger.sync]);
  });
}
