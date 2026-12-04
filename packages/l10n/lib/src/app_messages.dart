/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'fluent_catalog.dart';

/// Typed names for every sentence shown by the read-only Litzy client.
///
/// A widget calls one member of this class and never builds a sentence from
/// fragments. The resource file remains the only place that contains text.
final class AppMessages {
  /// Creates a typed view over [catalog].
  const AppMessages(this._catalog);

  static const String _appTitle = 'app-title';
  static const String _channelsTitle = 'channels-title';
  static const String _topicsTitle = 'topics-title';
  static const String _conversationTitle = 'conversation-title';
  static const String _viewsTitle = 'views-title';
  static const String _ownThreads = 'own-threads';
  static const String _unreadMail = 'unread-mail';
  static const String _awaitingReply = 'awaiting-reply';
  static const String _allTopics = 'all-topics';
  static const String _noChannels = 'no-channels';
  static const String _noTopics = 'no-topics';
  static const String _noConversation = 'no-conversation';
  static const String _branchCollapse = 'branch-collapse';
  static const String _branchExpand = 'branch-expand';
  static const String _patchBadge = 'patch-badge';
  static const String _topicCount = 'topic-count';
  static const String _quotedContext = 'quoted-context';
  static const String _diffSummary = 'diff-summary';
  static const String _composerPreview = 'composer-preview';
  static const String _none = 'none';
  static const String _backAction = 'back-action';
  static const String _loading = 'loading';
  static const String _errorProfileNotOpen = 'error-profile-not-open';
  static const String _errorProfileOpenFailed = 'error-profile-open-failed';
  static const String _errorChannelListFailed = 'error-channel-list-failed';
  static const String _errorThreadListFailed = 'error-thread-list-failed';
  static const String _errorThreadFailed = 'error-thread-failed';
  static const String _errorTransportTimeout = 'error-transport-timeout';
  static const String _errorTransportClosed = 'error-transport-closed';
  static const String _errorUnexpectedFailure = 'error-unexpected-failure';
  static const String _errorUnknown = 'error-unknown';
  static const String _emptyView = 'empty-view';
  static const String _passwordPrompt = 'password-prompt';
  static const String _passwordRequired = 'password-required';
  static const String _accountUnsupportedAuth = 'account-unsupported-auth';
  static const String _setupTitle = 'setup-title';
  static const String _setupDescription = 'setup-description';
  static const String _setupEmailLabel = 'setup-email-label';
  static const String _setupPasswordLabel = 'setup-password-label';
  static const String _setupConnectAction = 'setup-connect-action';
  static const String _setupSkipAction = 'setup-skip-action';
  static const String _setupDiscovering = 'setup-discovering';
  static const String _setupConnecting = 'setup-connecting';
  static const String _setupConnected = 'setup-connected';
  static const String _setupInvalidAddress = 'setup-invalid-address';
  static const String _setupError = 'setup-error';
  static const String _setupEndpoints = 'setup-endpoints';
  static const String _setupClearAction = 'setup-clear-action';
  static const String _oauthRegistering = 'oauth-registering';
  static const String _oauthAwaitingBrowser = 'oauth-awaiting-browser';
  static const String _oauthRedeeming = 'oauth-redeeming';
  static const String _oauthStored = 'oauth-stored';
  static const String _oauthCancelled = 'oauth-cancelled';
  static const String _oauthErrorStateMismatch = 'oauth-error-state-mismatch';
  static const String _oauthErrorUnsafeRedirect = 'oauth-error-unsafe-redirect';
  static const String _oauthErrorInvalidRedirect =
      'oauth-error-invalid-redirect';
  static const String _oauthErrorBrowserFailed = 'oauth-error-browser-failed';
  static const String _oauthErrorRegistrationFailed =
      'oauth-error-registration-failed';
  static const String _oauthErrorStorageFailed = 'oauth-error-storage-failed';
  static const String _oauthError = 'oauth-error';
  static const String _sourcesTitle = 'sources-title';
  static const String _sourcesFormTitle = 'sources-form-title';
  static const String _sourcesExistingTitle = 'sources-existing-title';
  static const String _sourcesDescription = 'sources-description';
  static const String _sourcesEmpty = 'sources-empty';
  static const String _sourcesIdLabel = 'sources-id-label';
  static const String _sourcesLabelLabel = 'sources-label-label';
  static const String _sourcesListIdLabel = 'sources-list-id-label';
  static const String _sourcesNntpHostLabel = 'sources-nntp-host-label';
  static const String _sourcesNntpPortLabel = 'sources-nntp-port-label';
  static const String _sourcesNewsgroupLabel = 'sources-newsgroup-label';
  static const String _sourcesInboxUrlLabel = 'sources-inbox-url-label';
  static const String _sourcesAddAction = 'sources-add-action';
  static const String _sourcesRemoveAction = 'sources-remove-action';
  static const String _sourcesOpenAction = 'sources-open-action';
  static const String _sourcesSaved = 'sources-saved';
  static const String _sourcesError = 'sources-error';
  static const String _transferTitle = 'transfer-title';
  static const String _transferDescription = 'transfer-description';
  static const String _transferFolderAction = 'transfer-folder-action';
  static const String _transferSyncAction = 'transfer-sync-action';
  static const String _transferOpenAction = 'transfer-open-action';
  static const String _transferResult = 'transfer-result';
  static const String _transferError = 'transfer-error';
  static const String _settingsTitle = 'settings-title';
  static const String _settingsDescription = 'settings-description';
  static const String _settingsProfileTitle = 'settings-profile-title';
  static const String _settingsStyleTitle = 'settings-style-title';
  static const String _settingsOpenAction = 'settings-open-action';
  static const String _settingsAccountsCount = 'settings-accounts-count';
  static const String _settingsListsCount = 'settings-lists-count';
  static const String _settingsChannelsCount = 'settings-channels-count';
  static const String _settingsTokens = 'settings-tokens';
  static const String _settingsError = 'settings-error';
  static const String _syncStatusTitle = 'sync-status-title';
  static const String _syncIdle = 'sync-idle';
  static const String _syncRunning = 'sync-running';
  static const String _syncSucceeded = 'sync-succeeded';
  static const String _syncFailed = 'sync-failed';
  static const String _syncRetryAction = 'sync-retry-action';
  static const String _pluginsTitle = 'plugins-title';
  static const String _pluginsDescription = 'plugins-description';
  static const String _pluginsOpenAction = 'plugins-open-action';
  static const String _pluginsEmpty = 'plugins-empty';
  static const String _pluginsDeclaration = 'plugins-declaration';
  static const String _pluginsCapability = 'plugins-capability';
  static const String _pluginsPermittedTitle = 'plugins-permitted-title';
  static const String _pluginsPermittedEmpty = 'plugins-permitted-empty';
  static const String _pluginsError = 'plugins-error';

