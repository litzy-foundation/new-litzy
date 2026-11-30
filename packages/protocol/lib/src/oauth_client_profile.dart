/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
part of 'message.dart';

/// Immutable set of RFC 7591 parameters that describe a public OAuth client.
///
/// R10 forbids a provider table, so the profile holds only declarative OAuth
/// parameter values and never names a provider or carries a secret.
final class OAuthClientProfile {
  /// Creates a profile whose parameter lists cannot be changed afterwards.
  factory OAuthClientProfile({
    required List<String> grantTypes,
    required List<String> responseTypes,
    required String tokenEndpointAuthMethod,
  }) => OAuthClientProfile._(
    grantTypes: List<String>.unmodifiable(grantTypes),
    responseTypes: List<String>.unmodifiable(responseTypes),
    tokenEndpointAuthMethod: tokenEndpointAuthMethod,
  );

  const OAuthClientProfile._({
    required this.grantTypes,
    required this.responseTypes,
    required this.tokenEndpointAuthMethod,
  });

  /// OAuth grant types requested at registration.
  final List<String> grantTypes;

  /// OAuth response types requested at registration.
  final List<String> responseTypes;

  /// Token endpoint auth method that identifies this client as public.
  final String tokenEndpointAuthMethod;

  @override
  bool operator ==(Object other) =>
      other is OAuthClientProfile &&
      other.tokenEndpointAuthMethod == tokenEndpointAuthMethod &&
      _same(other.grantTypes, grantTypes) &&
      _same(other.responseTypes, responseTypes);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(grantTypes),
    Object.hashAll(responseTypes),
    tokenEndpointAuthMethod,
  );

  static bool _same(List<String> first, List<String> second) {
    if (first.length != second.length) return false;
    for (var index = 0; index < first.length; index++) {
      if (first[index] != second[index]) return false;
    }
    return true;
  }
}
