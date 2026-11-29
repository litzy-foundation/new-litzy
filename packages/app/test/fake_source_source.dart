/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// In-memory list port used by widget tests of the GUI list surface.
library;

import 'package:app/app.dart';
import 'package:protocol/protocol.dart';

/// Records user list mutations without starting an engine.
final class FakeSourceSource implements SourceSource {
  /// Creates a source with an optional initial set of definitions.
  FakeSourceSource([List<SourceDefinition> initial = const []]) {
    _definitions.addAll(initial);
  }

  final List<SourceDefinition> _definitions = <SourceDefinition>[];

  /// When true, every operation fails with a stable test code.
  bool fail = false;

  @override
  Future<List<SourceDefinition>> sources() async {
    if (fail) throw const SourceSourceException('test_failure', 'failed');
    return List.unmodifiable(_definitions);
  }

  @override
  Future<void> add(SourceDefinition definition) async {
    if (fail) throw const SourceSourceException('test_failure', 'failed');
    _definitions.removeWhere((item) => item.id == definition.id);
    _definitions.add(definition);
  }

  @override
  Future<void> remove(String id) async {
    if (fail) throw const SourceSourceException('test_failure', 'failed');
    _definitions.removeWhere((item) => item.id == id);
  }
}