  final FluentCatalog _catalog;

  /// Title of the application window.
  String get appTitle => _catalog.message(_appTitle);

  /// Heading of the channel pane.
  String get channelsTitle => _catalog.message(_channelsTitle);

  /// Heading of the topic pane.
  String get topicsTitle => _catalog.message(_topicsTitle);

  /// Heading of the conversation pane.
  String get conversationTitle => _catalog.message(_conversationTitle);

  /// Heading of the cross-channel section in the channel pane.
  String get viewsTitle => _catalog.message(_viewsTitle);

  /// Label of the cross-channel view for threads started by the user.
  String get ownThreads => _catalog.message(_ownThreads);

  /// Label of the cross-channel view for unread messages.
  String get unreadMail => _catalog.message(_unreadMail);

  /// Label of the cross-channel view for threads awaiting a reply.
  String get awaitingReply => _catalog.message(_awaitingReply);

  /// Label of the view that contains topics from every channel.
  String get allTopics => _catalog.message(_allTopics);

  /// Message shown when the profile contains no channels.
  String get noChannels => _catalog.message(_noChannels);

  /// Message shown when the selected view contains no topics.
  String get noTopics => _catalog.message(_noTopics);

  /// Message shown before a topic is selected.
  String get noConversation => _catalog.message(_noConversation);

  /// Tooltip that hides the replies below one message.
  String get branchCollapse => _catalog.message(_branchCollapse);

