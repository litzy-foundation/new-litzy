# Permanent requirements of Litzy

This file is the ultimate source of project requirements. Every statement
made by the maintainer that expresses a directive, a decision, a preference
or a change of course is recorded here in the same session. No agent may
weaken or delete an existing requirement; a change of mind is recorded as a
new explicit decision that supersedes the old wording, and both entries
point at each other. `AGENTS.md` is an operative summary of this file.

The repository was rebuilt from zero on 2026-11-28. The previous working
tree and history are preserved as a local copy outside the repository. The
requirements below carry forward the earlier directives and incorporate the
decisions taken for the rebuild.

## R1 — Every desktop and mobile platform

Litzy App targets every desktop and mobile platform: Linux, macOS, Windows,
Android and iOS. One codebase serves all of them, with an adaptive interface
that becomes a master-detail layout on desktop and a stack on mobile. The
web is not included at present. Details are in `multiplatform.md`.

## R2 — Data separated from code

Data never lives inside Dart source. Declarative configuration, the source
catalogue, rulesets and test fixtures are versioned YAML under `data/`.
Runtime data such as messages, threads, triage state and cursors lives in
the local SQLite database. Credentials live in the environment or the
operating system keychain. The decision is recorded in ADR-0004.

## R3 — Documentation-first

The maintainer asked permanently to document everything they say and to
remember it forever. Every directive, decision or feature is written into
this file or an ADR before or together with the implementation. Nothing is
done until it is documented.

## R4 — Agent-agnostic skills

Working conventions live in `.agents/skills` as plain Markdown with front
matter, valid for every agent. The relevant skill is loaded before work in
its area. Skills are project files and are updated in the same change as the
conventions they encode. The index is in `skills.md`.

## R5 — Dart best practices

Code is idiomatic and defensive: sound null safety, immutable value types,
exhaustive handling of sealed types, no unjustified `dynamic` and a strict
analyzer. The standards are in `engineering-standards.md`.

## R6 — SOLID and design patterns

Components respect SOLID and use the appropriate pattern in the appropriate
place, including ports and adapters, repositories, strategies and sum types.
The mapping onto the packages is in `engineering-standards.md`.

## R7 — Self-questioning

Before implementing, the awkward questions are asked and answered: scale,
failure safety, alternatives and cost. Open questions stay in the open
questions section of this file and close only with a recorded decision.

## R8 — Continuous improvement

Every slice ends with a review that asks whether it can be done better.
Refactoring is encouraged while the suite stays green.

## R9 — Environment-driven configuration, superseded by R37

The original rule kept credentials out of source and versioned files, and
supplied configuration through `LITZY_*` environment variables loaded from a
git-ignored root `.env`, with `.env.example` documenting the variables.
The maintainer has since decided that the application, not an environment
file, manages credentials. This wording is preserved as history and is
superseded by R37 for every secret and for the whole configuration flow.

## R10 — Email provider agnosticism

Every component that speaks IMAP or SMTP works with any RFC-compliant
provider. No provider-specific default, header quirk or path is hard-coded.
An exception requires an ADR and a port or adapter boundary.

## R11 — English documentation

All documentation, ADRs, skills and agent instructions are written in
English. Source comments are English as well.

## R12 — Copyright

Every source file carries the notice `Copyright (c) 2026 Alessio Attilio and
the litzy contributors` verbatim. The root `LICENSE` carries the same
notice. The SPDX license choice is an open question.

## R13 — Dual front-end

Litzy is usable as a Flutter GUI and as a terminal CLI. Both are thin
front-ends over the same embedded engine, the same protocol and the same
database. A feature reachable from one is reachable from the other when the
input and output make sense. The decision is in ADR-0010.

## R14 — 100 percent local-first embedded client

No server infrastructure is required. The engine runs inside the client
process on a separate Dart isolate, and the database is a single local
SQLite file. All workers, ingestion, threading and outbound operations are
embedded. There is no server the project operates and no network hop between
the front-end and the engine. The decision is in ADR-0002.

## R15 — Mailbox separation, with opt-in purge

Mailing-list mail must never appear in the user's regular mailbox. The
earlier wording required an immediate `EXPUNGE` after a verified commit.
That wording is superseded by this requirement, because automatically
deleting thousands of messages from a personal account on first sync is an
unacceptable risk.

The safe default keeps the original mail intact. An ingested message is
moved to a dedicated IMAP folder such as `Litzy/Ingested`, or marked with
`\Seen` and removed from the inbox, according to the user's choice. Real
`EXPUNGE` is an explicit opt-in that is enabled per list only after the user
trusts the flow. Even then it happens only after verified persistence, behind
the two-phase commit and SHA-256 verification of the existing pipeline.
Uncertain messages are quarantined and never silently deleted. The `audit`
verb verifies that no residual list mail remains in the inbox under the
currently selected policy. Mode C never touches a personal mailbox because
it reads public sources directly. The decision is in ADR-0008.

## R16 — Root-cause, production-ready engineering

Work is done at the root cause rather than patched on top. Failures are
explicit and deterministic, every failure path is tested, and persistence
is durable from the first slice. Documentation, tests and implementation
land together.

## R17 — Everything in-app

The user subscribes from Litzy, authenticates with their own email at any
RFC-compliant provider, and completes subscribe, receive, read, triage,
reply and unsubscribe inside the application.

## R18 — Maximum security with no leaks

Local data is encrypted at rest, secret buffers are handled with care and
nothing is telemetried. Because the client and the engine share a process,
there is no network link to protect: mTLS and tokens between them are
removed. Security effort goes into protecting IMAP and SMTP passwords on the
user's disk through the operating system keychain, and into the encryption
of the local database. The decision is in ADR-0007 and ADR-0012.

## R19 — Plugins, RSS and newsletters

A typed plugin system handles sources, filters and agents. Newsletters,
feeds and lists share one destination and one governance surface. Content
extracted from a mailbox leaves that mailbox, as required by R15.

The governance surface now exists as versioned, typed declarations for
sources, filters and local agents under one engine registry. It grants only
declared, non-writing capabilities, and it has no execution path. Plugin
execution and the local summarizer remain out of scope.

## R20 — Paid cloud archiving, parked

Cloud archiving and a paid plan remain a future option. They are frozen at
zero cost: no hosted service is operated now, and pricing is versioned data
under `data/` if it is ever enabled. This requirement does not authorise any
infrastructure work.

## R21 — Local language model agent

A local-only agent produces brief thread summaries. It adapts to available
hardware, supports multiple models and runs as a sandboxed plugin. Content
never leaves the machine.

## R22 — The ecosystem

The long-term ambition is one ecosystem around mailing lists, feeds and the
various kinds of asynchronous junk: several sources, one governance surface,
optional intelligence and typed extensions.

That single governance surface now loads typed declarations for all three
plugin kinds from versioned YAML and gates capabilities before any execution
is considered. The registry is read-only: it cannot write messages, blobs,
exports or SQLite, and plugin execution remains out of scope.

