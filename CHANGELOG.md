# Changelog

This file is the record of changes that ship in each named version and the
source of the GitHub release news, as required by R69. Each entry follows
`docs/changelog-template.md`. Work that has not been released is not listed.

## Unreleased

Work after 1.0.0 is recorded here before it is assigned to a version.

- Plugin governance is reachable through the typed engine contract and the
  `plugins` command, which lists the declarations and permitted capabilities of
  an installation without opening a profile.

## Version 1.0.0 — 2026-11-29

Litzy is a local-first mailing list reader for Linux, macOS, Windows, Android
and iOS. A profile starts empty: the user adds every list inside the app, reads
public lists without an account, and connects a private mailbox with a password
held only in the operating system keychain. The graphical and terminal clients
are thin front-ends over one embedded engine, and reading, triage, transfer and
verification all happen on the device.

### Added

- An embedded engine in a Dart isolate with SQLite, FTS5 threading and
  compressed content-addressed message files.
- NNTP and public-inbox reading from a local YAML catalogue, Maildir and mbox
  import, and IMAP reading with a safe mailbox policy and opt-in purge.
- Chat-like reading with channels, a topic feed and a branch-aware thread pane
  with quote folding and diff rendering.
- An adaptive desktop and mobile interface with account setup, settings, sync
  status, empty states and the Quiet Workshop style.
- A terminal client for sync, read, search, triage, reply, audit and explicit
  import and export.
- Declarative folder and sync transfer rules behind a two-phase verification
  gate.
- Continuous integration and release artifacts for all five targets.

### Changed

- Protocol messages are Dart interfaces and immutable values over typed
  in-process streams; there is no wire protocol and no remote engine.
- Raw messages live in a local blob folder while SQLite holds metadata, full
  text search and incremental sync cursors.
- A fresh profile starts with no mailing lists and the user supplies every
  list in the app.

### Fixed

- No defect in a previously published version is covered by this release,
  because this is the first version of the rebuilt repository.

### Removed

- The inbound SMTP listener, the server-side pre-receive hook and the
  compressed SQLite blob backend from the active storage path.

### Security

- Credentials enter through an obscured form or OAuth and are stored in the
  operating system keychain; no secret is versioned or passed as an argument.
- IMAP uses TLS by default, and physical expunging requires a per-list decision,
  a two-phase commit and SHA-256 verification.
- The client sends no telemetry and operates no service for the project.

### Known limitations

- OAuth-only providers cannot be connected with a password; password-based
  providers work through the secure form and the keychain.
- The web client and the parked paid cloud option are out of scope.
- The iOS release application is unsigned and is distributed for sideloading.

### Verification

- The continuous integration workflow runs format, analysis and unit tests
  beside compiled binary acceptance on Linux, macOS, Windows, Android and iOS.
- The agent launched the compiled CLI and GUI against real SQLite profiles;
  the GUI acceptance reports a loaded channel and the empty settings baseline.
