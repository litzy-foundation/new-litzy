/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:app/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:l10n/l10n.dart';
import 'package:protocol/protocol.dart';

import 'app_test_helpers.dart';
import 'fake_transfer_source.dart';

void main() {
  initializeAppTests();

  final messages = AppMessages(
    FluentCatalog.parse(resourceText('data/l10n/en.ftl')),
  );

  test('a folder pass publishes the localized counts', () async {
    final source = FakeTransferSource(imported: 3, exported: 1);
    final controller = TransferController(source, messages);
    addTearDown(controller.dispose);

    await controller.runFolder();

    expect(source.triggers, <TransferTrigger>[TransferTrigger.folder]);
    expect(controller.state.value.busy, isFalse);
    expect(controller.state.value.imported, 3);
    expect(controller.state.value.exported, 1);
    expect(controller.state.value.message, messages.transferResult(3, 1));
  });

  test('a sync pass sends the sync trigger', () async {
    final source = FakeTransferSource();
    final controller = TransferController(source, messages);
    addTearDown(controller.dispose);

    await controller.runSync();

    expect(source.triggers, <TransferTrigger>[TransferTrigger.sync]);
  });

  test('a typed failure publishes the localized error', () async {
    final source = FakeTransferSource()..fail = true;
    final controller = TransferController(source, messages);
    addTearDown(controller.dispose);

    await controller.run(TransferTrigger.folder);

    expect(controller.state.value.busy, isFalse);
    expect(controller.state.value.message, messages.transferError);
    expect(controller.state.value.imported, 0);
  });
}
