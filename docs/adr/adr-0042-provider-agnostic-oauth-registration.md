# ADR-0042: Provider-agnostic OAuth dynamic registration

## Status

Accepted on 2026-11-30. This decision refines R10, R35, R53, R55, R57 and R72
and records the second implementation slice of S15b. It leaves P24 open.

## Context

ADR-0041 made OAuth configuration discoverable from open metadata without a
provider table, but a generic client still needs a registered client
identifier. R55 forbids a table of provider identifiers because it would
reintroduce the exceptions R10 removes, and R37 forbids a versioned secret.
RFC 7591 solves the identifier problem by letting a client register itself at
the registration endpoint published in the discovery document. A public client
authenticates with PKCE and normally has no secret. If a provider nevertheless
returns a secret in the registration response, the client must keep it out of
versioned files and move it directly into the operating system keychain.

The registration document and the token response are untrusted remote input.
They may be served over plaintext, redirect across origins, exceed a safe
size, hide control characters in a field, omit the client identifier, echo an
auth method the client cannot support or return malformed JSON. R53 requires
that these inputs fail closed without leaking a secret to a log, an argument,
a fixture or a versioned file.

The password access path must remain unchanged. Neither front-end is part of
this slice, and XOAUTH2 still waits for a later decision.

## Decision

The protocol carries immutable `OAuthRegistrationRequest`,
`OAuthClientProfile` and `OAuthRegistrationResult` values and a typed
`OAuthRegistrationPort`. The engine owns `OAuthRegistrationService`, which
posts a public-client profile to the discovered registration endpoint through
an injected HTTPS client. The request contains the discovered issuer, the
redirect URI, the requested scopes and the declarative grant, response and
token endpoint auth method values. The result contains the generated client
identifier and an optional client secret held in memory only until the vault
writes it to the operating system keychain.

The service rejects a plaintext remote registration endpoint, a final URL
outside the endpoint origin, a body above the declarative byte limit, control
characters in any response field, malformed or mistyped JSON, a missing client
identifier and a token endpoint auth method other than the public-client
method required by this client. It also rejects a registration endpoint
outside the issuer origin so a metadata document cannot turn the client into
an unrestricted HTTP caller. Every failure is a typed
`OAuthRegistrationException` with a deterministic code.

The security package adds `ConfiguredOAuthProvider`, built only from an
`OAuthConfiguration` and an `OAuthRegistrationResult`. It builds the
authorization URI with state and an S256 PKCE challenge, keeps the generated
verifier in memory keyed by state, and redeems an authorization code by
posting that verifier to the discovered token endpoint. It validates the token
response with the same transport, origin, size, control character and shape
rules. `CredentialVault` keeps its provider-list constructor and gains a
configuration-driven constructor that shares the existing keychain port.
Access and refresh tokens continue through the vault; a client secret, when
present, goes straight to `SecretStore` and nowhere else.

Every endpoint field name, registration parameter, parameter value, error
code, key template and numeric limit lives in `data/format/separators.yaml`
under named keys in `SeparatorKeys`. No provider name, precompiled provider
list, client identifier or secret is versioned. No front-end or XOAUTH2 change
is part of this slice, and P24 remains open until both front-ends and XOAUTH2
land.

## Consequences

Litzy can register a public client at any provider that publishes RFC 7591
metadata without knowing the provider in advance. A hostile registration or
token document cannot downgrade transport, escape its origin, inject control
characters, grow without limit or smuggle a secret into a file or a log. The
password flow stays available for providers without usable OAuth metadata.

Both front-ends can later construct the configured provider from the same
discovered values, but neither can start an OAuth flow yet. Providers that
only support OAuth remain unavailable under P24 until the front-end slice and
XOAUTH2 are implemented.
