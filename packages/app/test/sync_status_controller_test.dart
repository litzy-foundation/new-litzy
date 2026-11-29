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

  test('retry runs sync rules and publishes the localized result', () async {
    final source = FakeTransferSource(imported: 4, exported: 1);
    final controller = SyncStatusController(source, messages);
    addTearDown(controller.dispose);

    expect(controller.state.value.stage, SyncStage.idle);
    expect(controller.state.value.message, messages.syncIdle);

    await controller.retry();

    expect(source.triggers, <TransferTrigger>[TransferTrigger.sync]);
    expect(controller.state.value.stage, SyncStage.success);
    expect(controller.state.value.imported, 4);
    expect(controller.state.value.exported, 1);
    expect(controller.state.value.message, messages.syncSucceeded(4, 1));
  });

  test('a typed failure publishes a retryable status', () async {
    final source = FakeTransferSource()..fail = true;
    final controller = SyncStatusController(source, messages);
    addTearDown(controller.dispose);

    await controller.retry();

    expect(controller.state.value.stage, SyncStage.failed);
    expect(controller.state.value.message, messages.syncFailed);
  });
}
