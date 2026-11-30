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
final class ThreadPane extends StatefulWidget {
  /// Creates the conversation pane over one [controller].
  const ThreadPane({super.key, required this.controller, required this.bundle});

  /// Controller that supplies the selected conversation.
  final ReadingController controller;

  /// Declarative resources used by message bodies.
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
    final layout = const MessageTreeLayout();
    final depths = layout.depthsFor(state.messages);
    final branchParents = layout.parentIdsWithChildren(state.messages);
    final visible = layout.visibleFor(state.messages, _collapsed);
    final MessageData? first = state.messages.isEmpty
        ? null
        : state.messages.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(title: Text(widget.bundle.messages.conversationTitle)),
        Expanded(
          child: state.messages.isEmpty
              ? Center(child: Text(widget.bundle.messages.noConversation))
              : ListView.builder(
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
            messages: widget.bundle.messages,
          ),
      ],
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
    final padding = bundle.layout.cardPadding.toDouble();
    final indent = padding + depth * bundle.layout.threadIndent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (collapsible)
          Padding(
            padding: EdgeInsets.only(left: indent),
            child: IconButton(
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
              width: bundle.layout.branchGuideWidth.toDouble(),
              height: padding * 2,
              child: Container(color: bundle.theme.borderColor),
            ),
          ),
        MessageCard(message: message, depth: depth, bundle: bundle),
      ],
    );
  }
}
