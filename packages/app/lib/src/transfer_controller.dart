/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Drives the local transfer surface between the GUI and the typed port.
///
/// Every published sentence comes from the Fluent catalogue and transfer
/// failures stay typed, as required by R11, R48 and R64.
library;

import 'package:flutter/foundation.dart';
import 'package:l10n/l10n.dart';
import 'package:protocol/protocol.dart';

import 'transfer_source.dart';
import 'transfer_source_exception.dart';
import 'transfer_state.dart';

/// Publishes one local transfer session at a time.
final class TransferController {
  static const String _noMessage = '';

  /// Creates a controller over [source] with localized [messages].
  TransferController(this.source, this.messages);

  /// Typed transfer operations provided by the engine.
  final TransferSource source;

  /// Localized text published to the transfer surface.
  final AppMessages messages;

  /// Published snapshot of the current transfer state.
  final ValueNotifier<TransferState> state = ValueNotifier((
    message: _noMessage,
    busy: false,
    imported: 0,
    exported: 0,
  ));

  /// Runs folder-triggered rules through the typed port.
  Future<void> runFolder() => run(TransferTrigger.folder);

  /// Runs sync-triggered rules through the typed port.
  Future<void> runSync() => run(TransferTrigger.sync);

  /// Runs the rules selected by [trigger] and publishes the result.
  Future<void> run(TransferTrigger trigger) async {
    _busy();
    try {
      final result = await source.run(trigger);
      state.value = (
        message: messages.transferResult(result.imported, result.exported),
        busy: false,
        imported: result.imported,
        exported: result.exported,
      );
    } on TransferSourceException {
      _fail();
    }
  }

  /// Releases the published notifier.
  void dispose() => state.dispose();

  void _busy() {
    state.value = (
      message: _noMessage,
      busy: true,
      imported: state.value.imported,
      exported: state.value.exported,
    );
  }

  void _fail() {
    state.value = (
      message: messages.transferError,
      busy: false,
      imported: state.value.imported,
      exported: state.value.exported,
    );
  }
}
