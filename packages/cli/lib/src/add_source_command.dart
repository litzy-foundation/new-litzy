/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'command_line.dart';

/// Stores one mailing list definition chosen by the user.
final class AddSourceCommand extends CliCommand {
  /// Creates an add command for [definition].
  const AddSourceCommand(this.definition);

  /// Definition supplied through the command line.
  final SourceDefinition definition;
}
