# ADR-0038: Every behavioural value is declarative

## Status

Accepted on 2026-11-29. This decision implements R72 and broadens R47, R51,
R52 and R57.

## Context

The maintainer stated: "i valori vanno sempre in file yml fuori dal codice,
tutto parsato, nessun valore deve essere hardcodato". Earlier decisions moved
particular kinds of values out of source: user-visible text into Fluent, SQL
into standalone resources, control characters into `TextTokens`, and
separators and markers into `data/format/separators.yaml`. A tool added during
the version closeout then declared its option names, heading prefixes and tag
prefix as Dart constants, which reintroduced the same problem under a new
name. A value hidden in source has no single place to change and no guard that
can detect a regression.

## Decision

Every value that configures, limits, names, formats, marks, addresses or
otherwise steers behaviour is declared in versioned YAML under `data/` and
read through a typed loader. Source code expresses logic and keys, never the
value itself. A tool that runs outside the app uses the same resource as the
packages and locates the workspace root in the same way. A missing or
malformed value raises an explicit error at startup, and a source guard rejects
a new hardcoded value in the files brought under this decision. The release
news tool takes its option names, default path, heading prefixes and tag
prefix from `data/format/separators.yaml` through `SeparatorKeys`, and its
control characters from `TextTokens`.

The structural constants of the Dart language are not behavioural values.
Zero and one as arithmetic identities, loop bounds, boolean literals, `null`,
type names and operator symbols stay in source because they are the language
itself rather than data. Diagnostic prose written for a developer is not a
behavioural value either. Q15 closes this boundary by maintainer decision, and
P38 tracks the audit of the remaining source files after the 1.0.0 tag.

## Consequences

A behavioural value has one definition, one typed key and one place to change.
A regression becomes a failing guard rather than a review burden. The release
workflow and a local tool invocation read the same YAML as the app, so a
version heading cannot drift between them. Existing declarations in
`data/format/separators.yaml` remain valid. The audit of older source files is
real work tracked in P38 and is not closed by this decision alone.
