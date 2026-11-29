# ADR-0039: Generic list data in statements and documentation

## Status

Accepted on 2026-11-29. This decision implements R73 and refines R60, R72 and
R51.

## Context

The maintainer stated: "git.db andrebbe generalizzato" and then "nella docs e
nel file .sql (git.sql)". One engine SQL resource contained a concrete channel
identifier from the Git dogfooding fixture, and a live architecture paragraph
described that list instead of the mechanism. R60 already says the shipped
profile has no list and the user adds every one, while R72 says no behavioural
value is hardcoded. The remaining literals made a general engine look tied to
one public list.

## Decision

Every SQL resource is generic: list-dependent values are named markers from
`data/format/separators.yaml`, filled through a typed helper in `SqlResources`.
Concrete values live in versioned fixtures under `data/fixtures` and are read
by tests. Live documentation describes the mechanism without naming a
particular list. Verbatim maintainer directives and the historical context of
an ADR keep a concrete example because they record what was asked at the time,
not how the application behaves now. A guard reads the list identifiers from
the versioned fixture catalogue and fails if one appears in a statement.

## Consequences

A new list needs no change to SQL or to architecture documentation. The
corruption test can exercise any channel, so a failure is attributed to the
mechanism rather than to a fixture. Existing historical ADRs remain truthful as
records of the original request. The guard gives one focused signal if a
list-specific value returns to a statement.
