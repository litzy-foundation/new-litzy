/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Orchestrates account setup between the GUI and the secure ports.
///
/// From one address the controller derives endpoints and chooses the access
/// flow. Password accounts use one obscured field and the keychain; accounts
/// that publish bearer metadata use the shared OAuth session. The published
/// state never holds password, code or token material (ADR-0025 and R55).
library;

import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:l10n/l10n.dart';
import 'package:protocol/protocol.dart';
import 'package:security/security.dart';

import 'account_source.dart';
import 'account_source_exception.dart';
import 'app_request_keys.dart';
import 'setup_state.dart';

/// Drives one account setup attempt at a time.
final class SetupController {
  /// Creates a controller over the account port and the credential vault.
  SetupController({
    required this.source,
    required this.vault,
    required this.messages,
    this.oauthStarter,
    this.onOAuthStatus,
  });

  /// Typed account operations provided by the engine.
  final AccountSource source;

  /// Keychain-backed credential store.
  final CredentialVault vault;

  /// Localized text published to the setup surface.
  final AppMessages messages;

  /// Optional shared OAuth session used when discovery reports bearer access.
  final OAuthFrontendStarter? oauthStarter;

  /// Optional observer of the final non-secret OAuth status.
  final void Function(OAuthFrontendStatus status)? onOAuthStatus;

  /// Published snapshot of the current attempt.
  final ValueNotifier<SetupState> state = ValueNotifier(const SetupState());

  /// Derives endpoints and verifies [password] for [email].
  Future<void> submit(String email, String password) async {
    final address = email.trim().toLowerCase();
    if (!_validAddress(address)) {
      _fail(address, null, messages.setupInvalidAddress);
      return;
    }
    state.value = SetupState(
      stage: SetupStage.discovering,
      email: address,
      message: messages.setupDiscovering,
    );
    final DiscoveredAccount discovered;
    try {
      discovered = await source.discover(address);
    } on AccountSourceException catch (error) {
      _fail(address, null, _message(error.code));
      return;
    } on Object {
      _fail(address, null, messages.setupError);
      return;
    }
    final oauth = discovered.oauth;
    if (oauth != null) {
      await _oauth(address, discovered, oauth);
      return;
    }
    if (password.isEmpty) {
      _fail(address, discovered, messages.passwordRequired);
      return;
    }
    if (discovered.imap.authentication != AccountAuthentication.password ||
        discovered.smtp.authentication != AccountAuthentication.password) {
      _fail(address, discovered, messages.accountUnsupportedAuth);
      return;
    }
    state.value = SetupState(
      stage: SetupStage.connecting,
      email: address,
      discovered: discovered,
      message: messages.setupConnecting,
    );
    final server = Uri(
      scheme: discovered.imap.security == AccountSecurity.implicitTls
          ? 'imaps'
          : 'imap',
      host: discovered.imap.host,
      port: discovered.imap.port,
    );
    try {
      await vault.storePassword(
        server: server,
        username: address,
        password: password,
      );
    } on CredentialException {
      _fail(address, discovered, messages.setupError);
      return;
    }
    try {
      await source.connect(
        emailAddress: address,
        credential: AccountCredential.password(password),
        imap: discovered.imap,
        smtp: discovered.smtp,
      );
      state.value = SetupState(
        stage: SetupStage.connected,
        email: address,
        discovered: discovered,
        message: messages.setupConnected,
      );
    } on Object catch (error) {
      await vault.forgetPassword(server: server, username: address);
      _fail(
        address,
        discovered,
        error is AccountSourceException &&
                error.code == AppRequestKeys.unsupportedAuth
            ? messages.accountUnsupportedAuth
            : messages.setupError,
      );
    }
  }

  /// Returns the setup form to its initial state.
  void clear() => state.value = const SetupState();

  /// Releases the published notifier.
  void dispose() => state.dispose();

  Future<void> _oauth(
    String email,
    DiscoveredAccount discovered,
    OAuthConfiguration configuration,
  ) async {
    final starter = oauthStarter;
    if (starter == null) {
      _fail(email, discovered, messages.oauthError);
      return;
    }
    state.value = SetupState(
      stage: SetupStage.connecting,
      email: email,
      discovered: discovered,
      message: messages.oauthRegistering,
    );
    final status = await starter.start(configuration);
    onOAuthStatus?.call(status);
    state.value = SetupState(
      stage: switch (status.stage) {
        OAuthFrontendStage.stored => SetupStage.connected,
        OAuthFrontendStage.cancelled ||
        OAuthFrontendStage.failed => SetupStage.failed,
        _ => SetupStage.connecting,
      },
      email: email,
      discovered: discovered,
      message: _oauthMessage(status),
    );
  }

  String _oauthMessage(OAuthFrontendStatus status) => switch (status.stage) {
    OAuthFrontendStage.registering => messages.oauthRegistering,
    OAuthFrontendStage.awaitingBrowser => messages.oauthAwaitingBrowser,
    OAuthFrontendStage.redeeming => messages.oauthRedeeming,
    OAuthFrontendStage.stored => messages.oauthStored,
    OAuthFrontendStage.cancelled => messages.oauthCancelled,
    OAuthFrontendStage.failed => _oauthFailureMessage(status.failureCode),
  };

  String _oauthFailureMessage(String? code) {
    final resources = SeparatorResources.current;
    final messagesByCode = <String, String>{
      resources.text(SeparatorKeys.oauthFrontendErrorStateMismatch):
          messages.oauthErrorStateMismatch,
      resources.text(SeparatorKeys.oauthFrontendErrorUnsafeRedirect):
          messages.oauthErrorUnsafeRedirect,
      resources.text(SeparatorKeys.oauthFrontendErrorInvalidRedirect):
          messages.oauthErrorInvalidRedirect,
      resources.text(SeparatorKeys.oauthFrontendErrorBrowserFailed):
          messages.oauthErrorBrowserFailed,
      resources.text(SeparatorKeys.oauthFrontendErrorRegistrationFailed):
          messages.oauthErrorRegistrationFailed,
      resources.text(SeparatorKeys.oauthErrorCodeVaultStorageFailed):
          messages.oauthErrorStorageFailed,
    };
    return messagesByCode[code] ?? messages.oauthError;
  }

  void _fail(String email, DiscoveredAccount? discovered, String message) {
    state.value = SetupState(
      stage: SetupStage.failed,
      email: email,
      discovered: discovered,
      message: message,
    );
  }

  String _message(String code) {
    if (code == AppRequestKeys.unsupportedAuth ||
        code == AppRequestKeys.authenticationMismatch) {
      return messages.accountUnsupportedAuth;
    }
    return messages.setupError;
  }

  bool _validAddress(String value) =>
      value.isNotEmpty &&
      value
              .split(SeparatorResources.current.text(SeparatorKeys.textAtSign))
              .length ==
          2;
}
