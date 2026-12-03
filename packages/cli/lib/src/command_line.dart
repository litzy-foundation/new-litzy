/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:core/core.dart';
import 'package:protocol/protocol.dart';

import 'cli_keys.dart';

part 'accounts_command.dart';
part 'add_source_command.dart';
part 'channels_command.dart';
part 'connect_command.dart';
part 'discover_command.dart';
part 'export_command.dart';
part 'list_command.dart';
part 'list_sources_command.dart';
part 'plugins_command.dart';
part 'remove_source_command.dart';
part 'show_command.dart';
part 'transfer_command.dart';

/// Reports command-line input that cannot be mapped to a typed request.
final class CliUsageException implements Exception {
  /// Creates a usage error with a readable [message].
  const CliUsageException(this.message);

  /// Explanation of the invalid input.
  final String message;

  @override
  String toString() => 'usage error: $message';
}

/// One operation requested by the user.
sealed class CliCommand {
  /// Creates a command.
  const CliCommand();
}

/// Checks that the engine isolate answers.
final class PingCommand extends CliCommand {
  /// Creates a ping command.
  const PingCommand();
}

/// Refreshes one explicitly named channel through the engine.
final class SyncCommand extends CliCommand {
  /// Creates a sync command with the source and an optional fixture catalogue.
  const SyncCommand(this.cataloguePath, this.sourceId);

  /// Path of a fixture catalogue used only by tests, or null for the profile.
  final String? cataloguePath;

  /// Stable identifier of the source chosen by the user.
  final String? sourceId;
}

/// Searches subjects and bodies through the full-text index.
final class SearchCommand extends CliCommand {
  /// Creates a search command for [terms].
  const SearchCommand(this.terms);

  /// Full-text query terms.
  final String terms;
}

/// Reads one thread in pre-order.
final class ThreadCommand extends CliCommand {
  /// Creates a thread command for [rootId].
  const ThreadCommand(this.rootId);

  /// Identifier of the thread root.
  final String rootId;
}

/// Builds a local reply draft for one message.
final class ReplyCommand extends CliCommand {
  /// Creates a reply command for [messageId] with the user's [body].
  const ReplyCommand(this.messageId, this.body);

  /// Identifier of the message being answered.
  final String messageId;

  /// Text written by the user above the quoted original.
  final String body;
}

/// Imports a local Maildir folder or mbox file into the open profile.
final class ImportCommand extends CliCommand {
  /// Creates an import command for [path] in [format].
  const ImportCommand(this.path, this.format);

  /// Path of the local mail source.
  final String path;

  /// Format used to parse the source.
  final MailImportFormat format;
}

/// Changes one or two triage flags on a persisted message.
final class TriageCommand extends CliCommand {
  /// Creates a triage command with optional new values for both flags.
  const TriageCommand(this.messageId, {this.read, this.starred});

  /// Identifier of the message to change or inspect.
  final String messageId;

  /// New read value, or null when the flag is unchanged.
  final bool? read;

  /// New starred value, or null when the flag is unchanged.
  final bool? starred;
}

/// Audits a snapshot of inbox messages without changing a mailbox.
final class AuditCommand extends CliCommand {
  /// Creates an audit command reading [snapshotPath].
  const AuditCommand(this.snapshotPath);

  /// Path of the JSON snapshot supplied by a mailbox reader.
  final String snapshotPath;
}

/// A parsed invocation with its profile location and requested operation.
final class ParsedCliCommand {
  /// Creates a parsed command with optional local paths.
  const ParsedCliCommand({
    this.databasePath,
    this.blobsDirectory,
    required this.command,
  });

  /// Path of the SQLite profile, or null for a command that needs no data.
  final String? databasePath;

  /// Optional folder for raw message content.
  final String? blobsDirectory;

  /// Operation to execute.
  final CliCommand command;
}

Set<String> get _booleanOptions => <String>{
  CliKeys.read,
  CliKeys.unread,
  CliKeys.star,
  CliKeys.unstar,
};
Set<String> get _baseValueOptions => <String>{
  CliKeys.database,
  CliKeys.blobs,
  CliKeys.catalogue,
  CliKeys.source,
  CliKeys.body,
  CliKeys.format,
  CliKeys.snapshot,
};

