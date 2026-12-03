/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:core/core.dart';
import 'package:l10n/l10n.dart';
import 'package:test/test.dart';

import 'l10n_paths.dart';

String _fluentEntry(String key, String value) {
  final separator = SeparatorResources.current.text(
    SeparatorKeys.formatKeyValueSeparator,
  );
  return '$key$separator$value';
}

void main() {
  late AppMessages messages;

  setUp(() {
    messages = AppMessages(
      FluentCatalog.parse(resourceText('data/l10n/en.ftl')),
    );
  });

  test('every typed message resolves from the versioned resource', () {
    final rendered = <String>[
      messages.appTitle,
      messages.channelsTitle,
      messages.topicsTitle,
      messages.conversationTitle,
      messages.ownThreads,
      messages.unreadMail,
      messages.awaitingReply,
      messages.allTopics,
      messages.noChannels,
      messages.noTopics,
      messages.noConversation,
      messages.branchCollapse,
      messages.branchExpand,
      messages.patchBadge,
      messages.topicCount(2),
      messages.quotedContext(3),
      messages.diffSummary(4),
      messages.composerPreview('list', messages.none),
      messages.backAction,
      messages.loading,
      messages.errorProfileNotOpen,
      messages.errorProfileOpenFailed,
      messages.errorChannelListFailed,
      messages.errorThreadListFailed,
      messages.errorThreadFailed,
      messages.errorTransportTimeout,
      messages.errorTransportClosed,
      messages.errorUnexpectedFailure,
      messages.errorUnknown,
      messages.emptyView,
      messages.passwordPrompt('user@example.com'),
      messages.passwordRequired,
      messages.accountUnsupportedAuth,
      messages.setupTitle,
      messages.setupDescription,
      messages.setupEmailLabel,
      messages.setupPasswordLabel,
      messages.setupConnectAction,
      messages.setupSkipAction,
      messages.setupDiscovering,
      messages.setupConnecting,
      messages.setupConnected,
      messages.setupInvalidAddress,
      messages.setupError,
      messages.setupEndpoints('imap.example.com', 'smtp.example.com'),
      messages.setupClearAction,
      messages.oauthRegistering,
      messages.oauthAwaitingBrowser,
      messages.oauthRedeeming,
      messages.oauthStored,
      messages.oauthCancelled,
      messages.oauthErrorStateMismatch,
      messages.oauthErrorUnsafeRedirect,
      messages.oauthErrorInvalidRedirect,
      messages.oauthErrorBrowserFailed,
      messages.oauthErrorRegistrationFailed,
      messages.oauthErrorStorageFailed,
      messages.oauthError,
      messages.pluginsTitle,
      messages.pluginsDescription,
      messages.pluginsOpenAction,
      messages.pluginsEmpty,
      messages.pluginDeclaration(
        identifier: 'local-feed-source',
        kind: 'source',
        trust: 'local-only',
        rules: 'rulesets/transfer.yaml',
      ),
      messages.pluginCapability('read-local-source'),
      messages.pluginsPermittedTitle,
      messages.pluginsPermittedEmpty,
      messages.pluginsError,
    ];

    expect(rendered, everyElement(isNotEmpty));
  });

  test('placeholders render named values', () {
    expect(messages.topicCount(7), contains('7'));
    expect(
      messages.composerPreview('git list', messages.none),
      contains('git list'),
    );
  });

  test('topic counts describe every message in the conversation', () {
    expect(messages.topicCount(2), 'This topic contains 2 messages.');
  });

  test('an absent key raises a typed error', () {
    final catalog = FluentCatalog.parse('');

    expect(
      () => catalog.message('missing-key'),
      throwsA(isA<MissingMessageException>()),
    );
  });

  test('an absent placeholder raises a typed error', () {
    final catalog = FluentCatalog.parse(
      _fluentEntry('greeting', 'Hello { \$name }.'),
    );

    expect(
      () => catalog.message('greeting'),
      throwsA(isA<MissingPlaceholderException>()),
    );
  });

  test('a duplicate key is rejected during parsing', () {
    final lineFeed = String.fromCharCode(10);
    final source = [
      _fluentEntry('same', 'First'),
      _fluentEntry('same', 'Second'),
    ].join(lineFeed);

    expect(
      () => FluentCatalog.parse(source),
      throwsA(isA<FluentParseException>()),
    );
  });
}
