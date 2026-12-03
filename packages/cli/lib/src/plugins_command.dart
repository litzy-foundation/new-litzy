/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'command_line.dart';

/// Reads the governed plugin surface of the installation.
///
/// The command carries no argument and needs no local profile, because the
/// declarations live in versioned data rather than in the user's database.
final class PluginsCommand extends CliCommand {
  /// Creates a plugin governance command.
  const PluginsCommand();
}
