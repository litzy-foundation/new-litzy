/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:core/core.dart';
import 'package:test/test.dart';
import 'package:protocol/protocol.dart';
import 'package:cli/cli.dart';

String _option(String name) =>
    '${SeparatorResources.current.text(SeparatorKeys.cliOptionPrefix)}$name';

void main() {
  test('ping does not require a profile', () {
    final parsed = parseCommandLine([CliKeys.ping]);

    expect(parsed.databasePath, isNull);
    expect(parsed.command, isA<PingCommand>());
  });

  test('plugins reads versioned declarations without a profile', () {
    final parsed = parseCommandLine([CliKeys.plugins]);

    expect(parsed.databasePath, isNull);
    expect(parsed.command, isA<PluginsCommand>());
  });

  test('a database path and a sync source are parsed', () {
    final resources = SeparatorResources.current;
    final blobsDirectory = resources.text(
      SeparatorKeys.profileDefaultBlobsFolder,
    );
    final listId = resources.text(SeparatorKeys.fixtureDefaultListId);
    final parsed = parseCommandLine([
      _option(CliKeys.database),
      'profile.db',
      _option(CliKeys.blobs),
      blobsDirectory,
      CliKeys.sync,
      _option(CliKeys.catalogue),
      'lists.yaml',
      _option(CliKeys.source),
      listId,
    ]);

    expect(parsed.databasePath, 'profile.db');
    expect(parsed.blobsDirectory, blobsDirectory);
    final command = parsed.command as SyncCommand;
    expect(command.cataloguePath, 'lists.yaml');
    expect(command.sourceId, listId);
  });

  test('search and thread take one argument each', () {
    final search = parseCommandLine([
      _option(CliKeys.database),
      'p.db',
      CliKeys.search,
      'two words',
    ]);
    final thread = parseCommandLine([
      _option(CliKeys.database),
      'p.db',
      CliKeys.thread,
      'm1@example.invalid',
    ]);

    expect((search.command as SearchCommand).terms, 'two words');
    expect((thread.command as ThreadCommand).rootId, 'm1@example.invalid');
  });

  test('reply takes a message identifier and a body', () {
    final parsed = parseCommandLine([
      _option(CliKeys.database),
      'p.db',
      CliKeys.reply,
      'm1@example.invalid',
      _option(CliKeys.body),
      'my reply',
    ]);

    final command = parsed.command as ReplyCommand;
    expect(command.messageId, 'm1@example.invalid');
    expect(command.body, 'my reply');
  });

  test('reply needs a body', () {
    expect(
      () => parseCommandLine([
        _option(CliKeys.database),
        'p.db',
        CliKeys.reply,
        'm1@example.invalid',
      ]),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('import takes a local path and a format', () {
    final parsed = parseCommandLine([
      _option(CliKeys.database),
      'p.db',
      CliKeys.import,
      _option(CliKeys.format),
      'maildir',
      'Maildir',
    ]);

    final command = parsed.command as ImportCommand;
    expect(command.path, 'Maildir');
    expect(command.format, MailImportFormat.maildir);
  });

  test('import needs a known format', () {
    expect(
      () => parseCommandLine([
        _option(CliKeys.database),
        'p.db',
        CliKeys.import,
        'inbox.mbox',
      ]),
      throwsA(isA<CliUsageException>()),
    );
    expect(
      () => parseCommandLine([
        _option(CliKeys.database),
        'p.db',
        CliKeys.import,
        _option(CliKeys.format),
        'pst',
        'inbox.pst',
      ]),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('export names a root, a format and an output path', () {
    final parsed = parseCommandLine([
      _option(CliKeys.database),
      'p.db',
      CliKeys.exportCommand,
      _option(CliKeys.exportRoot),
      '<m1@example.invalid>',
      _option(CliKeys.format),
      'patch',
      _option(CliKeys.exportOutput),
      'out.patch',
    ]);

    final command = parsed.command as ExportCommand;
    expect(command.rootId, '<m1@example.invalid>');
    expect(command.format, MailExportFormat.patch);
    expect(command.path, 'out.patch');
  });

  test('export needs a root, an output path and a known format', () {
    expect(
      () => parseCommandLine([
        _option(CliKeys.database),
        'p.db',
        CliKeys.exportCommand,
      ]),
      throwsA(isA<CliUsageException>()),
    );
    expect(
      () => parseCommandLine([
        _option(CliKeys.database),
        'p.db',
        CliKeys.exportCommand,
        _option(CliKeys.exportRoot),
        'm1',
        _option(CliKeys.format),
        'mbox',
      ]),
      throwsA(isA<CliUsageException>()),
    );
    expect(
      () => parseCommandLine([
        _option(CliKeys.database),
        'p.db',
        CliKeys.exportCommand,
        _option(CliKeys.exportRoot),
        'm1',
        _option(CliKeys.exportOutput),
        'out.mbox',
        _option(CliKeys.format),
        'pst',
      ]),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('triage sets read and starred flags on one message', () {
    final parsed = parseCommandLine([
      _option(CliKeys.database),
      'p.db',
      CliKeys.triage,
      'm1@example.invalid',
      _option(CliKeys.read),
      _option(CliKeys.star),
    ]);

    final command = parsed.command as TriageCommand;
    expect(command.messageId, 'm1@example.invalid');
    expect(command.read, isTrue);
    expect(command.starred, isTrue);
  });

  test('a flag can be cleared', () {
    final parsed = parseCommandLine([
      _option(CliKeys.database),
      'p.db',
      CliKeys.triage,
      'm1@example.invalid',
      _option(CliKeys.unstar),
    ]);

    expect((parsed.command as TriageCommand).starred, isFalse);
  });

  test('conflicting triage flags are rejected', () {
    expect(
      () => parseCommandLine([
        _option(CliKeys.database),
        'p.db',
        CliKeys.triage,
        'm1',
        _option(CliKeys.read),
        _option(CliKeys.unread),
      ]),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('triage needs at least one flag', () {
    expect(
      () => parseCommandLine([
        _option(CliKeys.database),
        'p.db',
        CliKeys.triage,
        'm1',
      ]),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('audit reads a snapshot from a file', () {
    final parsed = parseCommandLine([
      _option(CliKeys.database),
      'p.db',
      CliKeys.audit,
      _option(CliKeys.snapshot),
      'inbox.json',
    ]);

    expect((parsed.command as AuditCommand).snapshotPath, 'inbox.json');
  });

  test('audit requires a snapshot path', () {
    expect(
      () =>
          parseCommandLine([_option(CliKeys.database), 'p.db', CliKeys.audit]),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('data verbs require a database path', () {
    expect(
      () => parseCommandLine([CliKeys.search, 'terms']),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('sync requires an explicit source', () {
    expect(
      () => parseCommandLine([_option(CliKeys.database), 'p.db', CliKeys.sync]),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('sync accepts an explicit source from the profile', () {
    final parsed = parseCommandLine([
      _option(CliKeys.database),
      'p.db',
      CliKeys.sync,
      _option(CliKeys.source),
      'git',
    ]);
    final command = parsed.command as SyncCommand;

    expect(command.cataloguePath, isNull);
    expect(command.sourceId, 'git');
  });

  test('channels, list and show are parsed as reading commands', () {
    final channels = parseCommandLine([
      _option(CliKeys.database),
      'p.db',
      CliKeys.channels,
    ]);
    final listed = parseCommandLine([
      _option(CliKeys.database),
      'p.db',
      CliKeys.list,
      'git',
    ]);
    final shown = parseCommandLine([
      _option(CliKeys.database),
      'p.db',
      CliKeys.show,
      'm1@example.invalid',
    ]);

    expect(channels.command, isA<ChannelsCommand>());
    expect((listed.command as ListCommand).channelId, 'git');
    expect((shown.command as ShowCommand).rootId, 'm1@example.invalid');
  });

  test('show needs a thread root', () {
    expect(
      () => parseCommandLine([_option(CliKeys.database), 'p.db', CliKeys.show]),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('discover needs only an email address', () {
    final parsed = parseCommandLine([CliKeys.discover, 'user@example.com']);

    expect(parsed.databasePath, isNull);
    expect(
      (parsed.command as DiscoverCommand).emailAddress,
      'user@example.com',
    );
  });

  test('connect needs an email address and accepts a database', () {
    final parsed = parseCommandLine([
      _option(CliKeys.database),
      'p.db',
      CliKeys.connect,
      'user@example.com',
    ]);

    expect(parsed.databasePath, 'p.db');
    expect((parsed.command as ConnectCommand).emailAddress, 'user@example.com');
  });

  test('the connect command never accepts a password option', () {
    expect(
      () => parseCommandLine([
        _option(CliKeys.database),
        'p.db',
        CliKeys.connect,
        'user@example.com',
        _option(CliKeys.password),
        'secret',
      ]),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('sources and remove-source manage the lists of a profile', () {
    final listed = parseCommandLine([
      _option(CliKeys.database),
      'p.db',
      CliKeys.sources,
    ]);
    final removed = parseCommandLine([
      _option(CliKeys.database),
      'p.db',
      CliKeys.removeSourceCommand,
      'git',
    ]);

    expect(listed.command, isA<ListSourcesCommand>());
    expect((removed.command as RemoveSourceCommand).sourceId, 'git');
    expect(
      () => parseCommandLine([
        _option(CliKeys.database),
        'p.db',
        CliKeys.removeSourceCommand,
      ]),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('add-source collects a user-owned public list', () {
    final parsed = parseCommandLine([
      _option(CliKeys.database),
      'p.db',
      CliKeys.addSourceCommand,
      _option(CliKeys.sourceId),
      'git',
      _option(CliKeys.sourceLabel),
      'Git',
      _option(CliKeys.sourceListId),
      'git@vger.kernel.org',
      _option(CliKeys.sourceInboxUrl),
      'https://mirror.example.invalid/git/',
    ]);

    final source = (parsed.command as AddSourceCommand).definition;
    expect(source.id, 'git');
    expect(source.label, 'Git');
    expect(source.listId, 'git@vger.kernel.org');
    expect(source.inboxBaseUrl, 'https://mirror.example.invalid/git/');
    expect(source.nntpPort, 119);
  });

  test('add-source rejects a definition without a usable endpoint', () {
    expect(
      () => parseCommandLine([
        _option(CliKeys.database),
        'p.db',
        CliKeys.addSourceCommand,
        _option(CliKeys.sourceId),
        'git',
        _option(CliKeys.sourceLabel),
        'Git',
        _option(CliKeys.sourceListId),
        'git@vger.kernel.org',
      ]),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('accounts takes no argument', () {
    final parsed = parseCommandLine([
      _option(CliKeys.database),
      'p.db',
      CliKeys.accounts,
    ]);
    expect(parsed.command, isA<AccountsCommand>());
    expect(
      () => parseCommandLine([
        _option(CliKeys.database),
        'p.db',
        CliKeys.accounts,
        'extra',
      ]),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('transfer names a profile root and a trigger', () {
    final parsed = parseCommandLine([
      _option(CliKeys.database),
      'p.db',
      CliKeys.transferCommand,
      _option(CliKeys.transferRoot),
      'profiles/git',
      _option(CliKeys.transferTrigger),
      'folder',
    ]);

    final command = parsed.command as TransferCommand;
    expect(command.rootPath, 'profiles/git');
    expect(command.trigger, TransferTrigger.folder);
  });

  test('transfer rejects an unknown trigger', () {
    expect(
      () => parseCommandLine([
        _option(CliKeys.database),
        'p.db',
        CliKeys.transferCommand,
        _option(CliKeys.transferRoot),
        'profiles/git',
        _option(CliKeys.transferTrigger),
        'delete',
      ]),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('an unknown command is rejected', () {
    expect(
      () => parseCommandLine([
        _option(CliKeys.database),
        'p.db',
        'delete-everything',
      ]),
      throwsA(isA<CliUsageException>()),
    );
  });

  test('an option without a value is rejected', () {
    expect(
      () => parseCommandLine([_option(CliKeys.database)]),
      throwsA(isA<CliUsageException>()),
    );
  });
}
