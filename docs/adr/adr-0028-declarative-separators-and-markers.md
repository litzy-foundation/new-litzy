# ADR-0028: Declarative separators and markers

## Status

Accepted on 2026-11-28. This decision implements R57 and sharpens R47 and R52.

## Context

The maintainer stated: "tutti i separatori e marcatori devono essere chiavi, non
valori , devono finire in yml o similari, non nel codice". R47 already required
keys instead of literal values, and R52 named the control characters that must
not appear as raw escapes. The repository still contained structural literals
such as statement separators, path prefixes, substitution markers and quote
wrappers. A reader could not tell whether such a literal was a format contract
or an implementation detail, and a change to a delimiter required a source edit
instead of a data change.

## Decision

Every separator or marker that code uses to join, split, format, delimit or
substitute values lives in a versioned YAML resource under `data/`. Dart source
holds only a named key and obtains the value through a typed loader. Named API
values such as `Platform.pathSeparator` and `TextTokens` remain valid because
they already express the meaning rather than the raw character. Ordinary
punctuation inside an English sentence is user-visible text and belongs in the
Fluent resources of the `l10n` package, not in the structural token resource.
A test rejects a structural delimiter literal in Dart source, and a missing key
is an explicit error.

## Consequences

The format contract becomes reviewable as data and can be changed without
touching algorithms. Every new delimiter needs a key and a loader call, which
adds a small indirection but prevents another class of hidden literals. The
repository audit in S18 migrates the existing values; P27 stays open until the
audit and its guard test are green. Packaged clients carry the token resource
as an asset, and the loader receives it through the same injection path used
for SQL resources.
