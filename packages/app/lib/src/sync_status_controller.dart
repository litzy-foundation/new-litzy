/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Publishes sync status and retries sync-triggered local rules.
///
/// The controller uses the same typed transfer port as the transfer surface,
/// so the status card never constructs a request or interprets raw responses.
library;

import 'package:flutter/foundation.dart';
import 'package:l10n/l10n.dart';
import 'package:protocol/protocol.dart';

import 'transfer_source.dart';
import 'transfer_source_exception.dart';
import 'sync_status_state.dart';

/// Publishes one local sync session at a time.
final class SyncStatusController {
  /// Creates a controller over [source] with localized [messages].
  SyncStatusController(this.source, this.messages)
    : state = ValueNotifier((
        stage: SyncStage.idle,
        message: messages.syncIdle,
        imported: 0,
        exported: 0,
      ));

  /// Typed port used to run sync-triggered rules.
  final TransferSource source;

  /// Localized text published to the status card.
  final AppMessages messages;

  /// Published snapshot of the current sync state.
  final ValueNotifier<SyncStatusState> state;

  /// Runs sync rules again and publishes the localized result.
  Future<void> retry() async {
    state.value = (
      stage: SyncStage.running,
      message: messages.syncRunning,
      imported: state.value.imported,
      exported: state.value.exported,
    );
    try {
      final result = await source.run(TransferTrigger.sync);
      state.value = (
        stage: SyncStage.success,
        message: messages.syncSucceeded(result.imported, result.exported),
        imported: result.imported,
        exported: result.exported,
      );
    } on TransferSourceException {
      state.value = (
        stage: SyncStage.failed,
        message: messages.syncFailed,
        imported: state.value.imported,
        exported: state.value.exported,
      );
    }
  }

  /// Releases the published notifier.
  void dispose() => state.dispose();
}