TransferTrigger _transferTrigger(String? value) {
  final resources = SeparatorResources.current;
  if (value == resources.text(SeparatorKeys.transferTriggerFolder)) {
    return TransferTrigger.folder;
  }
  if (value == resources.text(SeparatorKeys.transferTriggerSync)) {
    return TransferTrigger.sync;
  }
  throw CliUsageException('unknown transfer trigger $value');
}

MailExportFormat _mailExportFormat(String? value) {
  final resources = SeparatorResources.current;
  if (value == resources.text(SeparatorKeys.cliMailFormatMbox)) {
    return MailExportFormat.mbox;
  }
  if (value == resources.text(SeparatorKeys.cliMailFormatPatch)) {
    return MailExportFormat.patch;
  }
  throw CliUsageException('unknown export format $value');
}

/// Parses command-line arguments without touching the engine.
ParsedCliCommand parseCommandLine(List<String> arguments) {
  final resources = SeparatorResources.current;
  final optionPrefix = resources.text(SeparatorKeys.cliOptionPrefix);
  final optionPrefixLength = resources.integer(
    SeparatorKeys.cliOptionPrefixLength,
  );
  final sourceOptionId = resources.text(SeparatorKeys.cliSourceOptionId);
  final sourceOptionLabel = resources.text(SeparatorKeys.cliSourceOptionLabel);
  final sourceOptionListId = resources.text(
    SeparatorKeys.cliSourceOptionListId,
  );
  final sourceOptionNntpHost = resources.text(
    SeparatorKeys.cliSourceOptionNntpHost,
  );
  final sourceOptionNntpPort = resources.text(
    SeparatorKeys.cliSourceOptionNntpPort,
  );
  final sourceOptionNewsgroup = resources.text(
    SeparatorKeys.cliSourceOptionNewsgroup,
  );
  final sourceOptionInboxUrl = resources.text(
    SeparatorKeys.cliSourceOptionInboxUrl,
  );
  final exportOptionRoot = resources.text(SeparatorKeys.cliExportOptionRoot);
  final exportOptionOutput = resources.text(
    SeparatorKeys.cliExportOptionOutput,
  );
  final transferOptionRoot = resources.text(
    SeparatorKeys.cliTransferOptionRoot,
  );
  final transferOptionTrigger = resources.text(
    SeparatorKeys.cliTransferOptionTrigger,
  );
  final valueOptions = <String>{
    ..._baseValueOptions,
    sourceOptionId,
    sourceOptionLabel,
    sourceOptionListId,
    sourceOptionNntpHost,
    sourceOptionNntpPort,
    sourceOptionNewsgroup,
    sourceOptionInboxUrl,
    exportOptionRoot,
    exportOptionOutput,
    transferOptionRoot,
    transferOptionTrigger,
  };
  final options = <String, String>{};
  final flags = <String>{};
  final positional = <String>[];
  for (var index = 0; index < arguments.length; index++) {
    final token = arguments[index];
    if (token.startsWith(optionPrefix)) {
      final name = token.substring(optionPrefixLength);
      if (_booleanOptions.contains(name)) {
        flags.add(name);
        continue;
      }
      if (!valueOptions.contains(name)) {
        throw CliUsageException('unknown option $optionPrefix$name');
      }
      if (index + 1 >= arguments.length ||
          arguments[index + 1].startsWith(optionPrefix)) {
        throw CliUsageException('$token needs a value');
      }
      options[name] = arguments[++index];
    } else {
      positional.add(token);
    }
  }
  if (positional.isEmpty) throw const CliUsageException('no command given');
  final name = positional.removeAt(0);
  if (flags.isNotEmpty && name != CliKeys.triage) {
    throw const CliUsageException('triage flags belong to the triage command');
  }
  final database = options[CliKeys.database];
  final needsProfile =
      name != CliKeys.ping &&
      name != CliKeys.discover &&
      name != CliKeys.plugins;
  if (needsProfile && (database == null || database.isEmpty)) {
    throw CliUsageException(
      '${optionPrefix}database is required for data commands',
    );
  }
  if (positional.length > 1) {
    throw const CliUsageException('a command takes at most one argument');
  }
  final argument = positional.isEmpty ? null : positional.single;
  final blobs = options[CliKeys.blobs];
  final addSourceCommand = CliKeys.addSourceCommand;
  final removeSourceCommand = CliKeys.removeSourceCommand;
  final exportCommand = CliKeys.exportCommand;
  final transferCommand = CliKeys.transferCommand;

  if (name == transferCommand) {
    if (argument != null) {
      throw const CliUsageException('transfer takes no argument');
    }
    final root = options[transferOptionRoot];
    final trigger = options[transferOptionTrigger];
    if (root == null || root.isEmpty) {
      throw CliUsageException(
        'transfer needs $optionPrefix$transferOptionRoot',
      );
    }
    if (trigger == null || trigger.isEmpty) {
      throw CliUsageException(
        'transfer needs $optionPrefix$transferOptionTrigger',
      );
    }
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: TransferCommand(root, _transferTrigger(trigger)),
    );
  }

  if (name == exportCommand) {
    if (argument != null) {
      throw const CliUsageException('export takes no argument');
    }
    final root = options[exportOptionRoot];
    final output = options[exportOptionOutput];
    if (root == null || root.isEmpty) {
      throw CliUsageException('export needs $optionPrefix$exportOptionRoot');
    }
    if (output == null || output.isEmpty) {
      throw CliUsageException('export needs $optionPrefix$exportOptionOutput');
    }
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: ExportCommand(
        root,
        _mailExportFormat(options[CliKeys.format]),
        output,
      ),
    );
  }

  if (name == addSourceCommand) {
    if (argument != null) {
      throw const CliUsageException('add-source takes no argument');
    }
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: AddSourceCommand(
        _sourceDefinition(
          options,
          optionPrefix,
          resources,
          sourceOptionId,
          sourceOptionLabel,
          sourceOptionListId,
          sourceOptionNntpHost,
          sourceOptionNntpPort,
          sourceOptionNewsgroup,
          sourceOptionInboxUrl,
        ),
      ),
    );
  }
  if (name == removeSourceCommand) {
    if (argument == null || argument.isEmpty) {
      throw const CliUsageException('remove-source needs a source identifier');
    }
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: RemoveSourceCommand(argument),
    );
  }

  if (name == CliKeys.ping) {
    if (argument != null) {
      throw const CliUsageException('ping takes no argument');
    }
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: const PingCommand(),
    );
  }
  if (name == CliKeys.sync) {
    final catalogue = options[CliKeys.catalogue];
    final source = options[CliKeys.source];
    if (catalogue != null && catalogue.isEmpty) {
      throw CliUsageException('${optionPrefix}catalogue needs a path');
    }
    if (source == null || source.isEmpty) {
      throw CliUsageException('sync needs ${optionPrefix}source');
    }
    if (argument != null) {
      throw const CliUsageException('sync takes no argument');
    }
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: SyncCommand(catalogue, source),
    );
  }
  if (name == CliKeys.sources) {
    if (argument != null) {
      throw const CliUsageException('sources takes no argument');
    }
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: const ListSourcesCommand(),
    );
  }
  if (name == CliKeys.plugins) {
    if (argument != null) {
      throw const CliUsageException('plugins takes no argument');
    }
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: const PluginsCommand(),
    );
  }
  if (name == CliKeys.channels) {
    if (argument != null) {
      throw const CliUsageException('channels takes no argument');
    }
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: const ChannelsCommand(),
    );
  }
  if (name == CliKeys.list) {
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: ListCommand(argument),
    );
  }
  if (name == CliKeys.show) {
    if (argument == null || argument.isEmpty) {
      throw const CliUsageException('show needs a thread root');
    }
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: ShowCommand(argument),
    );
  }
  if (name == CliKeys.search) {
    if (argument == null || argument.isEmpty) {
      throw const CliUsageException('search needs query terms');
    }
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: SearchCommand(argument),
    );
  }
  if (name == CliKeys.thread) {
    if (argument == null || argument.isEmpty) {
      throw const CliUsageException('thread needs a root identifier');
    }
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: ThreadCommand(argument),
    );
  }
  if (name == CliKeys.reply) {
    if (argument == null || argument.isEmpty) {
      throw const CliUsageException('reply needs a message identifier');
    }
    final body = options[CliKeys.body];
    if (body == null || body.isEmpty) {
      throw CliUsageException('reply needs ${optionPrefix}body');
    }
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: ReplyCommand(argument, body),
    );
  }
  if (name == CliKeys.import) {
    if (argument == null || argument.isEmpty) {
      throw const CliUsageException('import needs a local path');
    }
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: ImportCommand(
        argument,
        _mailImportFormat(options[CliKeys.format]),
      ),
    );
  }
  if (name == CliKeys.triage) {
    if (argument == null || argument.isEmpty) {
      throw const CliUsageException('triage needs a message identifier');
    }
    if (flags.contains(CliKeys.read) && flags.contains(CliKeys.unread)) {
      throw const CliUsageException('read and unread conflict');
    }
    if (flags.contains(CliKeys.star) && flags.contains(CliKeys.unstar)) {
      throw const CliUsageException('star and unstar conflict');
    }
    if (flags.isEmpty) {
      throw const CliUsageException('triage needs at least one flag');
    }
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: TriageCommand(
        argument,
        read: flags.contains(CliKeys.read)
            ? true
            : flags.contains(CliKeys.unread)
            ? false
            : null,
        starred: flags.contains(CliKeys.star)
            ? true
            : flags.contains(CliKeys.unstar)
            ? false
            : null,
      ),
    );
  }
  if (name == CliKeys.discover) {
    if (argument == null || argument.isEmpty) {
      throw const CliUsageException('discover needs an email address');
    }
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: DiscoverCommand(argument),
    );
  }
  if (name == CliKeys.connect) {
    if (argument == null || argument.isEmpty) {
      throw const CliUsageException('connect needs an email address');
    }
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: ConnectCommand(argument),
    );
  }
  if (name == CliKeys.accounts) {
    if (argument != null) {
      throw const CliUsageException('accounts takes no argument');
    }
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: const AccountsCommand(),
    );
  }
  if (name == CliKeys.audit) {
    final snapshot = options[CliKeys.snapshot];
    if (snapshot == null || snapshot.isEmpty) {
      throw CliUsageException('audit needs ${optionPrefix}snapshot');
    }
    if (argument != null) {
      throw const CliUsageException('audit takes no argument');
    }
    return ParsedCliCommand(
      databasePath: database,
      blobsDirectory: blobs,
      command: AuditCommand(snapshot),
    );
  }
  throw CliUsageException('unknown command $name');
}

