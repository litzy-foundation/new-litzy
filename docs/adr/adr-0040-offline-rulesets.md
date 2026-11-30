# ADR-0040: Client-side rulesets work offline

## Status

Accepted on 2026-11-30. This decision closes Q3 and implements R78. It refines
R2, R19, R22 and R23.

## Context

Litzy keeps all reading and triage work on the user's device. R2 places
declarative configuration under `data/`, R19 and R22 put sources, filters and
local agents behind one governance surface, and R23 forbids a service operated
by the project. Q3 asked whether client-side rulesets are available offline. A
ruleset that needs a remote lookup would break the local-first contract and make
triage depend on a network that may not exist on a train, an aircraft or an
offline workstation.

## Decision

Every ruleset shipped by Litzy is versioned YAML under `data/`, parsed through
a typed loader and bundled with the client that uses it. Evaluation is local
and needs no account, network request or project-operated service. A ruleset
update arrives with an application release or through an explicit local import
that follows the same verification rules as other transfer data. A user may
edit a local copy, but a remote fetch is never a precondition for reading,
searching or triaging.

## Consequences

Reading and triage keep working without connectivity, and the rules that drive
them remain reviewable in versioned data. A new ruleset needs a release or an
explicit local transfer, so the verification gate still governs changes that
cross a profile boundary. The decision adds no server and no credential path.
Rulesets that would require live remote data are out of scope until a new
maintainer decision supersedes this ADR.
