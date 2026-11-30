/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Opens an authorization URI through the declarative browser command.
///
/// The command, its arguments and the URL placeholder live in versioned data,
/// as required by R57, so no platform command is embedded in Dart source.
library;

import 'dart:io';

import 'package:core/core.dart';

import 'oauth_browser_launcher.dart';

/// Launches the system browser through one configured process command.
final class ProcessOAuthBrowserLauncher implements OAuthBrowserLauncher {
  /// Creates a launcher that reads its command from the separator resource.
  const ProcessOAuthBrowserLauncher();

  @override
  Future<void> launch(Uri uri) async {
    final resources = SeparatorResources.current;
    final commandKey = <String>[
      ...SeparatorKeys.oauthFrontendBrowserCommands,
      Platform.operatingSystem,
    ];
    final command = resources.template(commandKey, <String, Object>{
      resources.text(SeparatorKeys.oauthFrontendBrowserUrlPlaceholder): uri
          .toString(),
    });
    final parts = command.split(TextTokens.space);
    final result = await Process.run(parts.first, parts.skip(1).toList());
    if (result.exitCode != 0) {
      throw StateError('the browser command did not start');
    }
  }
}
