# ADR-0029: Multi-target release workflow

## Status

Accepted on 2026-11-28. This decision implements R58 and refines R56.

## Context

The maintainer stated: "inoltre dobbiamo fornire release.yml per tutte le
versioni possibili" and then chose "All five targets". Continuous integration
already proves that the client builds and runs on Linux, macOS, Windows,
Android and iOS, but a pull request workflow does not turn those builds into a
release. A release needs artifacts that a user can download for each supported
target, and it must not introduce a new place where credentials or signing
material are stored in the repository.

## Decision

A GitHub Actions workflow named `release` runs when a version tag is pushed.
It builds a distributable artifact for Linux, macOS, Windows, Android and iOS,
using the toolchain and target matrix of the `ci` workflow. Desktop jobs upload
their packaged binaries and mobile jobs upload their installable artifacts to
the same release. The workflow uses repository-provided secrets only through
the existing secure mechanism and never writes a credential to an argument, an
environment value, a file or a log. It does not change `pr-guard`, which keeps
ownership of the pull request rules of R38.

## Consequences

Every supported target has a repeatable release path driven by a tag, so a
release no longer depends on a maintainer building each platform by hand.
Signing and notarisation remain platform concerns and are configured outside
versioned source until the project owns the required identities. S19 tracks the
workflow, and P28 stays in the problem register until a release run has
produced all five artifact sets. Targets that a hosted runner cannot sign or
package report the limitation explicitly instead of publishing an unusable
artifact.
