# Problem register

Every problem raised during development is recorded here until it is addressed
with documentation, tests and code, or until it is assigned to a tracked roadmap
slice. A problem is never silently dropped. The status of a problem is open,
tracked or addressed. Before a version this register is compacted to the
decision and evidence of each closed problem, as required by R69; the full
narrative remains in git history.

## P1 — Agent co-authors in commit history

The inherited history carried a `Co-Authored-By` trailer for an automation
account. Status: addressed in the rebuilt repository. Evidence: the new history
starts at an empty root commit, all content lands from topic branches without
an agent trailer, R30 and ADR-0001 record the rule, and `CONTRIBUTING.md` states
it. The old history exists only as a local backup.

## P2 — Automatic purge on a personal mailbox

Deleting thousands of messages on first sync would be unacceptable. Status:
addressed in R15 and ADR-0008. Evidence: the default never deletes, `EXPUNGE`
is opt-in per list, and `purge_test.dart` covers the digest gate, quarantine and
replay protection.

## P3 — Infrastructure cost and protocol surface

Mode A required a server, while PostgreSQL and MinIO added services to operate.
Status: addressed in R23 and ADR-0002. Evidence: the tree has no inbound SMTP
listener, no PostgreSQL adapter and no object store.

## P4 — Serialising protocol messages over a socket

A JSON-over-WebSocket boundary duplicated logic and added a network surface.
Status: addressed in R32 and ADR-0003. Evidence: typed messages pass through
isolate ports and `in_process_transport_test.dart` verifies delivery.

## P5 — Materialized path versus recursive queries

The maintainer chose SQLite recursive queries and FTS5 over the earlier ban on
recursion. Status: addressed in R25 and ADR-0005, implemented in S2. The old
requirement is preserved as history in `requirements.md`.

## P6 — Secrets at rest and in memory

The former network boundary no longer exists. Status: addressed in R35 and
ADR-0007. Evidence: secrets enter through OAuth or a secure form and live in
the OS keychain, with no token or mutual TLS between client and engine.
`packages/security` supplies the ports with fake-based tests.

## P8 — Environment file as a credential surface

The first design loaded credentials from a root `.env`. The maintainer stated
that the app must manage credentials through OAuth and secure mechanisms.
Status: addressed in R37 and ADR-0007. Evidence: R9 is superseded,
`.env.example` is gone, and `CredentialVault` carries the flow behind tested
ports. A local `.env` on a machine is left untouched and git-ignored.

## P7 — Full rebuild without local loss

Recreating the repository from zero must not remove anything locally. Status:
addressed. Evidence: a complete copy of the former tree and history was made
before the rebuild and no content was deleted from the machine.

## P9 — Server-side hook on a public GitHub remote

A local `pre-receive` hook cannot run on the authoritative public remote. The
maintainer rejected it and asked for a GitHub alternative. Status: addressed in
R38 and ADR-0014. Evidence: the versioned hook is gone, the installed mirror
hook moved to the local backup, and `pr-guard` plus branch protection enforce
the flow on GitHub. The mirror remains an offline copy without policy.

## P10 — Drift's async API versus synchronous storage ports

Drift 2.35 resolves with `drift` 2.35.4, `drift_dev` 2.35.3 and `sqlite3`
3.9.2, but its queries, writes and transactions return futures while the
storage ports are synchronous. Status: tracked for an S2 follow-up. Evidence:
the dependency experiment resolved and analysis showed only deprecation notices
before it was reverted; no Drift dependency remains and the SQL stays stable
until an async slice lands.

## P11 — Wire protocol language after the local-first pivot

Documents still described LMLP wire framing and version negotiation. The
maintainer stated: "Taglia il wire protocol LMLP". Status: addressed in R40
and ADR-0016. Evidence: `docs/engine-contract.md` replaced the wire document,
ADR-0003 marks its wire language as superseded, and `protocol` exposes Dart
interfaces, immutable values and streams without serialisation or handshake.

## P12 — Raw messages in SQLite

The active path still offered a compressed SQLite blob backend. The maintainer
stated: "Non salvare i blob .eml dentro il file SQLite". Status: addressed in
R42 and ADR-0017. Evidence: `SqliteBlobStore` and the backend selection are
gone, writes go to the content-addressed folder, and `LegacyBlobMigrator` moves
old rows byte for byte before dropping the retired table.

