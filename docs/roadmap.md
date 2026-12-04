# Roadmap

This is a living document updated at the end of every slice, as required by
R8. The permanent directives are in `requirements.md`, decisions are in the
ADRs, and problems are in `milestone-issues.md`. Before a version this document
is compacted to the decision and evidence of each closed slice, as required by
R69; the full narrative remains in git history.

## Where we are

The repository was rebuilt from zero on 2026-11-28 after the former tree was
copied to a local backup. Documentation lands before code, and every change
reaches `main` through a stacked pull request with one Conventional Commit.
Version 1.0.0 shipped with six verified artifacts and green five-target CI, as
recorded in P35, and the next version is planned in
`docs/next-version-milestones.md`. The reading interface of 1.0.0 was
rejected by the maintainer, so S50, S51 and S52 redesign it from the
declared tokens upward under R91.

## S0 — Foundation documentation, current slice

Landed R1 through R35, the contribution rules, agent instructions, ADRs, style
skills, development guide and versioned catalogue before any code. Evidence:
the documentation commit merged from a topic branch without an agent trailer;
P1 records the authorship problem.

## S0a — GitHub-native enforcement, landed

The maintainer rejected a pre-receive hook and asked for a GitHub alternative.
R38 and ADR-0014 record the decision; the hook is gone and `pr-guard` plus
branch protection enforce the pull request flow. Evidence:
`docs/repository-security.md` and the check run on every pull request.

## S1 — Engine isolate and typed LMLP transport

Decision: a typed message union crosses isolate ports, with no serialisation.
Landed `core`, `protocol` and `engine`, `InProcessLmlpTransport` with separate
request, response and event streams, and `EngineClient.start` over a real
isolate. Typed verbs then opened a profile, ingested a batch, searched with
FTS5 and read a thread with deterministic error codes. Evidence: isolated
round-trip and persistence tests; R32, R40 and ADR-0003, ADR-0016.

## S2 — SQLite storage, threading and search

Decision: one local SQLite database with recursive thread queries, FTS5 and a
content-addressed blob folder. Landed `LocalDatabase`, verified `BlobStore`
implementations, WAL with a five second busy timeout on every open, and a
`VACUUM INTO` backup. `SqliteBlobStore` is retired from the active path by S9.
A Drift mapping is deferred because Drift 2.35 is async while the storage ports
are synchronous; see P10. Evidence: S2 and S9 tests, ADR-0005, ADR-0017,
ADR-0019.

## S3 — Mode C ingestion

Decision: a local YAML catalogue maps a public list to a channel, and NNTP and
public-inbox are the two readers. Landed `CatalogLoader`, `NntpClient`,
`PublicInboxClient`, `ChannelMapper`, verified batch ingestion and SQLite cursors
per channel. A typed `SyncRequest` refreshes a named source through the real
isolate. Evidence: local fake servers, an end-to-end recorded thread and the
unsafe-identifier test; R24, R39, R41.

## S4 — Mode B with opt-in purge

Decision: IMAP reading moves or marks by default and only expunges on an
explicit per-list decision behind two-phase commit and SHA-256 verification.
Landed `PurgeCoordinator`, the quarantine ledger, a read-only `audit` verb and a
real RFC-compliant IMAP client behind `MailboxPort`. Transport and credential
choices are in ADR-0015; password access later landed in S15. Evidence:
`purge_test.dart` and R15, R39, R43.

## S4a — Secure configuration and OAuth

Decision: no versioned `.env` and no credential in code; the app owns the
credential flow and the OS keychain holds tokens. Landed `packages/security`
with `SecretStore`, `OAuthProvider` and `CredentialVault`, with deterministic
failure codes and fake-based tests. Native adapters landed in S15. Evidence:
R37, R53, R55 and ADR-0007.

## S5 — Terminal client

Decision: the CLI is a thin client over the typed bus and prints structured
JSON. Landed commands for sync, channels, list, show, search, triage, audit,
reply and local Maildir and mbox import, each closing its isolate. Sending stays
in S8. Evidence: compiled-binary acceptance with local fixtures; R13, R26.

