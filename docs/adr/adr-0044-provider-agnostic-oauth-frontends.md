# ADR-0044: Provider-agnostic OAuth front-end sessions

## Status

Accepted on 2026-11-30. This decision refines R13, R35, R37, R53, R55, R57,
R72 and records the next implementation slice of S15b. It leaves P24 open.

## Context

ADR-0041 made OAuth configuration discoverable from open metadata, and
ADR-0042 made client registration and authorization-code redemption available
without naming a provider. Neither decision made the feature reachable from
the CLI or the GUI. A user can type only an email address, so the front-end
must derive the issuer, register a client, open the authorization endpoint,
receive the redirect, bind the returned code to the original state and hand
the token to the keychain without ever showing a provider list.

The authorization redirect is hostile input. It may answer with a different
state, an unsafe host or path, a cancellation error, a control character or a
code that does not belong to this session. The redirect must be bound to one
locally created loopback listener and one generated state. The code and the
resulting token are secrets. The browser URL is public only after the state
field has been removed, because that field binds the redirect to this session.
Both front-ends must receive only a status view that carries the sanitized
browser URL and a failure code, never the state, code, token or client secret.

R55 keeps password access first. The OAuth path is selected only when
discovery reports bearer authentication and no password branch changes.
XOAUTH2 is a separate transport slice, so this slice stops after the token is
in the keychain and does not claim that an OAuth-only account can read mail.

## Decision

The security package owns one `OAuthFrontendSession`. It receives the
discovered public configuration, an engine-backed registration port, a keychain
port, a browser launcher, a loopback redirect reader and a state factory. The
session starts the loopback listener, generates a random state, registers a
public client through the typed engine verb, builds the configured provider
from the registration result, stores an optional client secret, opens the
authorization URI and waits for the redirect. It accepts a code only when the
redirect address, path, state field and code field match the values created by
that session. It redeems the code through the existing configured provider and
writes the token through `CredentialVault`.

A typed status publishes only the stage, the browser URI with its state field
removed and an optional failure code. The CLI prints that status as structured output and uses a
declarative browser command. The GUI shows the same status through the setup
surface and uses the same browser command. Both front-ends call the same
session, so neither owns redirect parsing, state validation or secret storage.

Every path, host, scheme, query field, error value, state prefix, random byte
count, browser command, argument template, timeout and failure code lives in
`data/format/separators.yaml` behind a named key in `SeparatorKeys`. Visible
sentences live in the Fluent resource and are reached through typed message
members. No provider name, provider table, authorization code, access token,
refresh token or client secret is written to Dart source, a fixture, an
argument, an environment value, a versioned file or a log.

## Consequences

A user can start a provider-agnostic OAuth authorization from either
front-end with only an email address. A redirect from another listener, path
or state is rejected before redemption, and a cancellation or keychain failure
becomes a deterministic status. The password flow remains the default and is
unchanged.

P24 stays open because no real provider authorization has been exercised and
an OAuth-only account has not yet been connected to a mailbox; the engine
XOAUTH2 transport from S38 is already available. Five-target evidence for the browser and
loopback listener also remains outside this slice where a target cannot be
exercised on the workstation. The hosted workflow continues to record that
evidence for the binaries it can run.