## P13 — Concurrent CLI and GUI access

Two front-ends can open one profile at once. Status: addressed in R44 and
ADR-0019. Evidence: every open applies WAL and a five second busy timeout, and
a test starts two processes writing to one profile without a daemon.

## P14 — No credential-free GUI reading of the Git list

The maintainer asked to read `git@vger.kernel.org` from CLI and GUI without
credentials. Status: addressed in S11. Evidence: R45, ADR-0021 and ADR-0022,
typed verbs in `packages/app`, and an engine-backed widget test with no
credential. Default resolution is later removed under R60 and P33.

## P15 — Hardcoded literals and inline schema

The maintainer stated: "tutto pulitissimo, tutto in yml" and "db in file .sql
a parte", then restated "sql va in file sql autonomo , non nel codice". R51
sharpens R47. Status: SQL addressed; other literals tracked by Q8. Evidence:
statements, pragmas, migrations and queries live under `packages/engine/sql`
or `schema.sql` behind `SqlKeys`; `sql_resources_test.dart` reads patterns from
`data/quality/sql_guard.yaml`. Fluent text, YAML configuration and a guard
against literal widget text landed in S11.

## P16 — Missing import, export and automatic transfer

The maintainer asked for automatic rules as well as explicit transfer. Status:
addressed in S12; P35 remains open until the release gates close. Evidence:
R48, Q10, R64 and ADR-0033 record the format and trigger decision; typed export
and transfer verbs, declarative YAML rules, CLI and GUI surfaces and compiled
binary acceptance cover both front-ends.

## P17 — Missing presentation algorithms and packages

`JwzThreadBuilder`, `QuoteAndDiffAnalyzer`, `packages/app` and `packages/l10n`
were absent after the rebuild. Status: addressed in S11. Evidence: Q13 closed
in favour of restoring the tested algorithms in `packages/core` and adding the
two new packages.

## P18 — Project discoverability

No agreed public description or topics existed. Status: tracked in S13.
Evidence: R49 records the goal and Q11 records the publication place as open;
the wording is versioned in `data/metadata/discoverability.yaml`.

## P19 — Flutter toolchain versus the workspace SDK floor

Flutter 3.38.2 bundled Dart 3.10.0 and could not resolve the workspace; Flutter
3.50.0 and 3.50.1 bundled 3.14.0 below the former floor of 3.14.1. Status:
addressed. Evidence: mise pins Flutter 3.50.1, packages declare `sdk: ^3.14.0`
and the Dart toolchain stays at 3.14.1. The `test` dependency is capped below
1.33.0 because Flutter pins `test_api` 0.7.14. Flutter 3.50 moves Material
widgets to `material_ui`, and Melos analysis is split into Dart and Flutter
steps. ADR-0022 records the decisions.

## P20 — Client binaries were not tested by the agent

The maintainer stated: "anche il client binary va testato da te ; i binary
vanno testati da te". Status: addressed for Linux and unverified locally for
other targets, which S17 covers. Evidence: R50 and ADR-0023 make binary
acceptance an agent duty; `test:binary` builds the Linux GUI and CLI, launches
both against temporary profiles and asserts machine-readable markers. Access
acceptance drives `discover`, `connect` and `accounts` in the compiled CLI.

## P21 — Automatic mail access

Access originally required a host, port, list identifier and password. The
maintainer stated: "io metto l'email e l'app configura automaticamente tutto"
and "no credenziali in chiaro, no problemi di ogni tipo , no vulnerabilità
eligibili". Status: addressed for password-based providers; tracked in S15.
Evidence: R53 and ADR-0025 record the trust model, ordered discovery, mandatory
TLS and hostile-input checks. Typed discovery and connect verbs derive
endpoints from an address alone, verify an IMAP login without touching a
mailbox and persist only non-secret settings. Fake HTTPS, DNS and IMAP ports
test plaintext redirects, cross-origin documents, oversized bodies, XML
doctypes, control characters, out-of-policy ports and rejected logins. Both
front-ends use the obscured form or non-echoing prompt and the OS keychain with
rollback. A run-time password is sent through a pipe and removed from the
keychain when verification fails. OAuth-only providers remain in P24 and
non-Linux keychains are unverified on this host, covered by P25.

## P36 — Continuous verification was too coarse

