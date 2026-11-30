/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// The in-app credential flow for Litzy front-ends.
///
/// R37 requires credentials to be acquired inside the application, and R35
/// requires the operating system keychain to hold them. This package provides
/// the ports, the vault that connects them and the Linux libsecret adapter.
/// Mobile and desktop Flutter adapters belong in the client package, and fakes
/// belong in tests.
library;

export 'src/configured_oauth_provider.dart';
export 'src/credential_vault.dart';
export 'src/http_oauth_token_client.dart';
export 'src/oauth_code_flow.dart';
export 'src/libsecret_store.dart';
export 'src/loopback_oauth_fixture_browser_launcher.dart';
export 'src/loopback_oauth_redirect_listener.dart';
export 'src/oauth_browser_launcher.dart';
export 'src/oauth_environment_keys.dart';
export 'src/oauth_engine_registration_port.dart';
export 'src/oauth_frontend_session.dart';
export 'src/oauth_frontend_session_factory.dart';
export 'src/oauth_frontend_stage.dart';
export 'src/oauth_frontend_starter.dart';
export 'src/oauth_frontend_status.dart';
export 'src/oauth_provider.dart';
export 'src/oauth_redirect.dart';
export 'src/oauth_redirect_binding.dart';
export 'src/oauth_redirect_listener.dart';
export 'src/oauth_state_factory.dart';
export 'src/oauth_token_http_client.dart';
export 'src/process_oauth_browser_launcher.dart';
export 'src/secure_oauth_state_factory.dart';
export 'src/secret_store.dart';