  /// Tooltip that shows the replies below one message.
  String get branchExpand => _catalog.message(_branchExpand);

  /// Badge shown on a topic that carries a patch.
  String get patchBadge => _catalog.message(_patchBadge);

  /// Description of the number of messages in one topic.
  String topicCount(int count) =>
      _catalog.message(_topicCount, {'count': count});

  /// Title of a folded block of quoted text.
  String quotedContext(int level) =>
      _catalog.message(_quotedContext, {'level': level});

  /// Summary shown above a rendered patch.
  String diffSummary(int count) =>
      _catalog.message(_diffSummary, {'count': count});

  /// Read-only preview of the recipients of a future reply.
  String composerPreview(String to, String cc) =>
      _catalog.message(_composerPreview, {'to': to, 'cc': cc});

  /// Word shown when a recipient list is empty.
  String get none => _catalog.message(_none);

  /// Label of the mobile action that returns to the previous pane.
  String get backAction => _catalog.message(_backAction);

  /// Message shown while the profile is loading.
  String get loading => _catalog.message(_loading);

  /// Message for an open profile failure.
  String get errorProfileNotOpen => _catalog.message(_errorProfileNotOpen);

  /// Message for a profile that could not be opened at startup.
  String get errorProfileOpenFailed =>
      _catalog.message(_errorProfileOpenFailed);

  /// Message for a channel read failure.
  String get errorChannelListFailed =>
      _catalog.message(_errorChannelListFailed);

  /// Message for a topic read failure.
  String get errorThreadListFailed => _catalog.message(_errorThreadListFailed);

  /// Message for a conversation read failure.
  String get errorThreadFailed => _catalog.message(_errorThreadFailed);

  /// Message for a request that exceeded its deadline.
  String get errorTransportTimeout => _catalog.message(_errorTransportTimeout);

  /// Message for an engine that closed during a request.
  String get errorTransportClosed => _catalog.message(_errorTransportClosed);

  /// Message for an exception without a more specific cause.
  String get errorUnexpectedFailure =>
      _catalog.message(_errorUnexpectedFailure);

  /// Message for an unexpected engine failure.
  String get errorUnknown => _catalog.message(_errorUnknown);

  /// Message shown when a cross-channel view has no matching topics.
  String get emptyView => _catalog.message(_emptyView);

  /// Prompt written before a password is read from the terminal.
  String passwordPrompt(String email) =>
      _catalog.message(_passwordPrompt, {'email': email});

  /// Diagnostic shown when the user supplies an empty password.
  String get passwordRequired => _catalog.message(_passwordRequired);

  /// Diagnostic shown when an account does not accept a password.
  String get accountUnsupportedAuth =>
      _catalog.message(_accountUnsupportedAuth);

  /// Heading of the account setup surface.
  String get setupTitle => _catalog.message(_setupTitle);

  /// Explanation of the account setup surface.
  String get setupDescription => _catalog.message(_setupDescription);

  /// Label of the email address field.
  String get setupEmailLabel => _catalog.message(_setupEmailLabel);

  /// Label of the obscured password field.
  String get setupPasswordLabel => _catalog.message(_setupPasswordLabel);

  /// Label of the action that verifies and stores an account.
  String get setupConnectAction => _catalog.message(_setupConnectAction);

  /// Label of the action that skips account setup.
  String get setupSkipAction => _catalog.message(_setupSkipAction);

  /// Status shown while endpoints are derived.
  String get setupDiscovering => _catalog.message(_setupDiscovering);

  /// Status shown while the login is verified.
  String get setupConnecting => _catalog.message(_setupConnecting);

  /// Status shown after a successful connection.
  String get setupConnected => _catalog.message(_setupConnected);

  /// Diagnostic shown when the address is not valid.
  String get setupInvalidAddress => _catalog.message(_setupInvalidAddress);

  /// Diagnostic shown when the setup flow fails.
  String get setupError => _catalog.message(_setupError);

  /// Non-secret summary of the derived endpoints.
  String setupEndpoints(String imap, String smtp) =>
      _catalog.message(_setupEndpoints, {'imap': imap, 'smtp': smtp});