## S9 — Local-only contract and storage cleanup

Decision: `protocol` is pure Dart interfaces, immutable values and streams, and
raw messages live in a local blob folder. Landed `LmlpEngine`, the removal of
`SqliteBlobStore` from the active path, the byte-identical legacy migration,
standalone `.sql` resources and WAL with a busy timeout. Evidence: S9 tests;
R40, R42, R44, R51 and ADR-0016 through ADR-0020.

## S14 — Presentation algorithms in core

Decision: restore and adapt the tested thread and quote/diff algorithms rather
than reimplement them. Landed `JwzThreadBuilder` and `QuoteAndDiffAnalyzer` in
`packages/core`. This closed Q13 and supplied S10 and S11. Evidence: adapted
tests in `packages/core/test`.

## S10 — Credential-free Git reading in the CLI

Decision under R60: no default catalogue or source in a profile. Landed
`channels`, `list` and `show` over typed verbs with structured JSON output, and
compiled acceptance with NNTP and public-inbox fixtures. Concrete lists live
only in test fixtures and every sync names its source. Evidence: R45, R60,
ADR-0021, ADR-0031 and P33.

## S11 — Chat-like read-only GUI

Decision: `packages/l10n` and `packages/app` are separate from the engine;
widgets receive immutable state from `ReadingController` through a
`ReadingSource` port. Landed Fluent resources, adaptive channel, topic and
thread panes with quote folding and monospace diffs, declarative layout and
theme assets, typed failure presentation and a guard against literal text. A
widget test opens a real isolate and SQLite database without a credential.
Binary acceptance was added in S14. Evidence: widget and engine-backed tests;
R46, R54, ADR-0020, ADR-0022.

## S12 — Import, export and automatic transfer

Decision from Q10: mbox and Maildir import, mbox and patch export, and rules
triggered by a watched folder or a completed sync, never bypassing the
verification gate. Landed typed export and transfer verbs, declarative rules in
`data/rulesets/transfer.yaml`, CLI and GUI surfaces, and compiled binary
acceptance on both front-ends. Status: implemented; tracked as P16 pending
hosted five-target evidence. Evidence: R48, R64, ADR-0033.

## S13 — Discoverability metadata

Decision: one truthful English description and a small set of topics in
`data/metadata/discoverability.yaml`, mirrored in the README and applied with
`gh repo edit`. Under R60 it names lists the user adds, not a shipped default.
Evidence: R49, P18.

## S14 — Agent-tested binaries and standalone SQL

Decision: the agent launches every binary it builds and all SQL lives in
standalone files. Landed the Linux GUI build through `tool/linux_toolchain`,
compiled CLI and GUI acceptance with temporary profiles, readiness windows
that survive full-suite load, and a SQL guard reading patterns from
`data/quality/sql_guard.yaml`. Status: done for Linux; other targets were
unverified locally and are covered by S17. Evidence: R50, R51, P20, P36.

## S15 — Automatic mail access

Decision: the user supplies only an email address and an obscured password;
discovery is provider agnostic, TLS is mandatory and credentials live in the
OS keychain. Landed typed discovery and connect verbs, a declarative policy
under `data/access/policy.yaml`, CLI libsecret and GUI
`flutter_secure_storage` adapters, and compiled binary acceptance against
loopback fixtures. Status: complete for password-based providers with evidence
in P21; OAuth-only providers remain in P24. Evidence: R53, R55, ADR-0025.

## S15b — Provider-agnostic OAuth

The metadata discovery slice is implemented in S35. The remaining OAuth client
work stays open under R55 and P24. A PKCE client needs a registered identifier
that open discovery documents do not publish, and deriving one from a provider
name would violate R10. Both front-ends must share one port and keep tokens in
the OS keychain when this lands.

## S15a — Named control characters

