/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Creates opaque authorization states from a secure random source.
///
/// The prefix and byte count are declarative values, as required by R57.
library;

import 'dart:convert';
import 'dart:math';

import 'package:core/core.dart';

import 'oauth_state_factory.dart';

/// Generates a fresh state for every OAuth authorization session.
final class SecureOAuthStateFactory implements OAuthStateFactory {
  /// Creates a stateless factory.
  const SecureOAuthStateFactory();

  @override
  String create() {
    final resources = SeparatorResources.current;
    final bytes = List<int>.generate(
      resources.integer(SeparatorKeys.oauthFrontendStateBytes),
      (_) => Random.secure().nextInt(256),
    );
    final encoded = base64Url
        .encode(bytes)
        .replaceAll(resources.text(SeparatorKeys.oauthPkcePaddingMarker), '');
    return '${resources.text(SeparatorKeys.oauthFrontendStatePrefix)}$encoded';
  }
}
