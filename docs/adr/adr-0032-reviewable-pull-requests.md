# ADR-0032 — Reviewable pull requests for large changes

## Context

The working tree accumulated roughly twelve thousand changed lines across the
continuous-integration workflows, five target platforms, declarative
resources, account access, user-managed lists and discoverability metadata.
The maintainer stated: "12k modifiche le splitterei in più pr". The previous
pull request also had failing hosted jobs, and the maintainer required those
to be resolved: "inoltre l'ultima pr ha job falliti da risolvere continua con
il resto delle cose da fare". R31 requires one Conventional Commit per pull
request, and R38 requires the `pr-guard` status check. The current guard
rejects a base other than `main` and a commit count other than one, so a stack
of pull requests cannot satisfy it.

## Decision

Large changes are divided into coherent slices, each on its own topic branch
with one Conventional Commit. The maintainer chose to revise `pr-guard` so a
slice may target `main` or a previous `pr/<number>-<slug>` branch, which allows
a stack of small pull requests. The guard keeps the branch naming rule, the
single-commit rule relative to the chosen base, the Conventional Commit
subject and the ban on agent co-authors. A slice that introduces or changes the
continuous-integration workflow carries every fix needed for that workflow to
pass on all five targets; a failing pull request is corrected or explicitly
superseded. The maintainer merges a stack from the bottom upward.

## Consequences

Reviewers see a small diff for each slice instead of one large submission, and
branch protection needs no change because the required check keeps its name.
The guard becomes slightly more permissive about the base branch, so the
maintainer must merge in order and the check still prevents arbitrary branches
from being used as a base. If a later slice is not based on the immediately
preceding pull request, its single commit is measured against a different tree
and the stack must be rebuilt. R63 records the maintainer's explicit approval
of this change to the enforcement rule.
