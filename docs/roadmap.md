# Roadmap

This is a living document updated at the end of every slice, as required by
R8. The permanent directives are in `requirements.md`, decisions are in the
ADRs, and problems are in `milestone-issues.md`.

## Where we are

The repository was rebuilt from zero on 2026-11-28. The previous tree and
history remain as a local backup, and no content was removed from the
machine. The rebuild starts from the documentation alone, because the new
rules about pull requests and agent authorship are part of the foundation
rather than an afterthought. The first slice records the complete local-first
architecture before any code is written.

## S0 — Foundation documentation, current slice

The goal of this slice is to make every directive durable before
implementation starts. It lands the requirements file with R1 through R35,
the contribution rules, the agent instructions, the ADRs that settle the
architectural choices, the style skills, the development guide and the
versioned data catalogue.

Evidence for this slice is the documentation commit itself, merged into
`main` from a topic branch, with no agent co-author trailer. The problem
register records the issues that motivated the rebuild and the evidence
that closes them.

## S0a — GitHub-native enforcement, landed

The maintainer decided that a pre-receive hook will never be used and asked
for a GitHub-based alternative. This slice records R38 and ADR-0014, removes
the versioned hook, and adds the `pr-guard` workflow. Branch protection on
`main` requires that check before merging. Evidence is the configuration in
`docs/repository-security.md` and the check run on every pull request after
this slice lands.

## S1 — Engine isolate and typed LMLP transport

Create `packages/protocol` with the typed message union and the in-process
transport built on `SendPort` and `ReceivePort`. Create `packages/engine`
with the isolate entry point. The GUI and CLI depend only on the protocol.

Landed: the workspace has `core`, `protocol` and `engine` packages, a sealed
LMLP message union with typed requests, responses and events, and
`InProcessLmlpTransport` with separate request, response and event streams.
`EngineClient.start` spawns a real isolate and binds the announced receive
port; a ping and a shutdown both complete through the typed bus. Tests cover
typed delivery, event typing, timeout on an unanswered request and the real
isolate round trip. Analysis is clean and all three package suites are green.

Landed in a later slice: typed verbs open a local profile, ingest a batch,
search with FTS5 and read a thread through the real isolate.
`EngineRequestHandler` answers the sealed request union with typed responses
and deterministic error codes for an invalid path, a closed profile, an empty
batch and a failed write. Tests drive the isolate and the SQLite database
together, and check that a duplicate message leaves no partial persistence.
Still to do: the purge and ingestion verbs on the bus, and the CLI and GUI
clients.

## S2 — SQLite storage, threading and search

Implement the single local SQLite database with migrations, recursive thread
queries, FTS5 indexing and the local blob backend. Tests cover deep threads,
bounded recursion, atomic batches, checksum verification and corrupted
content.

Partially landed: `LocalDatabase` creates the schema, persists batches in a
single transaction, reads threads with a bounded `WITH RECURSIVE` query,
searches with FTS5 and exposes a `VACUUM INTO` backup. Both blob backends now
implement the `BlobStore` port. `LocalBlobStore` keeps the content-addressed
folder and rejects a file whose bytes no longer match its digest.
`SqliteBlobStore` keeps a Zstd frame and its uncompressed size in the same
database, so one file is a complete backup. Both backends are selected by a
typed field on the open request, and tests cover them through identical
calls. Deferred: the Drift mapping that replaces the direct `sqlite3`
statements. Drift 2.35 exposes only an async query API, while
`LocalDatabase`, `BlobStore` and `ListMessageIngestor.ingest` are synchronous, so a
faithful mapping would change the engine API and the tests that call storage
directly. The mismatch is recorded as P10 in the problem register. The
migration belongs in a dedicated slice that converts the storage and blob
ports to async together; the current SQL stays unchanged until then.

## S3 — Mode C ingestion

Implement NNTP and public-inbox clients, the local YAML catalogue under
`data/catalog`, and the mapping from a selected list to a channel. Tests
use a local NNTP fixture server and a local public-inbox fixture, with an
end-to-end proof that reads a real thread through the real engine.

