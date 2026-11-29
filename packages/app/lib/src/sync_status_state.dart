/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Immutable state published by the GUI sync status controller.
library;

/// Stage of the most recent local sync pass.
enum SyncStage {
  /// No pass has run in this session.
  idle,

  /// A pass is in flight.
  running,

  /// A pass completed through the typed port.
  success,

  /// A pass failed with a typed error.
  failed,
}

/// Status of one local sync pass, with localized text and typed counts.
typedef SyncStatusState = ({
  SyncStage stage,
  String message,
  int imported,
  int exported,
});
