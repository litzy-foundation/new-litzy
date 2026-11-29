/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Writes verified local messages to an explicit mbox or patch file.
///
/// R48 and R64 require an explicit transfer path that leaves the mailbox
/// untouched and refuses to export content whose digest cannot be verified.
library;

import 'dart:convert';
import 'dart:io';

import 'package:core/core.dart';
import 'package:protocol/protocol.dart';

import '../storage/blob_store.dart';
import '../storage/local_database.dart';
import 'export_exception.dart';

/// Produces local exports from messages already verified in the profile.
final class ExportService {
  /// Creates an export service over the open profile stores.
  const ExportService({required this.database, required this.blobs});

  /// Local database holding the thread to export.
  final LocalDatabase database;

  /// Verified raw content addressed by message digest.
  final BlobStore blobs;

  /// Exports the thread rooted at [rootId] and returns the message count.
  ///
  /// All rows and blobs are verified before a file is written, so a failure
  /// never leaves a partial export behind.
  int export(String rootId, MailExportFormat format, String path) {
    final records = database.subtree(rootId);
    if (records.isEmpty) {
      throw const ExportException(
        'export_thread_missing',
        'the thread root is not in the open profile',
      );
    }
    final payloads = <String>[];
    for (final record in records) {
      if (!blobs.verify(record.checksum)) {
        throw const ExportException(
          'export_verification_failed',
          'a stored message does not match its digest',
        );
      }
      switch (format) {
        case MailExportFormat.mbox:
          final bytes = blobs.get(record.checksum);
          if (bytes == null) {
            throw const ExportException(
              'export_verification_failed',
              'a stored message could not be read',
            );
          }
          final envelope = SeparatorResources.current.text(
            SeparatorKeys.mailMboxFromPrefix,
          );
          payloads.add(
            '$envelope${record.fromAddress}${TextTokens.space}'
            '${record.dateEpoch}${TextTokens.lineFeed}${utf8.decode(bytes)}',
          );
        case MailExportFormat.patch:
          final patch = const QuoteAndDiffAnalyzer()
              .analyze(record.body)
              .patchText;
          if (patch.isNotEmpty) payloads.add(patch);
      }
    }
    if (payloads.isEmpty) {
      throw const ExportException(
        'export_no_patch',
        'the thread has no patch to export',
      );
    }
    final separator = TextTokens.lineFeed + TextTokens.lineFeed;
    final output = File(path);
    output.parent.createSync(recursive: true);
    output.writeAsStringSync(
      '${payloads.join(separator)}${TextTokens.lineFeed}',
      flush: true,
    );
    return records.length;
  }
}
