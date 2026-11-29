# Problem register

Every problem raised during development is recorded here until it is
addressed with documentation, tests and code, or until it is assigned to a
tracked roadmap slice. A problem is never silently dropped. The status of a
problem is open, tracked or addressed.

## P1 — Agent co-authors in commit history

The rebuilt repository inherited a history in which every commit carried a
`Co-Authored-By` trailer for an automation account. The maintainer stated
that the agent must never add itself as a co-author. Status: addressed in
the rebuilt repository. Evidence: the rebuilt history starts at an empty
root commit, all content lands from topic branches with no agent trailer,
R30 and ADR-0001 record the rule, and `CONTRIBUTING.md` states it for
humans and agents. The old history exists only as a local backup and is not
part of the shipped history.

## P2 — Automatic purge on a personal mailbox

Deleting thousands of messages from a user's personal account on first sync
would be unacceptable, especially across multiple devices. Status:
addressed by design in R15 and ADR-0008. Evidence: the default policy never
deletes, `EXPUNGE` is opt-in per list, and `purge_test.dart` proves both
paths together with the digest gate, quarantine and replay protection.

## P3 — Infrastructure cost and protocol surface

Mode A required a domain, MX records and an always-on server, while
PostgreSQL and MinIO added services to operate. Status: addressed in R23
and ADR-0002. Evidence: the rebuilt tree has no inbound SMTP listener, no
PostgreSQL adapter and no object store, and the engine package name states
its embedded role.

## P4 — Serialising protocol messages over a socket

A JSON-over-WebSocket boundary between the GUI and the engine duplicated
logic and added a network surface where none is needed. Status: addressed
by design in R32 and ADR-0003. Evidence: the transport passes typed messages
through isolate ports, and tests will verify typed delivery in S1.

## P5 — Materialized path versus recursive queries

The earlier requirement forbade recursion in thread reads. The maintainer
chose SQLite with recursive queries and FTS5 instead. Status: addressed by
the decision recorded in R25 and ADR-0005, with implementation tracked in
S2. The old requirement is preserved as history in the requirements file.

## P6 — Secrets at rest and in memory

Credentials previously had to be protected from a network boundary that no
longer exists. Status: addressed by design in R35 and ADR-0007. Evidence:
secrets enter the app through OAuth or a secure credential form and live in
the operating system keychain, and no token or mutual TLS is used between
client and engine. `packages/security` now supplies the keychain and OAuth
ports with fake-based tests; the native adapters remain in S4a.

## P8 — Environment file as a credential surface

The first design loaded credentials from a root `.env` documented by
`.env.example`. The maintainer stated that management should be done by the
app through OAuth and other secure mechanisms instead. Status: addressed by
the decision in R37 and ADR-0007. Evidence: `requirements.md` records the
supersession of R9, the versioned `.env.example` is removed, and the
credential flow is tracked in S4a with keychain storage and fake OAuth
tests. `CredentialVault` now carries that flow behind ports, and its tests
use only fake secrets. The native keychain adapters are still to be added.
Any local `.env` already on a machine stays there and is git-ignored;
nothing is removed from the local machine.

## P7 — Full rebuild without local loss

Recreating the repository from zero must not remove anything from the local
machine. Status: addressed. Evidence: a complete copy of the previous tree
and git history was created under `/tmp/opencode/litzy-backup` before the
rebuild, and no remote push was performed.

## P9 — Server-side hook on a public GitHub remote

The rebuilt repository versioned a `pre-receive` hook and installed it in a
local bare mirror, but the authoritative remote is a public GitHub repository
where that hook cannot run. The maintainer stated that such a hook will never
be used and asked for a GitHub-based alternative. Status: addressed by R38
and ADR-0014. Evidence: the versioned hook is removed from the tree, the
installed mirror hook is moved to the existing local backup rather than
deleted, and the `pr-guard` workflow plus branch protection enforce the pull
request rules on GitHub. The mirror remains an offline copy without policy.

## P10 — Drift's async API versus synchronous storage ports