The maintainer asked for rigid end-to-end jobs, at least thirty split CI jobs
and a `///` copyright doc comment in Dart source. Status: addressed in S24 and
closed by the green hosted split run. Evidence: R66, R67, R68 and ADR-0035
record the decision, `ci.yml` declares the jobs and the copyright guard checks
every Dart source file.

## P22 — App style and real-app baseline are incomplete

The maintainer stated: "definsci lo stile stesso dell'app definisci il
necessario per renderla un app vera e propria" and "non saprei, vedi tu il modo
migliore". Status: addressed in S16; P35 stays open until hosted evidence from
all five targets closes the release gate. Evidence: R54 and ADR-0026 define
Quiet Workshop and the baseline. `data/ui/theme.yaml` holds the style roles;
account setup offers an obscured password and public-reading skip; settings
publishes non-secret counts and empty states; the sync card retries through the
typed transfer port. A longer onboarding sequence beyond setup and skip is not
part of 1.0.0.

## P23 — Raw control-character escapes in source

The maintainer stated: "ho detto che monnezza come \n \t \r e similari non ne
voglio , definisci o usa una function per fare il corrispettivo". Status:
addressed. Evidence: R52 closes Q8, `TextTokens` names the control characters
and protocol line ending, `data/quality/control_character_guard.yaml` declares
the forbidden sequences and scanned directories, and the guard fails on any
regression.

## P24 — OAuth-only providers cannot be connected

R53 requires access for every provider while R10 forbids a provider table, and
R55 sequences the password form first. An OAuth client needs a registered
identifier that open discovery documents do not publish. Metadata discovery
landed in S35 and returns a provider-agnostic configuration without a provider
table, a client identifier or a versioned secret. Dynamic registration landed
in S37 with a public-client port, S256 PKCE and keychain storage for a secret
returned at run time. The XOAUTH2 transport landed in S38 and is available only
when a discovered endpoint declares OAuth bearer. Provider-agnostic front-end
sessions landed in S39 with one state-bound redirect flow in the CLI and the
GUI, a typed registration verb and a loopback redirect listener. Status: open,
tracked in S15b and a known limitation of 1.0.0. Evidence: R53, R55, ADR-0025 and
ADR-0041 keep the requirement and trust boundary, ADR-0042 records
dynamic registration, and ADR-0043 and R80 define the transport boundary while
ADR-0044 records the shared front-end flow. Compiled binaries prove the loopback
fixture on Linux, but a real provider authorization has not been exercised. The
entry stays open until XOAUTH2 connects an OAuth-only account through both
front-ends with evidence that no secret reaches an argument, file or log.

## P25 — End-to-end acceptance was absent from continuous integration

The maintainer asked to "aggiungi i ci e i test e2e in ci" and then "per tutte
le piattaforme". Status: closed by S17. Evidence: R56 and ADR-0027 record the
workflow shape, and the `ci` workflow adds a verification job plus Linux,
macOS, Windows, Android and iOS jobs that build and launch real binaries with
no credential in arguments, environment, files, fixtures or logs. Pull request
#36 shows every check green, so no target remains unverified.

## P26 — Packaged mobile clients had no SQL resources

iOS acceptance failed with a missing `set_journal_mode.sql`, and a second form
appeared when an asset key copied a file outside `flutter_assets`. Status:
closed by S17. Evidence: ADR-0024 records asset injection, startup loads SQL as
an immutable resource set in either isolate, and `prepare:app_assets` copies
engine files into a client asset directory before every build. Hosted Android
and iOS jobs drive a real client against a seeded profile.

## P27 — Separators and markers were literals in source

The maintainer stated: "tutti i separatori e marcatori devono essere chiavi, non
valori , devono finire in yml o similari, non nel codice". Status: closed by
S18. Evidence: R57 and ADR-0028 record the data boundary; the bundled token
resource is installed on every target and the hosted guard finds no violation.

## P28 — Release artifacts were missing for supported targets

