/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Immutable state published by the GUI settings controller.
library;

/// Non-secret snapshot of the local profile shown in settings.
typedef SettingsState = ({
  int accountCount,
  int listCount,
  int channelCount,
  String message,
});
