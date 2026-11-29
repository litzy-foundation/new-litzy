/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Immutable state published by the GUI transfer controller.
library;

/// Snapshot of one local transfer session.
typedef TransferState = ({
  String message,
  bool busy,
  int imported,
  int exported,
});
