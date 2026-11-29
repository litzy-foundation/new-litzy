/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Port through which the GUI manages user-owned mailing list definitions.
///
/// R60 requires a profile to start empty, so every list is added or removed
/// through this typed port instead of a shipped default catalogue.
library;

import 'package:protocol/protocol.dart';

/// Typed list operations exposed by the embedded engine.
abstract interface class SourceSource {
  /// Returns every list definition stored in the open profile.
  Future<List<SourceDefinition>> sources();

  /// Stores [definition] in the open profile.
  Future<void> add(SourceDefinition definition);

  /// Removes the definition with [id] from the open profile.
  Future<void> remove(String id);
}
