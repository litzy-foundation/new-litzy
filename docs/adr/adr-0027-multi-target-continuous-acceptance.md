# ADR-0027: Multi-target continuous acceptance

## Status

Accepted on 2026-11-28. This decision implements R56 and refines R27, R50 and
ADR-0023.

## Context

R1 requires one client for Linux, macOS, Windows, Android and iOS. R50 requires
the agent to launch every binary it builds, and ADR-0023 records that a widget
test is not enough. The local machine can build and launch only the Linux
desktop binaries, so a green local suite cannot prove that the other four
targets still build or that their packaged clients start. The maintainer asked
for continuous integration and end-to-end tests, then specified that the
coverage must include every platform.

A pull request must also keep the enforcement model of R38. The required
`pr-guard` check owns the branch name, base, single commit, commit subject and
co-author rules. Build and acceptance checks belong beside it, not inside it,
so a builder failure cannot be confused with a pull request flow failure.

## Decision

A GitHub Actions workflow named `ci` runs on every pull request. A verification
job checks formatting, analysis and the full Melos test suite with the pinned
mise toolchain. Five platform jobs build and exercise the client on the targets
named in R1. Linux uses an Ubuntu runner with a session keyring and a virtual
display. macOS uses a macOS runner for the desktop binary and the iOS
simulator. Windows uses a Windows runner for the desktop binary. Android uses
an Ubuntu runner with an emulator image.

The desktop jobs launch the compiled CLI and GUI executables through the same
acceptance markers used locally. The mobile jobs install the built application
on an emulator or simulator and drive the real client with a Flutter
integration test. The harness locates binaries through injected paths and
keeps profile state in temporary directories. A password used by an access
test is generated inside the run, passed only through a pipe, and removed from
the keychain on failure or at the end of the run. No secret is read from a
versioned file, an argument, an environment value or a `.env` file.

The `pr-guard` check remains separate and required. New checks are additional
evidence and never replace or relax the flow rules.

## Consequences

Every pull request now has to keep the generated platform shells buildable,
which makes a broken macOS, Windows, Android or iOS runner visible before
merge. Generated platform files need the copyright notice of R12, and any
build that rewrites them needs the notice restored before commit. The
keychain-specific CLI access flow stays on Linux in this slice because the
native adapters for the other desktop targets are not part of the CI change;
the macOS and Windows jobs exercise the compiled CLI against a real profile
without a credential. Mobile keychain behaviour is exercised only where the
platform runner can launch the application. A target that cannot be built or
launched in a run is reported as unverified and tracked in the problem
register rather than silently omitted. The Melos test scripts run one test
isolate at a time. Dart native assets are extracted into a temporary folder
shared by sibling isolates, so parallel tests could remove `libzstd.so` while
another isolate was loading it. The Android job enables KVM on the runner
before starting the emulator because software emulation could not boot within
the job timeout. A packaged client cannot rely on the checkout to find SQL or
format resources, so the front-end loads them from its asset bundle and injects
the texts into both isolates before opening a profile. The separator resource
is installed before any asset key is derived from it. Temporary profile
directories are removed only after the launched process has exited, with a
short retry for the file locks that Windows can hold briefly. On the
maintainer's machine the same binaries can be tried before CI with
`mise exec -- flutter pub run melos run build:gui-linux` followed by
`mise exec -- flutter pub run melos run test:binary:gui`; the latter launches the
compiled executable against a temporary real profile and reads its acceptance
markers.
