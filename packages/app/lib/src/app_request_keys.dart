/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:core/core.dart';

/// Request identifiers and error codes used by the Flutter client.
///
/// R72 requires these markers to come from the versioned separator resource.
/// Getters keep the public shape of the class while removing the values from
/// Dart source.
final class AppRequestKeys {
  const AppRequestKeys._();

  /// Identifier of the profile open request.
  static String get openProfile => _text(SeparatorKeys.appRequestOpenProfile);

  /// Machine-readable marker written after the first load completes.
  static String get ready => _text(SeparatorKeys.appRequestReady);

  /// Key of a loaded channel identifier in acceptance output.
  static String get channel => _text(SeparatorKeys.appRequestChannel);

  /// Key of the loaded topic count in acceptance output.
  static String get topics => _text(SeparatorKeys.appRequestTopics);

  /// Marker written when the compiled client opens the account setup gate.
  static String get setupRequired =>
      _text(SeparatorKeys.appRequestSetupRequired);

  /// Key of one non-secret OAuth stage in acceptance output.
  static String get oauthStage => SeparatorResources.current.text(
    SeparatorKeys.oauthFrontendAcceptanceStageKey,
  );

  /// Key of one non-secret OAuth failure code in acceptance output.
  static String get oauthFailure => SeparatorResources.current.text(
    SeparatorKeys.oauthFrontendAcceptanceFailureKey,
  );

  /// Key of the startup error in acceptance output.
  static String get failure => _text(SeparatorKeys.appRequestFailure);

  /// Prefix of user-owned source list requests.
  static String get listSources => _text(SeparatorKeys.appRequestListSources);

  /// Prefix of user-owned source add requests.
  static String get addSource => _text(SeparatorKeys.appRequestAddSource);

  /// Prefix of user-owned source remove requests.
  static String get removeSource => _text(SeparatorKeys.appRequestRemoveSource);

  /// Prefix of declarative transfer requests.
  static String get runTransferRules =>
      _text(SeparatorKeys.appRequestRunTransferRules);

  /// Key of the imported count after an acceptance transfer.
  static String get transferImported =>
      _text(SeparatorKeys.appRequestTransferImported);

  /// Key of the exported count after an acceptance transfer.
  static String get transferExported =>
      _text(SeparatorKeys.appRequestTransferExported);

  /// Marker written when the compiled client opened its settings baseline.
  static String get settings => _text(SeparatorKeys.appRequestSettings);

  /// Key of the declarative style name in settings acceptance output.
  static String get settingsStyle =>
      _text(SeparatorKeys.appRequestSettingsStyle);

  /// Key of the non-secret account count in settings acceptance output.
  static String get settingsAccounts =>
      _text(SeparatorKeys.appRequestSettingsAccounts);

  /// Key of the user-owned list count in settings acceptance output.
  static String get settingsLists =>
      _text(SeparatorKeys.appRequestSettingsLists);

  /// Key of the local channel count in settings acceptance output.
  static String get settingsChannels =>
      _text(SeparatorKeys.appRequestSettingsChannels);

  /// Key of the sync stage in settings acceptance output.
  static String get settingsSync => _text(SeparatorKeys.appRequestSettingsSync);

  /// Identifier of the governed plugin surface request.
  static String get pluginGovernance =>
      _text(SeparatorKeys.appRequestPluginGovernance);

  /// Key of one declared plugin identifier in acceptance output.
  static String get pluginDeclaration =>
      _text(SeparatorKeys.appRequestPluginDeclaration);

  /// Key of one permitted plugin capability in acceptance output.
  static String get pluginCapability =>
      _text(SeparatorKeys.appRequestPluginCapability);

  /// Key that ends one governance report with its declaration count.
  static String get pluginDeclarationCount =>
      _text(SeparatorKeys.appRequestPluginDeclarationCount);

  /// Prefix of channel list requests.
  static String get listChannels => _text(SeparatorKeys.appRequestListChannels);

  /// Prefix of topic list requests.
  static String get listThreads => _text(SeparatorKeys.appRequestListThreads);

  /// Prefix of conversation requests.
  static String get showThread => _text(SeparatorKeys.appRequestShowThread);

  /// Prefix of account list requests.
  static String get listAccounts => _text(SeparatorKeys.appRequestListAccounts);

  /// Prefix of account discovery requests.
  static String get discoverAccount =>
      _text(SeparatorKeys.appRequestDiscoverAccount);

  /// Prefix of account connect requests.
  static String get connectAccount =>
      _text(SeparatorKeys.appRequestConnectAccount);

  /// Key of a named acceptance phase in compiled-client output.
  static String get acceptancePhase =>
      _text(SeparatorKeys.appRequestAcceptancePhase);

  /// Code used when the engine returns an unexpected response type.
  static String get unexpectedResponse =>
      _text(SeparatorKeys.appErrorUnexpectedResponse);

  /// Code used when the local profile cannot be opened at startup.
  static String get profileOpenFailed =>
      _text(SeparatorKeys.appErrorProfileOpenFailed);

  /// Code used when a request does not receive an answer in time.
  static String get transportTimeout =>
      _text(SeparatorKeys.appErrorTransportTimeout);

  /// Code used when the local engine transport closes during a request.
  static String get transportClosed =>
      _text(SeparatorKeys.appErrorTransportClosed);

  /// Code used when an exception has no more specific reading code.
  static String get unexpectedFailure =>
      _text(SeparatorKeys.appErrorUnexpectedFailure);

  /// Code returned when no local profile is open.
  static String get profileNotOpen =>
      _text(SeparatorKeys.appErrorProfileNotOpen);

  /// Code returned when the channel list cannot be read.
  static String get channelListFailed =>
      _text(SeparatorKeys.appErrorChannelListFailed);

  /// Code returned when the topic list cannot be read.
  static String get threadListFailed =>
      _text(SeparatorKeys.appErrorThreadListFailed);

  /// Code returned when a conversation cannot be read.
  static String get threadFailed => _text(SeparatorKeys.appErrorThreadFailed);

  /// Code returned when an account uses authentication the app cannot provide.
  static String get unsupportedAuth =>
      _text(SeparatorKeys.appErrorUnsupportedAuth);

  /// Code returned when the discovered authentication does not match.
  static String get authenticationMismatch =>
      _text(SeparatorKeys.appErrorAuthenticationMismatch);

  static String _text(List<String> key) => SeparatorResources.current.text(key);
}