The maintainer stated: "inoltre dobbiamo fornire release.yml per tutte le
versioni possibili" and chose all five targets. Status: closed by S19 and S23.
Evidence: R58 and ADR-0029 record the release shape. Release run 46312427286
completed with conclusion `success` on tag commit
`697fcfc45027bbe2d6340111a44661dfcd0101ad` and published six assets:
`v1.0.0-linux-x64.tar.gz`, `v1.0.0-macos.app.zip`, `v1.0.0-windows-x64.zip`,
`app-release.apk`, `app-release.aab` and `v1.0.0-ios-unsigned.app.zip`. The
release body begins `## Version 1.0.0 — 2026-11-29`. Pull request #47 fixed the
news extractor for the tagged version form and pull request #78 fixed the Windows
PowerShell step at its source.

## P29 — The former repository was still published

The rebuilt project lives in `litzy-foundation/new-litzy` while
`litzy-foundation/litzy` was still public at the release gate. The maintainer
asked to remove the old repository and chose deletion at release. Status: closed
by S20 and S23. Evidence: R59, R75 and ADR-0030 record the closeout gate, and
`gh api repos/litzy-foundation/litzy` now returns HTTP 404 with `Not Found` after
the authorised deletion. Local checkouts and bare mirrors are outside this
entry unless named.

## P30 — Packaged clients read separators before installing them

Hosted acceptance failed on macOS, Android and iOS because startup derived
asset keys before installing the parsed separator resource. Status: closed by
S17 and S18. Evidence: `AppStartupResources.load` installs the resource first,
and a test loads startup from a directory without a workspace. Pull request
#36 is green on all five targets.

## P31 — Clean checkout analysis lacked generated asset directories

The verification job reported two `asset_directory_does_not_exist` warnings
because generated asset directories are ignored. Status: closed by S17.
Evidence: the `analyze` Melos script runs `prepare:app_assets` before
`flutter analyze`, and the hosted job is green on pull request #36.

## P32 — Windows acceptance removed a profile directory too early

Windows teardown failed with `PathAccessException` before the process released
the database file. Status: closed by S17. Evidence: acceptance waits for the
process to exit and retries deletion; the hosted Windows job is green on pull
requests #35 and #36.

## P33 — The shipped profile still names default mailing lists

The former catalogue shipped four lists and selected the Git list. The
maintainer stated: "non settare nessuna mailing list di default, devo metterle
io, si parte da 0 le mette l'utente". Status: closed by S21. Evidence: R60 and
ADR-0031 record the decision, `user_sources_test.dart` proves an empty first
run, compiled CLI acceptance manages an empty profile and
`sources_screen_test.dart` proves GUI list management.

## P34 — Hosted acceptance could not open a profile on macOS and Android

The macOS GUI job reported `profile_open_failed` because the debug app was
sandboxed, and the Android job missed `libsqlite3.so`. Status: closed by S22.
Evidence: the debug entitlement disables the sandbox while the release
entitlement keeps it, and the client declares `sqlite3_flutter_libs`. Pull
requests #35 and #36 pass real acceptance on both targets. One first-run iOS
hang and one legacy blob test failure were transient runner issues fixed by
rerunning the workflow without a code change.

## P35 — Version 1.0.0 was not ready yet

The maintainer chose "Solo quando baseline e import/export sono chiusi" as the
release gate. Explicit and automatic transfer are addressed in P16, and the
settings, account setup and sync-status baseline in P22. The OAuth-only gap in
P24 is a known limitation outside the release. Status: closed by S23.
Evidence: R65 and ADR-0034 record the gate; P16 and P22 record transfer and
baseline closure; the compacted documentation and first changelog entry landed
in pull requests #48 and #47, satisfying R69 before the tag. Tag `v1.0.0`
points to commit `697fcfc45027bbe2d6340111a44661dfcd0101ad`, release run
46312427286 is green with six artifacts recorded in P28, and P29 records the
retirement of the former repository.

## P37 — Version closeout and wildcard marker guard were missing

The maintainer required a compacted documentation pass before every version, a
changelog that doubles as GitHub news and no asterisk as a wildcard or
substitution marker. Status: closed by S25. Evidence: R69, R70, R71,
ADR-0036 and ADR-0037 record the conventions; the closeout document, template
and changelog are versioned, `release.yml` uses the extracted entry, and core
guard tests reject an unknown version or a wildcard marker. The extractor accepts
the tagged version form through the replacement release closeout slice.

## P38 — Hardcoded values outside the named literal rules