## R23 — Zero-infrastructure perimeter

The local-first pivot is the product, not a compromise. PostgreSQL and MinIO
adapters are not shipped. The engine package is named `packages/engine`,
which makes its in-process role explicit. Mode A, the inbound SMTP listener,
is removed: it requires a domain, MX records and an always-on server, which
contradicts the zero-infrastructure requirement. It may return as a future
plugin only after a new decision. The free perimeter is the local machine;
any remote publishing is an explicit human action. The decision is in
ADR-0002.

## R24 — Ingestion sources and Mode C

Mail reaches Litzy only from sources that run on the user's machine. They
are:

- Mode B, IMAP vacuum of the user's own mailbox, with the opt-in purge
  policy of R15.
- Mode C, direct reading from NNTP servers such as `nntp.lore.kernel.org`
  and from public-inbox mirrors through Atom feeds and `.mbox.gz`
  downloads. A local YAML catalogue under `data/catalog/` lets a user pick
  `git@vger.kernel.org` or a kernel list and read threads without an email
  account.
- Local Maildir and mbox import for users who already synchronise mail with
  mbsync, isync or offlineimap.

The maintainer's words for Mode C are that it offers a magical experience
without even asking for an email account, and that IMAP and SMTP stay
optional, only for people who want to reply or follow private lists. The
decision is in ADR-0009.

## R25 — Threading with SQLite recursion and full-text search

The earlier design stored threads through a fixed-width materialized path
and explicitly avoided recursion. That restriction is superseded by this
requirement. The current choice is SQLite with Drift, `WITH RECURSIVE`
queries for deep thread trees and FTS5 for search. SQLite handles deep trees
in milliseconds without an external dependency. The old materialized-path
entry is kept here as history: it was replaced because the recursive engine
is simpler and the dependency cost is zero. The decision is in ADR-0005.

## R26 — Simplified outbound

Authenticated SMTP to the user's provider is the main path. A sendmail or
msmtp pipe transport reuses the local `git send-email` setup. DKIM is
strictly opt-in for own-domain users. The thread view exports a series as
patch files or one mbox.

## R27 — End-to-end acceptance

Acceptance tests open the real application with the real binary, the real
engine and the real database and perform the flows. In-process fakes test
algorithmic cores but do not by themselves constitute acceptance.

## R28 — Pure prose documentation

Documentation is clean English prose with no emoji, no decorative markers
and no status symbols in place of words. The style guide is in
`.agents/skills/writing-documentation`.

## R29 — Agent-agnostic skills

General skills live in `.agents/skills` with plain front matter and are
valid for every agent, not only one vendor's tooling.

## R30 — Agents are never co-authors

The maintainer stated that the agent must not put itself in the co-authors,
as a permanent rule. An agent never adds itself, its model, its harness or
any of its tools to a commit trailer. No `Co-Authored-By` trailer naming an
agent or automation account is allowed. Only real human contributors are
credited, with their real name and address. This rule applies to every
commit in the rebuilt repository, including bootstrap and documentation
commits. The decision is in ADR-0001.

## R31 — Pull requests by default for everything

The maintainer stated that work proceeds only through pull requests by
default, and confirmed that the rule covers the initial commits of the
rebuild. Every change, including docs, data and configuration, lands on
`main` through a pull request. No agent commits directly to `main`. Locally
a pull request is represented by a topic branch merged with a merge commit.
The empty root commit that makes a new repository addressable carries no
content. The decision is in ADR-0001.

## R32 — LMLP as a typed in-process bus

The protocol package is kept, and JSON serialisation over WebSocket is
removed. An `InProcessLmlpTransport` passes typed messages between the UI
isolate and the engine isolate through `SendPort` and `ReceivePort`. This is
what allows one engine and one protocol to serve both the terminal client
and the Flutter application without duplicating logic. The decision is in
ADR-0003.

## R33 — The engine package

`packages/server` is renamed to `packages/engine`. The name states that the
component is an embedded engine running on a Dart isolate separate from the
UI, not a server. The decision is in ADR-0002.

## R34 — Local blob storage

MinIO and any object store are replaced by local storage. Raw `.eml` content
is kept either in a compressed SQLite blob table using Zstd or in a local
content-addressed `sha256/` folder. For messages below roughly 100 KB,
SQLite is often faster than the filesystem and gives an atomic backup in a
single database file. The decision is in ADR-0006.

## R35 — Secrets in the operating system keychain

The earlier M5 idea of mTLS or tokens between front-end and engine is
replaced by operating system keychain storage using `flutter_secure_storage`
on mobile and libsecret or the equivalent on desktop. With no network
between client and engine, security protects IMAP and SMTP passwords on the
user's disk. The decision is in ADR-0007.

## R36 — One commit per pull request, and a brief body from an agent

The maintainer stated that the standard for a pull request is always one
commit, and then showed the body of the foundation pull request as the style
they like for an agent: short, concrete and limited to what the change
establishes, what it records and what it does not include. A topic branch
therefore carries a single commit with its documentation and tests together,
and an agent opens the pull request with a brief body in that style. The
body states the purpose of the slice and its scope in a few sentences; it
does not claim human authorship or turn into a long narrative. The human
maintainer may expand the body during review. The rule is recorded in the
pull request template under `.github`, in `CONTRIBUTING.md` and in
`AGENTS.md`.

## R37 — Configuration and credentials are managed in the app through OAuth

The maintainer stated that a `.env` file would not be used for management
and that the app should manage everything through OAuth access and other
secure mechanisms of that kind. Credentials are entered and renewed inside
Litzy, using the OAuth flow of the provider where the provider supports it.
Tokens and passwords are stored in the operating system keychain as decided
in R35, and no `.env` file is part of the repository or of the supported
configuration flow. A provider without OAuth uses its secure credential
entry in the app, still kept in the keychain. Continuous integration may
inject non-secret settings as environment variables, but it never reads a
`.env` file and never stores a credential in a versioned file.

This decision supersedes the `.env` part of R9. It does not authorise any
remote service operated by the project, and it leaves R18 unchanged: no
telemetry, encryption at rest and no token between client and engine.

## R38 — GitHub-native enforcement replaces server-side hooks

The maintainer stated that a pre-receive hook will never be used, because a
public repository on GitHub does not offer that hook, and asked for a
GitHub-based alternative. Enforcement therefore lives entirely on GitHub.
Branch protection on `main` requires a pull request, applies to
administrators, and blocks force pushes and branch deletion. A required
status check named `pr-guard` comes from a GitHub Actions workflow on every
pull request. It verifies that the base is `main`, that the head branch is
named `pr/<number>-<slug>` with the pull request number, that the branch
carries exactly one commit, that its subject follows Conventional Commits,
and that no `Co-Authored-By` trailer names an agent, a model, a harness or an
automation account. A pull request that fails any of these checks cannot be
merged.

