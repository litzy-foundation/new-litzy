# ADR-0043: Opt-in XOAUTH2 IMAP transport

## Status

Accepted on 2026-11-30. This decision refines R10, R39, R53, R55, R57, R72
and R80. It records the engine transport slice S38 and leaves P24 open.

## Context

R39 chooses RFC LOGIN with a password from the operating system keychain as
the default Mode B transport. R55 keeps password access first because a
provider table of client identifiers would violate R10. R35, R37 and R53
require every secret to come from the application or a secure form and to stay
in the keychain, never in an argument, environment value, versioned file,
fixture, exception message or log.

Metadata discovery landed in S35 and can report that an IMAP endpoint accepts
an OAuth bearer token without naming a provider. The protocol already carries
that report as `AccountEndpoint.authentication` and carries a token as
`AccountCredential.oauthBearer`. Neither value was used by the IMAP transport:
the login verifier and the Mode B client always sent RFC LOGIN with the raw
credential value.

A bearer token must not become an unconditional alternative to a password. It
has to be enabled only when a discovered endpoint declares OAuth bearer, so a
server that advertises only password authentication can never receive a token
through a mistaken front-end choice. The SASL XOAUTH2 initial response uses a
unit separator control character and fixed field markers, which R52, R57 and
R72 require to be named values in versioned data rather than literals in Dart
source. An unsafe username or token must be rejected before the client writes
anything to the socket.

## Decision

The IMAP client accepts one `AccountCredential` and derives its authentication
mechanism from the credential kind. A password credential keeps RFC LOGIN and
is the default. An OAuth bearer credential uses `AUTHENTICATE XOAUTH2` and
waits for the server continuation request before sending the base64 encoded
initial response. The client validates the username and the token with the
named control-character check and builds the response from named separator and
marker keys before it opens a connection or writes a command. An unsafe
credential fails with a deterministic typed error whose message contains no
secret material.

The IMAP login verifier permits an OAuth bearer credential only when the
discovered endpoint declares OAuth bearer authentication. A password endpoint
or an endpoint whose authentication method is unspecified keeps RFC LOGIN or
fails before any socket is opened. No provider name, provider table, client
identifier, token literal or credential value is added to source, data or
tests. The command verb, field markers, separator code unit and failure codes
live in `data/format/separators.yaml` under named keys in `SeparatorKeys`.

This slice changes the engine transport and its loopback fixtures only. It
does not register a client, run an authorization flow, exchange a code, add a
CLI option or change the GUI. P24 stays open until dynamic registration, both
front-ends and the real OAuth flow land, and R55 keeps password access first.

## Consequences

Litzy can authenticate to any RFC-compliant IMAP server that declares OAuth
bearer support, using a token obtained by the application and held by the
operating system keychain. Password-only providers keep exactly the RFC LOGIN
path they had before this slice. A bearer credential cannot be sent to an
endpoint that did not declare it, and a control character in the username or
token cannot reach the wire.

The IMAP client now accepts the same credential value for a login check and
for a Mode B sync call, while the existing Mode B verb still carries a password
from the current front-end path. Front-ends have no way to obtain a token or
choose OAuth bearer in the interface, so OAuth-only providers remain
unavailable under P24. The failure codes and SASL markers are shared data, so
a change to the wire format is a versioned resource change rather than a code
edit.
