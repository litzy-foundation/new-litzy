/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// GUI keychain adapter backed by `flutter_secure_storage`.
///
/// R35 and R55 require credentials in the operating system keychain on every
/// target. The plugin maps to Keychain on iOS and macOS, Keystore on Android,
/// Credential Manager on Windows and libsecret on Linux. No secret is written
/// to SQLite, a versioned file or a log by this adapter.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:security/security.dart';

/// Stores secrets through the platform secure storage plugin.
final class FlutterSecureStorageStore implements SecretStore {
  /// Creates an adapter over an injected plugin for deterministic tests.
  const FlutterSecureStorageStore({this.storage});

  /// Plugin used for keychain access, or a fresh one when absent.
  final FlutterSecureStorage? storage;

  /// Storage used when [storage] is not injected.
  ///
  /// macOS debug acceptance runs the compiled app without a keychain entitlement
  /// that grants the data protection keychain. The file-based keychain with an
  /// item accessible after the first device unlock avoids an interactive
  /// keychain prompt in a headless hosted session and still keeps the secret in
  /// the operating system keychain.
  @visibleForTesting
  static const FlutterSecureStorage defaultStorage = FlutterSecureStorage(
    mOptions: MacOsOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
      usesDataProtectionKeychain: false,
    ),
  );

  FlutterSecureStorage get _storage => storage ?? defaultStorage;

  @override
  Future<void> put(String key, String secret) =>
      _run(() => _storage.write(key: key, value: secret));

  @override
  Future<String?> get(String key) => _run(() => _storage.read(key: key));

  @override
  Future<void> remove(String key) => _run(() => _storage.delete(key: key));

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on PlatformException catch (error) {
      throw SecretStoreException(error.message ?? error.code);
    } on MissingPluginException catch (error) {
      throw SecretStoreException(
        error.message ?? 'missing secure storage plugin',
      );
    }
  }
}
