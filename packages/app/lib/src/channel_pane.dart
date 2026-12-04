/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:material_ui/material_ui.dart';

import 'app_bundle.dart';
import 'reading_controller.dart';
import 'reading_view.dart';

/// Channel and cross-channel navigation for the reading interface.
///
/// R91 separates the cross-channel views from the channels the user added, so
/// the sidebar reads as two sections of one quiet surface instead of a flat
/// list of tiles.
final class ChannelPane extends StatelessWidget {
  /// Creates the channel pane over one [controller].
  const ChannelPane({
    super.key,
    required this.controller,
    required this.bundle,
  });

  /// Controller that handles channel and view selection.
  final ReadingController controller;

  /// Declarative messages, tokens and measurements.
  final AppBundle bundle;

  @override
  Widget build(BuildContext context) {
    final state = controller.state;
    final theme = bundle.theme;
    final spacing = theme.spacingUnit;
    final views = ReadingView.values.where(
      (view) => view != ReadingView.channel,
    );
    return ColoredBox(
      color: theme.surfaceAltColor,
      child: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: spacing,
          vertical: spacing * 2,
        ),
        children: [
          _SectionLabel(label: bundle.messages.viewsTitle, bundle: bundle),
          SizedBox(height: spacing),
          for (final view in views)
            _ViewRow(
              icon: _iconFor(view),
              label: _label(view),
              selected: state.view == view,
              onTap: () => controller.selectView(view),
              bundle: bundle,
            ),
          SizedBox(height: spacing * 3),
          _SectionLabel(label: bundle.messages.channelsTitle, bundle: bundle),
          SizedBox(height: spacing),
          if (state.channels.isEmpty)
            Padding(
              key: const Key('channels.empty'),
              padding: EdgeInsets.all(spacing),
              child: Text(
                bundle.messages.noChannels,
                style: TextStyle(
                  fontSize: theme.metaTextSize,
                  color: theme.mutedTextColor,
                ),
              ),
            ),
          for (final channel in state.channels)
            _ChannelRow(
              label: channel.label,
              listId: channel.listId,
              selected:
                  state.view == ReadingView.channel &&
                  state.channelId == channel.id,
              onTap: () => controller.selectChannel(channel.id),
              bundle: bundle,
            ),
        ],
      ),
    );
  }

  String _label(ReadingView view) {
    return switch (view) {
      ReadingView.all => bundle.messages.allTopics,
      ReadingView.own => bundle.messages.ownThreads,
      ReadingView.unread => bundle.messages.unreadMail,
      ReadingView.awaitingReply => bundle.messages.awaitingReply,
      ReadingView.channel => bundle.messages.channelsTitle,
    };
  }

  IconData _iconFor(ReadingView view) {
    return switch (view) {
      ReadingView.all => Icons.forum_outlined,
      ReadingView.own => Icons.person_outline,
      ReadingView.unread => Icons.mark_email_unread_outlined,
      ReadingView.awaitingReply => Icons.reply_outlined,
      ReadingView.channel => Icons.tag,
    };
  }
}

final class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.bundle});

  final String label;
  final AppBundle bundle;

  @override
  Widget build(BuildContext context) {
    final theme = bundle.theme;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: theme.spacingUnit),
      child: Text(
        label,
        style: TextStyle(
          fontSize: theme.metaTextSize,
          fontWeight: theme.titleWeight,
          letterSpacing: theme.labelLetterSpacing,
          color: theme.mutedTextColor,
        ),
      ),
    );
  }
}

final class _ViewRow extends StatelessWidget {
  const _ViewRow({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.bundle,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final AppBundle bundle;

  @override
  Widget build(BuildContext context) {
    final theme = bundle.theme;
    final spacing = theme.spacingUnit;
    return Padding(
      padding: EdgeInsets.only(bottom: spacing / 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(theme.cardRadius),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: spacing * 1.5,
            vertical: spacing * 1.25,
          ),
          decoration: BoxDecoration(
            color: selected ? theme.selectedSurfaceColor : null,
            borderRadius: BorderRadius.circular(theme.cardRadius),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: theme.iconSize,
                color: selected ? theme.accentColor : theme.mutedTextColor,
              ),
              SizedBox(width: spacing * 1.5),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: theme.bodyTextSize,
                    height: theme.bodyLineHeight,
                    fontWeight: selected ? theme.titleWeight : null,
                    color: theme.textColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _ChannelRow extends StatelessWidget {
  const _ChannelRow({
    required this.label,
    required this.listId,
    required this.selected,
    required this.onTap,
    required this.bundle,
  });

  final String label;
  final String listId;
  final bool selected;
  final VoidCallback onTap;
  final AppBundle bundle;

  @override
  Widget build(BuildContext context) {
    final theme = bundle.theme;
    final spacing = theme.spacingUnit;
    return Padding(
      padding: EdgeInsets.only(bottom: spacing / 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(theme.cardRadius),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: spacing * 1.5,
            vertical: spacing * 1.25,
          ),
          decoration: BoxDecoration(
            color: selected ? theme.selectedSurfaceColor : null,
            borderRadius: BorderRadius.circular(theme.cardRadius),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: theme.bodyTextSize,
                  height: theme.bodyLineHeight,
                  fontWeight: selected ? theme.titleWeight : null,
                  color: theme.textColor,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: spacing / 4),
              Text(
                listId,
                style: TextStyle(
                  fontSize: theme.metaTextSize,
                  color: theme.mutedTextColor,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
