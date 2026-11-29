/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Asks the engine to run declarative transfer rules for one trigger.
final class RunTransferRulesRequest extends LmlpRequest {
  /// Creates a request for the profile rooted at [rootPath].
  const RunTransferRulesRequest(super.id, this.rootPath, this.trigger);

  /// Root folder of the local profile that owns watched folders.
  final String rootPath;

  /// Event that selects which rules run.
  final TransferTrigger trigger;
}
