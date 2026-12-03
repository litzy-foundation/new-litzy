/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:io';

import 'package:core/core.dart';
import 'package:protocol/protocol.dart';
import 'package:security/security.dart';

import 'app_request_keys.dart';
import 'plugin_governance_state.dart';
import 'reading_state.dart';
import 'settings_state.dart';
import 'sync_status_state.dart';

String _keyValue(String key, Object value) {
  final separator = SeparatorResources.current.text(
    SeparatorKeys.formatKeyValueSeparator,
  );
  return '$key$separator$value';
}

/// Emits machine-readable proof that a compiled client loaded a real profile.
///
/// ADR-0023 requires the agent to launch every binary it builds. The output is
/// made of keys and values rather than localized interface text, so it can be
/// asserted without depending on rendering or language.
final class AcceptanceReporter {
  /// Creates a reporter that writes only when acceptance output is enabled.
  const AcceptanceReporter(this.enabled);

  /// Whether machine-readable output is requested.
  final bool enabled;

  /// Reports the state published after the first load completes.
  void report(ReadingState state) {
    if (!enabled) return;
    stdout.writeln(AppRequestKeys.ready);
    for (final channel in state.channels) {
      stdout.writeln(_keyValue(AppRequestKeys.channel, channel.id));
    }
    stdout.writeln(_keyValue(AppRequestKeys.topics, state.threads.length));
  }

  /// Reports the counts of one acceptance transfer through the real engine.
  void reportTransfer(TransferRulesResponse result) {
    if (!enabled) return;
    stdout.writeln(_keyValue(AppRequestKeys.transferImported, result.imported));
    stdout.writeln(_keyValue(AppRequestKeys.transferExported, result.exported));
  }

  /// Reports the non-secret baseline shown by the compiled settings surface.
  void reportSettings(SettingsState state, String style, SyncStage stage) {
    if (!enabled) return;
    stdout.writeln(AppRequestKeys.settings);
    stdout.writeln(_keyValue(AppRequestKeys.settingsStyle, style));
    stdout.writeln(
      _keyValue(AppRequestKeys.settingsAccounts, state.accountCount),
    );
    stdout.writeln(_keyValue(AppRequestKeys.settingsLists, state.listCount));
    stdout.writeln(
      _keyValue(AppRequestKeys.settingsChannels, state.channelCount),
    );
    stdout.writeln(_keyValue(AppRequestKeys.settingsSync, stage.name));
  }

  /// Reports the governed plugin surface read by the compiled client.
  void reportPluginGovernance(PluginGovernanceState state) {
    if (!enabled) return;
    stdout.writeln(AppRequestKeys.pluginGovernance);
    for (final declaration in state.declarations) {
      stdout.writeln(
        _keyValue(AppRequestKeys.pluginDeclaration, declaration.identifier),
      );
    }
    for (final capability in state.permittedCapabilities) {
      stdout.writeln(
        _keyValue(AppRequestKeys.pluginCapability, capability.value),
      );
    }
    stdout.writeln(
      _keyValue(
        AppRequestKeys.pluginDeclarationCount,
        state.declarations.length,
      ),
    );
  }

  /// Reports that the client opened account setup instead of the reader.
  void reportSetupRequired() {
    if (!enabled) return;
    stdout.writeln(AppRequestKeys.setupRequired);
  }

  /// Reports one non-secret OAuth status from a compiled setup flow.
  void reportOAuthStatus(OAuthFrontendStatus status) {
    if (!enabled) return;
    stdout.writeln(_keyValue(AppRequestKeys.oauthStage, status.code));
    if (status.failureCode != null) {
      stdout.writeln(
        _keyValue(AppRequestKeys.oauthFailure, status.failureCode!),
      );
    }
  }

  /// Reports a startup exception when acceptance output is enabled.
  void reportFailure(Object error) {
    if (!enabled) return;
    stderr.writeln(_keyValue(AppRequestKeys.failure, error));
  }

  /// Reports the status of one named acceptance phase.
  void reportPhase(String phase, String status, [Object? error]) {
    if (!enabled) return;
    final separator = SeparatorResources.current.text(SeparatorKeys.textColon);
    stdout.writeln(
      _keyValue(AppRequestKeys.acceptancePhase, '$phase$separator$status'),
    );
    if (error != null) reportFailure(error);
  }
}