Partially landed: `CatalogLoader` validates the versioned YAML catalogue and
produces typed `SourceDefinition` values; `NntpClient` performs `GROUP`, `XOVER`
and `ARTICLE` against a real socket; `PublicInboxClient` reads recent thread
identifiers from an atom feed and decompresses a thread mbox into typed
messages with digests. Failures are explicit types for bad status codes,
malformed documents, unsafe identifiers and timeouts. Tests drive a local
fake NNTP server and a local HTTP fixture, and check catalogue validation.
Landed: `ChannelMapper` turns a catalogue entry into a runtime channel that
`LocalDatabase` persists, and `ListMessageIngestor` verifies the list identifier,
the raw digest and thread references before writing messages and raw blobs.
An end-to-end test loads the versioned catalogue, serves an atom feed and a
gzipped mbox from a local HTTP fixture, and reads the persisted thread and
search result from the real SQLite database. A typed `SyncRequest` now refreshes
a named catalogue channel through either NNTP or public-inbox inside the
engine isolate, and an NNTP article converts to the same raw message shape.
Tests drive the real isolate path with local fake servers and check that an
untrusted list identifier leaves no persisted message. Incremental cursors now
live in SQLite per channel: NNTP advances by article number and public-inbox
remembers seen thread identifiers, so a repeated sync fetches no duplicate
messages. A cursor advances only after its batch commits. The `audit` verb
for residual list mail is tracked in S4.

## S4 — Mode B with opt-in purge

Implement IMAP vacuum with the safe default of moving to `Litzy/Ingested`
or marking as read and archiving. Real `EXPUNGE` is a per-list opt-in behind
the two-phase commit and SHA-256 check. Tests prove that the default never
deletes and that the opt-in path deletes only after verification.

Partially landed: `PurgeCoordinator` prepares a decision by verifying each
candidate against the SQLite checksum and the local blob store, quarantines
doubtful messages in a durable ledger, and records a SHA-256 digest. The
second phase rechecks that digest and the bytes, then applies the per-list
policy through a small `MailboxPort`. The default moves to
`Litzy/Ingested`; the other safe choice marks messages as seen, and real
expunging requires an explicit per-list opt-in. A consumed preparation cannot
be replayed and a mailbox failure leaves it retryable. Tests cover all of
these paths with a fake mailbox. A read-only typed `audit` verb now reports
residual list mail, unmanaged lists and quarantined messages from a snapshot
supplied by the front-end; the engine applies the stored policy and never
changes a mailbox. A real RFC-compliant IMAP client now implements
`MailboxPort`, reads a message batch and supplies a typed inbox snapshot. A
typed Mode B verb persists only messages whose list identifier matches the
selected list, then applies the stored mailbox policy through the purge
coordinator. TLS and credential choices are recorded in ADR-0015. Still to do:
the CLI command, which waits for a platform keychain adapter so no password
needs to be typed into a terminal.

## S4a — Secure configuration and OAuth

The maintainer decided that a `.env` file is not used for management and
that the app manages credentials through OAuth and other secure mechanisms.
This slice removes `.env.example` from the versioned tree and introduces the
in-app credential flow with token storage in the operating system keychain.
Tests use a fake keychain port and a fake OAuth provider; no real credential
is stored in the repository or in a test fixture.

Partially landed: `packages/security` defines the `SecretStore` and
`OAuthProvider` ports and a `CredentialVault` that exchanges an OAuth code,
accepts a password from a secure form, reads credentials and forgets them.
Failures are deterministic codes for an unknown provider, a rejected code, a
corrupt stored token and an unavailable keychain. Tests drive fakes and prove
that no secret is written to a versioned file or a fixture. Still to do: the
platform adapters for `flutter_secure_storage` and libsecret, the browser
redirect handling in the GUI, and the use of stored credentials by the IMAP
and SMTP transports.

## S5 — Terminal client

Build the CLI as a thin front-end over the typed bus, exposing sync, triage,
read, reply and audit. Acceptance tests use the real binary and the real
database.

