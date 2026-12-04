# Milestones for version 1.1.0

This file is the compact plan for the next version. It replaces the broad
`Later work` note in `docs/roadmap.md` as the place where upcoming work is
planned, while the roadmap keeps the detailed history of delivered slices and
the problem register keeps the evidence for each problem. Version 1.1.0 is not
tagged, so these milestones have no dates yet. A milestone closes only when its
evidence is recorded in the roadmap and the problem register.

## Compacted state after 1.0.0

Version 1.0.0 established the product shape: one embedded engine in a Dart
isolate, SQLite metadata and full-text search, local compressed blobs, public
list reading without an account, password access through the operating system
keychain, explicit and declarative transfer, and thin graphical and terminal
clients over the same typed ports. The five-target acceptance workflow and the
tag release produced six verified artifacts, with the release news taken from
the changelog entry for the tagged version. The detailed capability list is in
`CHANGELOG.md`, and the decisions are in `docs/requirements.md` and the ADRs.

The release closeout is documented. P28 records the six verified artifacts,
P29 records the retirement of `litzy-foundation/litzy`, and P35 records the
green release gate. P39 and P40 record the hosted acceptance fixes, and P41
records the iOS timeout correction. The former repository was deleted after the
token acquired the required scope.

Open work is concentrated in P24 and P38. P24 is a known limitation of 1.0.0
rather than a regression. P38 concerns the remaining audit of declarative values
after the release tool was migrated. The questions Q1, Q3 and Q4 are settled in
requirements: the web stays out of scope, bundled rulesets work offline, and
the project keeps its Mozilla Public License 2.0.

## M1 — Close the remaining documentation record

The goal is to make the documentation match the published release and the code,
and to retire the former public repository under R59. The work is limited to
evidence: confirm the repository deletion through the GitHub CLI, merge the
documentation that closes P28, P29 and P35, and align the register entries for
P39 and P40 with their implemented code. No feature belongs in this milestone.

Closure evidence is the confirmed absence of `litzy-foundation/litzy`, the merged
documentation pull request, and register entries that name the six artifacts and
the verified tag and mark P39, P40 and P41 closed. The repository deletion is
confirmed through the GitHub CLI and no longer blocks the milestone.
References: R59, R65, R75, S19, S20, S23, S27, S28, S29, S31, P28, P29, P35,
P39, P40 and P41.

## M2 — Provider-agnostic OAuth

The goal is to connect providers that require OAuth without introducing a
provider table, while keeping the password-first flow from 1.0.0. The work is to
define a registration mechanism that does not depend on a private client
identifier in versioned data, complete the `OAuthProvider` port, and use it from
both the CLI and the GUI. Tokens remain in the operating system keychain under
R35 and R37, and no secret enters an argument, environment value, file or log.

Closure evidence is a real OAuth flow on one provider and a password flow on
another, exercised through both front-ends, with P24 closed in the register.
References: R10, R35, R37, R53, R55, ADR-0025, S15b and P24.

## M3 — Finish the declarative value audit

The goal is to apply R72 to the source files that still carry behavioural
values as literals. The work is an audit of Dart source, test code, fixtures and
workflows for option names, paths, prefixes and limits, followed by migration to
typed YAML loaders and guards that reject a new hardcoded value. Language-level
constants stay in source as settled by ADR-0038, so the audit does not remove
zero, one, booleans or operator symbols.

Closure evidence is a clean guard run, the migrated loaders, and the closure of
P38. References: R47, R51, R52, R57, R72, ADR-0038, S26 and P38.

## M4 — Settle the open decisions

The goal is to remove ambiguity before larger work is planned. Q1 decides
whether the web target remains out of scope under R1. Q3 decides whether
client-side rulesets work offline and, if accepted, defines their local storage
and update behaviour. Q4 selects the SPDX license for the contributors named in
the copyright notice under R12 and R61. Each decision lands as a requirement,
an ADR where it changes architecture, and a slice in the roadmap.

Closure evidence is R77, R78 and R79 in `docs/requirements.md`, ADR-0040 for
offline rulesets, the Mozilla Public License 2.0 text in `LICENSE`, and the
S32, S33 and S34 slices in the roadmap. References: R1, R12, R19, R61, Q1, Q3
and Q4.

## M5 — Search, threads and plugin governance

The goal is to polish the reading model and open the extension surface without
changing the local-first boundary. The work is full-text search ranking and
snippets over the existing FTS5 index, branch-aware thread rendering
improvements, and one governance surface for sources, filters and local agents
as required by R19 and R22. Plugins remain local and cannot bypass the
verification gate used by transfer.

Closure evidence is engine tests for search and threading, real binary
acceptance of the reading flows on the five targets, and a documented plugin
contract. References: R19, R22, R25, R48, S7 and ADR-0011.

Status: ranking, branch ordering and the governance declarations are landed.
S43 serves plugin governance through the typed engine contract with
`docs/plugin-contract.md` as its documentation, S44 makes the governance
resources travel with a packaged client, and S45 adds the read-only graphical
surface, so both front-ends now reach the same verb and P50 closes. Hosted
five-target acceptance of the reading flows remains the evidence this
workstation cannot produce, so the milestone records implemented evidence rather
than hosted closure.

## M6 — Redesign the reading interface

The goal is to replace the interface rejected by the maintainer with a declared
visual identity that makes Litzy a real application, as required by R91: a quiet,
dense reader for technical mailing lists rather than a set of default widgets.
The work is the four-step type scale and the named colours under `data/ui`,
the header row with the local actions, the sidebar that separates views from
channels, a topic feed with subject, count and patch chip, and a conversation
that reads like chat while keeping reply branches, quote folding and monospace
diffs.

Closure evidence is a green analyzer and suite, widget coverage of the shell,
the sidebar, the feed and the conversation, and compiled GUI acceptance of the
redesigned client on Linux; the macOS, Windows, Android and iOS binaries stay
unverified on this workstation until hosted CI runs them. References: R13,
R46, R54, R72, R91, S50, S51, S52 and the reading widget tests.

## Documentation homes

`docs/requirements.md` is the home of every directive and open question.
`docs/adr` is the home of architectural decisions. `docs/roadmap.md` is the home
of slices and their status. `docs/milestone-issues.md` is the home of problems
and closure evidence. `CHANGELOG.md` is the home of shipped version news. This
file only plans the next version and points to those homes so that a fact is
written once.
