---
name: litzy-workflow
description: REQUIRED for any work in the Litzy monorepo. Covers toolchain, TDD, targeted tests, Conventional Commits, PR-only flow and the ban on agent co-authors.
---

# Litzy workflow

Read `docs/requirements.md` and `AGENTS.md` at the start of a session. If a
task changes architecture or adds a directive, write the documentation
first, then the code. Establish the baseline with `dart run melos run
analyze` and `dart run melos run test` before touching a package.

Use mise for toolchains and invoke melos through `dart run`. Work on a topic
branch and reach `main` only through a pull request, as required by R31.
Push the branch as `pr/<number>-<slug>`. The maintainer normally merges with a
merge commit; when the maintainer explicitly asks the agent to merge, the agent
merges the green stack bottom-up with two-parent commits named after the pull
requests, as recorded in R74. Never commit directly on `main`, never force push
and never add an agent co-author trailer, as required by R30.

Algorithm, ingestion and purge work follows red, green, refactor. Run the
targeted test command while iterating and the full suite before the pull
request is merged. Analysis at zero issues, clean formatting and green
tests are merge conditions, not goals. Commit messages follow Conventional
Commits and changes are atomic. Package names have no prefix and
`pubspec.lock` is committed.

The agent also runs acceptance against every binary it builds or changes,
including the compiled GUI client, as required by R50 and ADR-0023. Widget and
engine-backed tests do not close a binary slice. Every pull request also runs
the `ci` workflow of R56, which adds build and acceptance jobs for Linux,
macOS, Windows, Android and iOS beside the required `pr-guard` check. A target
that cannot be exercised locally is recorded as unverified in the roadmap and
the problem register until CI provides evidence. A `release.yml` workflow
builds artifacts for all five targets from a version tag, as required by R58
and ADR-0029, and leaves the required pull request check unchanged. The former
public repository is deleted only at release after all five targets are green
and artifacts exist, as required by R59 and ADR-0030. Under R65 and ADR-0034,
version 1.0.0 is tagged only after import, export and automatic transfer and
the real-app baseline have closure evidence; OAuth-only providers remain a
known limitation outside that release. Under R74 a failing hosted job is fixed
in the slice that introduced the defect; when a later fix would leave an earlier
stacked check red, the affected pull requests are rebuilt on the corrected base
instead of relying on a rerun.

A new profile starts with zero mailing lists. Acceptance seeds a list through
the engine verb before syncing, and concrete lists stay in test fixtures, as
required by R60 and ADR-0031.

Split a change that is too large to review into coherent slices, as required
by R62, R63 and ADR-0032. The maintainer chose stacked pull requests, so a
slice may target `main` or the previous `pr/<number>-<slug>` branch; `pr-guard`
accepts that base while still requiring one Conventional Commit, the matching
head name and no agent co-author. Merge a stack from the bottom upward. Put
every hosted-check fix in the slice that owns the workflow, and correct or
supersede a pull request with failing jobs before presenting further work as
complete. Before a version tag, follow the closeout in
`docs/version-closeout.md`: compact the documentation, move the changes of the
version into `CHANGELOG.md` with `docs/changelog-template.md`, and publish the
extracted entry as GitHub news, as required by R69 and ADR-0036.