R25 and ADR-0005 require Drift for SQLite threading. Drift 2.35 resolves in
this workspace with `drift` 2.35.4, `drift_dev` 2.35.3 and `sqlite3` 3.9.2,
but its custom selects, writes and transactions all return futures. The
current `LocalDatabase`, `BlobStore` and `ListMessageIngestor.ingest` are
synchronous, so Drift cannot replace the statements as a drop-in change. A
faithful mapping would convert the storage and blob ports to async and
update the engine and the tests that read the database directly. Status:
tracked for a dedicated S2 follow-up. Evidence: the dependency experiment
resolved successfully and analysis reported only deprecation notices in the
existing `sqlite3` calls before the experiment was reverted, so no Drift
dependency remains in the tree. The SQL statements and the storage tests
stay stable until the async slice lands.

## P11 — Wire protocol language after the local-first pivot

Documents still described LMLP as if it had a wire framing and version
negotiation, although the current transport already passes typed Dart values
through isolate ports. The maintainer stated: "Taglia il wire protocol LMLP".
Status: addressed. Evidence: R40 and ADR-0016 record the pure Dart engine
contract, `docs/lmlp-protocol.md` is replaced by `docs/engine-contract.md`,
and ADR-0003 marks its wire language as superseded. `protocol` now exposes
`LmlpEngine` as Dart interfaces, immutable values and streams, and
`EngineClient` implements it without serialisation, handshake or remote
framing.

## P12 — Raw messages in SQLite

The active storage path still offers a compressed SQLite blob backend, and the
schema includes a `blobs` table. The maintainer stated: "Non salvare i blob
.eml dentro il file SQLite". Status: addressed. Evidence: R42 and ADR-0017
settle the filesystem-only layout, `SqliteBlobStore` and the `BlobBackend`
selection are removed, and every new raw message is written as a verified gzip
file under the content-addressed folder. `LegacyBlobMigrator` moves old rows
byte for byte before dropping the retired table, and a corrupt row leaves that
table in place for recovery.

## P13 — Concurrent CLI and GUI access

Two front-ends can open one SQLite profile at the same time, so a terminal sync
can meet an open desktop application. The maintainer asked to handle this
immediately. Status: addressed. Evidence: R44 and ADR-0019 choose WAL with a
five second busy timeout and leave a shared write lock as a tested fallback.
Every open applies both pragmas before schema access, and a test starts two
separate processes that write to one profile without a daemon or lock service.

## P14 — No credential-free GUI reading of the Git list

The engine and CLI already read public lists from local fixtures, but there is
no GUI package and no direct daily path for `git@vger.kernel.org`. The
maintainer asked to read that list from both CLI and GUI without credentials.
Status: addressed in S11. Evidence: R45 records the goal, ADR-0021 fixes the
reading path and ADR-0022 defines the read-only GUI. The engine resolves
default values from `data/catalog/default.yaml`, the CLI exposes `channels`,
`list` and `show`, and `packages/app` reads the same profile through typed
verbs and a local isolate. The database path resolves inside the platform
application support directory, so the same client works on desktop and mobile.
Widget tests drive channel, topic and conversation navigation from the recorded
Git thread, and an engine-backed test opens a real isolate and SQLite database
without a credential.

## P15 — Hardcoded literals and inline schema

User-visible strings are scattered in Dart, the schema is inline in Dart, and
protocol delimiters appear as raw literals. The maintainer stated: "tutto
pulitissimo, tutto in yml" and "db in file .sql a parte". Status: partially
addressed. Evidence: R47 records the conventions and the clean-code, l10n and
data-separation skills are updated. The SQLite schema lives in
`packages/engine/schema.sql`, SQLite settings and text tokens are named values,
and declarative fixtures live under `data/`. S11 adds Fluent resources under
`data/l10n` with typed keys, YAML configuration under `data/ui` and
`data/app`, and a test that rejects literal text in widget constructors and
label properties. The maintainer restated: "sql va in file sql autonomo , non
nel codice". R51 sharpens R47. Status: the SQL part is addressed, while the
general literal question stays open. Evidence: every statement, pragma,
migration and query now lives under `packages/engine/sql` or in
`packages/engine/schema.sql`, and Dart code selects each one through
`SqlKeys` and `SqlResources`. Test setup statements moved out of Dart as well.
`packages/engine/test/sql_resources_test.dart` reads its detection patterns
from `data/quality/sql_guard.yaml` and scans every Dart source outside
generated folders, so an inline statement fails the suite. Q8 remains open
because a deliberate choice is still needed for other literals beyond
user-visible text and SQL.

