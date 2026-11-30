/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'dart:convert';
import 'dart:math';

import 'package:protocol/protocol.dart';
import 'package:test/test.dart';

String _opaque() => base64Url.encode(
  List<int>.generate(15, (_) => Random.secure().nextInt(256)),
);

String _domain() => '${_opaque()}.invalid';

void main() {
  test(
    'a registration request keeps its scope and profile lists immutable',
    () {
      final scopes = <String>[_opaque()];
      final request = OAuthRegistrationRequest(
        issuer: Uri.https(_domain()),
        registrationEndpoint: Uri.https(_domain(), '/${_opaque()}'),
        redirectUri: Uri(),
        scopes: scopes,
        profile: OAuthClientProfile(
          grantTypes: <String>[_opaque()],
          responseTypes: <String>[_opaque()],
          tokenEndpointAuthMethod: _opaque(),
        ),
      );
      final added = _opaque();

      scopes.add(added);

      expect(request.scopes, hasLength(1));
      expect(request.scopes, isNot(contains(added)));
      expect(() => request.scopes.add(added), throwsUnsupportedError);
      expect(() => request.profile.grantTypes.clear(), throwsUnsupportedError);
    },
  );

  test('a registration result compares by value and has no provider name', () {
    final identifier = _opaque();
    final issuer = Uri.https(_domain());
    final endpoint = Uri.https(_domain(), '/${_opaque()}');
    final method = _opaque();
    final first = OAuthRegistrationResult(
      issuer: issuer,
      registrationEndpoint: endpoint,
      clientId: identifier,
      clientSecret: null,
      tokenEndpointAuthMethod: method,
    );
    final second = OAuthRegistrationResult(
      issuer: issuer,
      registrationEndpoint: endpoint,
      clientId: identifier,
      clientSecret: null,
      tokenEndpointAuthMethod: method,
    );

    expect(first, second);
    expect(first.hashCode, second.hashCode);
    expect(first.clientSecret, isNull);
    expect(first.toString(), isNot(contains(identifier)));
  });
}
