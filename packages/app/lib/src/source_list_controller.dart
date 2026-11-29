/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Drives the list management surface between the GUI and the typed port.
///
/// The published state never holds secrets and reports failures through the
/// localized catalogue, as required by R11 and R60.
library;

import 'package:flutter/foundation.dart';
import 'package:l10n/l10n.dart';
import 'package:protocol/protocol.dart';

import 'source_list_state.dart';
import 'source_source.dart';
import 'source_source_exception.dart';

/// Publishes one list management session at a time.
final class SourceListController {
  static const String _noMessage = '';

  /// Creates a controller over [source] with localized [messages].
  SourceListController(this.source, this.messages);

  /// Typed list operations provided by the engine.
  final SourceSource source;

  /// Localized text published to the list management surface.
  final AppMessages messages;

  /// Published snapshot of the current list state.
  final ValueNotifier<SourceListState> state = ValueNotifier((
    sources: <SourceDefinition>[],
    message: _noMessage,
    busy: false,
  ));

  /// Loads the user-owned definitions from the open profile.
  Future<void> load() async {
    _busy();
    try {
      final sources = await source.sources();
      state.value = (sources: sources, message: _noMessage, busy: false);
    } on Object {
      _fail();
    }
  }

  /// Stores the definition and refreshes the published list.
  Future<void> add(SourceDefinition definition) async {
    _busy();
    try {
      await source.add(definition);
      final sources = await source.sources();
      state.value = (
        sources: sources,
        message: messages.sourcesSaved,
        busy: false,
      );
    } on SourceSourceException {
      _fail();
    } on Object {
      _fail();
    }
  }

  /// Removes [id] and refreshes the published list.
  Future<void> remove(String id) async {
    _busy();
    try {
      await source.remove(id);
      final sources = await source.sources();
      state.value = (
        sources: sources,
        message: messages.sourcesSaved,
        busy: false,
      );
    } on Object {
      _fail();
    }
  }

  /// Releases the published notifier.
  void dispose() => state.dispose();

  void _busy() {
    state.value = (
      sources: state.value.sources,
      message: _noMessage,
      busy: true,
    );
  }

  void _fail() {
    state.value = (
      sources: state.value.sources,
      message: messages.sourcesError,
      busy: false,
    );
  }
}