No versioned hook and no installed bare-mirror hook remain in the project.
The local bare repository is still an offline mirror, but it has no server-side
policy. This decision supersedes only the hook-based enforcement described in
R31 and ADR-0001; the pull request rule itself is unchanged. The two-parent
merge commit whose subject names the pull request remains the historical
evidence that every change came through a pull request.

## R39 — Mode B transport, authentication and command surface

For the real IMAP client the maintainer chose: "Password from keychain — Read
the password through CredentialVault and use RFC LOGIN. OAuth XOAUTH2 can be
added when provider adapters exist." The front-end reads the password from
the operating system keychain and passes it only through the typed in-process
bus to the engine. No password is written to SQLite, a versioned file, a log
or a `.env` file. The XOAUTH2 deferral is superseded only for the engine
transport by R80 and ADR-0043: an endpoint that declares OAuth bearer may use
XOAUTH2, while RFC LOGIN remains the default and no front-end flow is added.

The maintainer chose: "IMAPS 993, TLS required — Use SecureSocket by default;
a local test fixture can opt into plain sockets." Every connection to a
non-loopback host uses `SecureSocket` on port 993. Plain sockets are accepted
only for a loopback test host and are rejected for any remote address.

The maintainer chose: "Client plus typed Mode B verb — Add IMAP ingestion and
mailbox snapshot behind typed verbs, so purge and audit can use the real
client end to end." The RFC client sits behind `MailboxPort`, and the engine
owns the connection, the fetch, the verified persistence and the stored
mailbox policy. The front-end never speaks IMAP itself.

The maintainer chose: "Defer CLI command — Land the RFC client and typed Mode
B verb now, tested through the real engine isolate with a fake keychain
value. Add the CLI command when a platform SecretStore adapter exists." No
password flag, environment variable or interactive prompt is added to the CLI
in this slice. The decision is recorded in ADR-0015.

## R40 — Pure in-process Dart contract

The maintainer stated: "Taglia il wire protocol LMLP e InboundSmtpListener
(Mode A)" and "Trasforma protocol in un contratto puramente in-process
(interfacce Dart + Stream reattivi tra un background Isolate e la UI/CLI)".
The package named `protocol` remains the shared contract, but it contains
only Dart interfaces, immutable values and reactive streams. There is no
serialisation format, no remote procedure call layer, no WebSocket framing,
no protocol version handshake and no wire vocabulary. The engine is exposed
as an asynchronous `LmlpEngine` interface implemented on a dedicated isolate;
`SendPort` and `ReceivePort` are implementation details of that local hop and
not a protocol a front-end can send over a network. This supersedes the wire
framing language retained in R32 and `docs/lmlp-protocol.md`, while preserving
the typed in-process boundary itself. The decision is in ADR-0016.

## R41 — Public lists first, no inbound listener

The maintainer stated: "Sostituisci Mode A con un ingestor NNTP /
Public-Inbox" and "in pratica elimina tutta la parte infra/server nostra, solo
client". Mode A, the inbound SMTP listener, is permanently removed and cannot
return as a plugin without a new explicit decision. This closes Q6. The first
reading experience comes from NNTP or public-inbox mirrors such as
`nntp.lore.kernel.org` and `lore.kernel.org`, so `git@vger.kernel.org` can be
read without an email account, a domain or credentials once the user has added
that list in the app. No list is shipped as a default, as R60 supersedes the
implicit source in this requirement. IMAP remains an optional Mode B source for
people who want their own mailbox. The decision is in ADR-0018.

## R42 — Raw messages live on the filesystem

The maintainer stated: "Non salvare i blob .eml dentro il file SQLite". SQLite
keeps metadata, triage state, cursors, thread relations and the FTS5 index.
Raw messages are compressed on disk in a content-addressed folder shaped like
`blobs/ab/cd/<sha256>.eml.gz`, reached through the existing `BlobStore` port.
The compressed SQLite blob backend from R34 is superseded and is not the
default for any new profile. This keeps WAL checkpoints, vacuum and the FTS5
cache free of large message bodies. Existing profiles are migrated rather
than losing content. The decision is in ADR-0017.

## R43 — Purge stays opt-in on a local client

The maintainer stated: "Rendi l'EXPUNGE su IMAP opt-in, non il comportamento
predefinito". A local client cannot assume a server backup, so the default
IMAP action moves a message to a dedicated archive folder or marks it as
seen. Physical `EXPUNGE` requires an explicit per-list decision and still
passes the two-phase commit and SHA-256 gate of R15. This reinforces R15 and
does not weaken it.

## R44 — SQLite concurrency between front-ends

The maintainer stated: "Gestisci subito la concorrenza SQLite tra CLI
(litzy) e GUI (litzy-gui)". Every database open sets `journal_mode=WAL` and
`busy_timeout=5000` before schema access. A busy database must produce a
deterministic error rather than an unhandled process failure. A shared
write lock is added only if the two pragmas prove insufficient in an
acceptance test. No daemon or server process is introduced. The decision is
in ADR-0019.

## R45 — Credential-free dogfooding of the Git list

The maintainer stated: "proviamo quindi a leggere i mailing list di git.git
(git@vger.kernel.org), sia cli che gui, devi fare tu i test che non richiedono
credenziali". The next vertical slice reads that public list through the CLI
and the GUI using public data only. Tests use local fixtures and recorded
public messages, never an account, password or OAuth token. Reading is
separated from sending, so the slice does not depend on SMTP or on a platform
keychain adapter. R60 supersedes the implicit Git source: the user adds the
list in the app before reading it. The decision is tracked in the roadmap.

## R46 — Slack-like reading, Zulip-like thread depth

The maintainer defined the interface as "a metà tra Slack e Zulip": a left
sidebar of catalogue channels plus the cross-channel views for own threads,
unread mail and awaiting reply; a centre feed of topics ordered by last
activity with patch badges, unread counts and triage state; and a right pane
where a conversation reads like chat while preserving reply branches. Quote
folding collapses deeper citation levels by default, diffs render in
monospace with clear colour, selection can be quoted into the composer, and
sending uses Ctrl+Enter with a visible To and Cc preview rather than a bare
Enter. The maintainer added "conferme a non finire poi": the interface must
be defined once and then implemented, without repeated confirmation loops.
The decision is in ADR-0020 and its first read-only implementation is recorded
in ADR-0022.

## R47 — Clean local code conventions

The maintainer stated: "se la patch è valida, è valida e basta come principio"
and "1 file -> 1 classe (1 funzionalità, pulito)". A valid, focused patch is
accepted on its merits without ceremony beyond the permanent pull request
rules. One source file defines one public class with one reason to change.
The maintainer also stated: "no stringhe hardcoded di ogni tipo, tutte in
file esterni", "db in file .sql a parte", "no valori, solo chiavi, no cose
come \n \t \0 nel codice, usa cose fatte bene , ste cose mi sanno ti
zozzimma, tutto pulitissimo, tutto in yml". Code refers to keys rather than
literal values; user-visible text lives in Fluent resources, declarative
values in YAML and the schema in separate `.sql` files. Newline, tab and null
characters are never written as raw literals in source when a named
representation is possible. These conventions update the clean-code,
localisation and data-separation skills.