Partially landed: the `litzy` binary parses arguments, opens a profile and
sends typed ping, sync, import, search, thread, triage and audit requests through
a real engine isolate. Each invocation prints structured JSON and closes its isolate, so no
engine state survives between processes. Acceptance tests drive the binary
with a local NNTP fixture and check that a channel synced in one process can
be searched and read in the next. The audit command reads a typed snapshot
from a local file and prints the engine's verdict. Read and starred flags live
in SQLite behind typed verbs, and the CLI changes them with explicit flags.
Local Maildir and mbox import shares the mbox parser with public-inbox and
skips identifiers that are already persisted, so a repeated import adds no
duplicates. The reply command builds a quoted draft in the engine and stores it
in SQLite under one identifier per source message. Sending stays in the
outbound slice.

## S9 — Local-only contract and storage cleanup

The maintainer reset the order after S5, so this section takes precedence over
the older labels S6 through S8, which remain as historical scope. The slice
records R40 through R49, ADR-0016 through ADR-0020 and the updated architecture
before code changes. It then turns `protocol` into a pure Dart engine contract,
removes the compressed SQLite blob backend from the active path, moves raw
messages to a content-addressed compressed folder, extracts the schema into
`.sql` files and sets WAL with a five second busy timeout on every open. Tests
prove that an existing SQLite blob migrates byte for byte and that two real
processes can share one profile.

Landed: `protocol` now exposes the pure Dart `LmlpEngine` interface, and
`EngineClient` implements it through the existing in-process transport. The
`BlobBackend` selection and `SqliteBlobStore` are removed, while
`LegacyBlobMigrator` keeps a one-way Zstd decoder so an existing profile can
move its raw messages into `blobs/ab/cd/<sha256>.eml.gz` before the old table
is dropped. New writes always go through the gzip folder, and every read
verifies the SHA-256 digest. The schema lives in `packages/engine/schema.sql`,
and `LocalDatabase` applies WAL and a five second busy timeout before schema
access on every open. Tests cover a byte-identical legacy migration, a corrupt
row that keeps its table, a corrupt gzip file, pragma values on the open
connection and two separate processes writing to one profile. Analysis is
clean and all five package suites are green.

## S14 — Presentation algorithms in core

Restore `JwzThreadBuilder` and `QuoteAndDiffAnalyzer` from the preserved
backup into `packages/core`, keeping their coverage for missing parents,
reference cycles, duplicate identifiers, nested quotes and unified diffs.
Adapt their inputs to the current protocol values and remove any dependency
on algorithms that were not carried into the rebuild. This closes Q13 and
supplies the S10 thread display and the S11 folding and diff rendering without
reimplementing tested behaviour.

## S10 — Credential-free Git reading in the CLI

Give the terminal client a default catalogue path and a direct way to follow
`git@vger.kernel.org` through public-inbox or NNTP without credentials. Add
commands to list channels and threads and to show one reconstructed thread.
The path reads public data only and does not touch IMAP, SMTP or a keychain.
Acceptance tests use the real binary, the real engine and local fixtures that
serve an Atom feed, a gzipped mbox and an NNTP conversation.

Landed under R60: the engine no longer resolves a default catalogue or source.
The profile starts empty, the user adds each list from the CLI or the GUI, and
`litzy sync --source git` names its source explicitly; concrete lists live only
in `data/fixtures/catalog.yaml` for tests. The `channels`, `list` and `show`
commands list persisted channels,
summarise topics by last activity and reconstruct one thread with parent links.
The engine answers them with typed verbs over the same in-process contract, and
the CLI prints structured JSON. Acceptance tests drive the real binary with
local NNTP and public-inbox fixtures that serve a recorded article, an Atom
feed and a gzipped mbox. Analysis is clean and all five package suites are
green.

## S11 — Chat-like read-only GUI

Create `packages/l10n` and `packages/app`, then build the read-only interface
of ADR-0020 on desktop and mobile. The left pane holds catalogue channels and
cross-channel triage views, the centre pane holds topics ordered by last
activity, and the right pane holds a branch-aware conversation. Citation
folding and monospace diff blocks are part of the first version. The composer
is not active until S8, but its To and Cc preview shape is defined now. Tests
check adaptive layout, thread navigation and that no user-visible string is
hardcoded.

