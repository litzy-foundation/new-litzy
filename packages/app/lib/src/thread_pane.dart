/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Branch-aware conversation presentation for one reconstructed thread.
///
/// Collapse is local presentation state: the pane filters the flat engine
/// response without asking the controller to change the reading state.
library;

import 'package:material_ui/material_ui.dart';
import 'package:protocol/protocol.dart';

import 'app_bundle.dart';
import 'composer_preview.dart';
import 'message_card.dart';
import 'message_tree_layout.dart';
import 'reading_controller.dart';

/// Branch-aware conversation pane for one reconstructed thread.
///
/// R91 reads the conversation like chat: a declared header names the view and
/// the message count, every message is a bubble from the tokens and the
/// composer preview stays pinned under the list.
final class ThreadPane extends StatefulWidget {
  /// Creates the conversation pane over one [controller].
  const ThreadPane({super.key, required this.controller, required this.bundle});

  /// Controller that supplies the selected conversation.
  final ReadingController controller;

  /// Declarative messages, tokens and measurements.
  final AppBundle bundle;

  @override
  State<ThreadPane> createState() => _ThreadPaneState();
}

class _ThreadPaneState extends State<ThreadPane> {
  final Set<String> _collapsed = <String>{};

  void _toggle(String id) {
    setState(() {
      if (!_collapsed.remove(id)) {
        _collapsed.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.controller.state;
    final theme = widget.bundle.theme;
    final layout = widget.bundle.layout;
    final spacing = theme.spacingUnit;
    final divider = layout.dividerWidth.toDouble();
    final tree = const MessageTreeLayout();
    final depths = tree.depthsFor(state.messages);
    final branchParents = tree.parentIdsWithChildren(state.messages);
    final visible = tree.visibleFor(state.messages, _collapsed);
    final MessageData? first = state.messages.isEmpty
        ? null
        : state.messages.first;
    return ColoredBox(
      color: theme.surfaceColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: layout.headerHeight.toDouble(),
            padding: EdgeInsets.symmetric(horizontal: spacing * 2),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.bundle.messages.conversationTitle,
                    style: TextStyle(
                      fontSize: theme.displayTextSize,
                      fontWeight: theme.titleWeight,
                      color: theme.textColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (state.messages.isNotEmpty)
                  Text(
                    widget.bundle.messages.topicCount(state.messages.length),
                    style: TextStyle(
                      fontSize: theme.metaTextSize,
                      color: theme.mutedTextColor,
                    ),
                  ),
              ],
            ),
          ),
          Divider(
            height: divider,
            thickness: divider,
            color: theme.borderColor,
          ),
          Expanded(
            child: state.messages.isEmpty
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.all(spacing * 3),
                      child: Text(
                        widget.bundle.messages.noConversation,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: theme.bodyTextSize,
                          color: theme.mutedTextColor,
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.only(bottom: spacing * 2),
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final message = visible[index];
                      return _BranchRow(
                        message: message,
                        depth: depths[message.id] ?? 0,
                        bundle: widget.bundle,
                        collapsible: branchParents.contains(message.id),
                        collapsed: _collapsed.contains(message.id),
                        onToggle: () => _toggle(message.id),
                      );
                    },
                  ),
          ),
          if (first != null)
            ComposerPreview(
              to: first.listId,
              cc: widget.bundle.messages.none,
              bundle: widget.bundle,
            ),
        ],
      ),
    );
  }
}

final class _BranchRow extends StatelessWidget {
  const _BranchRow({
    required this.message,
    required this.depth,
    required this.bundle,
    required this.collapsible,
    required this.collapsed,
    required this.onToggle,
  });

  final MessageData message;
  final int depth;
  final AppBundle bundle;
  final bool collapsible;
  final bool collapsed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = bundle.theme;
    final layout = bundle.layout;
    final padding = layout.cardPadding.toDouble();
    final indent = padding + depth * layout.threadIndent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (collapsible)
          Padding(
            padding: EdgeInsets.only(left: indent),
            child: IconButton(
              iconSize: theme.iconSize,
              icon: Icon(collapsed ? Icons.expand_more : Icons.expand_less),
              tooltip: collapsed
                  ? bundle.messages.branchExpand
                  : bundle.messages.branchCollapse,
              onPressed: onToggle,
            ),
          ),
        if (depth > 0)
          Padding(
            padding: EdgeInsets.only(left: indent),
            child: SizedBox(
              width: layout.branchGuideWidth.toDouble(),
              height: padding * 2,
              child: Container(color: theme.borderColor),
            ),
          ),
        MessageCard(message: message, depth: depth, bundle: bundle),
      ],
    );
  }
}
