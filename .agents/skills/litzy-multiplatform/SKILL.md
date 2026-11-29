---
name: litzy-multiplatform
description: REQUIRED for user interface or packaging work across the five Litzy targets. Implements R1 and the decisions in multiplatform.md.
---

# Litzy multiplatform

Every client feature is designed for Linux, macOS, Windows, Android and iOS
from one codebase. The interface is adaptive: master-detail on desktop and
a navigation stack on mobile. No platform is secondary, and a reduced
feature set is acceptable only when the operating system forbids the
operation. The web is out of scope until the maintainer decides otherwise.

The Quiet Workshop style is defined by tokens in `data/ui/theme.yaml`. Widgets
use token keys, Fluent text keys and a single adaptive layout resolver; they
never carry literal colours, sizes or durations. Semantics, focus order, text
scaling, contrast and reduced motion belong in each screen from the start.
A real client also needs identity, account setup, settings, onboarding, empty
states, sync status and offline behaviour, as recorded in ADR-0026. A new
profile starts with zero mailing lists, and both the CLI and the GUI let the
user add and remove them through the engine, as required by R60 and ADR-0031.

Platform-specific code belongs in packaging and in small native ports such
as keychain access. Business rules stay in the engine and are reached
through the typed protocol. Continuous integration builds and exercises the
client on all five targets as required by R56 and ADR-0027: Ubuntu for Linux
and Android, macOS for macOS and iOS, and Windows for Windows. Before a
release, acceptance tests run the real engine and the packaged client on each
target that a runner can launch. When a binary is built for a target, the
acceptance job launches that binary against a temporary real profile. Targets
the agent cannot exercise on the local machine are recorded as unverified
rather than covered, as required by R50, and CI evidence closes that gap when
the checks run green. Package every resource a client needs, including SQL and
format tokens, as an asset and inject it into the engine isolate, because a
mobile bundle has no developer checkout to search. A `release.yml` workflow
builds distributable artifacts for all five targets from a version tag, as
required by R58 and ADR-0029.