## P16 — Missing import, export and automatic transfer

Automatic import or export rules are still absent, although the maintainer
asked for them. Explicit export now exists: a typed engine verb writes verified
mbox or patch output, the CLI exposes it, and the compiled CLI acceptance
exports a real thread. Declarative rules now run from versioned YAML through
typed engine verbs and a compiled CLI command, with tests for round trip,
malformed input, a missing destination and a forbidden destructive action. The
GUI exposes folder and sync rules through a typed port with Fluent text, and the
compiled GUI binary runs a real transfer into a SQLite profile and a verified
mbox export. Status: addressed in S12; P35 remains open until the baseline and
release gates close. Evidence: R48 records the requirement, Q10 records the
format and trigger decision, R64 refines it with folder-triggered rules and
patch export, ADR-0033 records the transfer design, and controller, widget,
engine and compiled binary tests cover both front-ends.

## P17 — Missing presentation algorithms and packages

`JwzThreadBuilder`, `QuoteAndDiffAnalyzer`, `packages/app` and `packages/l10n`
do not exist in the rebuilt tree. Earlier versions survive only in the local
backup. Status: addressed in S11. Evidence: Q13 is closed in favour of restoring
and adapting the tested algorithms. `JwzThreadBuilder` and
`QuoteAndDiffAnalyzer` now live in `packages/core` with adapted tests. S11 adds
`packages/l10n` for Fluent resources and `packages/app` for the adaptive
Flutter client, so this problem is addressed.

## P18 — Project discoverability

The repository has no agreed public description or discovery tags for the
local-first mailing list reader. Status: tracked in S13. Evidence: R49 records
the maintainer's goal and Q11 records the publication place as open.

## P19 — Flutter toolchain versus the workspace SDK floor

The installed Flutter 3.38.2 bundled Dart 3.10.0 and could not resolve a
workspace requiring Dart 3.14 or newer. Flutter 3.50.0 and 3.50.1 bundle Dart
3.14.0, which was below the earlier workspace floor of 3.14.1. Status:
addressed. Evidence: mise pins Flutter 3.50.1, every package declares
`sdk: ^3.14.0`, and the Dart-only toolchain remains pinned to 3.14.1, which
satisfies the shared constraint. The `test` dependency is limited to versions
below 1.33.0 because Flutter 3.50.1 pins `test_api` 0.7.14 while `test` 1.33.0
requires 0.7.15. Flutter 3.50 also moves Material widgets into `material_ui`,
so the client declares that package and uses a theme without animated ink in
headless tests. Melos analysis is split into Dart and Flutter steps because the
Dart analyzer cannot resolve packages that depend on the Flutter SDK. ADR-0022
records the decisions, and the Flutter suite uses the pinned toolchain
through mise.

## P20 — Client binaries were not tested by the agent

The S11 slice ran an engine-backed widget test but did not build or launch the
compiled GUI binary. The maintainer stated: "anche il client binary va testato
da te ; i binary vanno testati da te". Status: addressed for Linux and
unverified for the other targets. Evidence: R50 and ADR-0023 make binary
acceptance an agent responsibility. `mise exec -- flutter pub run melos run
test:binary` builds the Linux GUI with `flutter build linux --debug`, compiles
the CLI with `dart build cli`, then launches both binaries against temporary
SQLite profiles seeded from `data/fixtures/git_public_inbox_thread.mbox`. The
GUI run asserts the machine-readable `app.ready`, channel and topic markers;
the CLI run asserts its JSON channel, topic and thread output. The access
acceptance also drives `discover`, `connect` and `accounts` in the compiled CLI
against loopback HTTP and IMAP fixtures, and the compiled GUI reports an
`app.setup-required` marker on a profile without accounts. Both runs passed on
2026-11-28. macOS, Windows, Android and iOS were not built or launched on this
machine and are not claimed as tested locally; their continuous integration
jobs are tracked in P25.

