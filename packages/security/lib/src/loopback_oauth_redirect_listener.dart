/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Binds a loopback HTTP listener for one OAuth authorization redirect.
///
/// The listener accepts only one response and releases its socket afterwards.
/// The host, scheme and path are versioned values, as required by R57.
library;

import 'dart:async';
import 'dart:io';

import 'package:core/core.dart';

import 'oauth_redirect.dart';
import 'oauth_redirect_binding.dart';
import 'oauth_redirect_listener.dart';

/// Creates real loopback bindings for authorization redirects.
final class LoopbackOAuthRedirectListener implements OAuthRedirectListener {
  /// Creates a stateless listener factory.
  const LoopbackOAuthRedirectListener();

  @override
  Future<OAuthRedirectBinding> bind() async {
    final resources = SeparatorResources.current;
    final server = await HttpServer.bind(
      resources.text(SeparatorKeys.textLoopbackIpv4),
      0,
    );
    final redirectUri = Uri(
      scheme: resources.text(SeparatorKeys.oauthInsecureScheme),
      host: resources.text(SeparatorKeys.textLoopbackIpv4),
      port: server.port,
      path: resources.text(SeparatorKeys.oauthFrontendRedirectPath),
    );
    return _LoopbackBinding(server, redirectUri);
  }
}

final class _LoopbackBinding implements OAuthRedirectBinding {
  _LoopbackBinding(this._server, this.redirectUri) {
    _server.listen(_accept);
  }

  final HttpServer _server;
  final Completer<OAuthRedirect> _completer = Completer<OAuthRedirect>();

  @override
  final Uri redirectUri;

  @override
  Future<OAuthRedirect> receive() => _completer.future;

  @override
  Future<void> close() async => _server.close();

  Future<void> _accept(HttpRequest request) async {
    final resources = SeparatorResources.current;
    request.response.headers.contentType = ContentType.parse(
      resources.text(SeparatorKeys.oauthFrontendRedirectContentType),
    );
    request.response.write(
      resources.text(SeparatorKeys.oauthFrontendRedirectResponse),
    );
    await request.response.close();
    if (!_completer.isCompleted) {
      _completer.complete(
        OAuthRedirect.received(
          redirectUri.replace(path: request.uri.path, query: request.uri.query),
        ),
      );
    }
    await close();
  }
}
