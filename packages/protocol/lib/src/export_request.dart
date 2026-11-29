/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Asks the engine to write one thread to a local export file.
final class ExportRequest extends LmlpRequest {
  /// Creates an export request for [rootId] in [format] at [path].
  const ExportRequest(super.id, this.rootId, this.format, this.path);

  /// Root identifier of the thread to export.
  final String rootId;

  /// Format used for the exported file.
  final MailExportFormat format;

  /// Local path of the file to write.
  final String path;
}