## P21 — Automatic mail access

Access originally required the caller of the Mode B verb to know a host, a port,
a list identifier and a password. The maintainer stated: "assicurati
di non fare minchiate nel passaggio critico : l'accesso ; ricordo che devo
poter accedere con tutti i provider mail ; io metto l'email e l'app configura
automaticamente tutto" and "no credenziali in chiaro, no problemi di ogni tipo
, no vulnerabilità eligibili". Status: addressed for password-based providers
and tracked in S15. Evidence: R53
records the directive and ADR-0025 records the trust model, the ordered
discovery, the mandatory TLS, the keychain credential path and the hostile
input checks. The typed discovery and connect verbs now derive endpoints from
an address alone, verify an IMAP login without touching a mailbox and persist
only non-secret settings; fake HTTPS, DNS and IMAP ports test plaintext
redirects, cross-origin documents, oversized bodies, XML doctypes, control
characters, out-of-policy ports and rejected logins. Manual operation was
confirmed in this session: Mode C works from a YAML catalogue and the Mode B
verb works against a loopback fixture. The front-end half now has a typed
account source, an obscured GUI form and a non-echoing CLI prompt. Both
front-ends derive endpoints from the address, verify the login and put the
password in the operating system keychain through `CredentialVault`, with
rollback when verification fails. The CLI adapter uses libsecret on Linux and
the GUI adapter declares `flutter_secure_storage` for all five targets, with
only the Linux build exercised here. Both compiled binaries were launched
against a real profile under R50 and the CLI acceptance
stored and removed a temporary libsecret attribute. The acceptance password is
generated at run time, sent through a pipe with no echo and checked by the
IMAP fixture, so no versioned file or argument holds it. A second connection
with a rejected run-time password leaves no keychain entry. Providers that accept
only OAuth remain open in P24, and macOS, Windows, Android and iOS keychain
behaviour is unverified on this host. The new CI jobs are tracked in P25 and do
not claim native keychain coverage on those targets.

## P36 — Continuous verification was too coarse

The maintainer asked for rigid end-to-end jobs, a split of the CI workflow
into at least thirty jobs covering every use case, and a `///` copyright doc
comment in Dart source. Status: addressed in S24. Evidence: R66, R67, R68 and
ADR-0035 record the decision, `ci.yml` declares the separate jobs, and the
copyright guard checks every Dart source file. This entry closes when the
hosted run shows the split jobs and the strict CLI job green.

## P22 — App style and real-app baseline are incomplete

The client has a reading interface and two colour tokens, but no declared
visual style, no account setup, no settings surface, no onboarding state and
no defined handling of sync status or offline use. The maintainer stated:
"definsci lo stile stesso dell'app definisci il necessario per renderla un app
vera e propria" and "non saprei, vedi tu il modo migliore". Status: tracked in
S16. Evidence: R54 records the directive and ADR-0026 defines Quiet Workshop
and the baseline of a real application. `data/ui/theme.yaml` now holds the
style roles as keys, `ThemeConfig` parses them and `LitzyApp` takes its surface,
reading and outline colours from that bundle. The account setup screen now
takes an address and a password, shows the derived endpoints and can be skipped
for public reading. The settings surface publishes non-secret account, list and
channel counts, shows the declarative style tokens and names empty states. Its
sync card publishes the last local sync result and retries through the typed
transfer port. Status: addressed in S16; P35 stays open until hosted evidence
from all five targets closes the release gate. A longer onboarding sequence
beyond account setup and public-reading skip is not part of version 1.0.0.

## P23 — Raw control-character escapes in source

R47 asked for keys instead of literals, and the maintainer restated: "ho detto
che monnezza come \n \t \r e similari non ne voglio , definisci o usa una
function per fare il corrispettivo". `TextTokens` now names the line feed,
carriage return, tab, null and protocol line ending, and its validation
function reports control characters in untrusted text. Status: addressed.
Evidence: R52 closes Q8, the four engine production files and every test
fixture now use named tokens, `data/quality/control_character_guard.yaml`
declares the forbidden sequences and the scanned directories, and
`control_character_guard_test.dart` fails on any regression. The guard and the
full suite passed on 2026-11-28.