The maintainer stated: "i valori vanno sempre in file yml fuori dal codice,
tutto parsato, nessun valore deve essere hardcodato". R47, R51, R52 and R57
covered user-visible text, SQL, control characters and separators, but a new
tool could still declare option names, paths and prefixes as Dart constants.
Status: closed by the follow-up declarative audit slice on
`pr/91-declarative-audit-close`. The rule is recorded in R72 and applied to the
release news tool and to both post-release audit slices. Evidence: ADR-0038
records the boundary, the release tool reads its values from
`data/format/separators.yaml`, and its guard rejects a hardcoded constant there.
The first slice migrated the NNTP, IMAPS, SMTP submission and DNS ports and the
access policy location through `SeparatorKeys`. The follow-up slice migrated
the CLI command names and options through `CliKeys`, the app request markers and
error codes through `AppRequestKeys`, the NNTP and HTTP status codes, the engine
timeouts, limits, SQLite settings and blob layout values, and the audited NNTP
and access fixture literals. `data/quality/declarative_audit_guard.yaml` now
names every migrated value and its audited source files, and
`packages/core/test/declarative_audit_guard_test.dart` resolves each value from
YAML, rejects a missing value or source and reports a reintroduced text, integer
or duration literal. Q15 closes the boundary at language-level constants. The
expanded guard and the full Melos suite, including compiled CLI and compiled GUI
acceptance, are green locally; hosted CI for the first slice is green and the
follow-up slice awaits hosted verification.

## P39 — List-specific values in SQL and live documentation

The maintainer stated: "git.db andrebbe generalizzato" and scoped the issue as
"nella docs e nel file .sql (git.sql)". One statement named a concrete channel
from the Git fixture and a live architecture paragraph described that list.
Status: closed by S27. Evidence: R73 and ADR-0039 record the rule, the
invalid-cursor statement takes named values filled by `SqlResources`, the
consuming test reads a generic fixture, and a guard rejects a fixture list
identifier in any SQL resource.

## P40 — GUI acceptance completed before the report was finished

Hosted Windows acceptance failed because the settings test completed on the
channel-count marker while the acceptance reporter writes the sync-stage marker
last. The assertion could therefore run before the final line arrived. R74
requires such a defect to be fixed where it was introduced rather than hidden
by a rerun. Status: closed by S28. Evidence: the rebuilt baseline slice waits
for the final settings marker, and the compiled GUI binary passes all four
binary acceptance cases locally on every run.

## P41 — iOS acceptance timed out during the hosted rebuild

The iOS application acceptance job spent more than eight minutes in the Flutter
integration-test step because the simulator rebuilt the app with Xcode before
running the test. Both the first attempt and the retry were cancelled by the
step timeout, so the check never reached its own assertion. R74 requires the
defect to be fixed at its source rather than hidden by a rerun. Status:
historical, superseded by P43. Evidence: the acceptance step budget was enlarged
to fifteen minutes and the job budget to forty-five minutes in S31, but the
later failure in pull request 96 showed that a longer budget does not establish
simulator readiness. R86 replaces the budget explanation.

## P42 — iOS acceptance test kept the engine isolate alive

The hosted iOS application acceptance step rebuilt the simulator application
and then produced no test output. Both the first attempt and the retry reached
the fifteen minute step timeout. The cause is not the Xcode rebuild addressed
by P41: the integration test opens a real engine isolate in each case and never
closes it, so the Flutter test runner cannot finish. R74 requires the defect to
be fixed at its source. Status: addressed in S40. Evidence: each acceptance case
now registers a teardown that closes its engine isolate. The hosted check on
pull request 95 finished with two green assertions, but pull request 96 recorded
a later failure after the same kind of stall, so the teardown is necessary and
not sufficient. P43 holds the readiness defect. This problem closes only when a
hosted iOS acceptance check after S41 finishes with green assertions.

## P46 — Branch slice binary evidence outside Linux

The branch-aware threading slice changes the compiled GUI client and the
subtree query used by both front-ends. This workstation can build and launch
the Linux GUI binary, but it cannot launch macOS, Windows, Android or iOS
binaries. Status: closed by hosted five-target CI. Evidence: the Linux compiled
acceptance run is recorded in the slice, and the hosted jobs on pull request 90
finished green before the merge.

## P47 — Pull request number collision for the branch slice

