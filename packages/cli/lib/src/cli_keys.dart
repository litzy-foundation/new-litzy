/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Typed access to the declarative command-line vocabulary.
///
/// R72 requires command names, options and request markers to live in the
/// versioned separator resource. This class gives the parser, the runner and
/// their tests one key-based way to read those values.
library;

import 'package:core/core.dart';

/// Declarative command names, option names and request markers.
final class CliKeys {
  const CliKeys._();

  /// Ping command name.
  static String get ping => _text(SeparatorKeys.cliCommandPing);

  /// Discovery command name.
  static String get discover => _text(SeparatorKeys.cliCommandDiscover);

  /// Sync command name.
  static String get sync => _text(SeparatorKeys.cliCommandSync);

  /// Source list command name.
  static String get sources => _text(SeparatorKeys.cliCommandSources);

  /// Channel list command name.
  static String get channels => _text(SeparatorKeys.cliCommandChannels);

  /// Thread list command name.
  static String get list => _text(SeparatorKeys.cliCommandList);

  /// Thread display command name.
  static String get show => _text(SeparatorKeys.cliCommandShow);

  /// Search command name.
  static String get search => _text(SeparatorKeys.cliCommandSearch);

  /// Conversation command name.
  static String get thread => _text(SeparatorKeys.cliCommandThread);

  /// Reply command name.
  static String get reply => _text(SeparatorKeys.cliCommandReply);

  /// Import command name.
  static String get import => _text(SeparatorKeys.cliCommandImport);

  /// Triage command name.
  static String get triage => _text(SeparatorKeys.cliCommandTriage);

  /// Connect command name.
  static String get connect => _text(SeparatorKeys.cliCommandConnect);

  /// Account list command name.
  static String get accounts => _text(SeparatorKeys.cliCommandAccounts);

  /// Audit command name.
  static String get audit => _text(SeparatorKeys.cliCommandAudit);

  /// Plugin governance command name.
  static String get plugins => _text(SeparatorKeys.cliCommandPlugins);

  /// Export command name.
  static String get exportCommand => _text(SeparatorKeys.cliExportCommand);

  /// Transfer command name.
  static String get transferCommand => _text(SeparatorKeys.cliTransferCommand);

  /// Source add command name.
  static String get addSourceCommand =>
      _text(SeparatorKeys.cliAddSourceCommand);

  /// Source remove command name.
  static String get removeSourceCommand =>
      _text(SeparatorKeys.cliRemoveSourceCommand);

  /// Read flag name.
  static String get read => _text(SeparatorKeys.cliBooleanOptionRead);

  /// Unread flag name.
  static String get unread => _text(SeparatorKeys.cliBooleanOptionUnread);

  /// Star flag name.
  static String get star => _text(SeparatorKeys.cliBooleanOptionStar);

  /// Unstar flag name.
  static String get unstar => _text(SeparatorKeys.cliBooleanOptionUnstar);

  /// Database option name.
  static String get database => _text(SeparatorKeys.cliValueOptionDatabase);

  /// Blob folder option name.
  static String get blobs => _text(SeparatorKeys.cliValueOptionBlobs);

  /// Catalogue option name.
  static String get catalogue => _text(SeparatorKeys.cliValueOptionCatalogue);

  /// Source option name.
  static String get source => _text(SeparatorKeys.cliValueOptionSource);

  /// Reply body option name.
  static String get body => _text(SeparatorKeys.cliValueOptionBody);

  /// Transfer format option name.
  static String get format => _text(SeparatorKeys.cliValueOptionFormat);

  /// Audit snapshot option name.
  static String get snapshot => _text(SeparatorKeys.cliValueOptionSnapshot);

  /// Rejected password option name used by a regression test.
  static String get password => _text(SeparatorKeys.cliValueOptionPassword);

  /// Export root option name.
  static String get exportRoot => _text(SeparatorKeys.cliExportOptionRoot);

  /// Export output option name.
  static String get exportOutput => _text(SeparatorKeys.cliExportOptionOutput);

  /// Transfer root option name.
  static String get transferRoot => _text(SeparatorKeys.cliTransferOptionRoot);

  /// Transfer trigger option name.
  static String get transferTrigger =>
      _text(SeparatorKeys.cliTransferOptionTrigger);

  /// Source identifier option name.
  static String get sourceId => _text(SeparatorKeys.cliSourceOptionId);

  /// Source label option name.
  static String get sourceLabel => _text(SeparatorKeys.cliSourceOptionLabel);

  /// Source list identifier option name.
  static String get sourceListId => _text(SeparatorKeys.cliSourceOptionListId);

  /// Source newsgroup option name.
  static String get sourceNewsgroup =>
      _text(SeparatorKeys.cliSourceOptionNewsgroup);

  /// Source public inbox option name.
  static String get sourceInboxUrl =>
      _text(SeparatorKeys.cliSourceOptionInboxUrl);

  /// Identifier used for CLI request markers.
  static String get commandMarker =>
      _text(SeparatorKeys.cliRequestMarkerCommand);

  /// Identifier used for the CLI profile open request.
  static String get openMarker => _text(SeparatorKeys.cliRequestMarkerOpen);

  /// Identifier used for the CLI discovery request.
  static String get discoverMarker =>
      _text(SeparatorKeys.cliRequestMarkerDiscover);

  /// Identifier used for the CLI connect request.
  static String get connectMarker =>
      _text(SeparatorKeys.cliRequestMarkerConnect);

  static String _text(List<String> key) => SeparatorResources.current.text(key);
}