## R48 — Import, export and automatic transfer

The maintainer stated: "aggiungiamo la possibilità di import/export,
autoimport/autoexport". Litzy offers explicit import and export of profile
data and supports declarative automatic transfer rules. The first transfer
slice uses mbox and Maildir for import and mbox for export, because both
formats already exist in the local import path and need no remote service.
Automatic rules are versioned YAML under `data/rulesets` and run when a sync
completes; they write to a declared local directory and never perform a
destructive mailbox action without the existing verification gate. This
closes Q10 and is tracked in S12.

## R49 — Discoverability of the project

The maintainer stated: "definisci la descrizione giusta ed anche i tag giusti
per farmi trovare, voglio indicizzarmi, voglio fare un sacco di like e
utilizzatori". The project needs an accurate public description and a small
set of discoverability tags that describe a local-first mailing list reader
for technical lists. The description and the topics are defined in
`data/metadata/discoverability.yaml` and mirrored in the README. They are
then applied to the GitHub repository description and topics, which closes
Q11 and is tracked in S13. Claims must match implemented behaviour; a
planned feature is never advertised as present. The maintainer restated the
requirement as "con gh aggiungi i topics e la descrizione in inglese, fatta
bene, per ottenere tanti like": the published description and topics are in
English, written with care and applied with the GitHub CLI. Under R60 the
metadata describes lists the user adds, never a shipped default list.

## R50 — The agent tests every binary

The maintainer stated: "anche il client binary va testato da te ; i binary
vanno testati da te". Every binary the agent builds or changes must be
exercised by the agent in a real acceptance run before the slice is called
done. This includes the compiled GUI client and not only in-process engines,
widget trees and unit tests. R27 defines the acceptance standard; this
requirement makes the agent responsible for carrying it out for every binary
it ships. ADR-0023 records the boundary, S14 tracks the GUI binary harness,
and P20 stays in the problem register until the agent has evidence of
closure.

## R51 — SQL lives only in standalone files

The maintainer restated: "sql va in file sql autonomo , non nel codice". All
SQL statements and schema definitions live in standalone `.sql` resources
that the code loads by a named key. No SQL text is embedded in Dart source.
This sharpens R47 without weakening its other conventions, and it applies to
schema, queries, pragmas and reusable fragments alike. On a packaged client the
same `.sql` resources are bundled as assets and injected into the engine as
text, so the loader never guesses a developer workspace path. ADR-0024 records
the loading boundary, S14 tracks the audit and any extraction, and P15 remains
open until the audit has evidence of closure.

## R52 — Control characters use named representations

The maintainer restated: "ho detto che monnezza come \n \t \r e similari non ne
voglio , definisci o usa una function per fare il corrispettivo". Newline, tab,
carriage return, null and similar control characters are never written as raw
escapes in Dart source. The existing `TextTokens` class in `packages/core` is
the named representation: algorithms join, split and compare through its
members. A function validates untrusted text for any control character, so a
caller does not build its own regular expression from raw escapes. This closes
Q8 by giving the literal question in R47 a tested answer, without weakening
any other part of R47. P23 tracks the migration of remaining source and test
fixtures, and the roadmap records the boundary enforcement.

## R53 — Automatic mail access for every provider

The maintainer stated: "assicurati di non fare minchiate nel passaggio critico :
l'accesso ; ricordo che devo poter accedere con tutti i provider mail ; io metto
l'email e l'app configura automaticamente tutto" and "no credenziali in chiaro,
no problemi di ogni tipo , no vulnerabilità eligibili". A user enters only an
email address, and the application derives the mail endpoints automatically for
any RFC-compliant provider. Discovery uses open standards in a fixed order of
trust and never a table of provider exceptions. Transport is TLS by default,
and no remote connection may downgrade to plaintext. Credentials arrive only
through OAuth managed by the application or a secure credential form, and they
live in the operating system keychain as required by R35 and R37. No password
or token is written to a versioned file, a fixture, a log or a plain argument.
The design prevents avoidable vulnerabilities such as server-side request
forgery, redirect abuse, XML entity expansion, oversized responses and
control-character injection. ADR-0025 records the trust model, S15 tracks the
slice and P21 stays in the problem register until access is implemented and
verified.

## R54 — Defined app style and real-app baseline

The maintainer stated: "definsci lo stile stesso dell'app definisci il
necessario per renderla un app vera e propria" and "non saprei, vedi tu il modo
migliore". The application has one declared visual style, expressed as
declarative tokens under `data/ui` and referenced by key, not as literal
colours or sizes in widgets. The style is adaptive on Linux, macOS, Windows,
Android and iOS, accessible and fully localized. The project also defines the
baseline that makes Litzy a real application rather than a collection of
demos: identity, account setup, settings, onboarding and empty states, sync
status, deterministic error and offline behaviour, search and triage, a
secure credential lifecycle, local data lifecycle and no telemetry. ADR-0026
records the choice, S16 tracks the work and P22 stays in the problem register
until the baseline is implemented and verified.

## R55 — Password access first and provider-agnostic OAuth later

When asked how to handle providers that advertise only OAuth 2.0 without
breaking R10, the maintainer chose "Password ora, OAuth tracciato". The first
user-facing access slice therefore supports a password entered through an
obscured form or a non-echoing terminal prompt, with the secret held by the
operating system keychain for every RFC-compliant provider. A generic OAuth
client cannot work without a registered client identifier, and a table of
provider identifiers would reintroduce the exceptions that R10 forbids. OAuth
is deferred rather than abandoned: when it is implemented it must discover its
configuration from the provider and keep no provider table. P24 records the
providers that cannot be connected until that work exists. R53 remains in
force, including the ban on plaintext credentials in arguments, files,
fixtures, logs and environment variables. ADR-0041 supersedes only the deferred
scope of this paragraph: provider-agnostic metadata discovery has landed in S35
without a provider table, a client identifier or a versioned secret. ADR-0042
records that dynamic registration landed in S37 with the same boundaries and a
public-client port. ADR-0043 and R80 land the engine XOAUTH2 transport only, so
the password-first rule, P24 and the need for both front-ends and a real
provider authorization remain unchanged. The engine sends a bearer credential
only when discovery declares OAuth bearer; RFC LOGIN stays the default.
ADR-0044 records that provider-agnostic front-end sessions landed in S39 with
one shared redirect flow for the CLI and the GUI and a keychain-backed token,
but no real provider authorization has been exercised. The password-first rule
and P24 remain unchanged, and an authorized OAuth-only account is still needed
before the flow can be called closed.

## R56 — Continuous integration on every target

