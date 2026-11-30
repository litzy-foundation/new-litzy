/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:protocol/protocol.dart';

/// Computes the visual depth of each message in a reconstructed conversation.
final class MessageTreeLayout {
  /// Creates a layout calculator with no mutable state.
  const MessageTreeLayout();

  /// Returns a depth by message identifier for [messages].
  ///
  /// A missing parent or a reference cycle is treated as a root, so the
  /// presenter never throws while drawing data that the engine accepted.
  Map<String, int> depthsFor(List<MessageData> messages) {
    final byId = <String, MessageData>{
      for (final message in messages) message.id: message,
    };
    final depths = <String, int>{};

    for (final message in messages) {
      var depth = 0;
      final visited = <String>{message.id};
      var parentId = message.parentId;
      while (parentId != null &&
          byId.containsKey(parentId) &&
          visited.add(parentId)) {
        depth++;
        parentId = byId[parentId]!.parentId;
      }
      depths[message.id] = depth;
    }
    return Map.unmodifiable(depths);
  }

  /// Returns identifiers that have a child in [messages].
  Set<String> parentIdsWithChildren(List<MessageData> messages) {
    final ids = messages.map((message) => message.id).toSet();
    final parents = <String>{};
    for (final message in messages) {
      final parentId = message.parentId;
      if (parentId != null && ids.contains(parentId)) {
        parents.add(parentId);
      }
    }
    return Set<String>.unmodifiable(parents);
  }

  /// Returns [messages] without descendants of the identifiers in [collapsed].
  ///
  /// A collapsed message remains visible so its branch can be expanded again.
  List<MessageData> visibleFor(
    List<MessageData> messages,
    Set<String> collapsed,
  ) {
    final blocked = collapsed.toSet();
    final hidden = <String>{};
    var changed = true;
    while (changed) {
      changed = false;
      for (final message in messages) {
        final parentId = message.parentId;
        if (parentId != null &&
            blocked.contains(parentId) &&
            blocked.add(message.id)) {
          hidden.add(message.id);
          changed = true;
        }
      }
    }
    return List<MessageData>.unmodifiable(
      messages.where((message) => !hidden.contains(message.id)),
    );
  }
}
