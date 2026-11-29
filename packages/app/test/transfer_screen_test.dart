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

  testWidgets('the transfer surface explains that nothing is deleted', (
    tester,
  ) async {
    final bundle = testBundle();
    final source = FakeTransferSource();
    final controller = TransferController(source, bundle.messages);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: TransferScreen(controller: controller, theme: bundle.theme),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(bundle.messages.transferTitle), findsOneWidget);
    expect(find.text(bundle.messages.transferDescription), findsOneWidget);
  });

  testWidgets('each action runs only its own trigger', (tester) async {
    final bundle = testBundle();
    final source = FakeTransferSource();
    final controller = TransferController(source, bundle.messages);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: TransferScreen(controller: controller, theme: bundle.theme),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('transfer.folder')));
    await tester.pumpAndSettle();

    expect(source.triggers, <TransferTrigger>[TransferTrigger.folder]);
    expect(find.text(bundle.messages.transferResult(2, 2)), findsOneWidget);

    await tester.tap(find.byKey(const Key('transfer.sync')));
    await tester.pumpAndSettle();

    expect(source.triggers, <TransferTrigger>[
      TransferTrigger.folder,
      TransferTrigger.sync,
    ]);
  });

  testWidgets('a failed pass shows the localized error', (tester) async {
    final bundle = testBundle();
    final source = FakeTransferSource()..fail = true;
    final controller = TransferController(source, bundle.messages);
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: TransferScreen(controller: controller, theme: bundle.theme),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('transfer.folder')));
    await tester.pumpAndSettle();

    expect(find.text(bundle.messages.transferError), findsOneWidget);
  });
}
