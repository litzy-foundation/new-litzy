/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:material_ui/material_ui.dart';

import 'app_bundle.dart';
import 'reading_controller.dart';
import 'reading_state.dart';
import 'reading_view.dart';
import 'topic_row.dart';

/// Topic feed ordered by last activity by the engine.
///
/// R91 gives the feed a declared header with the selected view name and a
/// separated list, so a conversation stands out without a tile around it.
final class TopicPane extends StatelessWidget {
  /// Creates the topic pane over one [controller].
  const TopicPane({super.key, required this.controller, required this.bundle});

  /// Controller that handles topic selection.
  final ReadingController controller;

  /// Declarative resources used by topic rows.
  final AppBundle bundle;

  @override
  Widget build(BuildContext context) {
    final state = controller.state;
    final theme = bundle.theme;
    final layout = bundle.layout;
    final spacing = theme.spacingUnit;
    final divider = layout.dividerWidth.toDouble();
    return ColoredBox(
      color: theme.surfaceColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: layout.headerHeight.toDouble(),
            padding: EdgeInsets.symmetric(horizontal: spacing * 2),
            alignment: Alignment.centerLeft,
            child: Text(
              _title(state),
              style: TextStyle(
                fontSize: theme.displayTextSize,
                fontWeight: theme.titleWeight,
                color: theme.textColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Divider(
            height: divider,
            thickness: divider,
            color: theme.borderColor,
          ),
          Expanded(
            child: state.loading && state.threads.isEmpty
                ? _EmptyState(message: bundle.messages.loading, bundle: bundle)
                : state.threads.isEmpty
                ? _EmptyState(message: _emptyMessage(state), bundle: bundle)
                : ListView.separated(
                    itemCount: state.threads.length,
                    separatorBuilder: (context, index) => Divider(
                      height: divider,
                      thickness: divider,
                      color: theme.borderColor,
                    ),
                    itemBuilder: (context, index) {
                      final summary = state.threads[index];
                      return TopicRow(
                        summary: summary,
                        bundle: bundle,
                        onTap: () => controller.selectThread(summary.rootId),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _title(ReadingState state) {
    if (state.view == ReadingView.channel) {
      for (final channel in state.channels) {
        if (channel.id == state.channelId) return channel.label;
      }
    }
    return bundle.messages.topicsTitle;
  }

  String _emptyMessage(ReadingState state) {
    if (state.view == ReadingView.all || state.view == ReadingView.channel) {
      return bundle.messages.noTopics;
    }
    return bundle.messages.emptyView;
  }
}

final class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message, required this.bundle});

  final String message;
  final AppBundle bundle;

  @override
  Widget build(BuildContext context) {
    final theme = bundle.theme;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(theme.spacingUnit * 3),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: theme.bodyTextSize,
            height: theme.bodyLineHeight,
            color: theme.mutedTextColor,
          ),
        ),
      ),
    );
  }
}
