# ADR-0035: Granular continuous verification with a strict CLI gate

## Status

Accepted on 2026-11-29. This decision implements R66, R67 and R68 and refines
R56 without weakening its five-target coverage.

## Context

The continuous-integration workflow bundled formatting, analysis, tests and
binary acceptance into a few long jobs. A single failure in a combined job did
not say which use case broke, and a hosted GUI run cannot always be reproduced
on every target. The maintainer asked for a dedicated rigid end-to-end job at
least for the CLI, for workstation evidence when a GUI cannot be verified in
continuous integration, and for at least thirty split jobs covering all use
cases. The maintainer also changed the Dart copyright marker to a doc comment.

## Decision

The `ci` workflow has separate jobs for formatting, per-package analysis,
per-package tests, resource guards, strict CLI end-to-end cases, compiled
desktop GUI acceptance, Android and iOS acceptance, and release readiness.
Each job runs one command or one tightly related group and fails independently.
A dedicated CLI end-to-end job launches the compiled binary against a real
profile with no credential and rejects the pull request if any case fails.
A workstation run closes a GUI case that hosted CI cannot exercise, and the
evidence is written in the roadmap and the problem register. Every Dart source
file starts with the copyright notice as a `///` doc comment, enforced by a
guard test. The Linux security test runs inside a DBus session with a
gnome-keyring daemon because the libsecret adapter needs a live secret service
and the native library installed on the runner.

## Consequences

A maintainer can identify the failing use case from the check name alone, and
the required `pr-guard` check is unchanged because branch protection names only
that check. More jobs consume more runner time, so each job uses the same mise
toolchain setup and avoids rebuilding artifacts that another job does not need.
The copyright change is mechanical but touches every Dart file, so it lands as
one isolated slice rather than inside a feature. Absence of a hosted GUI run is
never reported as a pass; it is recorded as workstation evidence with the
command and result.