Decision: `TextTokens` and a validation function replace raw escapes, and a
guard reads its detection patterns from `data/quality`. Landed across every
Dart source directory. Evidence: R52, P23, ADR-0028.

## S16 — Quiet Workshop style and real-app baseline

Decision: `data/ui/theme.yaml` is the single source of colour, spacing, type,
radius, elevation, density and motion tokens, shared by all targets. Landed the
theme wiring, account setup with an obscured password and public-reading skip,
a settings surface with non-secret counts and empty states, a sync card that
retries through the typed transfer port, and a named channel empty state.
Composer and sending are in S8. Status: implemented in the client, tracked as
P22 and P35 pending hosted five-target evidence. Evidence: R54, R65, ADR-0026.

## S17 — Continuous integration on every target

Decision from the maintainer: "aggiungi i ci e i test e2e in ci" and "per tutte
le piattaforme". Landed the `ci` workflow with compiled binary acceptance on
Linux, macOS and Windows, emulator and simulator acceptance on Android and iOS,
run-time generated credentials, KVM for Android and packaged SQL assets.
Status: implemented and closed by pull request #36 with hosted checks green.
Evidence: P25, P26, P30, P31, P32, R56, ADR-0027.

## S18 — Declarative separators and markers

Decision: every delimiter and substitution marker lives in versioned YAML and
is called by a typed key; user-visible punctuation stays in Fluent. Landed the
token resource, loader and guard. Status: closed by pull request #34; see P27
and P30. Evidence: R57, ADR-0028.

## S19 — Release workflow for all targets

Decision: `release.yml` builds and uploads artifacts for Linux, macOS, Windows,
Android and iOS from a version tag, with no credential in arguments,
environment, files or logs and with `pr-guard` unchanged. Status: closed in
version 1.0.0; P28 records the green tagged run and six artifacts. Pull request
#47 fixed the news extractor for the tagged version form and pull request #78
fixed the Windows PowerShell step at its source. Evidence: R58, ADR-0029.

## S20 — Retire the former repository

Decision: after green five-target acceptance and published artifacts, delete
`litzy-foundation/litzy` as a deliberate release closeout and leave local
checkouts and bare mirrors untouched unless named. Status: closed; P29 records
the HTTP 404 returned by the GitHub API after the authorised deletion. Evidence:
R59, R75, ADR-0030.

## S6 — Flutter GUI

Historical scope, superseded by S11.

## S7 — Plugins and local agent

Decision: sources, filters and local agents share one versioned, typed
governance surface. This slice prepared immutable protocol declarations, a
declarative catalogue under `data/plugins`, a typed loader that rejects missing
fields, unknown capabilities and forbidden write capabilities, and a read-only
engine registry with capability, duplicate and no-write tests. Fixtures now also
cover unknown kinds and trust modes, unsupported versions, malformed entries,
empty capability values and malformed schema resources. The registry
never writes messages, blobs, exports or SQLite outside the verified services.
Status: governance ready in pull request #87; plugin execution and the local
summarizer remain out of scope. Evidence: R19, R22, R48, ADR-0011, ADR-0033.

## S8 — Outbound and export

Open: authenticated SMTP, sendmail or msmtp transport, opt-in DKIM and patch or
mbox export from the thread view, under R26. The engine-side export in S12 is
not sending.

## S22 — Reviewable pull request slices

Decision: split large changes into coherent stacked pull requests with one
Conventional Commit each, merged from the bottom upward. `pr-guard` accepts a
`pr/<number>-<slug>` base. Status: implemented in pull requests #34 through
#47; #33, #40 and #41 were closed as superseded. Hosted failures were recorded
in P34 and fixed in the owning slices. Evidence: R62, R63, ADR-0032.

## S21 — User-managed lists with an empty first run

Decision: a new profile has zero lists and the user adds every one in the app;
concrete lists exist only in fixtures and every sync names its source. Landed
typed engine verbs and CLI and GUI management surfaces. Status: closed by S21
with evidence in P33. See R60 and ADR-0031.

## S23 — Version 1.0.0 closeout

