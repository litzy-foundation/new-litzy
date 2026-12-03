# Plugin governance contract

Litzy keeps sources, filters and local agents on one governed surface, as R19
and R22 require. This document states what a declaration may contain, what the
engine enforces, and how both a person and a front-end reach the surface. The
architecture behind it is ADR-0048, and the vocabulary itself is versioned data.

## Declarations live in versioned data

Every declaration is an entry in `data/plugins/catalogue.yaml`. The accepted
field names, kinds, trust modes, capabilities and error codes live in
`data/plugins/schema.yaml`, and the engine reads both files through the
separator resource rather than from a Dart constant. A packaged client installs
the same texts before its first request, so the vocabulary cannot drift between
a checkout and a shipped application: it loads both files from its asset bundle
during startup and hands them to the engine isolate through
`EngineClient.start`, as S44 records. A checkout falls back to the workspace
only when no text was installed.

A declaration carries five values: an identifier that must be unique in the
catalogue, a kind, a list of capabilities, a trust mode and a reference to the
declarative rules that govern it. The kind is `source`, `filter` or `agent`. The
trust mode is `local-only` or `reviewed`. The rule reference names a versioned
ruleset such as `rulesets/transfer.yaml`.

## Capabilities are read-only

The schema grants three capabilities: `read-local-source`, `filter-threads` and
`summarize-locally`. Four write capabilities are forbidden:
`write-messages`, `write-blobs`, `write-exports` and `write-sqlite`.

A declaration that requests a forbidden capability is rejected while the
catalogue is parsed, before any registry exists. The read-only registry refuses a
forbidden capability as well, so a later schema change cannot quietly widen the
surface. A duplicate identifier, an unknown kind, an unknown trust mode, an
unknown capability, an empty value and an unsupported version are each a typed
`PluginException` with a stable code from the schema.

The consequence is that a plugin can read a local source, filter threads and
summarise locally, and it cannot write a message, a blob, an export or the
database. Import, export and transfer stay behind the verified services of R48
and ADR-0033, and no plugin can bypass the verification gate of R15.

## The engine answers one typed verb

The protocol carries a `PluginGovernanceRequest` and a
`PluginGovernanceResponse`. The response holds every validated declaration in
catalogue order and the capabilities the installation permits, which is the
schema vocabulary minus the forbidden writes. The values are immutable, the
lists are unmodifiable, and nothing executable or secret crosses the in-process
bus.

The verb reads metadata only. It needs no open profile, it changes no file, and
it writes no row, so a front-end may call it before the user adds a list or
connects an account.

## The terminal client lists the surface

`litzy plugins` prints one JSON object with `permittedCapabilities` and
`declarations`. Each declaration reports its identifier, kind, trust mode, rule
reference and capabilities. The command takes no argument and needs no
`--database` option.

## The graphical client shows the surface

The client reaches the same typed verb through a `PluginGovernanceSource` port.
The read-only screen behind the `plugins` action lists every declaration with
its kind, trust mode, rule reference and capabilities, and it lists the
capabilities this installation permits. It offers no action, because governance
is metadata: a front-end cannot grant or widen a capability, and every visible
sentence comes from the Fluent catalogue. The compiled client reports the same
surface during binary acceptance, as S45 records.

## What is not covered

Plugin execution and the local summariser of R21 remain outside this contract.
Adding either is a new slice, and neither may widen the capabilities listed here
without a decision recorded in the requirements and an ADR.
