# ADR-0041: Provider-agnostic OAuth metadata discovery

## Status

Accepted on 2026-11-30. This decision refines R10, R53, R55, R57 and R72 and
records the first implementation slice of S15b. It leaves P24 open.

## Context

R55 sequences password access before OAuth because a generic OAuth client needs
a registered client identifier, and a table of provider identifiers would
reintroduce the exceptions that R10 forbids. R53 nevertheless requires automatic
access for every RFC-compliant provider, and R57 and R72 require every path,
field name and marker that steers behaviour to live in versioned data rather
than in Dart source.

RFC 8414 and OpenID Connect publish the issuer, the authorization endpoint, the
token endpoint, optional supported scopes, an optional registration endpoint and
the supported PKCE methods in a JSON document at a well-known path. That
document is enough to configure a client without naming a provider. The
document is untrusted remote input: it can be served over plaintext, redirect
across origins, claim a foreign issuer, carry an excessive body, hide control
characters in a URL or omit the endpoints the client needs.

The password path must keep working when an endpoint advertises OAuth but the
metadata cannot be read or validated. No token, authorization code, PKCE
verifier, client identifier or client secret belongs in this slice, and none of
those values may be versioned.

## Decision

The engine owns an `OAuthMetadataDiscoveryService` behind the typed protocol.
When autoconfiguration reports an OAuth bearer endpoint, account discovery asks
the metadata service for the email domain. The service reads RFC 8414 metadata
first and OpenID Connect metadata second. It accepts only a document whose
final URL is HTTPS on the expected origin, whose issuer has the same origin as
that document, and whose issuer and endpoint URLs are secure and free of
control characters. It rejects a body larger than the declarative limit,
malformed JSON, a missing issuer, authorization endpoint or token endpoint, and
a PKCE method list without S256. A registration endpoint is optional and is
carried as a nullable field; no dynamic registration request is made.

A failure is a typed `OAuthDiscoveryException` with a deterministic code.
Account discovery catches that exception, leaves the OAuth configuration null
and returns the password endpoints untouched. A password-only account does not
trigger a metadata request at all.

Every well-known path template, metadata field name and PKCE method value lives
in `data/format/separators.yaml` under named keys in `SeparatorKeys`. The
protocol carries an immutable `OAuthConfiguration` value across the in-process
boundary, and `DiscoveredAccount` gains an optional field with a null default so
existing callers keep compiling.

This slice does not register a client, run an authorization flow, exchange a
code or change either front-end. ADR-0043 and S38 later landed the engine
XOAUTH2 transport, which uses the configuration discovered here without adding
a provider table or a credential value to source. P24 stays open until dynamic
registration, both front-ends and the real OAuth flow land.

## Consequences

Litzy can derive OAuth endpoints from any provider that publishes standard
metadata without a provider table, a versioned secret or a client identifier.
A hostile or incomplete metadata document cannot downgrade transport, escape
its origin, inject control characters or abort password discovery. The typed
configuration reaches both front-ends through the same protocol as the mail
endpoints, but neither front-end can use it yet. Clients that publish no usable
metadata keep the password flow, and OAuth-only providers remain unavailable
under P24.
