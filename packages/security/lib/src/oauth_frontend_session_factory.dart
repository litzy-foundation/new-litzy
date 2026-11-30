/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Builds one shared OAuth session from the ports available to a front-end.
///
/// The CLI and the GUI inject the same factory, so neither owns redirect
/// validation, state generation or keychain storage, as required by ADR-0044.
library;

import 'package:protocol/protocol.dart';

import 'http_oauth_token_client.dart';
import 'loopback_oauth_redirect_listener.dart';
import 'oauth_browser_launcher.dart';
import 'oauth_engine_registration_port.dart';
import 'oauth_frontend_session.dart';
import 'oauth_frontend_starter.dart';
import 'oauth_frontend_status.dart';
import 'oauth_redirect_listener.dart';
import 'oauth_state_factory.dart';
import 'oauth_token_http_client.dart';
import 'process_oauth_browser_launcher.dart';
import 'secure_oauth_state_factory.dart';
import 'secret_store.dart';

/// Creates OAuth front-end sessions over the embedded engine and keychain.
final class OAuthFrontendSessionFactory implements OAuthFrontendStarter {
  /// Creates a factory with real ports, or injected ports for acceptance tests.
  const OAuthFrontendSessionFactory({
    required this.engine,
    required this.store,
    required this.registrationFactory,
    this.browser,
    this.redirects,
    this.stateFactory,
    this.tokenHttp,
    this.onStatus,
  });

  /// Embedded engine that answers the typed registration verb.
  final LmlpEngine engine;

  /// Keychain port that receives tokens and optional client secrets.
  final SecretStore store;

  /// Declarative factory of the registration request.
  final OAuthRegistrationRequestFactoryPort registrationFactory;

  /// Browser launcher, or null to use the configured system command.
  final OAuthBrowserLauncher? browser;

  /// Redirect listener, or null to use the real loopback listener.
  final OAuthRedirectListener? redirects;

  /// State factory, or null to use secure random state.
  final OAuthStateFactory? stateFactory;

  /// Token transport, or null to use the bounded HTTP client.
  final OAuthTokenHttpClient? tokenHttp;

  /// Optional observer of non-secret progress.
  final void Function(OAuthFrontendStatus status)? onStatus;

  @override
  Future<OAuthFrontendStatus> start(OAuthConfiguration configuration) =>
      OAuthFrontendSession(
        configuration: configuration,
        registration: OAuthEngineRegistrationPort(engine),
        registrationFactory: registrationFactory,
        browser: browser ?? const ProcessOAuthBrowserLauncher(),
        redirects: redirects ?? const LoopbackOAuthRedirectListener(),
        stateFactory: stateFactory ?? const SecureOAuthStateFactory(),
        tokenHttp: tokenHttp ?? const HttpOAuthTokenClient(),
        store: store,
        onStatus: onStatus,
      ).start();
}