  /// Label of the action that clears the setup form.
  String get setupClearAction => _catalog.message(_setupClearAction);

  /// Status shown while the application is registered for sign-in.
  String get oauthRegistering => _catalog.message(_oauthRegistering);

  /// Status shown while the user completes sign-in in a browser.
  String get oauthAwaitingBrowser => _catalog.message(_oauthAwaitingBrowser);

  /// Status shown while the authorization response is redeemed.
  String get oauthRedeeming => _catalog.message(_oauthRedeeming);

  /// Status shown after sign-in details are stored securely.
  String get oauthStored => _catalog.message(_oauthStored);

  /// Status shown when the user cancels sign-in.
  String get oauthCancelled => _catalog.message(_oauthCancelled);

  /// Diagnostic for an authorization response from another session.
  String get oauthErrorStateMismatch =>
      _catalog.message(_oauthErrorStateMismatch);

  /// Diagnostic for an authorization response from an unexpected address.
  String get oauthErrorUnsafeRedirect =>
      _catalog.message(_oauthErrorUnsafeRedirect);

  /// Diagnostic for an unusable authorization response.
  String get oauthErrorInvalidRedirect =>
      _catalog.message(_oauthErrorInvalidRedirect);

  /// Diagnostic for a browser that cannot be opened.
  String get oauthErrorBrowserFailed =>
      _catalog.message(_oauthErrorBrowserFailed);

  /// Diagnostic for a client that cannot be registered.
  String get oauthErrorRegistrationFailed =>
      _catalog.message(_oauthErrorRegistrationFailed);

  /// Diagnostic for a secure store that cannot hold sign-in details.
  String get oauthErrorStorageFailed =>
      _catalog.message(_oauthErrorStorageFailed);

  /// General diagnostic for a failed OAuth session.
  String get oauthError => _catalog.message(_oauthError);

  /// Heading of the user-owned list management surface.
  String get sourcesTitle => _catalog.message(_sourcesTitle);

  /// Heading of the form that adds one mailing list.
  String get sourcesFormTitle => _catalog.message(_sourcesFormTitle);

  /// Heading of the user-owned list collection.
  String get sourcesExistingTitle => _catalog.message(_sourcesExistingTitle);

  /// Explanation of user-owned list management.
  String get sourcesDescription => _catalog.message(_sourcesDescription);

  /// Message shown when the profile contains no lists.
  String get sourcesEmpty => _catalog.message(_sourcesEmpty);

  /// Label of the short identifier field.
  String get sourcesIdLabel => _catalog.message(_sourcesIdLabel);

  /// Label of the display name field.
  String get sourcesLabelLabel => _catalog.message(_sourcesLabelLabel);

  /// Label of the RFC list identifier field.
  String get sourcesListIdLabel => _catalog.message(_sourcesListIdLabel);

  /// Label of the NNTP host field.
  String get sourcesNntpHostLabel => _catalog.message(_sourcesNntpHostLabel);

  /// Label of the NNTP port field.
  String get sourcesNntpPortLabel => _catalog.message(_sourcesNntpPortLabel);

  /// Label of the newsgroup field.
  String get sourcesNewsgroupLabel => _catalog.message(_sourcesNewsgroupLabel);

  /// Label of the public-inbox address field.
  String get sourcesInboxUrlLabel => _catalog.message(_sourcesInboxUrlLabel);

  /// Label of the action that stores a list definition.
  String get sourcesAddAction => _catalog.message(_sourcesAddAction);

  /// Label of the action that removes a list definition.
  String get sourcesRemoveAction => _catalog.message(_sourcesRemoveAction);

  /// Label of the action that opens list management.
  String get sourcesOpenAction => _catalog.message(_sourcesOpenAction);

  /// Message shown after a list definition is saved.
  String get sourcesSaved => _catalog.message(_sourcesSaved);

  /// Message shown when a list definition cannot be saved.
  String get sourcesError => _catalog.message(_sourcesError);

  /// Title of the local transfer surface.
  String get transferTitle => _catalog.message(_transferTitle);

  /// Explanation of watched-folder transfer.
  String get transferDescription => _catalog.message(_transferDescription);

