/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:material_ui/material_ui.dart';
import 'package:protocol/protocol.dart';

import 'app_bundle.dart';
import 'message_body_view.dart';

/// One message in a branch-aware conversation.
///
/// R91 shows a message as a raised bubble with the author initial and address
/// above it, while the indentation of a reply branch still comes from the
/// declarative measurements.
final class MessageCard extends StatelessWidget {
  /// Creates a card for [message] at visual [depth].
  const MessageCard({
    super.key,
    required this.message,
    required this.depth,
    required this.bundle,
  });

  /// Message reported by the engine.
  final MessageData message;

  /// Number of ancestors shown before this message.
  final int depth;

  /// Declarative resources used by the body.
  final AppBundle bundle;

  @override
  Widget build(BuildContext context) {
    final theme = bundle.theme;
    final layout = bundle.layout;
    final spacing = theme.spacingUnit;
    final left = (layout.cardPadding + depth * layout.threadIndent).toDouble();
    final author = message.fromAddress;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        left + spacing,
        spacing,
        spacing * 2,
        spacing,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: layout.avatarSize / 2,
            backgroundColor: theme.accentSoftColor,
            child: Text(
              _initial(author),
              style: TextStyle(
                fontSize: theme.metaTextSize,
                fontWeight: theme.titleWeight,
                color: theme.accentColor,
              ),
            ),
          ),
          SizedBox(width: spacing * 1.5),
          Expanded(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: layout.bubbleMaxWidth.toDouble(),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    author,
                    style: TextStyle(
                      fontSize: theme.metaTextSize,
                      fontWeight: theme.titleWeight,
                      color: theme.mutedTextColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: spacing / 2),
                  Container(
                    padding: EdgeInsets.all(spacing * 1.5),
                    decoration: BoxDecoration(
                      color: theme.raisedSurfaceColor,
                      border: Border.all(color: theme.borderColor),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(theme.cardRadius / 3),
                        topRight: Radius.circular(theme.cardRadius),
                        bottomLeft: Radius.circular(theme.cardRadius),
                        bottomRight: Radius.circular(theme.cardRadius),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        MessageBodyView(body: message.body, bundle: bundle),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _initial(String author) {
    if (author.isEmpty) return '';
    return author.substring(0, 1).toUpperCase();
  }
}