ADR-0022 fixes the package boundary and the presentation rules before code.
The client reaches the engine through a `ReadingSource` port implemented by
`EngineReadingSource`, while widgets receive immutable state from a
`ReadingController`. Layout, theme and subject markers are declarative YAML
assets. The slice is landed. `packages/l10n` parses the Fluent resource, and
`packages/app` renders channels, topics and conversations with localized labels,
folded citations, monospace diffs and declarative patch prefixes. A test
rejects literal text in widget constructors and label properties. Widget tests
cover the desktop and mobile layouts and navigation from a fake source. One
widget test opens the real engine isolate and SQLite database from the recorded
Git thread and reads the reconstructed conversation without a credential;
isolate calls run through `tester.runAsync` because Flutter test scheduling
otherwise stalls them. Profile paths resolve inside platform support
directories, and transport, timeout and unknown failures become typed localized
errors. Formatting is clean,
Dart and Flutter analysis report no issues, and the full Dart and Flutter suites
are green. A compiled GUI binary was not built in that slice. S14 now requires
the agent to build and launch one, so packaged acceptance is tracked rather
than treated as complete.

## S12 — Import, export and automatic transfer

Add explicit import and export of profile data plus declarative automatic
rules under `data/`. The maintainer chose "mbox + Maildir, trigger su cartella"
in Q10, so import reads mbox files or Maildir folders, export writes mbox or
patch output, and rules observe a watched local directory as well as a
completed sync. Automatic transfer never bypasses the verification gate of
R15. Tests cover round trips, malformed input and a rule that refuses a
destructive mailbox action. The explicit side has landed: a typed
`ExportRequest` writes verified mbox or patch output through the engine, and
the CLI exposes `export --root --format --output`. The compiled CLI acceptance
exports a real Git thread through that binary. Declarative rules now load from
`data/rulesets/transfer.yaml`, observe mbox files or Maildir folders, export
verified mbox or patch files, reject destructive actions and record each source
so a repeated pass writes no duplicate. The CLI exposes `transfer --root
--trigger`, with typed engine verbs and compiled binary acceptance. The GUI
opens a local transfer surface through a typed engine port and Fluent text, and
the compiled GUI binary runs folder rules against a real SQLite profile and
writes a verified mbox export. Status: implemented in all three surfaces;
tracked as P16 pending hosted five-target evidence. R64 and ADR-0033 record
the format and trigger decision.

## S13 — Discoverability metadata

Landed: the public description and topics live in
`data/metadata/discoverability.yaml`, are mirrored in the README and were
applied to `litzy-foundation/new-litzy` with `gh repo edit`. The wording is in
English, describes a local-first mailing list reader for technical lists and
makes no claim about unimplemented features. Under R60 it names lists the user
adds and no shipped default list.

## S14 — Agent-tested binaries and standalone SQL

The maintainer required the agent to test every binary and to keep SQL in
standalone files. Build the Linux GUI client from the pinned Flutter toolchain
and add an acceptance test that launches the compiled binary against a
recorded Git fixture and a real SQLite profile in a temporary directory. The
CLI binary keeps its existing process-level acceptance, and any target that
cannot be exercised on this machine is recorded as unverified rather than
claimed as covered. Audit all Dart source for embedded SQL and move any
statement into a `.sql` resource loaded by key. A test guards the boundary.

