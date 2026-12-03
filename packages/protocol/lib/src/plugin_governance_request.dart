/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Asks the engine for the governed plugin surface of this installation.
///
/// R19 and R22 put sources, filters and local agents behind one surface, and
/// ADR-0048 makes that surface reachable from both front-ends through the typed
/// engine contract rather than from engine internals alone.
final class PluginGovernanceRequest extends LmlpRequest {
  /// Creates a plugin governance request.
  const PluginGovernanceRequest(super.id);
}
