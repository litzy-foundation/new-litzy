/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Verifies the keychain options used by the compiled GUI client.
///
/// R35 requires secrets in the operating system keychain, while hosted macOS
/// acceptance has no interactive session to unlock a keychain item. The default
/// adapter must therefore use file-based keychain storage that becomes readable
/// after the first unlock of the device.
library;

import 'package:app/src/secure_storage_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the default macOS keychain avoids interactive item access', () {
    final options = FlutterSecureStorageStore.defaultStorage.mOptions.params;

    expect(options['usesDataProtectionKeychain'], 'false');
    expect(options['accessibility'], 'first_unlock_this_device');
  });
}
