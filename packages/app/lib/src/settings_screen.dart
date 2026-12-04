/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Settings surface of the Flutter client.
///
/// Only non-secret counts and declarative style tokens are shown. The sync
/// card reuses the typed transfer port through a dedicated status controller.
library;

import 'package:material_ui/material_ui.dart';

import 'app_page.dart';
import 'section_card.dart';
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
    return AppPage(
      title: messages.settingsTitle,
      theme: theme,
      child: ValueListenableBuilder<SettingsState>(
        valueListenable: controller.state,
        builder: (context, state, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                messages.settingsDescription,
                key: const Key('settings.description'),
                style: TextStyle(
                  fontSize: theme.bodyTextSize,
                  height: theme.bodyLineHeight,
                  color: theme.mutedTextColor,
                ),
              ),
              SizedBox(height: spacing * 2),
              SectionCard(
                key: const Key('settings.profile'),
                theme: theme,
                title: messages.settingsProfileTitle,
                children: [
                  _CountRow(
                    theme: theme,
                    icon: Icons.person_outline,
                    label: messages.settingsAccountsCount(state.accountCount),
                    key: const Key('settings.accounts'),
                  ),
                  _CountRow(
                    theme: theme,
                    icon: Icons.list_alt,
                    label: messages.settingsListsCount(state.listCount),
                    key: const Key('settings.lists'),
                  ),
                  _CountRow(
                    theme: theme,
                    icon: Icons.tag,
                    label: messages.settingsChannelsCount(state.channelCount),
                    key: const Key('settings.channels'),
                  ),
                  if (state.listCount == 0)
                    _EmptyNote(
                      theme: theme,
                      text: messages.sourcesEmpty,
                      key: const Key('settings.lists-empty'),
                    ),
                  if (state.channelCount == 0)
                    _EmptyNote(
                      theme: theme,
                      text: messages.noChannels,
                      key: const Key('settings.channels-empty'),
                    ),
                ],
              ),
              SizedBox(height: spacing * 2),
              SectionCard(
                key: const Key('settings.style'),
                theme: theme,
                title: messages.settingsStyleTitle,
                children: [
                  Text(
                    messages.settingsTokens(
                      style: theme.styleName,
                      spacing: theme.spacingUnit.toStringAsFixed(1),
                      radius: theme.cardRadius.toStringAsFixed(1),
                      scale: theme.bodyTextScale.toString(),
                    ),
                    key: const Key('settings.tokens'),
                    style: TextStyle(
                      fontSize: theme.bodyTextSize,
                      height: theme.bodyLineHeight,
                    ),
                  ),
                ],
              ),
              if (state.message.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: spacing * 2),
                  child: Text(state.message, key: const Key('settings.error')),
                ),
              if (sync != null)
                Padding(
                  padding: EdgeInsets.only(top: spacing * 2),
                  child: ValueListenableBuilder<SyncStatusState>(
                    valueListenable: sync!.state,
                    builder: (context, status, _) {
                      return SectionCard(
                        key: const Key('settings.sync'),
                        theme: theme,
                        title: messages.syncStatusTitle,
                        children: [
                          Text(
                            status.message,
                            key: const Key('settings.sync-status'),
                            style: TextStyle(
                              fontSize: theme.bodyTextSize,
                              height: theme.bodyLineHeight,
                              color: theme.mutedTextColor,
                            ),
                          ),
                          SizedBox(height: spacing * 1.5),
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
          );
        },
      ),
    );
  }
}

final class _CountRow extends StatelessWidget {
  const _CountRow({
    super.key,
    required this.theme,
    required this.icon,
    required this.label,
  });

  final ThemeConfig theme;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: theme.spacingUnit / 2),
      child: Row(
        children: [
          Icon(icon, size: theme.iconSize, color: theme.mutedTextColor),
          SizedBox(width: theme.spacingUnit * 1.5),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: theme.bodyTextSize,
                height: theme.bodyLineHeight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _EmptyNote extends StatelessWidget {
  const _EmptyNote({super.key, required this.theme, required this.text});

  final ThemeConfig theme;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: theme.spacingUnit),
      child: Text(
        text,
        style: TextStyle(
          fontSize: theme.metaTextSize,
          color: theme.mutedTextColor,
        ),
      ),
    );
  }
}
