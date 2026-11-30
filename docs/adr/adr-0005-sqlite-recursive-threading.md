# ADR-0005: Threading with SQLite recursive queries and FTS5

## Status

Accepted on 2026-11-28. This decision implements R25 and supersedes the
earlier materialized-path design.

## Context

The earlier requirement stored threads through a fixed-width lexicographic
path and explicitly avoided recursion. It was designed for a PostgreSQL
`ltree` column and was carried over when the project moved to SQLite. The
maintainer chose a pure SQLite replacement, noting that SQLite manages deep
thread trees in milliseconds without an external dependency, and asked for
`WITH RECURSIVE` plus FTS5.

The M5 branch-aware reading slice exposed an ordering defect. Ordering rows by
depth and date interleaves siblings: every shallow reply appeared before any
deeper reply, so a branch was split across the pane. The GUI also needed a
local way to hide a reply subtree without changing the flat thread contract or
the reading state.

## Decision

Thread storage uses SQLite through Drift. Parent and root identifiers stay
in the message rows, and subtree reads and pre-order traversal are expressed
with recursive common table expressions. Full-text search is provided by
FTS5 in the same database. The fixed-width path is no longer the storage
mechanism; its earlier requirement is preserved in `requirements.md` as
history and is explicitly superseded here.

A subtree read builds a transient traversal key in the recursive expression.
Each segment contains a zero-padded epoch, the hexadecimal form of the message
identifier and a trailing separator, so a parent key is a prefix of every
descendant key and siblings keep date order with an identifier tie-breaker.
A second key holds the visited identifiers and prevents a cycle from emitting
the same message twice. The separator and numeric format are values of
`data/format/separators.yaml`, bound as query parameters through
`SeparatorResources`; neither appears as a literal in SQL or Dart. The maximum
depth stays a caller-supplied bound. `ThreadResponse` and `MessageData` remain
flat, and the GUI computes collapse locally from the same parent links.

## Consequences

One database file now holds messages, threads and search indexes, which
makes backup atomic and removes a whole class of migration between two
stores. Recursive queries are easier to read and change than path
arithmetic, and the analyzer remains clean. Sibling branches are contiguous
in the pane, equal dates have a stable order, and a cyclic parent chain stops
at the first repeated message. The cost is that query plans must be checked
on deep threads with tests, recursion depth has to be bounded explicitly so a
malformed message chain cannot exhaust resources, and the traversal key adds
text work to a recursive step. The GUI keeps collapse state inside the widget,
so it cannot change persisted data or a front-end response.
