# ADR-0031: User-managed lists with an empty first run

## Status

Accepted on 2026-11-29. This decision implements R60, supersedes the implicit
catalogue and source of ADR-0021, and refines R2, R24, R41 and R45.

## Context

The maintainer stated: "non settare nessuna mailing list di default, devo
metterle io, si parte da 0 le mette l'utente". A versioned catalogue with four
public lists and a default file selecting the Git list made a fresh
installation start with channels the user had never chosen. When asked where
the user should add lists, the maintainer chose in-app management. When asked
whether test fixtures could keep concrete lists, the maintainer chose fixtures
only. The client must remain one local-first application whose CLI and GUI are
thin clients over the same engine, so list management belongs behind the typed
engine contract rather than inside either front-end.

## Decision

A shipped profile contains zero mailing lists and no selected source. The
versioned catalogue is used only by fixtures and tests; the application never
loads it as a default. The user adds, lists and removes sources through typed
engine verbs reached from both the CLI and the GUI. User-added definitions are
local data in the profile's SQLite database, because the user owns them and
they are not declarative files shipped with the application. A sync request
names a source that the user added, and an absent source fails with a typed
error. The Git list remains available as a fixture and as a list the user may
add, but it is never preconfigured.

## Consequences

The first run is empty, so the interface needs an explicit empty state and an
entry point for adding a list. Acceptance tests seed a list through the typed
verb before syncing, which keeps the same path as a user. Removing an implicit
source means a plain `litzy sync` without a source is no longer a supported
daily command. User definitions stay inside the local profile and are migrated
with the schema rather than edited in the repository. No credential or secret
is ever part of a list definition. P33 stays open until both front-ends have
demonstrated the empty first run and the add flow, and S21 tracks the work.
