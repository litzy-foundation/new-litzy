# ADR-0048: Plugin governance through the typed engine contract

## Status

Accepted on 2026-12-03. This decision implements M5 of
`docs/next-version-milestones.md` for the terminal client and does not close
the milestone, because the graphical governance surface stays open. It serves
R19 and R22 and keeps R48 and ADR-0033 unchanged. P50 records the problem and
its evidence.

## Context

Version 1.0.0 shipped a declarative plugin surface in the engine: a validated
catalogue under `data/plugins`, a typed loader that rejects missing fields,
unknown capabilities and forbidden write capabilities, and a read-only registry
that answers capability queries. The surface was reachable only from engine
internals. A front-end could not list the declarations of an installation, so
the "one governance surface" of R19 and R22 existed in the code and not in the
product. M5 lists a documented plugin contract as closure evidence.

The engine already receives its declarative resources in two ways. A developer
checkout searches the workspace through the parent prefixes named in the
separator resource, and a packaged client installs the same texts before the
first request, as ADR-0024 and ADR-0033 do for SQL and the transfer catalogue.
The plugin resources had none of that: two Dart constants named
`data/plugins/schema.yaml` and `data/plugins/catalogue.yaml` directly, which
also contradicted R72.

## Decision

Plugin governance travels through the typed engine contract. A
`PluginGovernanceRequest` crosses the in-process bus and the engine answers with
a `PluginGovernanceResponse` that carries every validated declaration in
catalogue order together with the capabilities this installation permits.

The engine builds that answer from `PluginSchema` and `PluginCatalogue` read
through a new `PluginResources` locator. The locator accepts an installed
schema and catalogue for a packaged client and otherwise searches the workspace
through the declarative parent prefixes. The file names, the `data` directory
and the plugin directory are keys in `data/format/separators.yaml`, so the two
former Dart constants are gone.

The permitted capabilities are derived from the schema and not from the
catalogue: every declared capability except the ones the schema forbids. A
declaration that requests a forbidden write is rejected by the loader before the
registry exists, and the registry refuses a forbidden capability even when a
future schema granted it. Nothing executable, secret or writable crosses the
bus, and the verb reads metadata only, so it needs no open profile and it cannot
bypass the verification gate of R15 and R48.

The terminal client exposes the verb as `plugins`. The command takes no
argument, needs no profile, prints the declarations and the permitted
capabilities as JSON, and therefore works on a fresh installation. The
governance vocabulary, the command name and the file names stay in versioned
data, and the declarative audit guard now covers the command name.

## Consequences

A user or a script can inspect the governed surface of an installation without
reading Dart source, and a future graphical screen has one typed verb to call.

The graphical client has no plugin screen in this slice, so M5 is implemented
rather than closed. When that screen lands, the packaged client must pass the
two texts to the engine isolate the way it already passes the separator, SQL and
transfer resources; `PluginResources.install` is that boundary.

Plugin execution and the local summariser of R21 stay out of scope under S7.
This decision adds no execution path, so the read-only guarantee of ADR-0011 is
unchanged and no new sandbox is required.
