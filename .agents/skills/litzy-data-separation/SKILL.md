---
name: litzy-data-separation
description: REQUIRED when adding data or deciding where a kind of data belongs. Implements ADR-0004 and R2.
---

# Litzy data separation

Classify a piece of data before creating a file. Declarative data such as
rules, policies, the test catalogue and fixtures is versioned YAML under
`data/`. The shipped catalogue contains no mailing lists, as required by R60.
Runtime data such as messages, threads, triage state, cursors, search indexes
and user-added list definitions lives in the local SQLite database. Sensitive data such as
OAuth tokens and IMAP or SMTP passwords is acquired inside the app through
OAuth or a secure credential form and lives in the operating system keychain,
as required by R37. No `.env` file is used for management and no secret is
versioned.

Files under `data/` are pure data with no logic, no imports and no secrets.
A missing required field is an explicit startup error. The catalogue lives
under `data/catalog`, rulesets under `data/rulesets`, style tokens under
`data/ui`, discovery limits under `data/access`, structural separators and
markers under `data/format` and fixtures under `data/fixtures` with descriptive
names. A local ignored directory under
`data/local` may hold development-only data that never enters the
repository. Tests load fixtures through a helper rather than inline strings.
An autoconfiguration policy holds limits and ports, never provider names or
secrets, as required by ADR-0025. A structural delimiter is never a literal in
Dart source; it is a key in `data/format` read through a typed loader, as
required by R57 and ADR-0028. R72 broadens this to every value that configures,
limits, names, formats, marks, addresses or steers behaviour: declare it in
versioned YAML and parse it through a typed loader, as recorded in ADR-0038.
A tool outside the app uses the same resource and locates the workspace root in
the same way. Source expresses logic and keys; data expresses values. Q15 closes
the boundary at language-level constants, and P38 recorded the audit of source
files already written after the 1.0.0 tag until the follow-up slice closed it.
R73 keeps a concrete mailing list
out of SQL statements and live documentation: it belongs in user data, a test
fixture or a historical quote, as recorded in ADR-0039 and tracked in P39.
