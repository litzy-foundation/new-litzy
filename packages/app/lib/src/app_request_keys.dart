/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:core/core.dart';

/// Request identifiers and error codes used by the Flutter client.
final class AppRequestKeys {
  const AppRequestKeys._();

  /// Identifier of the profile open request.
  static const String openProfile = 'app.open-profile';

  /// Machine-readable marker written after the first load completes.
  static const String ready = 'app.ready';

  /// Key of a loaded channel identifier in acceptance output.
  static const String channel = 'app.channel';

  /// Key of the loaded topic count in acceptance output.
  static const String topics = 'app.topics';

  /// Marker written when the compiled client opens the account setup gate.
  static const String setupRequired = 'app.setup-required';

  /// Key of one non-secret OAuth stage in acceptance output.
  static String get oauthStage => SeparatorResources.current.text(
    SeparatorKeys.oauthFrontendAcceptanceStageKey,
  );

  /// Key of one non-secret OAuth failure code in acceptance output.
  static String get oauthFailure => SeparatorResources.current.text(
    SeparatorKeys.oauthFrontendAcceptanceFailureKey,
  );

  /// Key of the startup error in acceptance output.
  static const String failure = 'app.failure';

  /// Prefix of user-owned source list requests.
  static const String listSources = 'app.list-sources';

  /// Prefix of user-owned source add requests.
  static const String addSource = 'app.add-source';

  /// Prefix of user-owned source remove requests.
  static const String removeSource = 'app.remove-source';

  /// Prefix of declarative transfer requests.
  static const String runTransferRules = 'app.run-transfer-rules';

  /// Key of the imported count after an acceptance transfer.
  static const String transferImported = 'app.transfer-imported';

  /// Key of the exported count after an acceptance transfer.
  static const String transferExported = 'app.transfer-exported';

  /// Marker written when the compiled client opened its settings baseline.
  static const String settings = 'app.settings';

  /// Key of the declarative style name in settings acceptance output.
  static const String settingsStyle = 'app.settings-style';

  /// Key of the non-secret account count in settings acceptance output.
  static const String settingsAccounts = 'app.settings-accounts';

  /// Key of the user-owned list count in settings acceptance output.
  static const String settingsLists = 'app.settings-lists';

  /// Key of the local channel count in settings acceptance output.
  static const String settingsChannels = 'app.settings-channels';

  /// Key of the sync stage in settings acceptance output.
  static const String settingsSync = 'app.settings-sync';

  /// Prefix of channel list requests.
  static const String listChannels = 'app.list-channels';

  /// Prefix of topic list requests.
  static const String listThreads = 'app.list-threads';

  /// Prefix of conversation requests.
  static const String showThread = 'app.show-thread';

  /// Code used when the engine returns an unexpected response type.
  static const String unexpectedResponse = 'unexpected_response';

  /// Code used when the local profile cannot be opened at startup.
  static const String profileOpenFailed = 'profile_open_failed';

  /// Code used when a request does not receive an answer in time.
  static const String transportTimeout = 'transport_timeout';

  /// Code used when the local engine transport closes during a request.
  static const String transportClosed = 'transport_closed';

  /// Code used when an exception has no more specific reading code.
  static const String unexpectedFailure = 'unexpected_failure';

  /// Code returned when no local profile is open.
  static const String profileNotOpen = 'profile_not_open';

  /// Code returned when the channel list cannot be read.
  static const String channelListFailed = 'channel_list_failed';

  /// Code returned when the topic list cannot be read.
  static const String threadListFailed = 'thread_list_failed';

  /// Code returned when a conversation cannot be read.
  static const String threadFailed = 'thread_failed';
}