Status: done for Linux, with the other targets unverified. Evidence: the root
Melos script builds the Linux GUI through `tool/linux_toolchain`, whose two
small wrappers delegate to the system C and C++ compilers because Flutter 3.50
expects a `clang` beside `clang++`. The CLI is compiled with `dart build cli`
because `dart compile exe` does not support packages with build hooks. Both
binaries are launched by tests under `binary_test` directories with temporary
profiles and the recorded Git mbox fixture. `mise exec -- dart format
--output=none --set-exit-if-changed .`, `mise exec -- flutter pub run melos run
analyze`, `mise exec -- flutter pub run melos run test` and `mise exec --
flutter pub run melos run test:binary` all passed on 2026-11-28. An earlier run
showed the two-process profile test failing only under the load of the full
engine suite: the workers started after the five second readiness window had
closed. The readiness window is now 35 seconds, the worker barrier is 30
seconds and the test bound is 90 seconds; isolated and repeated runs stayed
green and the final full run passed. All SQL statements now live in
`packages/engine/sql` or `packages/engine/schema.sql`, and the guard reads its
patterns from `data/quality/sql_guard.yaml`. This closes P20 for Linux and the
SQL part of P15. macOS, Windows, Android and iOS remain unverified locally.

## S15 — Automatic mail access

Implement the engine part of the account setup flow of ADR-0025. A typed
discovery request takes only an email address and returns non-secret endpoints
with their trust source. A typed connection request verifies IMAP login
without touching a mailbox and persists the settings in SQLite; the front-end
owns `CredentialVault`, because a platform keychain adapter cannot be sent to
the engine isolate. Discovery follows HTTPS autoconfiguration, DNS SRV and
HTTPS Autodiscover in that order, with a derived fallback. A declarative
policy under `data/access` holds timeouts, byte limits, ports and the redirect
budget; it holds no provider names. TLS is mandatory and every hostile input
has a deterministic typed error.

Tests are written first with fake HTTPS, DNS and IMAP ports. They cover a
redirect to plaintext, a cross-origin endpoint, an oversized document, an
external XML entity, a control character in the address and a downgrade
attempt. No test stores a real credential or contacts a real provider.

The front-end half takes an address and a password entered through an obscured
form or a non-echoing terminal prompt. A typed discover verb derives the
endpoints, a typed connect verb verifies the login, and the credential goes to
the operating system keychain through `CredentialVault` and a platform
`SecretStore`. The CLI uses libsecret on Linux and the GUI declares
`flutter_secure_storage` for every mobile and desktop target, with only Linux
verified on this host. A failure removes
the stored secret, and neither front-end prints or persists the password. The
declarative policy is read from `data/access/policy.yaml`, and acceptance
supplies a fixture policy through `LITZY_ACCESS_POLICY` instead of placing a
provider or a secret in code. R50 acceptance drives the real CLI and GUI
binaries against a local profile; the CLI derives endpoints from an HTTP
loopback fixture, verifies a run-time password against an IMAP loopback fixture,
lists the stored account and confirms that a rejected password removes the
keychain entry, while the GUI reports the setup gate on an empty profile.
Status: complete for password-based providers, with evidence in P21. The shipped
policy disables loopback plaintext fixtures; acceptance supplies its own
fixture policy through a path variable. OAuth-only providers remain open in
S15b and P24 under R55. macOS, Windows, Android and iOS are not verified on
this host.

## S15b — Provider-agnostic OAuth

Implement the OAuth branch of ADR-0025 without a provider table, as decided in
R55. The vault already owns an `OAuthProvider` port and token storage, but a
PKCE client needs a registered client identifier that open discovery documents
do not publish. Deriving one from a provider name would violate R10, so this
slice stays open until a provider-agnostic registration mechanism exists. When
it lands, both front-ends must use the same port and must keep tokens in the
operating system keychain. Status: open, tracked as P24.

## S15a — Named control characters

Give R52 a tested boundary. Extend `TextTokens` with the protocol line ending
and a function that reports whether untrusted text contains a control
character. Replace the raw escapes in the engine production source with those
named members, then add a guard that reads its detection patterns from a
declarative file under `data/quality` and fails when a raw escape returns.
Inline test fixtures refer to named `TextTokens` members instead, so tests
also stop embedding control escapes. Status: complete, with the named
representation, the production and test migration and the declarative guard
covering every Dart source directory. Evidence is recorded in P23.

## S16 — Quiet Workshop style and real-app baseline