The maintainer asked to "aggiungi i ci e i test e2e in ci" and then specified
"per tutte le piattaforme". Every pull request runs a GitHub Actions workflow
that checks formatting, analysis and the full test suite, and then builds and
exercises real client binaries on Linux, macOS, Windows, Android and iOS. The
web remains out of scope under R1. This does not weaken the required
`pr-guard` check of R38: the CI checks add build and acceptance evidence while
the guard keeps ownership of the pull request rules.

Acceptance in CI never reads a `.env` file and never places a credential in an
argument, an environment value, a versioned file, a fixture or a log. A
password used by an acceptance run is generated at run time and removed from
the keychain when the run ends. A runner that cannot build or launch a target
reports that target as unverified instead of claiming coverage. ADR-0027
records the workflow shape and S17 tracks the work.

## R57 — Separators and markers are declarative keys

The maintainer stated: "tutti i separatori e marcatori devono essere chiavi, non
valori , devono finire in yml o similari, non nel codice". A separator or marker
that code uses to join, split, format, delimit or substitute values is stored
as declarative data under `data/` or in another versioned resource of the same
kind. Dart source holds a named key and obtains the value through a typed
loader. This extends R47 and R52 from control characters and user-visible text
to every structural delimiter, including path prefixes, statement separators,
substitution markers and quote wrappers. Ordinary punctuation inside English
text is not a separator or marker. ADR-0028 records the boundary, S18 tracks
the repository audit and P27 stays open until the audit has evidence of
closure.

## R58 — Release workflow for every target

The maintainer stated: "inoltre dobbiamo fornire release.yml per tutte le
versioni possibili" and then chose "All five targets". A `release.yml` GitHub
Actions workflow builds distributable artifacts for Linux, macOS, Windows,
Android and iOS from a version tag. It follows the same target matrix as R56
and publishes artifacts without placing credentials in arguments, environment
values, files or logs. The workflow is additional evidence and does not relax
`pr-guard` or the pull request rules of R31 and R38. ADR-0029 records the
release shape, S19 tracks the work and P28 stays open until a release run has
produced all five artifact sets.

## R59 — Retire the former repository at release

The maintainer asked "poi possiamo eliminare il vecchio litzy?", clarified that
the target is "vecchio repository /litzy", and chose "Elimina alla release".
The old public repository `litzy-foundation/litzy` is deleted only after
`litzy-foundation/new-litzy` has green continuous acceptance, distributable
1.0.0 artifacts for all five targets and documentation that points to the new
repository. No remote repository or local data is removed as a side effect of
ordinary work, and the deletion is a deliberate release closeout action. ADR-
0030 records the transition, S20 tracks it and P29 stays open until the old
repository has been removed.

## R60 — No default mailing list

The maintainer stated: "non settare nessuna mailing list di default, devo metterle
io, si parte da 0 le mette l'utente". When asked where the user adds them, the
maintainer chose "Nell'app" and confirmed that concrete lists may remain "Solo
fixture" in tests. A shipped profile therefore contains zero mailing lists and
zero selected sources. Every list is added, renamed and removed by the user
through the same typed engine used by the CLI and the GUI, and the user's list
definitions are local data rather than versioned defaults. A sync request names
the source explicitly; no front-end resolves an implicit Git list or any other
list. This supersedes only the automatic catalogue and source in R45 and
ADR-0021, and refines R41: the public Git list remains a test fixture and a
list the user can add, never a preconfigured one. ADR-0031 records the design,
S21 tracks the work and P33 stays open until the first run starts empty and
both front-ends can add a list.

## R61 — Copyright and library documentation on every source file

The maintainer stated: "anche il copyright e un fdoc comment". Every new source
file carries the verbatim notice `Copyright (c) 2026 Alessio Attilio and the
litzy contributors` and a library-level doc comment that explains the role of
the file and the requirement it serves. Public declarations keep their own doc
comments, so this requirement adds the file header to the existing convention
in R12 and R47. The clean-code skill records the check, and no source file is
committed without both elements.

## R62 — Reviewable pull requests and green checks

The maintainer stated: "12k modifiche le splitterei in più pr" and, about the
previous pull request, "inoltre l'ultima pr ha job falliti da risolvere continua
con il resto delle cose da fare". A change of this size is divided into several
reviewable pull requests instead of one large submission, and a pull request
whose checks fail is corrected or explicitly superseded before further work is
presented as complete. The maintainer values small, coherent slices over a
single large diff. R31 and R38 continue to govern the flow: every pull request
targets `main`, carries exactly one Conventional Commit, has no agent
co-author, and satisfies `pr-guard`. Because `pr-guard` rejects a base other
than `main`, stacked pull requests are not permitted under the current rule;
each split slice is therefore an independent branch from `main` that includes
the code and tests it needs to pass on its own. When a slice cannot be made
independent without duplicating a large amount of work, the boundary is
recorded in the roadmap and raised with the maintainer instead of silently
breaking the guard. This no-stacking clause is superseded by R63, which the
maintainer chose after the constraint was explained. ADR-0032 records the
splitting model and S22 tracks the work.

## R63 — Stacked pull requests under a revised guard

After the no-stacking constraint of R62 was explained, the maintainer chose
"Guard rivisto, PR impilate": `pr-guard` is revised so that a pull request may
target either `main` or another branch named `pr/<number>-<slug>`, while every
pull request still carries one Conventional Commit, keeps the required naming
for its own number, and rejects any agent co-author. The single-commit rule is
evaluated against the chosen base, so each slice in a stack contributes exactly
one commit. The maintainer approves this change to the enforcement rule; branch
protection keeps requiring the `pr-guard` check and does not need another
change because the check name is unchanged. ADR-0032 records the decision, S22
tracks the split, and R31 and R38 remain in force for every other rule.

## R64 — Folder-triggered transfer with mbox and Maildir

When Q10 was presented again, the maintainer chose "mbox + Maildir, trigger su
cartella". Explicit import reads mbox files or Maildir folders, and explicit
export writes mbox or patch output. Declarative automatic rules live under
`data/rulesets` and react when a watched local folder changes as well as when
a sync completes. A rule writes only to a declared local directory and never
performs a destructive mailbox action without the verification gate of R15.
This refines R48 and supersedes its sync-only trigger while keeping the
format baseline of that requirement. ADR-0033 records the design and S12
tracks the implementation.

## R65 — Release gate for version 1.0.0

The maintainer chose "Solo quando baseline e import/export sono chiusi" as the
scope of version 1.0.0. A version tag and published artifacts for all five
targets happen only after P16 and P22 have closure evidence in the problem
register and the five-target continuous-integration workflow is green. The
OAuth-only provider gap in P24 stays outside 1.0.0 as a known limitation and
does not block the tag. The former repository is deleted only after that
release, under R59. ADR-0034 records the gate and S23 tracks the closeout.

## R66 — Copyright as a Dart doc comment