Decision: tag 1.0.0 only after S12 and S16 have closure evidence and five-target
CI is green, publish artifacts, verify each one, and only then retire the
former repository. Status: closed; P35 records the green gate, P28 records the
six verified artifacts and P29 records the retirement of the former repository.
Evidence: R65, R75, ADR-0034.

## S24 — Granular verification jobs and copyright convention

Decision: at least thirty single-purpose CI jobs, strict CLI end-to-end cases,
a `///` copyright doc comment on every Dart source and a guard for the first
line. Landed with workstation evidence where hosted CI cannot launch a GUI.
Status: implemented, tracked as P36. Evidence: R66, R67, R68, ADR-0035.

## S25 — Version closeout and marker conventions

Decision: compact documentation before every version, keep the changelog as the
only release news, and use named markers instead of an asterisk wildcard.
Landed `docs/version-closeout.md`, `docs/changelog-template.md`, the extractor,
guards and the `litzy-version-closeout` skill. The first entry lands in pull
request #47 and this compaction in #48. Status: procedure implemented; see P37.
Evidence: R69, R70, R71, ADR-0036, ADR-0037.

## S26 — Every behavioural value declarative

Decision from the maintainer: "i valori vanno sempre in file yml fuori dal
codice, tutto parsato, nessun valore deve essere hardcodato". R72 broadens the
literal conventions to every value that configures or steers behaviour, and
ADR-0038 sets the boundary against language-level constants. Status: closed.
The first post-release audit slice moved the NNTP, IMAPS, SMTP submission and
DNS ports and the access policy location into `data/format/separators.yaml`.
The follow-up slice on `pr/91-declarative-audit-close` completed the audit for
the CLI command names and options, the app request markers and error codes, the
NNTP and HTTP status codes, the remaining engine limits and timeouts, and the
audited test fixture values. Q15 closes the boundary at language-level
constants. Evidence: `CliKeys` and `AppRequestKeys` read the CLI and app
vocabulary through `SeparatorKeys`, `SeparatorResources` exposes typed duration
reads, and `data/quality/declarative_audit_guard.yaml` names every migrated
value and its audited source files. The guard test in `packages/core` resolves
each value from YAML, rejects a missing value or source, and reports a
reintroduced text, integer or duration literal. The full Melos suite, compiled
CLI acceptance, compiled GUI acceptance and hosted CI for the first slice are
green; hosted CI for the follow-up slice remains pending. P38 records the
problem closure. The directive is summarized in AGENTS.md and the data and
clean-code skills.

## S27 — Generic list data in statements and documentation

Decision from the maintainer: "git.db andrebbe generalizzato", scoped as "nella
docs e nel file .sql (git.sql)". R73 keeps concrete lists in user data, fixtures
and historical quotes; ADR-0039 sets the rule for SQL resources and live
documentation. Status: closed; P39 records the engine statement, the live
architecture text and the regression guard. Evidence: the invalid-cursor
statement takes named values from versioned data, its test reads a generic
fixture, and a guard rejects a fixture list identifier inside any SQL resource.

## S28 — Root-cause hosted fixes and release merge

The maintainer stated: "per tutte le pr procedi a risolvere i job alla radice, poi quando sono pronte tutte procedi con il merge". A failing hosted job is corrected in the slice that introduced the defect. When a fix lands above the defective slice in a stack, the affected pull requests are rebuilt on the corrected base so every check is green from its own commit. Once all checks pass, the agent performs the bottom-up merge with two-parent commits named after the pull requests, as explicitly authorised by the maintainer. Status: closed; the GUI acceptance race was removed at its source in the rebuilt baseline slice and P40 records the closure evidence. R74 records the directive.

## S29 — Agent-assisted release closeout

The maintainer stated: "e procedi tu con tutto". After the merge stack is green, the agent creates and pushes the 1.0.0 tag, verifies that the release workflow publishes artifacts for Linux, macOS, Windows, Android and iOS, deletes the former repository under R59, and records the closure evidence. Status: authorised for execution after the green stack; R75 records the directive and S23 tracks the release gate.

