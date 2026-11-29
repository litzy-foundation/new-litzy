/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Format of an explicit export of verified local mail.
///
/// R64 requires both the mbox archive and a patch payload that can be sent to
/// a technical mailing list.
enum MailExportFormat {
  /// A single archive with one envelope line before every raw message.
  mbox,

  /// The diff blocks of the exported thread, without surrounding prose.
  patch,
}
