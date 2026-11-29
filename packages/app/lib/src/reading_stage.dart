/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

/// Pane shown by the mobile navigation stack.
enum ReadingStage {
  /// Channel and cross-channel selection.
  channels,

  /// Topic feed for the selected view.
  topics,

  /// Reconstructed conversation for the selected topic.
  conversation,
}