## S30 — Compact plan for the next version

The maintainer stated: "quali sono i milestone per la prossima versione ? definiscili un file md , compattando quindi la docs fatta finora". The next version is planned in `docs/next-version-milestones.md`, with a summary of the state after 1.0.0 and numbered milestones for the closeout, OAuth, the declarative audit, open decisions and reading extensions. Status: implemented in this slice. Evidence: the roadmap's `Later work` section points to the new file, R76 records the directive, and AGENTS.md summarizes it.

## S31 — iOS acceptance timeout at the source

The hosted iOS application acceptance step timed out after eight minutes while
Xcode rebuilt the simulator app, and the retry timed out as well. The budget was
enlarged to fifteen minutes for the step and forty-five minutes for the job.
Status: superseded by S41. The later hosted failure showed that a longer budget
does not establish simulator readiness or name a hung phase; P41 keeps the
historical failure and P43 records the defect that the budget change did not
fix. R86 replaces the timeout-budget explanation.

## S32 — Web target remains out of scope

Q1 asked whether the Flutter GUI should also target the web. The scope in R1
already names Linux, macOS, Windows, Android and iOS and excludes the web.
Status: decided in this slice. Evidence: R77 records the decision, Q1 is closed
in `docs/requirements.md`, and no web code, CI job or release artifact is added.
A later target needs a new maintainer decision that supersedes R77.

## S33 — Offline client-side rulesets

Q3 asked whether client-side rulesets are available offline. Litzy already
keeps declarative data in versioned YAML under `data/` and forbids a
project-operated service under R23. Status: decided in this slice. Evidence:
R78 and ADR-0040 record that bundled rulesets are evaluated locally, Q3 is
closed in `docs/requirements.md`, and a ruleset update requires a release or an
explicit verified local import.

## S34 — Mozilla Public License 2.0 project license

Q4 asked which SPDX license applies to the contributors named in the copyright
notice. Status: decided in this slice. Evidence: R79 records Mozilla Public
License 2.0, the canonical text is in `LICENSE`, `README.md` links to it, and
Q4 is closed in `docs/requirements.md`. The source-file copyright notice remains
verbatim.

## S35 — Provider-agnostic OAuth metadata discovery

RFC 8414 and OpenID Connect publish issuer, endpoint, scope and PKCE metadata
without naming a provider. Status: implemented for metadata only. The engine
reads RFC 8414 first and OpenID Connect second, validates origin, transport,
size and control characters, and returns an immutable configuration through the
typed protocol. A failed or absent OAuth document leaves password discovery
untouched. Evidence: ADR-0041 records the decision, `data/format/separators.yaml`
holds every path and field name, P24 stays open until dynamic registration,
both front-ends and XOAUTH2 land, and R55 keeps password access first.

## S36 — Branch-aware thread ordering and GUI affordances

Decision: a bounded recursive subtree read returns true depth-first pre-order
through a transient traversal key built from named separator and format values,
and the GUI adds a declarative branch guide with local collapse. The flat
`ThreadResponse` API stays unchanged. Status: implemented on branch
`pr/90-thread-branches`, opened as PR #90 after earlier pull request numbers
were taken by other slices. Engine tests cover contiguous siblings, the depth
bound, cyclic and broken parent links; widget tests cover guide rendering,
collapse and unchanged reading state. The full local suite, including the
compiled Linux GUI and CLI binaries, is green after the transient timeout
recorded in P48. Hosted CI will provide the macOS, Windows, Android and iOS
binary evidence that this workstation cannot produce, recorded in P46. Evidence:
R82 through R85, ADR-0005 and the targeted and full test runs.

## S37 — Provider-agnostic OAuth dynamic registration

