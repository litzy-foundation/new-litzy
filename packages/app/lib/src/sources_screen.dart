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
    final spacing = widget.theme.spacingUnit;
    return Scaffold(
      appBar: AppBar(title: Text(messages.sourcesTitle)),
      body: SafeArea(
        child: ValueListenableBuilder<SourceListState>(
          valueListenable: widget.controller.state,
          builder: (context, state, _) {
            return SingleChildScrollView(
              padding: EdgeInsets.all(spacing * 3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(messages.sourcesDescription),
                  SizedBox(height: spacing * 2),
                  TextField(
                    key: const Key('sources.id'),
                    controller: _id,
                    decoration: InputDecoration(
                      labelText: messages.sourcesIdLabel,
                    ),
                  ),
                  SizedBox(height: spacing),
                  TextField(
                    key: const Key('sources.label'),
                    controller: _label,
                    decoration: InputDecoration(
                      labelText: messages.sourcesLabelLabel,
                    ),
                  ),
                  SizedBox(height: spacing),
                  TextField(
                    key: const Key('sources.listId'),
                    controller: _listId,
                    decoration: InputDecoration(
                      labelText: messages.sourcesListIdLabel,
                    ),
                  ),
                  SizedBox(height: spacing),
                  TextField(
                    key: const Key('sources.host'),
                    controller: _host,
                    decoration: InputDecoration(
                      labelText: messages.sourcesNntpHostLabel,
                    ),
                  ),
                  SizedBox(height: spacing),
                  TextField(
                    key: const Key('sources.port'),
                    controller: _port,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: messages.sourcesNntpPortLabel,
                    ),
                  ),
                  SizedBox(height: spacing),
                  TextField(
                    key: const Key('sources.newsgroup'),
                    controller: _newsgroup,
                    decoration: InputDecoration(
                      labelText: messages.sourcesNewsgroupLabel,
                    ),
                  ),
                  SizedBox(height: spacing),
                  TextField(
                    key: const Key('sources.inboxUrl'),
                    controller: _inboxUrl,
                    decoration: InputDecoration(
                      labelText: messages.sourcesInboxUrlLabel,
                    ),
                  ),
                  SizedBox(height: spacing * 2),
                  FilledButton(
                    key: const Key('sources.add'),
                    onPressed: state.busy ? null : _add,
                    child: Text(messages.sourcesAddAction),
                  ),
                  if (state.message.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: spacing),
                      child: Text(
                        state.message,
                        key: const Key('sources.message'),
                      ),
                    ),
                  SizedBox(height: spacing * 2),
                  if (state.sources.isEmpty) Text(messages.sourcesEmpty),
                  ...state.sources.map(
                    (source) => ListTile(
                      key: Key('sources.${source.id}'),
                      title: Text(source.label),
                      subtitle: Text(source.listId),
                      trailing: TextButton(
                        key: const Key('sources.remove'),
                        onPressed: state.busy
                            ? null
                            : () => unawaited(
                                widget.controller.remove(source.id),
                              ),
                        child: Text(messages.sourcesRemoveAction),
                      ),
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
}
