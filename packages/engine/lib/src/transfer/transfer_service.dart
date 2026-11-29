/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Runs declarative transfer rules against watched local folders.
///
/// R48 and ADR-0033 require an explicit transfer that imports local mbox or
/// Maildir mail, exports only verified local content and never deletes,
/// expunges or rewrites a mailbox. Every processed source is recorded so a
/// repeated pass cannot write a duplicate export.
library;

import 'dart:io';

import 'package:core/core.dart';
import 'package:protocol/protocol.dart';

import '../ingestion/export_exception.dart';
import '../ingestion/export_service.dart';
import '../ingestion/local_import_service.dart';
import '../ingestion/local_mail_parser.dart';
import '../ingestion/message_headers.dart';
import '../ingestion/public_inbox_client.dart';
import '../storage/blob_store.dart';
import '../storage/local_database.dart';
import 'transfer_exception.dart';
import 'transfer_format.dart';
import 'transfer_result.dart';
import 'transfer_rule.dart';
import 'transfer_rule_set.dart';

/// Executes one validated set of transfer rules over a local profile.
final class TransferService {
  /// Creates a service over the open profile stores and rule set.
  const TransferService({
    required this.database,
    required this.blobs,
    required this.rules,
    required this.rootPath,
  });

  /// Database that receives imports and holds transfer state.
  final LocalDatabase database;

  /// Content-addressed store verified before every export.
  final BlobStore blobs;

  /// Validated declarative rules.
  final TransferRuleSet rules;

  /// Root folder of the local profile.
  final String rootPath;

  /// Runs every rule selected by [trigger].
  TransferResult run(TransferTrigger trigger) {
    var imported = 0;
    var exported = 0;
    for (final rule in rules.forTrigger(trigger)) {
      final watched = Directory(_path(rule.watched));
      final destination = Directory(_path(rule.destination));
      if (!destination.existsSync()) {
        throw TransferException(
          'transfer_destination_missing',
          'destination ${rule.destination} is not a local folder',
        );
      }
      for (final source in _sources(rule, watched)) {
        final key = _sourceKey(rule, source);
        if (database.isTransferProcessed(key)) continue;
        final messages = _messages(source, rule.importFormat);
        final roots = _roots(messages);
        try {
          imported += ImportService(
            database: database,
            blobs: blobs,
          ).importMessages(source.path, _importFormat(rule.importFormat));
        } on ImportException catch (error) {
          throw TransferException('transfer_import_failed', error.message);
        }
        var index = 1;
        for (final root in roots) {
          final path = _exportPath(destination, rule, index++);
          try {
            exported += ExportService(
              database: database,
              blobs: blobs,
            ).export(root, _exportFormat(rule.exportFormat), path);
          } on ExportException catch (error) {
            throw TransferException('transfer_export_failed', error.message);
          }
        }
        database.markTransferProcessed(key, rule.id);
      }
    }
    return TransferResult(imported, exported);
  }

  String _path(String relative) =>
      '$rootPath${Platform.pathSeparator}${relative.replaceAll(SeparatorResources.current.text(SeparatorKeys.resourcePathPosixSeparator), Platform.pathSeparator)}';

  List<FileSystemEntity> _sources(TransferRule rule, Directory watched) {
    if (!watched.existsSync()) {
      throw const TransferException(
        'transfer_source_missing',
        'the watched folder is not present in the profile',
      );
    }
    if (rule.importFormat == TransferFormat.maildir) {
      return <FileSystemEntity>[watched];
    }
    final files = watched.listSync().whereType<File>().toList()
      ..sort((left, right) => left.path.compareTo(right.path));
    return files;
  }

  List<RawMessage> _messages(FileSystemEntity source, TransferFormat format) {
    if (format == TransferFormat.maildir) {
      return LocalMailParser.parseMaildir(Directory(source.path));
    }
    final text = File(source.path).readAsStringSync();
    final messages = LocalMailParser.parseMbox(text);
    if (messages.isEmpty && text.trim().isNotEmpty) {
      return <RawMessage>[LocalMailParser.parseMessage(text)];
    }
    return messages;
  }

  List<String> _roots(List<RawMessage> messages) {
    final roots = <String, String>{};
    for (final message in messages) {
      final headers = message.headers;
      final id = headerIdentifier(headers['message-id']);
      if (id.isEmpty) {
        throw const TransferException(
          'transfer_import_failed',
          'a watched message has no usable Message-ID',
        );
      }
      final root = headerThreadRoot(
        messageId: id,
        inReplyTo: headers['in-reply-to'] ?? '',
        references: headers['references'] ?? '',
        roots: roots,
      );
      roots[id] = root;
    }
    return roots.values.toSet().toList();
  }

  MailImportFormat _importFormat(TransferFormat format) =>
      format == TransferFormat.maildir
      ? MailImportFormat.maildir
      : MailImportFormat.mbox;

  MailExportFormat _exportFormat(TransferFormat format) =>
      format == TransferFormat.patch
      ? MailExportFormat.patch
      : MailExportFormat.mbox;

  String _exportPath(Directory destination, TransferRule rule, int index) {
    final resources = SeparatorResources.current;
    final extension = rule.exportFormat == TransferFormat.patch
        ? resources.text(SeparatorKeys.transferExportExtensionPatch)
        : resources.text(SeparatorKeys.transferExportExtensionMbox);
    final name = resources.template(
      SeparatorKeys.transferExportFileNameTemplate,
      {'rule': rule.id, 'index': index, 'extension': extension},
    );
    return '${destination.path}${Platform.pathSeparator}$name';
  }

  String _sourceKey(TransferRule rule, FileSystemEntity source) {
    final separator = SeparatorResources.current.text(
      SeparatorKeys.transferStateKeySeparator,
    );
    final base = _path(rule.watched);
    final name = source.path.startsWith('$base${Platform.pathSeparator}')
        ? source.path.substring(base.length + 1)
        : source.uri.pathSegments.last;
    return '${rule.id}$separator$name';
  }
}