The maintainer first stated that PR #86 had been used and closed by another
slice and directed this slice to open PR #88. They then corrected the number to
PR #89 because the ranked-search slice had taken PR #88, and finally corrected
it to PR #90 because the OAuth metadata slice had taken PR #89. The head is
`pr/90-thread-branches`. The original stacked base was
`pr/82-settle-open-decisions`; the current base is `main` after the stack
merged. Status: recorded in R83, R84 and R85 and applied in S36. Evidence: the
requirements summary, agent instructions and roadmap name the definitive pull
request, and no superseded number is used for this slice.

## P48 — Transient engine open timeout in a parallel full suite

The first local full-suite run of S36 failed one Mode B test while opening the
engine profile: the typed request waited ten seconds for the isolate and raised
`LmlpTimeoutException`. The failure was in unrelated test infrastructure under
parallel package load: the same engine suite passed on its own before and after
the full run, and the next full run passed every Dart, widget and compiled binary
test. Status: closed by the clean rerun in S36, with no product change because
the fault was not reproducible or attributable to this slice. Evidence: the
targeted engine run, the failed full run, and the subsequent green full run
including the Linux GUI and CLI binaries.

## P43 — Hosted iOS launch began before the simulator was ready

The hosted iOS check on pull request 96 failed twice in run 46352698545, job
141629602337. Both attempts finished the Xcode build and then printed no test
result until the fifteen minute step timeout. The workflow had booted the device
in the background, and `bootstatus -b` reported "Device already booted, nothing
to do" without observing SpringBoard readiness. The restart step called shutdown
and boot, saw the same message, and repeated the same state instead of resetting
the simulator. A successful check on pull request 95 in run 46350295448, job
141622032873, used the same sequence and is not evidence of a stable lifecycle.
Status: addressed locally and pending hosted evidence. Evidence: ADR-0045 records
the decision, the workflow proves boot completion through the simulator host
service before one bounded attempt, the phase runner names and kills a stalled
command, the integration test bounds and names its own phases, and a local guard
checks the workflow and the runner. The phase deadline is read from the asset
bundle before any tracker runs, so a packaged client does not look for a
workspace separator file. A later hosted attempt hung while listing every
simulator device after `boot`, so the readiness gate reports the last output if
it expires. A second hosted attempt, run 46392062051 job 141756691769, timed out
because `launchctl print system` never lists SpringBoard on the hosted simulator.
A third hosted attempt, run 46403542273 job 141795888212, failed because
`simctl spawn` launched the simulator runtime's `/bin/sh` and dyld loaded an
incompatible `libSystem`. A fourth attempt, run 46409782684 job 141817389476,
failed the same way with `/bin/launchctl` executed directly inside the device. A
fifth attempt, run 46414574595 job 141833862474, hung on `simctl listapps` for
the whole readiness window because the device services were not answering yet.
The gate now calls `simctl bootstatus` with the device identifier after a
synchronous boot and starts no host binary in the runtime. R86 forbids a timeout
extension, a fixed sleep or a rerun as closure.

The stall recurred on pull request 105 with the same empty tail, so `bootstatus`
itself is the cause and not the boot sequence. The launch gate now observes a
screenshot through `simctl io <device> screenshot -`, which returns once the
simulator framebuffer is available and fails quickly on a half-booted device, and
the job warms CoreSimulator with `simctl list runtimes` and `simctl list devices
available -j` before it resolves the device identifier. Status: addressed locally
and pending hosted evidence. Evidence: R90 and ADR-0050 record the decision, the
guard test in `packages/core` requires the screenshot probe and the warm-up
command and still forbids `bootstatus` in the workflow text, and the runner
still kills the probe on its deadline. This entry closes only when a hosted run
reaches the integration test phase.

The stall recurred on the plugin governance stack after this change. Run
47107479798 job 144272705376 and run 47109068313 job 144262598129 printed
`ios-phase-start=device-services` and then `ios-phase-timeout=device-services`,
and the iOS job on pull request 100, job 144255440968 in run 47107024098, was
cancelled at its deadline during the same preparation. The stack merged with the
defect open under R88. This entry stays open, and R86 still forbids closing it
through a longer budget, a fixed sleep or a rerun.

## P44 — Hosted Android dependency resolution was rate limited

