/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Drives the plugin governance surface between the GUI and the typed port.
///
/// Only metadata is published: no executable plugin code and no secret enters
/// the presentation state, as R18, R19 and ADR-0011 require.
library;

import 'package:flutter/foundation.dart';
import 'package:l10n/l10n.dart';
import 'package:protocol/protocol.dart';

import 'plugin_governance_source.dart';
import 'plugin_governance_source_exception.dart';
import 'plugin_governance_state.dart';

/// Publishes one read of the governed plugin surface at a time.
final class PluginGovernanceController {
  static const String _noMessage = '';

  /// Creates a controller over [source] with localized [messages].
  PluginGovernanceController(this.source, this.messages);

  /// Typed governance read provided by the engine.
  final PluginGovernanceSource source;

  /// Localized text published to the governance surface.
  final AppMessages messages;

  /// Published snapshot of the last read.
  final ValueNotifier<PluginGovernanceState> state =
      ValueNotifier<PluginGovernanceState>((
        declarations: const <PluginDeclaration>[],
        permittedCapabilities: const <PluginCapability>[],
        message: _noMessage,
        busy: false,
      ));

  /// Reads the surface through the typed port and publishes the result.
  Future<void> load() async {
    final current = state.value;
    state.value = (
      declarations: current.declarations,
      permittedCapabilities: current.permittedCapabilities,
      message: _noMessage,
      busy: true,
    );
    try {
      final view = await source.governance();
      state.value = (
        declarations: view.declarations,
        permittedCapabilities: view.permittedCapabilities,
        message: _noMessage,
        busy: false,
      );
    } on PluginGovernanceSourceException {
      state.value = (
        declarations: current.declarations,
        permittedCapabilities: current.permittedCapabilities,
        message: messages.pluginsError,
        busy: false,
      );
    }
  }

  /// Releases the published notifier.
  void dispose() => state.dispose();
}
