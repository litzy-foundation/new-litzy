/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'command_line.dart';

/// Exports one verified thread to an explicit local file.
final class ExportCommand extends CliCommand {
  /// Creates an export command for [rootId] in [format] at [path].
  const ExportCommand(this.rootId, this.format, this.path);

  /// Root identifier of the thread to export.
  final String rootId;

  /// Format used for the exported file.
  final MailExportFormat format;

  /// Local path of the file to write.
  final String path;
}
