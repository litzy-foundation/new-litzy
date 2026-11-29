/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Locates the versioned Fluent resource for the terminal client.
///
/// R11 requires user-visible text to come from a Fluent file. The locator
/// searches the workspace and the directories beside a compiled bundle, so a
/// missing resource fails explicitly rather than silently using a literal.
library;

import 'dart:io';

import 'package:core/core.dart';
import 'package:l10n/l10n.dart';

/// Loads the typed messages used by the terminal client.
final class CliMessages {
  const CliMessages._();

  /// Reads and parses the versioned Fluent resource.
  static AppMessages read() =>
      AppMessages(FluentCatalog.parse(_locate().readAsStringSync()));

  static File _locate() {
    final resources = SeparatorResources.current;
    for (final parent in resources.strings(SeparatorKeys.resourceParents)) {
      final relative = resources.template(
        SeparatorKeys.cliMessagesPathTemplate,
        <String, Object>{'parent': parent},
      );
      final candidate = File.fromUri(Platform.script.resolve(relative));
      if (candidate.existsSync()) return candidate;
    }
    final relative = resources.template(
      SeparatorKeys.cliMessagesPathTemplate,
      <String, Object>{'parent': ''},
    );
    var directory = Directory.current;
    while (true) {
      final candidate = File.fromUri(directory.uri.resolve(relative));
      if (candidate.existsSync()) return candidate;
      final parent = directory.parent;
      if (parent.path == directory.path) break;
      directory = parent;
    }
    throw StateError('the Fluent resource is missing');
  }
}
