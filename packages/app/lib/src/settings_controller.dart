/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Reads non-secret settings from the typed account and list ports.
///
/// Credentials never enter this controller: only counts and localized status
/// are published, as required by R18 and R37.
library;

import 'package:flutter/foundation.dart';
import 'package:l10n/l10n.dart';

import 'account_source.dart';
import 'settings_state.dart';
import 'source_source.dart';

/// Publishes a settings snapshot built from typed ports.
final class SettingsController {
  static const String _noMessage = '';

  /// Creates a controller over the optional account and list ports.
  SettingsController({this.accounts, this.sources, required this.messages});

  /// Port that lists stored accounts without revealing credentials.
  final AccountSource? accounts;

  /// Port that lists user-owned mailing lists.
  final SourceSource? sources;

  /// Localized text published to the settings surface.
  final AppMessages messages;

  /// Published snapshot of the current settings.
  final ValueNotifier<SettingsState> state = ValueNotifier(const (
    accountCount: 0,
    listCount: 0,
    channelCount: 0,
    message: _noMessage,
  ));

  /// Reads the ports and publishes counts for [channelCount].
  Future<void> refresh({int channelCount = 0}) async {
    final accountCount = await _count(accounts?.accounts);
    final listCount = await _count(sources?.sources);
    final failed = accountCount == null || listCount == null;
    state.value = (
      accountCount: accountCount ?? 0,
      listCount: listCount ?? 0,
      channelCount: channelCount,
      message: failed ? messages.settingsError : _noMessage,
    );
  }

  /// Releases the published notifier.
  void dispose() => state.dispose();

  Future<int?> _count(Future<List<Object>> Function()? operation) async {
    if (operation == null) return 0;
    try {
      return (await operation()).length;
    } on Object {
      return null;
    }
  }
}
