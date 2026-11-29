---
name: litzy-clean-code
description: REQUIRED when writing or reviewing any Litzy Dart source file. Enforces doc comments only, no banner comments, no stubs or dead code, and root-cause quality.
---

# Litzy clean code

The file is the structure. Comments decorate declarations, never the page.
Section banners, aligned rules of punctuation, ASCII art and all-caps
headers are forbidden in every case. A section expressed by a comment is a
request for two files.

The only comments allowed are doc comments on public declarations, a
library-level doc comment explaining the role of the file and the driving
requirement, and rare inline comments that explain a why which code cannot
express. R61 adds that every new source file carries the verbatim copyright
notice and the library-level doc comment before any import. Comments are English complete sentences. Every public symbol has a
doc comment a newcomer understands.

Committed code contains no stub, no `UnimplementedError`, no `TODO`, no
commented-out code and no unused import. A feature that is not ready ships
nothing and is tracked in the roadmap or the problem register. Prefer final
classes, const constructors and immutable values. Order a file by cohesion,
keep one concept per file and avoid dumping grounds.

One source file defines one public class with one reason to change. Code refers
to keys rather than literal values. R72 requires every behavioural value to be
declarative: it lives in versioned YAML under `data/` and is parsed through a
typed loader, as recorded in ADR-0038. All SQL lives in standalone `.sql`
resources loaded by key, and user-visible text lives in Fluent resources. A new
tool must not introduce Dart constants for option names, paths, limits or
prefixes; language-level constants such as zero, one, `null` and booleans are
outside this rule, as Q15 closes. R73 adds that SQL takes named values for a
channel identifier and other list-dependent data, never a concrete list, as
recorded in ADR-0039.
Newline, tab, carriage return, null and similar control characters are never
written as raw escapes. Use `TextTokens` from `packages/core` for named
characters and named protocol line endings, and its validation function when
untrusted text must be checked. A guard rejects a raw escape that returns.
Structural separators and markers for joining, splitting, formatting, delimiting
or substituting values also live in YAML under `data/`, as required by R57 and
ADR-0028. Code uses a named key and a typed loader, never a bare delimiter
literal. A guard rejects a new structural literal in Dart source. R70 and
ADR-0037 forbid an asterisk as a wildcard, catch-all or substitution marker in
Dart source. Every marker, including a test fixture prefix, comes from a named
key in versioned data. Arithmetic multiplication and a quantifier inside a
regular expression stored in YAML are not markers.
A valid focused patch is accepted on its merits without ceremony beyond the
permanent pull request rules.

Before committing, format the source, run analysis at zero issues, check the
diff for forbidden markers and verify that failure paths are tested.
