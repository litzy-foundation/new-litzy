/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Settings surface of the Flutter client.
///
/// Only non-secret counts and declarative style tokens are shown. The sync
/// card reuses the typed transfer port through a dedicated status controller.
library;

import 'package:material_ui/material_ui.dart';

import 'settings_controller.dart';
import 'settings_state.dart';
import 'sync_status_controller.dart';
import 'sync_status_state.dart';
import 'theme_config.dart';

/// Surface that presents the local profile and declarative style tokens.
final class SettingsScreen extends StatelessWidget {
  /// Creates a settings surface with optional local sync status.
  const SettingsScreen({
    super.key,
    required this.controller,
    required this.theme,
    this.sync,
  });

  /// Controller that publishes non-secret profile counts.
  final SettingsController controller;

  /// Declarative tokens shared by every Litzy surface.
  final ThemeConfig theme;

  /// Optional sync status controller for sync-triggered local rules.
  final SyncStatusController? sync;

  @override
  Widget build(BuildContext context) {
    final messages = controller.messages;
    final spacing = theme.spacingUnit;
    return Scaffold(
      appBar: AppBar(title: Text(messages.settingsTitle)),
      body: SafeArea(
        child: ValueListenableBuilder<SettingsState>(
          valueListenable: controller.state,
          builder: (context, state, _) {
            return SingleChildScrollView(
              padding: EdgeInsets.all(spacing * 3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    messages.settingsDescription,
                    key: const Key('settings.description'),
                  ),
                  SizedBox(height: spacing * 2),
                  _card(
                    key: const Key('settings.profile'),
                    children: [
                      Text(
                        messages.settingsAccountsCount(state.accountCount),
                        key: const Key('settings.accounts'),
                      ),
                      SizedBox(height: spacing),
                      Text(
                        messages.settingsListsCount(state.listCount),
                        key: const Key('settings.lists'),
                      ),
                      SizedBox(height: spacing),
                      Text(
                        messages.settingsChannelsCount(state.channelCount),
                        key: const Key('settings.channels'),
                      ),
                      if (state.listCount == 0)
                        Padding(
                          padding: EdgeInsets.only(top: spacing),
                          child: Text(
                            messages.sourcesEmpty,
                            key: const Key('settings.lists-empty'),
                          ),
                        ),
                      if (state.channelCount == 0)
                        Padding(
                          padding: EdgeInsets.only(top: spacing),
                          child: Text(
                            messages.noChannels,
                            key: const Key('settings.channels-empty'),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: spacing * 2),
                  _card(
                    key: const Key('settings.style'),
                    children: [
                      Text(
                        messages.settingsTokens(
                          style: theme.styleName,
                          spacing: theme.spacingUnit.toStringAsFixed(1),
                          radius: theme.cardRadius.toStringAsFixed(1),
                          scale: theme.bodyTextScale.toString(),
                        ),
                        key: const Key('settings.tokens'),
                      ),
                    ],
                  ),
                  if (state.message.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: spacing * 2),
                      child: Text(
                        state.message,
                        key: const Key('settings.error'),
                      ),
                    ),
                  if (sync != null)
                    Padding(
                      padding: EdgeInsets.only(top: spacing * 2),
                      child: ValueListenableBuilder<SyncStatusState>(
                        valueListenable: sync!.state,
                        builder: (context, status, _) {
                          return _card(
                            key: const Key('settings.sync'),
                            children: [
                              Text(messages.syncStatusTitle),
                              SizedBox(height: spacing),
                              Text(
                                status.message,
                                key: const Key('settings.sync-status'),
                              ),
                              SizedBox(height: spacing),
                              FilledButton(
                                key: const Key('settings.sync-retry'),
                                onPressed: status.stage == SyncStage.running
                                    ? null
                                    : sync!.retry,
                                child: Text(messages.syncRetryAction),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _card({required Key key, required List<Widget> children}) {
    return Card(
      key: key,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(theme.cardRadius),
      ),
      child: Padding(
        padding: EdgeInsets.all(theme.spacingUnit * 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}