  /// Label of the action that runs folder-triggered rules.
  String get transferFolderAction => _catalog.message(_transferFolderAction);

  /// Label of the action that runs sync-triggered rules.
  String get transferSyncAction => _catalog.message(_transferSyncAction);

  /// Tooltip that opens the local transfer surface.
  String get transferOpenAction => _catalog.message(_transferOpenAction);

  /// Result of one successful transfer pass.
  String transferResult(int imported, int exported) => _catalog.message(
    _transferResult,
    {'imported': imported, 'exported': exported},
  );

  /// Failure shown when a transfer pass cannot complete.
  String get transferError => _catalog.message(_transferError);

  /// Heading of the application settings surface.
  String get settingsTitle => _catalog.message(_settingsTitle);

  /// Heading of the local profile section.
  String get settingsProfileTitle => _catalog.message(_settingsProfileTitle);

  /// Heading of the declarative style section.
  String get settingsStyleTitle => _catalog.message(_settingsStyleTitle);

  /// Explanation of the local settings surface.
  String get settingsDescription => _catalog.message(_settingsDescription);

  /// Tooltip that opens the settings surface.
  String get settingsOpenAction => _catalog.message(_settingsOpenAction);

  /// Non-secret count of stored accounts.
  String settingsAccountsCount(int count) =>
      _catalog.message(_settingsAccountsCount, {'count': count});

  /// Non-secret count of user-owned mailing lists.
  String settingsListsCount(int count) =>
      _catalog.message(_settingsListsCount, {'count': count});

  /// Non-secret count of local channels.
  String settingsChannelsCount(int count) =>
      _catalog.message(_settingsChannelsCount, {'count': count});

  /// Declarative style tokens shown in settings.
  String settingsTokens({
    required String style,
    required String spacing,
    required String radius,
    required String scale,
  }) => _catalog.message(_settingsTokens, {
    'style': style,
    'spacing': spacing,
    'radius': radius,
    'scale': scale,
  });

  /// Diagnostic shown when a settings port cannot be read.
  String get settingsError => _catalog.message(_settingsError);

  /// Heading of the sync status card.
  String get syncStatusTitle => _catalog.message(_syncStatusTitle);

  /// Status shown before the first sync.
  String get syncIdle => _catalog.message(_syncIdle);

  /// Status shown while sync rules run.
  String get syncRunning => _catalog.message(_syncRunning);

  /// Result of a successful sync pass.
  String syncSucceeded(int imported, int exported) => _catalog.message(
    _syncSucceeded,
    {'imported': imported, 'exported': exported},
  );

  /// Result of a failed sync pass.
  String get syncFailed => _catalog.message(_syncFailed);

  /// Label of the action that repeats the last sync.
  String get syncRetryAction => _catalog.message(_syncRetryAction);

  /// Heading of the plugin governance surface.
  String get pluginsTitle => _catalog.message(_pluginsTitle);

  /// Explanation of the read-only plugin governance surface.
  String get pluginsDescription => _catalog.message(_pluginsDescription);

  /// Tooltip that opens plugin governance.
  String get pluginsOpenAction => _catalog.message(_pluginsOpenAction);

  /// Message shown when the installation declares no plugin.
  String get pluginsEmpty => _catalog.message(_pluginsEmpty);

  /// Description of one declared plugin.
  String pluginDeclaration({
    required String identifier,
    required String kind,
    required String trust,
    required String rules,
  }) => _catalog.message(_pluginsDeclaration, {
    'identifier': identifier,
    'kind': kind,
    'trust': trust,
    'rules': rules,
  });

  /// Description of one plugin capability.
  String pluginCapability(String capability) =>
      _catalog.message(_pluginsCapability, {'capability': capability});

  /// Heading of the capabilities this installation permits.
  String get pluginsPermittedTitle => _catalog.message(_pluginsPermittedTitle);

  /// Message shown when the installation permits no capability.
  String get pluginsPermittedEmpty => _catalog.message(_pluginsPermittedEmpty);

  /// Diagnostic shown when the governance surface cannot be read.
  String get pluginsError => _catalog.message(_pluginsError);
}