Implement ADR-0026. The existing `data/ui/theme.yaml` becomes the single file
of style tokens; colour, spacing, type, radius, elevation, density and motion
are referenced by key from widgets. The desktop and mobile layouts keep the
same tokens, and semantics, focus, text scaling, contrast and reduced motion
are part of each screen. Onboarding, empty states, sync status, settings and
account setup use Fluent messages from `l10n`.

The baseline items are tracked separately: account setup in S15, composer and
sending in S8, import and export in S12. This slice does not claim those
slices as complete. A target is called covered only after the agent has
launched its binary, and targets unavailable on this host stay unverified.
The Quiet Workshop token file and the Flutter theme wiring are in place. The
account setup gate offers an obscured password and a public-reading skip, and
the settings surface now shows non-secret counts, declarative style tokens and
empty states. Its sync card retries sync-triggered rules through the same typed
port used by the transfer surface, and the channel pane names its empty state.
Version 1.0.0 waits for this slice and for S12 to close, as required by R65.
Status: implemented in the client, tracked as P22 and P35 pending hosted
five-target evidence.

## S17 — Continuous integration on every target

The maintainer asked to "aggiungi i ci e i test e2e in ci" and then specified
"per tutte le piattaforme". Add a `ci` workflow on every pull request with a
verification job and five target jobs. The verification job checks formatting,
analysis and the full suite. The Linux, macOS and Windows jobs build and launch
the compiled CLI and GUI binaries through the existing acceptance markers. The
Android and iOS jobs build the application, install it on an emulator or
simulator and run a real integration acceptance. The generated platform shells
carry the copyright notice of R12, and the acceptance harness takes binary
paths from injected settings instead of developer paths.

The keychain-specific access acceptance stays on Linux in this slice, where the
libsecret adapter exists locally. The other desktop jobs exercise the compiled
CLI against a real profile without a credential. Every acceptance password is
generated at run time, sent through a pipe and removed from the keychain at the
end of the run. No `.env` file, versioned fixture, argument or log holds a
secret. The workflow adds checks beside `pr-guard` and leaves the required flow
check unchanged. The Melos test scripts run one test isolate at a time because
sibling isolates share an extracted native asset folder. The Android job enables
KVM before starting its emulator. Packaged clients inject SQL texts loaded from
assets, because a mobile bundle has no developer checkout to search. Status:
implemented and closed by pull request #36, which shows every hosted check green.
P25, P26, P30, P31 and P32 record the evidence. ADR-0027 records the decision
and R56 records the directive.

## S18 — Declarative separators and markers

Audit every Dart source file for literals that join, split, format, delimit or
substitute values, including path prefixes, statement separators, substitution
markers and quote wrappers. Move those values into a versioned YAML resource
under `data/`, expose them through a typed loader and call them by key from the
code. Keep user-visible punctuation in Fluent resources and keep named API
values such as `Platform.pathSeparator` and `TextTokens`. Add a guard test that
rejects a new structural literal and bundle the token resource with the app.
Status: implemented and closed by pull request #34; P27 and P30 record the
hosted evidence. R57 records the directive and ADR-0028 records the decision.

## S19 — Release workflow for all targets

Add `release.yml` so a version tag builds and uploads a distributable artifact
for Linux, macOS, Windows, Android and iOS. Reuse the target matrix and
toolchain of the continuous integration workflow, keep credentials out of
arguments, environment values, versioned files and logs, and leave `pr-guard`
unchanged. Status: tracked as P28. R58 records the directive and ADR-0029
records the decision.

## S20 — Retire the former repository

After `new-litzy` has green acceptance on all five targets and a tagged release
that produced artifacts for all five targets, delete the former public
repository `litzy-foundation/litzy`. Do not remove a local checkout or a bare
mirror as part of this slice unless the maintainer names it explicitly. Keep
the deletion as a deliberate release closeout and record its evidence in the
problem register. Status: tracked as P29. R59 records the directive and
ADR-0030 records the decision.

## S6 — Flutter GUI

Build the adaptive master-detail GUI on desktop and mobile, using the same
protocol. Include channel selection from the local catalogue and thread
reading. Package for Linux first, then the other targets. This heading is
superseded by S11.

