/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Engine-backed implementation of the GUI list management port.
///
/// Each operation is one typed LMLP request over the in-process bus, as
/// required by R32 and R60. No definition is read from a shipped catalogue.
library;

import 'package:protocol/protocol.dart';

import 'app_request_keys.dart';
import 'source_source.dart';
import 'source_source_exception.dart';

/// Sends list management verbs to the embedded engine.
final class EngineSourceSource implements SourceSource {
  /// Creates a source over [engine].
  const EngineSourceSource(this.engine);

  /// Engine that answers the typed requests.
  final LmlpEngine engine;

  @override
  Future<List<SourceDefinition>> sources() async {
    final response = await engine.send(
      const ListSourcesRequest(AppRequestKeys.listSources),
    );
    return switch (response) {
      SourceListResponse(:final sources) => sources,
      ErrorResponse(:final code, :final message) => throw SourceSourceException(
        code,
        message,
      ),
      _ => throw const SourceSourceException(
        AppRequestKeys.unexpectedResponse,
        'the engine returned an unexpected list response',
      ),
    };
  }

  @override
  Future<void> add(SourceDefinition definition) async {
    final response = await engine.send(
      AddSourceRequest(AppRequestKeys.addSource, definition),
    );
    _check(response);
  }

  @override
  Future<void> remove(String id) async {
    final response = await engine.send(
      RemoveSourceRequest(AppRequestKeys.removeSource, id),
    );
    _check(response);
  }

  void _check(LmlpResponse response) {
    if (response case ErrorResponse(:final code, :final message)) {
      throw SourceSourceException(code, message);
    }
    if (response is! AckResponse) {
      throw const SourceSourceException(
        AppRequestKeys.unexpectedResponse,
        'the engine returned an unexpected response',
      );
    }
  }
}