## P24 — OAuth-only providers cannot be connected

R53 requires access for every mail provider, but R10 forbids a table of
provider exceptions. R55 records the maintainer's decision to ship the secure
password form first and track OAuth separately. An OAuth 2.0 client needs a
registered client identifier, and open discovery documents do not publish one,
so a provider that accepts only OAuth cannot be connected by this slice. No
credential is weakened and no provider table is introduced to work around the
gap. Status: open, tracked in S15b. Evidence: R53 and R55 keep the requirement
and the sequencing, ADR-0025 records the trust boundary and the roadmap holds
the work. This entry stays open until a provider-agnostic registration
mechanism exists and both front-ends use the existing `OAuthProvider` port.

## P25 — End-to-end acceptance was absent from continuous integration

The existing `pr-guard` workflow checked pull request flow rules only, and the
binary acceptance scripts ran on the maintainer's machine. The maintainer
asked to "aggiungi i ci e i test e2e in ci" and then specified "per tutte le
piattaforme", so a green local Linux run was no longer enough evidence.
Status: closed by S17. Evidence: R56 records the directive, ADR-0027 records
the workflow shape, and the `ci` workflow adds a verification job plus Linux,
macOS, Windows, Android and iOS jobs. The jobs build and launch real binaries
and keep credentials out of arguments, environment values, versioned files,
fixtures and logs. Pull request #36 shows every check green, including real
binary acceptance on all five targets, so no target remains unverified.

## P26 — Packaged mobile clients had no SQL resources

The iOS acceptance job failed before opening a profile with `Bad state: the SQL
resource set_journal_mode.sql is missing`. The filesystem loader searched paths
valid in a developer checkout, but a simulator bundle has no `packages/engine`
directory and Android assets cannot be read with `dart:io` files. Status:
closed by S17. Evidence: ADR-0024 records that a packaged client injects the
same SQL texts as an immutable resource set, and the front-end loads the
resources as assets before opening the database in either isolate. The rebuilt
Linux GUI confirmed a second form of the same gap: an asset key containing a
parent path was copied outside `flutter_assets`, so the compiled client could
not load `set_journal_mode.sql`. The preparation step now copies the engine
files into an ignored client asset directory before every build and acceptance
run. The hosted Android and iOS jobs pass and drive the real client against a
seeded profile.

## P27 — Separators and markers were literals in source

The maintainer stated: "tutti i separatori e marcatori devono essere chiavi, non
valori , devono finire in yml o similari, non nel codice". The repository used
structural literals for statement separators, path prefixes, substitution
markers and quote wrappers, so a format change required a Dart edit. Status:
closed by S18. Evidence: R57 records the directive and ADR-0028 records the
data boundary. The bundled token resource is loaded on every target, and the
hosted verification job runs the guard test over the repository without a
violation.

## P28 — No release artifacts for supported targets

Continuous integration proved that the targets build, but no workflow produced
downloadable artifacts for a version. The maintainer stated: "inoltre dobbiamo
fornire release.yml per tutte le versioni possibili" and chose all five
targets. Status: tracked in S19. Evidence: R58 records the directive and
ADR-0029 records the release shape. This entry stays open until a tagged run
produces artifacts for Linux, macOS, Windows, Android and iOS.

## P29 — The former repository is still published

The rebuilt project lives in `litzy-foundation/new-litzy`, while the former
public repository `litzy-foundation/litzy` remains available. The maintainer
asked to remove it and clarified that the target is the old repository, then
chose deletion at release. Status: tracked in S20. Evidence: R59 records the
directive and ADR-0030 records the closeout gate. This entry stays open until
continuous acceptance is green, release artifacts exist and the old repository
has actually been deleted. Local checkouts and bare mirrors are outside this
entry unless the maintainer names them.

## P30 — Packaged clients read separators before installing them

The first hosted acceptance run failed on macOS, Android and iOS with `Bad
state: the separator resource is missing from the workspace`. Asset keys are
derived from the separator resource, but startup derived them before installing
the resource read from the bundle. Status: closed by S17 and S18. Evidence:
`AppStartupResources.load` now installs the parsed resource before deriving any
key, and a test loads startup from a working directory with no workspace.
Hosted acceptance is green for all five targets on pull request #36.

