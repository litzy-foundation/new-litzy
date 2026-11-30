/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Browser launcher used only by compiled-binary acceptance runs.
///
/// It answers the authorization URI through the session's loopback redirect
/// with a generated code. Neither the code nor the resulting token enters a
/// command line, an environment value, a file or a log, as required by R35.
library;

import 'dart:convert';
import 'dart:math';

import 'package:core/core.dart';
import 'package:http/http.dart' as http;

import 'oauth_browser_launcher.dart';

/// Completes an acceptance authorization through one loopback redirect.
final class LoopbackOAuthFixtureBrowserLauncher
    implements OAuthBrowserLauncher {
  /// Creates a launcher over an injected transport, or over a fresh one.
  const LoopbackOAuthFixtureBrowserLauncher({this.client});

  /// Injected transport used by tests, or null for a fresh client.
  final http.Client? client;

  @override
  Future<void> launch(Uri uri) async {
    final resources = SeparatorResources.current;
    final stateField = resources.text(
      SeparatorKeys.oauthAuthorizationStateField,
    );
    final redirectField = resources.text(
      SeparatorKeys.oauthAuthorizationRedirectUriField,
    );
    final state = uri.queryParameters[stateField];
    final redirectText = uri.queryParameters[redirectField];
    if (state == null || state.isEmpty || redirectText == null) {
      throw StateError('the authorization URI is missing a session value');
    }
    final redirect = Uri.parse(redirectText);
    if (TextTokens.containsControlCharacter(state) ||
        TextTokens.containsControlCharacter(redirectText) ||
        redirect.scheme != resources.text(SeparatorKeys.oauthInsecureScheme) ||
        redirect.host != resources.text(SeparatorKeys.textLoopbackIpv4) ||
        redirect.path !=
            resources.text(SeparatorKeys.oauthFrontendRedirectPath)) {
      throw StateError('the authorization URI is not a loopback redirect');
    }
    final code = _randomCode(
      resources.integer(SeparatorKeys.oauthFrontendFixtureCodeBytes),
    );
    final transport = client ?? http.Client();
    try {
      final response = await transport
          .get(
            redirect.replace(
              queryParameters: <String, String>{
                stateField: state,
                resources.text(SeparatorKeys.oauthTokenCodeField): code,
              },
            ),
          )
          .timeout(
            Duration(
              milliseconds: resources.integer(
                SeparatorKeys.oauthTokenHttpTimeoutMs,
              ),
            ),
          );
      if (response.statusCode != 200) {
        throw StateError('the acceptance redirect did not complete');
      }
    } finally {
      if (client == null) transport.close();
    }
  }

  String _randomCode(int length) {
    final bytes = List<int>.generate(
      length,
      (_) => Random.secure().nextInt(256),
    );
    return base64Url
        .encode(bytes)
        .replaceAll(
          SeparatorResources.current.text(SeparatorKeys.oauthPkcePaddingMarker),
          '',
        );
  }
}
