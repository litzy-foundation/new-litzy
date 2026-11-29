/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Event that starts a declarative transfer pass.
enum TransferTrigger {
  /// Inspect a watched local folder.
  folder,

  /// Inspect watched folders after a completed synchronisation.
  sync,
}