RFC 7591 lets a client obtain an identifier from the registration endpoint
published in open discovery metadata. Status: implemented in this slice. The
protocol carries immutable registration values and a typed port; the engine
validates the hostile registration document; the security package builds a
public-client authorization URI with S256 PKCE and redeems a code with the
verifier held in memory. Evidence: ADR-0042 records the decision, every field
name, parameter, value, error code and key template is a named key in
`data/format/separators.yaml`, the client secret reaches only `SecretStore`,
and focused tests cover the success path and every rejection. Neither
front-end nor XOAUTH2 is changed, and P24 stays open. R55 keeps password
access first.

## S38 — Opt-in XOAUTH2 IMAP transport

The maintainer asked for XOAUTH2 in the engine without adding a front-end
flow. Status: implemented for the IMAP login verifier and the Mode B client.
The client derives its mechanism from one credential value, keeps RFC LOGIN as
the default and sends a validated SASL initial response only for a bearer
credential. The verifier allows that credential only when the discovered
endpoint declares OAuth bearer. Evidence: ADR-0043 and R80 record the
decision, loopback fixture tests cover both mechanisms and the unsafe-input
failure, all SASL markers and failure codes live in named keys under
`data/format/separators.yaml`, and P24 stays open until both front-ends and a
real provider authorization land. S39 later adds the CLI and GUI sessions
without changing this transport decision.

## S39 — Provider-agnostic OAuth front-end sessions

The CLI and the GUI can start one authorization-code session from the OAuth
metadata discovered for an email address. Status: implemented in this slice.
The security package owns redirect listening, state generation, public-client
registration, browser launching, redirect validation and keychain storage. The
engine answers a typed registration verb through the existing validated
service. Evidence: ADR-0044 records the decision, every behavioural value is a
named key in `data/format/separators.yaml`, Fluent messages carry the visible
text, and focused tests cover successful state-bound redemption, state
mismatch, an unsafe redirect, cancellation, a keychain failure and the
unchanged password flow. Compiled CLI and Linux GUI binaries exercise a
loopback fixture. The XOAUTH2 transport from S38 is available to the session,
but no real provider authorization has been exercised, so P24 stays open and R55
keeps password access first.

The hosted macOS GUI acceptance check in run 46398953084, job 141780103417,
timed out without publishing the final OAuth stage. The compiled-binary
acceptance test was changed to fail immediately on a reported OAuth failure and
to print the sequence of non-secret stages. The next hosted run, 46411947502
job 141824839150, published `registering`, `awaiting_browser`, `redeeming` and
`failed`, followed by the non-secret failure code `storage_failed`. The matching
Linux and Windows GUI checks and the macOS CLI check finished green, so the
defect is in the compiled GUI keychain adapter on macOS rather than in the
shared OAuth flow. Status: implemented, open pending hosted evidence. Evidence:
ADR-0047 records the change to file-based keychain storage with after-first-
unlock accessibility, and a focused test locks that option in place. No timeout
was extended and no secret is printed. P49 records the defect.

## S40 — iOS acceptance closes the engine isolate

The hosted iOS acceptance step built the application and then stopped before
printing any test result. Both attempts were cancelled by the step timeout.
The integration test started a real engine isolate for each case but never
closed it, so the Flutter test process could not finish. Status: implemented but
not closed. Evidence: both acceptance cases register a teardown that closes
their engine, and the hosted check on pull request 95 finished with two green
assertions. Pull request 96 used those results to claim closure, but its own
hosted iOS check failed after the same kind of stall. P42 therefore stays open
until a green check after S41 supplies closure evidence.

## S41 — Deterministic hosted iOS acceptance

