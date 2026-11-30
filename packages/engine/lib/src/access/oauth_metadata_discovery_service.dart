/// Copyright (c) 2026 Alessio Attilio and the litzy contributors
/// Reads provider-agnostic OAuth metadata from open standard documents.
///
/// ADR-0041 fixes the order of trust, keeps every path and field name in the
/// declarative separator resource and treats each remote document as hostile.
/// No provider name, registered identifier or secret is held here.
library;

import 'dart:convert';

import 'package:core/core.dart';
import 'package:protocol/protocol.dart';

import 'access_policy.dart';
import 'discovery_exception.dart';
import 'discovery_http_client.dart';
import 'oauth_discovery_exception.dart';

/// Derives non-secret OAuth endpoints from the domain of an email address.
final class OAuthMetadataDiscoveryService {
  /// Creates a discovery service over declarative limits and an injected port.
  const OAuthMetadataDiscoveryService({
    required this.policy,
    required this.http,
  });

  /// Declarative limits applied to every remote document.
  final AccessPolicy policy;

  /// Port that reads HTTPS metadata documents.
  final DiscoveryHttpClient http;

  RegExp get _hostname =>
      SeparatorResources.current.pattern(SeparatorKeys.regexHostname);

  /// Reads RFC 8414 metadata first and OpenID Connect metadata second.
  ///
  /// A recoverable failure of the first document falls through to the second;
  /// a transport or hostile-input failure stops both attempts.
  Future<OAuthConfiguration> discover(String domain) async {
    final resources = SeparatorResources.current;
    final normalized = domain.trim().toLowerCase();
    if (TextTokens.containsControlCharacter(normalized) ||
        !_hostname.hasMatch(normalized)) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeInvalidDomain,
        'the email domain is not a valid discovery host',
      );
    }
    final origin = _origin(normalized);
    OAuthDiscoveryException? firstFailure;
    for (final pathKey in const [
      SeparatorKeys.oauthRfc8414PathTemplate,
      SeparatorKeys.oauthOpenIdPathTemplate,
    ]) {
      final path = resources.template(pathKey, <String, Object>{
        resources.text(SeparatorKeys.oauthPathPlaceholder): origin.path,
      });
      final uri = origin.replace(path: path);
      try {
        return _parse(await _read(uri, origin));
      } on OAuthDiscoveryException catch (error) {
        if (_aborts(error)) rethrow;
        firstFailure ??= error;
      }
    }
    throw firstFailure ??
        _failure(
          SeparatorKeys.oauthErrorCodeDiscoveryFailed,
          'no OAuth metadata document could be read',
        );
  }

  Future<DiscoveryDocument> _read(Uri uri, Uri expectedOrigin) async {
    late final DiscoveryDocument document;
    try {
      document = await http.get(
        uri,
        timeout: policy.httpTimeout,
        maxBytes: policy.maxDocumentBytes,
        redirectBudget: policy.redirectBudget,
      );
    } on DiscoveryException catch (error) {
      throw OAuthDiscoveryException(error.code, error.message);
    }
    if (document.body.length > policy.maxDocumentBytes) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeOversizedDocument,
        'the OAuth metadata document exceeded the policy limit',
      );
    }
    if (!_isSecure(document.finalUri)) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeInsecureTransport,
        'the OAuth metadata document was served over a plaintext transport',
      );
    }
    if (document.finalUri.origin != expectedOrigin.origin) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeUnsafeRedirect,
        'the OAuth metadata document did not come from the expected origin',
      );
    }
    return document;
  }

  OAuthConfiguration _parse(DiscoveryDocument document) {
    final resources = SeparatorResources.current;
    final Object? decoded;
    try {
      decoded = jsonDecode(document.body);
    } on FormatException {
      throw _failure(
        SeparatorKeys.oauthErrorCodeInvalidDocument,
        'the OAuth metadata document is not valid JSON',
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeInvalidDocument,
        'the OAuth metadata document is not a JSON object',
      );
    }
    final issuerText = _field(decoded, SeparatorKeys.oauthIssuerField);
    final authorizationText = _field(
      decoded,
      SeparatorKeys.oauthAuthorizationEndpointField,
    );
    final tokenText = _field(decoded, SeparatorKeys.oauthTokenEndpointField);
    if (issuerText.isEmpty || authorizationText.isEmpty || tokenText.isEmpty) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeDiscoveryIncomplete,
        'the document omitted the issuer or a required endpoint',
      );
    }
    final issuer = _secureUri(issuerText);
    if (issuer.origin != document.finalUri.origin) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeIssuerMismatch,
        'the issuer origin differs from the metadata document origin',
      );
    }
    final registrationText = _field(
      decoded,
      SeparatorKeys.oauthRegistrationEndpointField,
    );
    final scopes = _listField(decoded, SeparatorKeys.oauthScopesField);
    final methods = _listField(decoded, SeparatorKeys.oauthPkceMethodsField);
    if (!methods.contains(resources.text(SeparatorKeys.oauthPkceMethodS256))) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeUnsupportedPkce,
        'the document did not advertise the required PKCE method',
      );
    }
    return OAuthConfiguration(
      issuer: issuer,
      authorizationEndpoint: _secureUri(authorizationText),
      tokenEndpoint: _secureUri(tokenText),
      registrationEndpoint: registrationText.isEmpty
          ? null
          : _secureUri(registrationText),
      scopes: scopes,
      supportsPkce: true,
    );
  }

  String _field(Map<String, dynamic> fields, List<String> key) {
    final value = fields[SeparatorResources.current.text(key)];
    if (value == null) return '';
    if (value is! String) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeInvalidDocument,
        'a metadata field is not text',
      );
    }
    if (TextTokens.containsControlCharacter(value)) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeUnsafeControlCharacter,
        'a metadata field contains a control character',
      );
    }
    return value.trim();
  }

  List<String> _listField(Map<String, dynamic> fields, List<String> key) {
    final value = fields[SeparatorResources.current.text(key)];
    if (value == null) return const <String>[];
    if (value is! List<Object?>) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeInvalidDocument,
        'a metadata list is not an array',
      );
    }
    final entries = <String>[];
    for (final entry in value) {
      if (entry is! String) {
        throw _failure(
          SeparatorKeys.oauthErrorCodeInvalidDocument,
          'a metadata list entry is not text',
        );
      }
      if (TextTokens.containsControlCharacter(entry)) {
        throw _failure(
          SeparatorKeys.oauthErrorCodeUnsafeControlCharacter,
          'a metadata list entry contains a control character',
        );
      }
      final text = entry.trim();
      if (text.isNotEmpty) entries.add(text);
    }
    return List<String>.unmodifiable(entries);
  }

  Uri _secureUri(String text) {
    final uri = Uri.tryParse(text);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeInvalidDocument,
        'a metadata field is not an absolute URI',
      );
    }
    if (!_isSecure(uri)) {
      throw _failure(
        SeparatorKeys.oauthErrorCodeInsecureTransport,
        'a metadata endpoint does not require TLS',
      );
    }
    return uri;
  }

  OAuthDiscoveryException _failure(List<String> codeKey, String message) =>
      OAuthDiscoveryException(
        SeparatorResources.current.text(codeKey),
        message,
      );

  Uri _origin(String domain) {
    if (policy.allowLoopbackPlaintextFixtures &&
        policy.loopbackFixtureHttpPort > 0 &&
        _isLoopback(domain)) {
      return Uri.http('$domain:${policy.loopbackFixtureHttpPort}');
    }
    return Uri.https(domain);
  }

  bool _isLoopback(String host) {
    final resources = SeparatorResources.current;
    return host == resources.text(SeparatorKeys.textLocalhost) ||
        host == resources.text(SeparatorKeys.textLoopbackIpv4) ||
        host == resources.text(SeparatorKeys.textLoopbackIpv6);
  }

  bool _isSecure(Uri uri) {
    if (uri.scheme ==
        SeparatorResources.current.text(SeparatorKeys.oauthSecureScheme)) {
      return true;
    }
    if (!policy.allowLoopbackPlaintextFixtures) return false;
    return _isLoopback(uri.host.toLowerCase());
  }

  bool _isRemote(OAuthDiscoveryException error) {
    final resources = SeparatorResources.current;
    return error.code ==
            resources.text(SeparatorKeys.oauthErrorCodeInsecureTransport) ||
        error.code ==
            resources.text(SeparatorKeys.oauthErrorCodeUnsafeRedirect) ||
        error.code ==
            resources.text(SeparatorKeys.oauthErrorCodeOversizedDocument) ||
        error.code ==
            resources.text(SeparatorKeys.oauthErrorCodeUnsafeControlCharacter);
  }

  bool _aborts(OAuthDiscoveryException error) =>
      _isRemote(error) ||
      error.code ==
          SeparatorResources.current.text(
            SeparatorKeys.oauthErrorCodeInvalidDomain,
          );
}
