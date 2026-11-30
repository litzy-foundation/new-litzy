/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// One provider-agnostic OAuth authorization-code session shared by the
/// CLI and the GUI.
///
/// The session owns state generation, public-client registration, browser
/// launching, redirect validation and keychain storage. It publishes only a
/// non-secret status, as required by R13, R35 and ADR-0044.
library;

import 'package:core/core.dart';
import 'package:protocol/protocol.dart';

import 'configured_oauth_provider.dart';
import 'credential_vault.dart';
import 'oauth_browser_launcher.dart';
import 'oauth_frontend_stage.dart';
import 'oauth_frontend_status.dart';
import 'oauth_redirect_binding.dart';
import 'oauth_redirect_listener.dart';
import 'oauth_state_factory.dart';
import 'oauth_token_http_client.dart';
import 'secret_store.dart';

/// Drives one authorization-code exchange from registration to keychain.
final class OAuthFrontendSession {
  /// Creates a session over injected, platform-independent ports.
  OAuthFrontendSession({
    required this.configuration,
    required this.registration,
    required this.registrationFactory,
    required this.browser,
    required this.redirects,
    required this.stateFactory,
    required this.tokenHttp,
    required this.store,
    this.onStatus,
  });

  /// Public metadata discovered for one email address.
  final OAuthConfiguration configuration;

  /// Engine-backed public-client registration port.
  final OAuthRegistrationPort registration;

  /// Declarative factory of the registration request.
  final OAuthRegistrationRequestFactoryPort registrationFactory;

  /// Browser launcher shared by both front-ends.
  final OAuthBrowserLauncher browser;

  /// Source of the one loopback redirect binding for this session.
  final OAuthRedirectListener redirects;

  /// Source of the state bound to this session.
  final OAuthStateFactory stateFactory;

  /// HTTP transport used by the configured provider to redeem a code.
  final OAuthTokenHttpClient tokenHttp;

  /// Keychain port that receives the token.
  final SecretStore store;

  /// Optional observer of non-secret progress.
  final void Function(OAuthFrontendStatus status)? onStatus;

  /// Runs the session and returns its final non-secret status.
  Future<OAuthFrontendStatus> start() async {
    final resources = SeparatorResources.current;
    _publish(
      OAuthFrontendStage.registering,
      resources.text(SeparatorKeys.oauthFrontendStageRegistering),
    );
    OAuthRedirectBinding? binding;
    try {
      binding = await redirects.bind();
      final state = stateFactory.create();
      final result = await registration.register(
        registrationFactory.create(
          configuration: configuration,
          redirectUri: binding.redirectUri,
        ),
      );
      final flow = ConfiguredOAuthProvider(
        configuration: configuration,
        registration: result,
        http: tokenHttp,
      );
      final vault = CredentialVault.forConfiguration(store: store, flow: flow);
      await vault.storeClientSecret();
      final browserUri = flow.authorizationUri(
        redirectUri: binding.redirectUri,
        state: state,
      );
      _publish(
        OAuthFrontendStage.awaitingBrowser,
        resources.text(SeparatorKeys.oauthFrontendStageAwaitingBrowser),
        browserUri: _withoutState(browserUri),
      );
      try {
        await browser.launch(browserUri);
      } on Object {
        return _fail(
          resources.text(SeparatorKeys.oauthFrontendErrorBrowserFailed),
        );
      }
      final response = await binding.receive();
      if (response.cancelled) {
        _publish(
          OAuthFrontendStage.cancelled,
          resources.text(SeparatorKeys.oauthFrontendStageCancelled),
        );
        return _last!;
      }
      final validation = _validate(response.uri, binding.redirectUri, state);
      if (validation.cancelled) return _last!;
      if (validation.failureCode != null) return _fail(validation.failureCode!);
      _publish(
        OAuthFrontendStage.redeeming,
        resources.text(SeparatorKeys.oauthFrontendStageRedeeming),
      );
      await vault.signInWithConfiguration(
        code: _code!,
        state: state,
        redirectUri: binding.redirectUri,
      );
      _publish(
        OAuthFrontendStage.stored,
        resources.text(SeparatorKeys.oauthFrontendStageStored),
      );
      return _last!;
    } on CredentialException catch (error) {
      return _fail(error.code);
    } on Object {
      return _fail(
        resources.text(SeparatorKeys.oauthFrontendErrorRegistrationFailed),
      );
    } finally {
      await binding?.close();
    }
  }

  Uri _withoutState(Uri browserUri) {
    final stateField = SeparatorResources.current.text(
      SeparatorKeys.oauthAuthorizationStateField,
    );
    return browserUri.replace(
      queryParameters: Map<String, String>.fromEntries(
        browserUri.queryParameters.entries.where(
          (entry) => entry.key != stateField,
        ),
      ),
    );
  }

  OAuthFrontendStatus? _last;
  String? _code;

  void _publish(
    OAuthFrontendStage stage,
    String code, {
    Uri? browserUri,
    String? failureCode,
  }) {
    _last = OAuthFrontendStatus(
      stage: stage,
      code: code,
      browserUri: browserUri,
      failureCode: failureCode,
    );
    onStatus?.call(_last!);
  }

  OAuthFrontendStatus _fail(String code) {
    _publish(
      OAuthFrontendStage.failed,
      SeparatorResources.current.text(SeparatorKeys.oauthFrontendStageFailed),
      failureCode: code,
    );
    return _last!;
  }

  ({String? failureCode, bool cancelled}) _validate(
    Uri? received,
    Uri expected,
    String state,
  ) {
    final resources = SeparatorResources.current;
    if (received == null ||
        received.scheme != expected.scheme ||
        received.host != expected.host ||
        received.port != expected.port ||
        received.path != expected.path) {
      return (
        failureCode: resources.text(
          SeparatorKeys.oauthFrontendErrorUnsafeRedirect,
        ),
        cancelled: false,
      );
    }
    final query = received.queryParameters;
    final errorField = resources.text(
      SeparatorKeys.oauthFrontendAuthorizationErrorField,
    );
    if (query.containsKey(errorField)) {
      if (query[errorField] ==
          resources.text(SeparatorKeys.oauthFrontendCancelledValue)) {
        _publish(
          OAuthFrontendStage.cancelled,
          resources.text(SeparatorKeys.oauthFrontendStageCancelled),
        );
        return (failureCode: null, cancelled: true);
      }
      return (
        failureCode: resources.text(
          SeparatorKeys.oauthFrontendErrorInvalidRedirect,
        ),
        cancelled: false,
      );
    }
    final stateField = resources.text(
      SeparatorKeys.oauthAuthorizationStateField,
    );
    if (query[stateField] != state) {
      return (
        failureCode: resources.text(
          SeparatorKeys.oauthFrontendErrorStateMismatch,
        ),
        cancelled: false,
      );
    }
    final codeField = resources.text(SeparatorKeys.oauthTokenCodeField);
    final code = query[codeField] ?? '';
    if (code.isEmpty || TextTokens.containsControlCharacter(code)) {
      return (
        failureCode: resources.text(
          SeparatorKeys.oauthFrontendErrorInvalidRedirect,
        ),
        cancelled: false,
      );
    }
    _code = code;
    return (failureCode: null, cancelled: false);
  }
}
