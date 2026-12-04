/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:material_ui/material_ui.dart';
import 'package:protocol/protocol.dart';

import 'app_bundle.dart';

/// One topic summary in the centre feed.
///
/// R91 makes the feed read as a list of conversations: the subject carries the
/// title weight, the message count is quiet metadata and a patch series is a
/// chip on the accent surface, all from declarative tokens.
final class TopicRow extends StatelessWidget {
  /// Creates a topic row with its [summary] and presentation resources.
  const TopicRow({
    super.key,
    required this.summary,
    required this.bundle,
    required this.onTap,
  });

  /// Topic summary reported by the engine.
  final ThreadSummary summary;

  /// Declarative messages, tokens and measurements.
  final AppBundle bundle;

  /// Action that opens the conversation.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = bundle.theme;
    final layout = bundle.layout;
    final spacing = theme.spacingUnit;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(
          minHeight: layout.topicRowMinHeight.toDouble(),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: spacing * 2,
          vertical: spacing * 1.5,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    summary.subject,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: theme.titleTextSize,
                      fontWeight: theme.titleWeight,
                      height: theme.bodyLineHeight,
                      color: theme.textColor,
                    ),
                  ),
                  SizedBox(height: spacing / 2),
                  Text(
                    bundle.messages.topicCount(summary.messageCount),
                    style: TextStyle(
                      fontSize: theme.metaTextSize,
                      color: theme.mutedTextColor,
                    ),
                  ),
                ],
              ),
            ),
            if (bundle.markers.isPatch(summary.subject)) ...[
              SizedBox(width: spacing * 2),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: spacing,
                  vertical: spacing / 2,
                ),
                decoration: BoxDecoration(
                  color: theme.accentSoftColor,
                  borderRadius: BorderRadius.circular(theme.cardRadius),
                ),
                child: Text(
                  bundle.messages.patchBadge,
                  style: TextStyle(
                    fontSize: theme.metaTextSize,
                    fontWeight: theme.titleWeight,
                    color: theme.accentColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
