# ADR-0033: Folder-triggered transfer with mbox and Maildir

## Status

Accepted on 2026-11-29. This decision implements R64, refines R48 and keeps
the verification gate of R15 intact.

## Context

R48 already chose mbox and Maildir for import, mbox for export and versioned
YAML rules under `data/rulesets`. The first rule design ran only after a sync
completed. When the remaining choice was presented again, the maintainer
chose "mbox + Maildir, trigger su cartella". A rule that observes a local
folder matches the local-first design better than one tied only to a network
sync, because the user can drop an mbox file or a Maildir into a watched
directory without starting a mailbox operation. The export side needs patch
output as well as mbox so that a thread can leave the application in a form
that technical mailing lists accept.

## Decision

Explicit import accepts an mbox file or a Maildir folder and writes verified
messages into the local profile. Explicit export writes an mbox file or a
patch. Automatic transfer remains declarative: rules are versioned YAML under
`data/rulesets`, name a watched local directory and a destination directory,
and run when the watched directory changes or when a sync completes. A rule
only reads from the watched directory and writes to its declared destination.
No rule may delete, expunge or rewrite a mailbox message, and every import
still passes through checksum and content verification before it is stored.
Both front-ends reach the transfer verbs through the same typed engine, as
required by R13.

## Consequences

The engine needs a folder observer and a declarative rule loader in addition
to the existing import path. Tests use temporary directories and cover a
round trip, a malformed message, a missing rule target and a rule that asks
for a destructive mailbox action. The observer is local and needs no service.
A watched folder can change while the application is closed, so the rule is
evaluated at startup and on change with the same verification path. R64
supersedes the sync-only trigger in R48, and S12 tracks the implementation.