The maintainer stated: "anche il copyright è con '///'". Every Dart source
file begins with `/// Copyright (c) 2026 Alessio Attilio and the litzy
contributors`. This changes only the comment marker of R12 and R61; the notice
text remains verbatim, and the library-level doc comment after it remains
required. A file that has no library doc comment declares `library;` directly
after the notice so the comment is not dangling, while a part file keeps `part
of` there. A guard test checks the first line of every Dart source file.

## R67 — Strict end-to-end verification jobs

The maintainer stated: "aggiungi anche job rigidi per la verifica end2end ,
almeno per la cli, se la gui non si può verificare su ci , test da workstation".
A dedicated CLI end-to-end job builds the shipped binary and runs compiled
acceptance against a real profile, and it blocks the pull request when any
case fails. Windows, macOS and Linux keep their compiled GUI acceptance. Where
a target cannot be exercised in continuous integration, the agent runs the
acceptance on the workstation and records that evidence in the roadmap and the
problem register instead of claiming hosted coverage.

## R68 — At least thirty granular continuous-integration jobs

The maintainer stated: "splitta anche le ci 20/30 ci almeno" and then
"per coprire tutti i casi d'uso". The `ci` workflow is split into at least
thirty separate jobs, each with a single reviewable purpose: formatting,
per-package analysis, per-package tests, resource guards, strict CLI
end-to-end cases, per-target binary acceptance and release-readiness checks.
Every use case keeps its own failing signal, and the five supported targets
stay covered. ADR-0035 records the design and S24 tracks the work.

## R69 — Version closeout, changelog and GitHub news

The maintainer stated: "prima di ogni versione va compattata la documentazione per far spazio alle nuove cose , le modifiche fatte nella versione vanno nel changelog , che farà anche da news in github , definiscilo con relativo template". Before every version tag the documentation is compacted: completed roadmap slices and closed problems become brief historical entries, superseded decisions point at their replacements, and duplicated facts are removed so new work has room. Every change that ships in that version is written to `CHANGELOG.md` from the structure in `docs/changelog-template.md`. The entry for the tagged version is published as the GitHub release news, so the changelog is the single source of that text rather than generated commit notes. ADR-0036 records the closeout procedure and S25 tracks the work.

## R70 — No wildcard markers in source or data

The maintainer stated: "no \* nel codice ho detto, usa le definizioni fatte" and clarified the scope as "nessuna \{*} nel senso tutti i marcatori". No asterisk is written in Dart source or versioned data as a wildcard, catch-all or substitution marker. Every marker is a named definition in versioned data reached through a typed key, including markers that look like protocol prefixes or test fixtures. Arithmetic multiplication and quantifiers inside a versioned regular expression are not markers and stay unchanged. This refines R57 and R52; ADR-0037 records the decision and a guard rejects a new wildcard marker in source.

## R71 — Every rule lives in requirements and skills

The maintainer stated: "usa tutte le regole che ti ho detto, documenta tutte le regole in skills o documentazione varia". Every directive, preference and correction is applied to the work and recorded in `docs/requirements.md`, summarized in `AGENTS.md`, and reflected in the relevant skill under `.agents/skills` when it changes how work is done. A rule that exists only in a conversation is not in force.

## R72 — Every value is declarative

The maintainer stated: "i valori vanno sempre in file yml fuori dal codice, tutto parsato, nessun valore deve essere hardcodato". Every value that configures, limits, names, formats, marks, addresses or otherwise steers behaviour lives in a versioned YAML file under `data/` and is parsed through a typed loader. No such value is written as a literal in Dart source, test code, a fixture or a workflow. This broadens R47, R51, R52 and R57 from named classes of literals to the general rule that source expresses logic and keys while data expresses values. A missing or malformed value is an explicit startup error, and a guard rejects a new hardcoded value. ADR-0038 records the boundary between declarative values and the structural constants of the Dart language, which Q15 closes: zero, one, `null`, booleans and operator symbols stay in source.

## R73 — List-specific values stay out of statements and live documentation

The maintainer stated: "git.db andrebbe generalizzato" and clarified the scope as "nella docs e nel file .sql (git.sql)". A concrete mailing list is user data, a test fixture or a historical quote. It is never a literal in an SQL statement, nor the subject of a live architectural description. Statements take named values for channel identifiers and other list-dependent data, and live documentation describes the mechanism generically while verbatim maintainer directives and historical ADR context keep the concrete example. This applies R60 and R72 to SQL resources and documentation; ADR-0039 records the decision and P39 tracks the audit.

## R74 — Root-cause job fixes and agent-assisted merge

The maintainer stated: "per tutte le pr procedi a risolvere i job alla radice, poi quando sono pronte tutte procedi con il merge". Every failing hosted job is corrected in the slice that introduced the defect. When a later fix cannot make an earlier stacked pull request green, the affected stack is rebuilt on the corrected base so each pull request carries its own root-cause fix rather than relying on a lucky rerun. Once every pull request is green, the agent performs the bottom-up merge through the GitHub CLI with two-parent merge commits whose subjects name the pull requests, because the maintainer explicitly authorised that action in this session.

This supersedes only the operative step in R31 and R38 that reserved the merge action to the maintainer. The pull-request-only rule, the single commit per branch, the `pr/<number>-<slug>` head name, the required `pr-guard` check and the ban on agent co-authors remain unchanged. The merge commit is attributed to the maintainer account used by the agent, never to an agent, model, harness or tool.

## R75 — Agent-assisted release closeout

The maintainer stated: "e procedi tu con tutto". The agent is explicitly
authorised to finish the first release after the merge stack is green: create
and push the version tag, verify that `release.yml` publishes artifacts for
all five targets, delete `litzy-foundation/litzy` under R59, and record the
closure evidence in the roadmap and the problem register. This supersedes only
the operative step in R59 and R65 that reserved the tag, artifact verification
and repository retirement to the maintainer. The pull-request-only flow, one
Conventional Commit per branch, `pr/<number>-<slug>` heads, the required
`pr-guard` check and the ban on agent co-authors remain in force, including for
the closeout documentation pull request. No credential is passed in arguments,
environment values, files or logs.

## R76 — Milestones for the next version in one compact file

The maintainer stated: "quali sono i milestone per la prossima versione ? definiscili un file md , compattando quindi la docs fatta finora". The plan for the next version lives in `docs/next-version-milestones.md`: a compact summary of the released state, numbered milestones with closure evidence, and references to the documents that own each fact. The `Later work` section of `docs/roadmap.md` points to that file instead of restating its content. Requirements, ADRs, the problem register and the changelog keep their existing homes, so this compact plan does not duplicate or delete the detailed record. S30 tracks the slice.

## R77 — Web remains out of scope