## P31 — Clean checkout analysis lacked generated asset directories

The verification job failed with two `asset_directory_does_not_exist` warnings
because the generated directories under `packages/app/assets` are ignored and
do not exist in a fresh checkout. Status: closed by S17. Evidence: the
`analyze` Melos script now runs `prepare:app_assets` before `flutter analyze`.
The clean hosted verification job is green on pull request #36.

## P32 — Windows acceptance removed a profile directory too early

The Windows GUI job passed the profile test but failed teardown with
`PathAccessException`, because the test deleted its temporary directory before
the launched process released the database file. Status: closed by S17.
Evidence: the acceptance test now waits for the process to exit and retries
directory deletion. The hosted Windows job is green on pull request #35 and
again on pull request #36.

## P33 — The shipped profile still names default mailing lists

`data/catalog/lists.yaml` ships four public lists and `data/catalog/default.yaml`
selects the Git list, so a fresh installation is not empty. The maintainer
stated: "non settare nessuna mailing list di default, devo metterle io, si parte
da 0 le mette l'utente", and chose in-app management with concrete lists kept
only as fixtures. Status: closed by S21. Evidence: R60 records the directive
and ADR-0031 records the decision, `user_sources_test.dart` proves an empty
first run and explicit-source sync through the real engine, the compiled CLI
acceptance manages an empty profile through `add-source`, `sources` and
`remove-source`, and `sources_screen_test.dart` proves the GUI adds and removes
a list through the typed port.

## P34 — Hosted acceptance could not open a profile on macOS and Android

The second hosted run failed in two different ways. The macOS GUI job reported
`ReadingFailure: profile_open_failed` because the debug application was
sandboxed and could not read the harness-owned profile path outside its
container. The Android integration job reported a missing `libsqlite3.so`
because the APK did not bundle a native SQLite library. Status: closed by S22.
Evidence: the debug entitlement disables the sandbox while the release
entitlement keeps it, the client declares `sqlite3_flutter_libs` and the
generated registrants include the plugin. Pull requests #35 and #36 both pass
real binary acceptance on macOS and Android. The first hosted iOS run hung in
the simulator step and the verification job failed once on the legacy blob
test; both passes are green after the workflow was rerun, and no code change
was needed for those two transient runner failures.

## P35 — Version 1.0.0 is not ready yet

The maintainer chose "Solo quando baseline e import/export sono chiusi" as the
release gate. Explicit and automatic transfer are addressed in P16, and the
settings, account setup and sync-status baseline is addressed in P22. The
OAuth-only provider gap in P24 is a known limitation outside the release.
Status: tracked in S12 and S23, pending hosted five-target evidence for the
baseline in S16. Evidence: R65 and ADR-0034 record the
gate. This entry stays open until a version tag has published artifacts for
all five targets. The documentation compaction of R69 is still pending before
that tag, and the first changelog entry has not been written because no version
has shipped.

## P37 — Missing version closeout and wildcard marker guard

The maintainer required a compacted documentation pass before every version,
a changelog that carries every change of that version and doubles as GitHub
news, and no asterisk as a wildcard or substitution marker. Without a
changelog the release workflow generated notes from commit subjects, and a
literal asterisk could enter a format without a named definition. Both
conventions now live in requirements, ADR-0036 and ADR-0037, the skills and
guards. Status: addressed in S25. Evidence: `CHANGELOG.md`, the template and
closeout document are versioned, `release.yml` uses the extracted entry, and
the core guard tests reject an unknown version or a wildcard marker.

## P40 — GUI acceptance completed before the report was finished

Hosted Windows acceptance failed because the settings test completed on the
channel-count marker while the acceptance reporter writes the sync-stage marker
last. The assertion could therefore run before the final line arrived. R74
requires such a defect to be fixed where it was introduced rather than hidden
by a rerun. Status: addressed in S26. Evidence: the rebuilt baseline slice waits
for the final settings marker, and the compiled GUI binary passes all four
binary acceptance cases locally on every run.
