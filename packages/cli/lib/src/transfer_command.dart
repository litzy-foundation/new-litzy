/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'command_line.dart';

/// Runs declarative transfer rules for one trigger.
final class TransferCommand extends CliCommand {
  /// Creates a transfer command for a profile root and a trigger.
  const TransferCommand(this.rootPath, this.trigger);

  /// Folder that owns the watched and destination folders.
  final String rootPath;

  /// Event that selects the rules to run.
  final TransferTrigger trigger;
}
