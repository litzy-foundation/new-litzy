/// Copyright (c) 2026 Alessio Attilio and the litzy contributors

library;

import 'package:protocol/protocol.dart';
import 'package:test/test.dart';

OAuthConfiguration configuration({
  Uri? registrationEndpoint,
  List<String>? scopes,
}) => OAuthConfiguration(
  issuer: Uri.parse('https://issuer.invalid/tenant'),
  authorizationEndpoint: Uri.parse('https://issuer.invalid/authorize'),
  tokenEndpoint: Uri.parse('https://issuer.invalid/token'),
  registrationEndpoint: registrationEndpoint,
  scopes: scopes ?? <String>['mail.read', 'mail.write'],
  supportsPkce: true,
);

void main() {
  test('an OAuth configuration compares by value', () {
    expect(configuration(), equals(configuration()));
    expect(configuration().hashCode, configuration().hashCode);
    expect(
      configuration(
        registrationEndpoint: Uri.parse('https://issuer.invalid/register'),
      ),
      isNot(equals(configuration())),
    );
  });

  test('an OAuth configuration keeps an immutable scope list', () {
    final scopes = <String>['mail.read'];
    final value = configuration(scopes: scopes);
    scopes.add('mail.send');
    expect(value.scopes, hasLength(1));
    expect(() => value.scopes.add('mail.send'), throwsUnsupportedError);
  });
}
