/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'command_line.dart';

/// Removes one mailing list definition chosen by the user.
final class RemoveSourceCommand extends CliCommand {
  /// Creates a remove command for [sourceId].
  const RemoveSourceCommand(this.sourceId);

  /// Stable identifier of the list to remove.
  final String sourceId;
}