Q1 is closed by the scope already stated in R1: Litzy targets Linux, macOS,
Windows, Android and iOS from one codebase. The web is not a target in 1.1.0 and
no code, continuous-integration job or release artifact is added for it. A
future target needs an explicit maintainer decision that supersedes this entry
and adds a new requirement, ADR, roadmap slice and release artifact. S32 records
the decision.

## R78 — Client-side rulesets work offline

Q3 is closed: every ruleset shipped by Litzy is versioned YAML under `data/`,
parsed through a typed loader and bundled with the client that uses it.
Evaluation is local and needs no account, network request or project-operated
service. A ruleset update arrives with an application release or through an
explicit local import that follows the same verification rules as other
transfer data. ADR-0040 records the boundary and S33 tracks the decision.

## R79 — Mozilla Public License 2.0

Q4 is closed: the project is licensed under the Mozilla Public License,
Version 2.0. The canonical text is in `LICENSE` at the repository root, and the
copyright notice required by R12 and R61 remains verbatim on every source file.
Contributions are accepted under the same license under R71; no other SPDX
identifier applies to the versioned project without a new maintainer decision.
S34 records the decision.

## R80 — Opt-in XOAUTH2 IMAP transport

The maintainer requested an engine-only slice that authenticates an IMAP login
verifier and a Mode B client with XOAUTH2 when a discovered endpoint declares
OAuth bearer, while leaving the front-ends and the real OAuth flow unchanged.
XOAUTH2 must be opt-in from that declaration because R39 keeps RFC LOGIN as the
default transport. No provider table, provider name, client identifier or
versioned secret may be introduced, in line with R10, R53 and R55. S39 adds the
front-end sessions that obtain a bearer token, but this requirement governs only
the IMAP transport.

The engine builds the SASL initial response from the username and the bearer
token with named separator and marker keys from versioned data under `data/`.
It validates control characters with the shared check and fails with a stable
typed error before any socket write. A token, a password and any other secret
never appears in an exception message, a debug value or a log. Every command
verb, field marker, separator value and failure code for this transport lives
in `data/format/separators.yaml` behind keys in `SeparatorKeys`, as required by
R57 and R72.

This requirement supersedes only the transport deferral in R39 and the
XOAUTH2 item left open by ADR-0041. It does not weaken the password-first rule
in R55, does not add an OAuth choice to the CLI or GUI and does not close P24.
ADR-0043 records the decision and S38 tracks the implementation. S39 adds the
provider-agnostic front-end sessions without changing this transport boundary.

## R81 — Pull request numbers come from GitHub

The maintainer stated: "pull request number 93 was used and closed as a superseded XOAUTH2 pull request, so the front-end slice cannot use 93. If GitHub assigns a different number when you open the pull request, rename the local and remote head branch to `pr/<assigned-number>-oauth-frontends` before reporting, and verify `pr-guard`-style invariants: base `pr/92-oauth-registration`, exactly one commit, matching head name, no agent co-author. Do not reuse the closed number and do not modify any other worktree." A closed pull request number is never reused. The number GitHub assigns when the pull request is opened governs the head branch: the agent renames both the local and the remote head to `pr/<assigned-number>-oauth-frontends` before reporting, verifies that the base is `main` after PR #92 merged, that the branch contains exactly one commit relative to that base, that the head name matches its number and that no commit carries an agent co-author. This refines R31, R38, R62 and R63 for this slice without weakening their other rules. Work stays in the assigned worktree; no other worktree is modified.

## R82 — Deterministic branch pre-order and local collapse

The maintainer asked the M5 threading slice to preserve reply branches without
changing the flat `ThreadResponse` API or adding a protocol part. A bounded
recursive subtree read returns depth-first pre-order: a message is followed by
its entire reply subtree before the next sibling, siblings are ordered by date
with a deterministic identifier tie-breaker, and a malformed or cyclic parent
link cannot duplicate or lose a reachable message. The separator and numeric
format used to build the traversal key are named values under
`data/format/separators.yaml` reached through `SeparatorResources`, as required
by R57 and R72; no separator literal belongs in SQL or Dart. The GUI shows a
branch guide from declarative layout tokens and can collapse a reply subtree
locally. Collapsing is a presentation choice and never changes the reading
state or the engine response. The decision is in ADR-0005 and the slice is S36.

## R83 — Branch slice pull request number

The maintainer stated: "PR #86 was just used and closed by another slice. When
your branch is ready, open it as PR #88 (not #86) with base
`pr/82-settle-open-decisions`. Everything else in your original instructions is
unchanged." The branch-aware threading slice therefore uses the head
`pr/88-thread-branches` and targets the stacked base
`pr/82-settle-open-decisions`. This is a course correction for S36 only and does
not change the permanent pull request rules in R31, R36, R62 and R63. The
collision is recorded in P47. R84 supersedes the number in this entry.

## R84 — Final branch slice pull request number

The maintainer stated: "Correcting the number again: PR #88 was just taken by the
ranked-search slice. Open your thread-branching PR as #89 (not #86 and not #88),
with head `pr/89-thread-branches` and base `pr/82-settle-open-decisions`.
Everything else in your original instructions is unchanged." The branch-aware
threading slice therefore uses PR #89 and the head `pr/89-thread-branches`; the
stacked base and every other requirement stay as before. This supersedes only
the number and head in R83, and P47 records both collisions. R85 supersedes the
number in this entry.

## R85 — Definitive branch slice pull request number

The maintainer stated: "Final numbering correction: PR #89 was just taken by the
OAuth metadata slice. Open the thread-branching PR as #90 with head
`pr/90-thread-branches` and base `pr/82-settle-open-decisions`. Do not use #86,
#88 or #89. Everything else is unchanged." The branch-aware threading slice
therefore uses PR #90 and the head `pr/90-thread-branches`; the stacked base and
all other requirements remain unchanged. This supersedes only the number and
head in R83 and R84, and P47 records all three collisions. After the stacked slices merged, the branch is rebased onto `main`; the original base remains part of the recorded directive.
## R86 — Deterministic hosted iOS acceptance

The maintainer stated: "Do not fix this by extending timeouts or relying on
reruns." The hosted iOS acceptance instability is corrected where it originates:
the simulator lifecycle, the readiness check and the missing phase signal. A
hosted acceptance job observes boot completion through the simulator host
service before it launches the application, without starting a host binary inside
the simulator runtime, runs one bounded attempt, and names the phase that failed
when a command stalls. The maintainer also asked to "Remove the
ineffective restart hack if a proper fix makes it unnecessary", so a retry that
shuts down and boots a device without proving the new state is not accepted as a
fix. Extending a step budget, trusting a fixed sleep or treating a green rerun as
evidence does not close the defect. This supersedes the timeout-budget explanation
in S31 and P41 but keeps R74 and R16 in force. S41 records the slice, P43 holds
the new defect, and ADR-0045 records the lifecycle decision.

## R87 — Cached and bounded hosted dependency resolution