The hosted iOS check in pull request 96 failed in both attempts after Xcode
finished its build. The simulator had been booted in the background, and
`bootstatus -b` only reported that the device was already booted. The restart
step repeated that state instead of creating a fresh one, so neither attempt
proved that the simulator was ready to launch the application. Status:
implemented locally and pending hosted evidence. Evidence: ADR-0045 records the
lifecycle decision, the workflow observes device services before one bounded
acceptance attempt, a phase runner names a stalled command and fails on its
deadline, the integration test bounds and names its own phases, and a local
guard checks the workflow and the runner. The phase deadline is loaded from the
asset bundle before any tracker is created and installed, so a packaged client
never falls back to a workspace separator file. Readiness after `shutdown` and
`boot` is proved by the simulator host service instead of re-listing every
simulator device, which hung for a full readiness window in the hosted attempt.
A later hosted attempt queried the system launchd domain and timed out because
that domain does not expose SpringBoard. Two further hosted attempts started a
host binary inside the simulator runtime, first `/bin/sh` and then
`/bin/launchctl`, and both failed on an incompatible `libSystem`. A later
`simctl listapps` gate also hung while the device services were unavailable. The
declarative gate now calls `simctl bootstatus` with the device identifier. P43
records the defect; P42 remains
open until the hosted iOS acceptance check is green. R86 records the maintainer's
decision not to extend timeouts or rely on reruns.

## S42 — Cached and bounded hosted dependency resolution

The Android application acceptance job on pull request 87 failed while Gradle
resolved Kotlin artifacts because Maven Central replied with HTTP 429. The
shared setup action cached only the toolchain, so many concurrent jobs fetched
the same artifacts through shared runner addresses, and Flutter repeated the
failed request after a short wait. Status: implemented locally and pending
hosted evidence. Evidence: R87 and ADR-0046 record the decision, the shared
setup action offers an opt-in Gradle cache that both Android jobs enable, and a
bounded retry with an increasing delay wraps only the dependency-backed build
command. A standalone POSIX script keeps the loop intact because the emulator
runner executes each line of its `script` input separately. The workflow guard
checks the cache wiring, the retry declarations and the single-command invocation.
P44 stays open until a hosted Android application acceptance check is green.

## S43 — Plugin governance through the engine

Decision: the governed plugin surface of M5 is reachable from a front-end
through the typed engine contract instead of engine internals. The protocol
carries a `PluginGovernanceRequest` and a `PluginGovernanceResponse` with the
validated declarations and the permitted capabilities, the engine builds them
from `PluginSchema` and `PluginCatalogue` read through a new `PluginResources`
locator, and the terminal client exposes them as `litzy plugins`. The `data`
directory, the plugin directory and both file names became keys in
`data/format/separators.yaml`, so the two former Dart path constants are gone.
Status: implemented for the terminal client, with the graphical surface open.
Evidence: ADR-0048 records the decision, `docs/plugin-contract.md` documents the
contract, `plugin_governance_verb_test.dart` drives the real isolate for the
accepted path and the typed error for a forbidden write capability, the CLI
parse test covers a command that needs no profile, and the compiled CLI
acceptance lists the surface of an installation. R19, R22 and R72 stay in
force, and plugin execution remains outside S7.

## S44 — Plugin governance reaches a packaged client

Decision: the governance resources of ADR-0048 travel with the client instead
of being looked up in a developer workspace. The client reads
`data/plugins/schema.yaml` and `data/plugins/catalogue.yaml` from its asset
bundle during startup, installs them in the UI isolate through
`PluginResources` and hands both texts to the engine isolate through
`EngineClient.start`, exactly as it already does for the SQL statements and the
transfer catalogue. Status: implemented; the graphical surface that reads the
verb remains open in P50. Evidence: the two former asset-only gaps are declared
in `packages/app/pubspec.yaml`, `AppAssetKeys` derives both paths from the
`plugins` keys of `data/format/separators.yaml` instead of a Dart literal, and
`app_startup_resources_test.dart` proves that the registry answers after the
workspace has been left. R19, R22 and R57 stay in force.

## S45 — Plugin governance in the graphical client

Decision: the graphical client reaches the same typed verb as the terminal
client instead of reading engine internals, so R19 and R22 hold on both
front-ends. The client gains a `PluginGovernanceSource` port with an
engine-backed implementation, a controller that publishes immutable state, and a
read-only screen that lists every declaration and the permitted capabilities
from the Fluent catalogue. Status: implemented, and P50 closes with this slice.
Evidence: `plugin_governance_screen_test.dart` covers a populated installation,
an empty one and a typed failure, `litzy_app.dart` opens the surface through the
`open.plugins` action, and the compiled Linux client reports the surface during
binary acceptance. The screen offers no write action, so no capability widens.

