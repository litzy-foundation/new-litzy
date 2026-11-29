/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// In-memory transfer port used by widget and controller tests of the GUI.
library;

import 'package:app/app.dart';
import 'package:protocol/protocol.dart';

/// Records transfer triggers without starting an engine.
final class FakeTransferSource implements TransferSource {
  /// Creates a source that returns the given counts for every pass.
  FakeTransferSource({this.imported = 2, this.exported = 2});

  /// Count reported as newly persisted messages.
  final int imported;

  /// Count reported as included in verified exports.
  final int exported;

  /// Triggers received by this source in order.
  final List<TransferTrigger> triggers = <TransferTrigger>[];

  /// When true, every pass fails with a typed test error.
  bool fail = false;

  @override
  Future<TransferRulesResponse> run(TransferTrigger trigger) async {
    triggers.add(trigger);
    if (fail) {
      throw const TransferSourceException('test_failure', 'failed');
    }
    return TransferRulesResponse('test', imported, exported);
  }
}