## S7 — Plugins and local agent

Restore the typed plugin surface for sources and filters, then the local
summarizer behind the same boundary.

## S8 — Outbound and export

Authenticated SMTP, sendmail or msmtp transport, opt-in DKIM and patch or
mbox export from the thread view.

## S22 — Reviewable pull request slices

Apply R62, R63 and ADR-0032 to the accumulated work. Revise `pr-guard` to
accept a stacked base, close the failing pull request as superseded, and split
the remaining work into stacked slices merged from the bottom upward. Keep the
slice that owns the continuous-integration workflow green on all five hosted
targets. Small metadata and documentation slices are separated where they do
not depend on the code, and every slice keeps exactly one Conventional Commit.
The work is split into pull requests #34, #35 and #36, and pull request #33 was
closed as superseded. Pull request #36 shows every hosted check green. The two
failures found in the first hosted run are recorded in P34 and fixed in the
slice that owns the workflow.

## S21 — User-managed lists with an empty first run

Remove the shipped catalogue entries and the implicit catalogue and source
resolution so a new profile starts with zero mailing lists. Add typed engine
verbs that let the CLI and the GUI add, list and remove user-owned sources, and
persist those definitions locally outside versioned data. Keep concrete lists
only in test fixtures and require every sync to name its source. R60 records the
directive, ADR-0031 records the decision and P33 records the closed evidence
from both front-ends.

## S23 — Version 1.0.0 closeout

After S12 and S16 have closure evidence and the five-target continuous
integration workflow is green, tag version 1.0.0 and publish distributable
artifacts for Linux, macOS, Windows, Android and iOS from `release.yml`. Verify
that every artifact exists and record the run in the problem register. Only
then delete the former `litzy-foundation/litzy` repository under R59, and keep
the local checkout or bare mirror untouched unless the maintainer names it.
Status: open, tracked as P29 and P35. R65 and ADR-0034 record the gate.

## S24 — Granular verification jobs and copyright convention

Split continuous integration into at least thirty single-purpose jobs that
cover formatting, analysis, tests, resource guards, strict CLI end-to-end
cases, compiled desktop GUI acceptance, mobile acceptance and release
readiness. Add a dedicated CLI end-to-end job that blocks a pull request when
the compiled binary fails one case. Change every Dart copyright line to a
`///` doc comment and add a guard that checks the first line of every Dart
source file. Record workstation runs where hosted CI cannot exercise a GUI.
Status: implemented in this slice, tracked as P36. R66, R67, R68 and ADR-0035
record the decision.

## S25 — Version closeout and marker conventions

Write the closeout procedure that compacts the documentation before a version,
defines a changelog template and publishes the version entry as GitHub news.
Wire `release.yml` to extract that entry instead of generating notes from
commits. Forbid an asterisk as a wildcard or substitution marker in source and
data, move the remaining synthetic-root marker into named versioned data, and
add guards for both conventions. The procedure lives in the
`litzy-version-closeout` skill. The compaction itself and the first released
changelog entry remain open until a version is tagged, as recorded in P35.
Status: procedure implemented in this slice, tracked as P37. R69, R70, R71,
ADR-0036 and ADR-0037 record the decisions.

## S26 — Root-cause hosted fixes and release merge

The maintainer stated: "per tutte le pr procedi a risolvere i job alla radice, poi quando sono pronte tutte procedi con il merge". A failing hosted job is corrected in the slice that introduced the defect. When a fix lands above the defective slice in a stack, the affected pull requests are rebuilt on the corrected base so every check is green from its own commit. Once all checks pass, the agent performs the bottom-up merge with two-parent commits named after the pull requests, as explicitly authorised by the maintainer. Status: the GUI acceptance race is removed at its source in the rebuilt baseline slice; P40 records the closure evidence. R74 records the directive.

## Later work

Maildir and mbox import, full-text search polish, remaining platform
packages and the parked cloud option are tracked here when a slice opens.
The open questions in `requirements.md` stay open until a decision closes
them.