## S46 — Live documentation matches the shipped tree

Decision: a live document describes what the repository contains today, and a
historical statement stays only where the text marks it as history. The package
reference now lists all seven workspace packages and describes how the two
front-ends reach the engine, the development guide names every package test
script that exists, and the roadmap opens with the shipped 1.0.0 gate instead of
the condition that preceded it. Status: closed. Evidence: `docs/packages.md`,
`docs/development.md` and this file were checked against `pubspec.yaml`, against
the Melos scripts and against P35, and no live page still calls a shipped
package planned. R3 and R11 stay in force, and no requirement changes.

## S47 — Bottom-up merge of the plugin governance stack

The maintainer stated: "procedi con i merge". Pull requests 100, 101, 102 and
103 were merged into `main` in order, each as a two-parent merge commit whose
subject names the pull request: `0fbaa36`, `0086692`, `8882b10` and `b53a335`.
Every stacked branch was retargeted to `main` and rebased onto the merged base
before its own merge, so `pr-guard` still saw exactly one commit and the head
kept the `pr/<number>-<slug>` name. The tree of each rebased commit is the tree
that was reviewed, which an empty `git diff --stat` between the original and the
rebased commit shows. Status: merged, with two hosted acceptance checks still
red. P49 records the macOS failure code `app.oauth-failure=storage_failed`, P42
with P43 records the iOS device services stall, and R88 records the instruction
that allowed the merge with those entries open. Neither entry closes here.

## S50 — Declared visual language and shell chrome

Decision from the maintainer: the interface of 1.0.0 is not acceptable at its
root, so it is redesigned and every visual value stays declarative. The
tokens under `data/ui/theme.yaml` now name the paper, sidebar, raised,
selected, accent-soft and border colours, a four-step type scale, a title
weight, a body line height and a label letter spacing, and
`data/ui/layout.yaml` names the header height, the topic row height, the
avatar size, the bubble width, the composer height and the divider width.
`ThemeConfig` and `LayoutConfig` parse every one of them, and the whole
`ThemeData` is derived from those tokens instead of from defaults.

The shell carries the local actions in a header row whose buttons keep the
`open.sources`, `open.transfers`, `open.plugins` and `open.settings` keys, the
three panes of the desktop layout are separated by declarative dividers, and
the mobile stack uses a header with the localized back action. The setup,
settings, list and plugin surfaces share one bounded page frame and one raised
section card, so the secondary screens carry the same declared identity as the
reading interface. Status: implemented. Evidence: R91, R54, R72,
`theme_config_test.dart`, the widget tests of the reading shell and the tests
of the setup, settings, list and plugin surfaces.

## S51 — Sidebar and topic feed

The sidebar separates the cross-channel views from the channels the user
added, marks the selected row with the selected surface, shows the list
identifier as secondary text and keeps the empty channel message. The topic
feed gives every conversation a subject line, its message count and its patch
chip, with the loading and empty states of the selected view. Status:
implemented. Evidence: R46, R91, `adaptive_layout_test.dart` and
`litzy_app_test.dart`.

## S52 — The conversation reads like chat

Each message is a raised bubble with the author initial, the author address
and the body, while the branch guide keeps the declarative width and colour
and local collapse still works. Quote folding and monospace diffs keep the
`QuoteAndDiffAnalyzer` blocks, and the composer preview becomes a bordered
bar pinned under the conversation. Status: implemented. Evidence: R46, R82,
R91 and `thread_pane_test.dart`.

## Later work

Milestones for version 1.1.0 are defined in
`docs/next-version-milestones.md`. This roadmap keeps the detailed history of
delivered slices, while the milestone file plans the next version and points to
the requirements, ADRs, problem register and changelog for facts that already
have a home.
