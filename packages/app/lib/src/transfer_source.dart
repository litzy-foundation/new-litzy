/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Typed port through which the GUI starts declarative transfer passes.
library;

import 'package:protocol/protocol.dart';

/// Starts local transfer rules without exposing mailbox credentials.
abstract interface class TransferSource {
  /// Runs the rules selected by [trigger] in the open profile.
  Future<TransferRulesResponse> run(TransferTrigger trigger);
}