SourceDefinition _sourceDefinition(
  Map<String, String> options,
  String optionPrefix,
  SeparatorResources resources,
  String optionId,
  String optionLabel,
  String optionListId,
  String optionNntpHost,
  String optionNntpPort,
  String optionNewsgroup,
  String optionInboxUrl,
) {
  String valueOf(String name, String description) {
    final value = options[name];
    if (value == null || value.trim().isEmpty) {
      throw CliUsageException('$optionPrefix$name needs $description');
    }
    return value;
  }

  final portText = options[optionNntpPort];
  final port = portText == null
      ? resources.integer(SeparatorKeys.nntpDefaultPort)
      : int.tryParse(portText);
  if (port == null || port <= 0) {
    throw CliUsageException('$optionPrefix$optionNntpPort needs a port number');
  }
  final host = options[optionNntpHost] ?? '';
  final newsgroup = options[optionNewsgroup] ?? '';
  final inboxUrl = options[optionInboxUrl] ?? '';
  final hasNntp = host.isNotEmpty && newsgroup.isNotEmpty;
  if (!hasNntp && inboxUrl.isEmpty) {
    throw const CliUsageException(
      'a source needs a newsgroup or a public-inbox address',
    );
  }
  return SourceDefinition(
    id: valueOf(optionId, 'an identifier'),
    label: valueOf(optionLabel, 'a label'),
    listId: valueOf(optionListId, 'a list identifier'),
    nntpHost: host,
    nntpPort: port,
    newsgroup: newsgroup,
    inboxBaseUrl: inboxUrl,
  );
}

MailImportFormat _mailImportFormat(String? value) => switch (value) {
  'maildir' => MailImportFormat.maildir,
  'mbox' => MailImportFormat.mbox,
  _ => throw CliUsageException('unknown mail format $value'),
};