The maintainer asked that failing hosted jobs be corrected at their source for
every pull request. The Android application acceptance job failed because
fresh Gradle dependency resolution in many concurrent runners received HTTP 429
responses from Maven Central, and the Flutter retry repeated the same request
after only a short wait. Hosted Android jobs therefore restore and save a Gradle
dependency cache and retry a dependency-backed build with a bounded, increasing
delay. A retry applies only to the build command that resolves dependencies; it
never hides a failing test, assertion, format check or analysis result. Extending
an acceptance timeout or accepting a rerun as closure does not satisfy this
requirement. ADR-0046 records the continuous-integration decision, S42 tracks
the slice, and P44 holds the hosted failure until a green Android check exists.
## R88 — Merging a stack while a tracked acceptance defect is open

The maintainer stated: "procedi con i merge" on 3 December 2026. Pull requests
100 to 103, the plugin governance stack, were merged into `main` bottom-up
although the macOS GUI acceptance check still fails with
`app.oauth-failure=storage_failed` and the iOS application acceptance check
still stops in the device services phase. The instruction waives the green
precondition of R74 for this stack only. It closes neither P49 nor P42 and P43:
those entries stay open in the problem register until a later slice corrects the
cause, and no rerun, longer budget or skipped job counts as evidence. A stacked
branch that is rebased before its merge keeps the tree of the reviewed commit,
and every pull request keeps exactly one commit.

## R89 — An unlocked keychain for the hosted macOS session

The maintainer stated: "procedi" on 3 December 2026, after the plugin governance
stack merged with P49 still open. The macOS GUI acceptance job ran the compiled
client in a session that never unlocked a keychain, while the Linux GUI job
starts a keyring daemon and a D-Bus session before the same test, and the write
of the OAuth token failed with the non-secret `storage_failed` status while
every earlier stage passed. A hosted macOS acceptance job therefore prepares a
keychain inside its own session: an ephemeral keychain with an empty password,
no lock timeout, unlocked, set as the default keychain and as the only user
search list, printed through `security show-keychain-info`. The empty password
keeps every credential out of arguments, environment values, files and logs, as
R56 requires, and the client keeps storing secrets in the operating system
keychain under R35 and R37. The job still runs the compiled binary once, so R74
and R86 stay in force and no rerun, longer budget or skipped job counts as
evidence. A local guard test in `packages/core` checks the preparation, its
order before acceptance and the absence of a password variable. ADR-0049 records
the decision, S48 tracks the slice, and P49 stays open until a hosted run reports
the stored stage.

## R90 — Screenshot-based iOS simulator readiness

The maintainer stated: "continua, vedo due job falliti inoltre, risolvili alla
radice e apri un pr per cil" on 3 December 2026, after the macOS keychain slice
was opened and the iOS acceptance job still stopped in the device services phase.
The readiness gate from ADR-0045 used `simctl bootstatus`, which stalls on the
hosted runner without returning a line, so the failure could not be attributed
to a named cause. The launch gate now observes a screenshot through `simctl io
<device> screenshot -`, which returns once the simulator framebuffer is available
and fails quickly on a half-booted device, and the job warms CoreSimulator with
`simctl list runtimes` and `simctl list devices available -j` before it resolves
the device identifier. The probe, its arguments and the device identifier
position come from `data/ci/ios_acceptance.yaml`, the runner still kills the
probe on its deadline, and no rerun, longer budget, fixed sleep or skipped job
counts as evidence under R74 and R86. ADR-0050 records the decision, S49 tracks
the slice, and P43 stays open until a hosted run reaches the integration test
phase.

## Open questions

| # | Question | Status |
| :-- | :--- | :--- |
| Q1 | Should the Flutter GUI also target the web? The maintainer's phrase was desktop and mobile of every kind, which excludes the web. | Closed by R77: the web remains outside the five supported targets |
| Q2 | iOS builds need macOS tooling. Should CI use a macOS runner or should builds stay manual? | Closed by R56: CI uses a macOS runner for macOS and iOS, a Windows runner for Windows, and an Ubuntu runner for Linux and Android |
| Q3 | Should client-side rulesets be available offline? | Closed by R78 and ADR-0040: bundled rulesets are evaluated locally without a network request |
| Q4 | Which SPDX license applies to the contributors named in the copyright notice? | Closed by R79: Mozilla Public License 2.0 with the canonical text in `LICENSE` |
| Q5 | Should the GUI and CLI share the engine in-process or over local IPC? | Closed by R32 and refined by R40: one local Dart isolate, no wire protocol |
| Q6 | Can the former inbound SMTP listener return as a plugin? | Closed by R41: permanently removed until a new maintainer decision |
| Q7 | Should cloud archiving ever be enabled, and who would operate it? | Parked by R20 |
| Q8 | Which literals must be moved out of source besides user-visible text, especially protocol delimiters and control characters? | Closed by R52 and broadened by R57: named representations replace raw control escapes, and declarative keys replace separators and markers, with P23 and P27 tracking the migrations |
| Q9 | Should the Flutter GUI package be created now, or should the first credential-free slice prove the CLI against real Git list data? | Closed by the maintainer's explicit request for both: CLI first in S10, GUI next in S11, as recorded in R45 |
| Q10 | Which formats and triggers do import, export, autoimport and autoexport use in the first slice? | Closed by R48 for the formats and refined by R64: mbox and Maildir import, mbox or patch export, and YAML rules triggered by a watched folder as well as by a completed sync |
| Q11 | Where are the public description and discoverability tags published? | Closed by R49: versioned YAML, README and GitHub repository metadata in S13 |
| Q12 | Is WAL with a five second busy timeout enough, or is a shared write lock needed from the first two-front-end test? | Closed by S9: two real processes write to one profile with WAL and a five second busy timeout, so no shared lock is added |
| Q13 | Should the thread builder and quote or diff analyzer be restored from the preserved backup or reimplemented against the current engine contract? | Closed: restore and adapt the preserved algorithms in S11, because their tests cover hostile reference chains and real patch bodies |
| Q14 | What happens to the former `litzy-foundation/litzy` repository after the rebuild? | Closed by R59: delete it at release, after `new-litzy` has green CI and published 1.0.0 artifacts |
| Q15 | Does R72 also cover language-level constants such as zero, one, null and boolean literals, or only values that configure behaviour? | Closed by the maintainer: behavioural values only; language-level constants stay in source |

Decisions recorded in this cycle close the questions about front-end order,
transfer formats, publication place, algorithm provenance, SQLite contention
and control-character literals. R57 broadens the literal convention to all
separators and markers, and P23 and P27 track the remaining migrations. R64
adds folder observation to the transfer triggers chosen in R48. R59 closes
the future of the old repository, and R65 keeps both the release and the
deletion tied to a successful and complete application. R72 broadens the
convention to every behavioural value, with P38 tracking the audit of source
files after the 1.0.0 tag. Q15 closes the boundary at language-level constants.
R77, R78 and R79 close the remaining questions about the web target, offline
rulesets and the SPDX license.
