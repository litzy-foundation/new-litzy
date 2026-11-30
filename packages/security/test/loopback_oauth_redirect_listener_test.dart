/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Covers the absolute redirect URI published by the real loopback listener.
///
/// A server-side `HttpRequest.uri` is relative, so the adapter reconstructs the
/// public URI from the bound redirect before the shared session validates it,
/// as required by ADR-0044.
library;

import 'dart:io';

import 'package:core/core.dart';
import 'package:security/security.dart';
import 'package:test/test.dart';

void main() {
  test('a real loopback redirect is published as an absolute URI', () async {
    final resources = SeparatorResources.current;
    final binding = await const LoopbackOAuthRedirectListener().bind();
    final client = HttpClient();
    final sent = binding.redirectUri.replace(
      queryParameters: <String, String>{
        resources.text(SeparatorKeys.oauthAuthorizationStateField): 'bound',
        resources.text(SeparatorKeys.oauthTokenCodeField): 'issued',
      },
    );
    try {
      final request = await client.getUrl(sent);
      final response = await request.close();
      await response.drain<void>();
      final received = await binding.receive();

      expect(received.cancelled, isFalse);
      expect(received.uri!.scheme, binding.redirectUri.scheme);
      expect(received.uri!.host, binding.redirectUri.host);
      expect(received.uri!.port, binding.redirectUri.port);
      expect(received.uri!.path, binding.redirectUri.path);
      expect(received.uri!.queryParameters, sent.queryParameters);
    } finally {
      client.close();
      await binding.close();
    }
  });
}
