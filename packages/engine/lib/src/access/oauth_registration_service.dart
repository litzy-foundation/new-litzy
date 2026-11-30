/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Performs provider-agnostic RFC 7591 dynamic client registration.
///
/// ADR-0042 fixes every field name, parameter value and error code in versioned
/// data and treats the registration response as hostile input. No provider
/// name, client identifier or secret is held by this service.
library;

import 'dart:convert';

import 'package:core/core.dart';
import 'package:protocol/protocol.dart';

import 'access_policy.dart';
import 'oauth_registration_exception.dart';
import 'oauth_registration_http_client.dart';

/// Registers a public OAuth client through an injected HTTPS client.
final class OAuthRegistrationService implements OAuthRegistrationPort {
  /// Creates a service over declarative limits and an injected port.
  const OAuthRegistrationService({required this.policy, required this.http});

  /// Declarative limits applied to every remote document.
  final AccessPolicy policy;

  /// Port that posts registration documents over HTTPS.
  final OAuthRegistrationHttpClient http;

  /// Registers [request] and returns the values assigned by the issuer.
  @override
  Future<OAuthRegistrationResult> register(
    OAuthRegistrationRequest request,
  ) async {
    final resources = SeparatorResources.current;
    final endpoint = request.registrationEndpoint;
    if (endpoint == null) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeRegistrationMissingEndpoint,
        'the issuer published no registration endpoint',
      );
    }
    if (!_isSecure(endpoint)) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeRegistrationInsecureTransport,
        'the registration endpoint does not require TLS',
      );
    }
    if (endpoint.origin != request.issuer.origin) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeRegistrationOriginMismatch,
        'the registration endpoint is outside the issuer origin',
      );
    }

    final body = jsonEncode(<String, Object>{
      resources.text(SeparatorKeys.oauthRegistrationRedirectUrisField):
          <String>[request.redirectUri.toString()],
      resources.text(SeparatorKeys.oauthRegistrationAuthMethodField):
          request.profile.tokenEndpointAuthMethod,
      resources.text(SeparatorKeys.oauthRegistrationGrantTypesField):
          request.profile.grantTypes,
      resources.text(SeparatorKeys.oauthRegistrationResponseTypesField):
          request.profile.responseTypes,
      resources.text(SeparatorKeys.oauthRegistrationScopeField): request.scopes
          .join(resources.text(SeparatorKeys.oauthScopeSeparator)),
    });

    late final RegistrationDocument document;
    try {
      document = await http.post(
        endpoint,
        body: body,
        timeout: policy.httpTimeout,
        maxBytes: policy.maxDocumentBytes,
        redirectBudget: policy.redirectBudget,
      );
    } catch (_) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeRegistrationTransportFailed,
        'the registration request could not be completed',
      );
    }
    if (utf8.encode(document.body).length > policy.maxDocumentBytes) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeRegistrationOversizedDocument,
        'the registration document exceeded the policy limit',
      );
    }
    if (!_isSecure(document.finalUri)) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeRegistrationInsecureTransport,
        'the registration response was served over a plaintext transport',
      );
    }
    if (document.finalUri.origin != endpoint.origin) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeRegistrationUnsafeRedirect,
        'the registration response came from another origin',
      );
    }

    final fields = _object(document.body);
    _rejectControlCharacters(fields);
    final clientId = _text(
      fields,
      SeparatorKeys.oauthRegistrationClientIdField,
    );
    if (clientId.isEmpty) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeRegistrationMissingClientId,
        'the registration document omitted the client identifier',
      );
    }
    final rawSecret =
        fields[resources.text(
          SeparatorKeys.oauthRegistrationClientSecretField,
        )];
    if (rawSecret != null && rawSecret is! String) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeRegistrationInvalidDocument,
        'the client secret field is not text',
      );
    }
    final clientSecret = rawSecret is String && rawSecret.trim().isNotEmpty
        ? rawSecret.trim()
        : null;
    final method =
        fields[resources.text(SeparatorKeys.oauthRegistrationAuthMethodField)];
    if (method != null &&
        method !=
            resources.text(SeparatorKeys.oauthRegistrationAuthMethodNone)) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeRegistrationUnsupportedAuthMethod,
        'the registration response requires an unsupported auth method',
      );
    }
    return OAuthRegistrationResult(
      issuer: request.issuer,
      registrationEndpoint: endpoint,
      clientId: clientId,
      clientSecret: clientSecret,
      tokenEndpointAuthMethod: resources.text(
        SeparatorKeys.oauthRegistrationAuthMethodNone,
      ),
    );
  }

  Map<String, dynamic> _object(String body) {
    final Object? decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException {
      throw _failure(
        SeparatorKeys.oauthErrorCodeRegistrationInvalidDocument,
        'the registration document is not valid JSON',
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeRegistrationInvalidDocument,
        'the registration document is not a JSON object',
      );
    }
    return decoded;
  }

  String _text(Map<String, dynamic> fields, List<String> key) {
    final value = fields[SeparatorResources.current.text(key)];
    if (value == null) return '';
    if (value is! String) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeRegistrationInvalidDocument,
        'a registration field is not text',
      );
    }
    return value.trim();
  }

  void _rejectControlCharacters(Object? value) {
    if (value is String) {
      if (TextTokens.containsControlCharacter(value)) {
        throw _failure(
          SeparatorKeys.oauthErrorCodeRegistrationControlCharacter,
          'a registration field contains a control character',
        );
      }
      return;
    }
    if (value is List<Object?>) {
      for (final entry in value) {
        _rejectControlCharacters(entry);
      }
      return;
    }
    if (value is Map<String, dynamic>) {
      for (final entry in value.entries) {
        _rejectControlCharacters(entry.key);
        _rejectControlCharacters(entry.value);
      }
    }
  }

  bool _isSecure(Uri uri) {
    if (uri.scheme ==
        SeparatorResources.current.text(SeparatorKeys.oauthSecureScheme)) {
      return true;
    }
    if (!policy.allowLoopbackPlaintextFixtures) return false;
    final resources = SeparatorResources.current;
    final host = uri.host.toLowerCase();
    return host == resources.text(SeparatorKeys.textLocalhost) ||
        host == resources.text(SeparatorKeys.textLoopbackIpv4) ||
        host == resources.text(SeparatorKeys.textLoopbackIpv6);
  }

  OAuthRegistrationException _failure(List<String> codeKey, String message) =>
      OAuthRegistrationException(
        SeparatorResources.current.text(codeKey),
        message,
      );
}
