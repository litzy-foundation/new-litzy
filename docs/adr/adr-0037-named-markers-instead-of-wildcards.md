# ADR-0037: Named markers instead of wildcard markers

## Status

Accepted on 2026-11-29. This decision implements R70 and refines R52 and R57.

## Context

The maintainer stated: "no \* nel codice ho detto, usa le definizioni fatte" and clarified the scope as "nessuna \{*} nel senso tutti i marcatori". An asterisk used as a placeholder in code or data makes a format ambiguous: it can mean a catch-all, a repetition, a protocol response prefix or an intentionally missing value. The repository already defines named markers such as the IMAP untagged prefix and the text quote marker in `data/format/separators.yaml`, reached through typed keys. A literal asterisk in a new format would bypass those definitions and make the same meaning appear in two places.

## Decision

Every marker used by code is a named definition in versioned data with a typed key in `packages/core`. No asterisk is introduced as a wildcard, catch-all or substitution marker in Dart source or versioned data. A format that needs a marker reads an existing key or adds a named key to the resource, as required by ADR-0028. Arithmetic multiplication and quantifiers inside a regular expression stored in versioned data are not markers and remain allowed. A guard test rejects a forbidden wildcard marker in source and data, and the JWZ thread test reads its synthetic-root prefix from the same named resource as production code.

## Consequences

A marker has one definition and one place to change. A new format cannot accidentally depend on an ambiguous catch-all. The guard adds one focused failing signal for a convention that was previously enforced only by review. Existing protocol prefixes in `data/format/separators.yaml` remain valid because they are named definitions, and no mailbox or thread data changes.