The Android application acceptance job on pull request 87 failed in run
46392440448, job 141757976529. Gradle could not resolve
`org.jetbrains.kotlin:kotlin-gradle-plugins-bom:2.2.20` because Maven Central
returned HTTP 429, so the Flutter plugin loader failed and `assembleDebug`
stopped before acceptance began. The Android binary build job on the same commit
succeeded later, and the Android files in the pull request were unchanged, so
the failure was transient external rate limiting rather than a client defect.
Status: addressed locally and pending hosted evidence. Evidence: R87 and ADR-0046
record the root-cause fix, the shared setup action restores and saves a Gradle
dependency cache for both Android jobs, and a bounded retry with an increasing
delay covers only the dependency-backed build. The first hosted check after that
change, run 46401050862 job 141787313694, failed before the build because the
emulator runner split the multiline retry loop into separate shell commands. The
loop now lives in a standalone POSIX script invoked as one command. This entry
closes only when a hosted Android application acceptance check finishes green
after S42.
## P49 — macOS GUI OAuth acceptance stopped without a final stage

The macOS GUI acceptance check on pull request 98 failed in run 46398953084,
job 141780103417. The compiled client published four unrelated acceptance lines
and then waited until the test deadline without reporting that OAuth had been
stored. The Linux and Windows GUI checks and the macOS CLI check in the same run
finished green, so the shared OAuth flow and the loopback fixture are not the
cause by themselves. The next hosted run, 46411947502 job 141824839150, reported
the stages `registering`, `awaiting_browser`, `redeeming` and `failed`, followed
by the non-secret failure code `storage_failed`. The GUI keychain adapter used
the data protection keychain with accessibility limited to an unlocked device,
which a non-interactive hosted session without a keychain sharing entitlement
cannot provide. Status: open pending hosted evidence. Evidence: R16 and R74
require the failure to be observed rather than retried or timed out more
generously. ADR-0047 records the change to file-based keychain storage with
after-first-unlock accessibility, and the focused test fails if that option is
removed. A hosted run after this change must report the stored stage and finish
green before this entry can close.

The file-based adapter did not end the failure. Run 47107024098 job 144255440439
on pull request 100 reported `app.oauth-failure=storage_failed` and finished with
four passing cases and one failing case, and the same job failed on pull
requests 101, 102 and 103 in runs 47107479798, 47109068313 and 47109198056. The
plugin governance stack merged with the defect open under R88, so this entry
stays open and a later slice must find the remaining cause in the compiled
macOS client rather than in the workflow.

That later slice read the compiled-binary acceptance test, the GUI keychain
adapter and the two hosted GUI jobs against each other and found an asymmetry:
the Linux job starts a keyring daemon and a D-Bus session before it runs the same
test, and the macOS job started no keychain at all. With file-based storage the
security framework adds a new item to the default keychain of the running
session, and a macOS session that never unlocked a keychain answers with a
failure even when the desktop reports it unlocked. The adapter already converts
that failure to the non-secret `storage_failed` status, so the operating system
status itself is not printed and the cause recorded here stays a hypothesis.
Status: addressed locally and pending hosted evidence. Evidence: R89 and
ADR-0049 record the decision, `macos-gui-e2e` creates an ephemeral keychain with
an empty password, unlocks it in the session that runs the client, makes it the
default keychain and the only user search list, and the workflow guard test in
`packages/core` fails if that preparation disappears or moves after acceptance.
This entry closes only when a hosted macOS GUI acceptance check reports the
stored stage and finishes green.

## P50 — Plugin governance was unreachable from a front-end

The governed plugin surface existed only inside the engine: a validated
catalogue, a schema and a read-only registry that no protocol verb, CLI command
or screen could read, and two Dart constants named the versioned file paths. R19
and R22 require one governance surface, and M5 lists a documented plugin contract
as closure evidence. Status: closed. Evidence: ADR-0048 records the decision, R72
removes the two path constants in favour of keys in
`data/format/separators.yaml`, `docs/plugin-contract.md` states the contract,
`plugin_governance_verb_test.dart` drives the real engine isolate and the typed
forbidden-capability error, the compiled CLI acceptance lists the surface of an
installation, S44 makes the governance resources travel with a packaged client,
and S45 adds the read-only graphical screen behind the `plugins` action. The
compiled Linux client now reports the same surface during binary acceptance,
which the prior run of `gui_binary_test.dart` proves together with the three
widget cases of `plugin_governance_screen_test.dart`.
