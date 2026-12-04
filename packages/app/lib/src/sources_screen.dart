/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// List management surface of the Flutter client.
///
/// The user adds every mailing list here, as required by R60. All visible
/// sentences come from the Fluent catalogue and every mutation crosses the
/// typed engine port instead of reading a shipped catalogue.
library;

import 'dart:async';

import 'package:core/core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:protocol/protocol.dart';

import 'app_page.dart';
import 'section_card.dart';
import 'source_list_controller.dart';
import 'source_list_state.dart';
import 'theme_config.dart';

/// Form and list that manage the user-owned mailing list definitions.
final class SourcesScreen extends StatefulWidget {
  /// Creates a list surface driven by [controller] with declarative [theme].
  const SourcesScreen({
    super.key,
    required this.controller,
    required this.theme,
  });

  /// Controller that performs the typed list operations.
  final SourceListController controller;

  /// Declarative spacing tokens shared by every Litzy surface.
  final ThemeConfig theme;

  @override
  State<SourcesScreen> createState() => _SourcesScreenState();
}

final class _SourcesScreenState extends State<SourcesScreen> {
  final TextEditingController _id = TextEditingController();
  final TextEditingController _label = TextEditingController();
  final TextEditingController _listId = TextEditingController();
  final TextEditingController _host = TextEditingController();
  final TextEditingController _port = TextEditingController();
  final TextEditingController _newsgroup = TextEditingController();
  final TextEditingController _inboxUrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    unawaited(widget.controller.load());
  }

  @override
  void dispose() {
    _id.dispose();
    _label.dispose();
    _listId.dispose();
    _host.dispose();
    _port.dispose();
    _newsgroup.dispose();
    _inboxUrl.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final defaultPort = SeparatorResources.current.integer(
      SeparatorKeys.nntpDefaultPort,
    );
    await widget.controller.add(
      SourceDefinition(
        id: _id.text.trim(),
        label: _label.text.trim(),
        listId: _listId.text.trim(),
        nntpHost: _host.text.trim(),
        nntpPort: int.tryParse(_port.text.trim()) ?? defaultPort,
        newsgroup: _newsgroup.text.trim(),
        inboxBaseUrl: _inboxUrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.controller.messages;
    final theme = widget.theme;
    final spacing = theme.spacingUnit;
    return AppPage(
      title: messages.sourcesTitle,
      theme: theme,
      child: ValueListenableBuilder<SourceListState>(
        valueListenable: widget.controller.state,
        builder: (context, state, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                messages.sourcesDescription,
                style: TextStyle(
                  fontSize: theme.bodyTextSize,
                  height: theme.bodyLineHeight,
                  color: theme.mutedTextColor,
                ),
              ),
              SizedBox(height: spacing * 2),
              SectionCard(
                theme: theme,
                title: messages.sourcesFormTitle,
                children: [
                  _field(
                    key: const Key('sources.id'),
                    controller: _id,
                    label: messages.sourcesIdLabel,
                  ),
                  _field(
                    key: const Key('sources.label'),
                    controller: _label,
                    label: messages.sourcesLabelLabel,
                  ),
                  _field(
                    key: const Key('sources.listId'),
                    controller: _listId,
                    label: messages.sourcesListIdLabel,
                  ),
                  _field(
                    key: const Key('sources.host'),
                    controller: _host,
                    label: messages.sourcesNntpHostLabel,
                  ),
                  _field(
                    key: const Key('sources.port'),
                    controller: _port,
                    label: messages.sourcesNntpPortLabel,
                    keyboardType: TextInputType.number,
                  ),
                  _field(
                    key: const Key('sources.newsgroup'),
                    controller: _newsgroup,
                    label: messages.sourcesNewsgroupLabel,
                  ),
                  _field(
                    key: const Key('sources.inboxUrl'),
                    controller: _inboxUrl,
                    label: messages.sourcesInboxUrlLabel,
                  ),
                  SizedBox(height: spacing * 2),
                  FilledButton(
                    key: const Key('sources.add'),
                    onPressed: state.busy ? null : _add,
                    child: Text(messages.sourcesAddAction),
                  ),
                  if (state.message.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: spacing * 1.5),
                      child: Text(
                        state.message,
                        key: const Key('sources.message'),
                        style: TextStyle(
                          fontSize: theme.metaTextSize,
                          color: theme.mutedTextColor,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: spacing * 2),
              SectionCard(
                theme: theme,
                title: messages.sourcesExistingTitle,
                children: [
                  if (state.sources.isEmpty)
                    Text(
                      messages.sourcesEmpty,
                      style: TextStyle(
                        fontSize: theme.metaTextSize,
                        color: theme.mutedTextColor,
                      ),
                    ),
                  for (final source in state.sources)
                    _SourceRow(
                      key: Key('sources.${source.id}'),
                      theme: theme,
                      label: source.label,
                      listId: source.listId,
                      removeLabel: messages.sourcesRemoveAction,
                      onRemove: state.busy
                          ? null
                          : () =>
                                unawaited(widget.controller.remove(source.id)),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _field({
    required Key key,
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: widget.theme.spacingUnit),
      child: TextField(
        key: key,
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}

final class _SourceRow extends StatelessWidget {
  const _SourceRow({
    super.key,
    required this.theme,
    required this.label,
    required this.listId,
    required this.removeLabel,
    required this.onRemove,
  });

  final ThemeConfig theme;
  final String label;
  final String listId;
  final String removeLabel;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final spacing = theme.spacingUnit;
    return Container(
      margin: EdgeInsets.only(bottom: spacing),
      padding: EdgeInsets.symmetric(
        horizontal: spacing * 1.5,
        vertical: spacing,
      ),
      decoration: BoxDecoration(
        color: theme.surfaceAltColor,
        borderRadius: BorderRadius.circular(theme.cardRadius),
        border: Border.all(color: theme.borderColor),
      ),
      child: Row(
        children: [
          Icon(Icons.tag, size: theme.iconSize, color: theme.mutedTextColor),
          SizedBox(width: spacing * 1.5),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: theme.bodyTextSize,
                    height: theme.bodyLineHeight,
                    fontWeight: theme.titleWeight,
                    color: theme.textColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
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
          TextButton(
            key: const Key('sources.remove'),
            onPressed: onRemove,
            child: Text(removeLabel),
          ),
        ],
      ),
    );
  }
}
