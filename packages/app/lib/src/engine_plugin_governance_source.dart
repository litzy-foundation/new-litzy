/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Engine-backed implementation of the GUI plugin governance port.
///
/// Each read is one typed LMLP request over the in-process bus, as required by
/// R32 and ADR-0048. No executable code or secret crosses that bus.
library;

import 'package:protocol/protocol.dart';

import 'app_request_keys.dart';
import 'plugin_governance_source.dart';
import 'plugin_governance_source_exception.dart';
import 'plugin_governance_view.dart';

/// Reads the governed plugin surface from the embedded engine.
final class EnginePluginGovernanceSource implements PluginGovernanceSource {
  /// Creates a source over [engine].
  const EnginePluginGovernanceSource(this.engine);

  /// Engine that answers the typed governance request.
  final LmlpEngine engine;

  @override
  Future<PluginGovernanceView> governance() async {
    final response = await engine.send(
      PluginGovernanceRequest(AppRequestKeys.pluginGovernance),
    );
    return switch (response) {
      PluginGovernanceResponse(
        :final declarations,
        :final permittedCapabilities,
      ) =>
        (
          declarations: declarations,
          permittedCapabilities: permittedCapabilities,
        ),
      ErrorResponse(:final code, :final message) =>
        throw PluginGovernanceSourceException(code, message),
      _ => throw PluginGovernanceSourceException(
        AppRequestKeys.unexpectedResponse,
        'the engine returned an unexpected governance response',
      ),
    };
  }
}
