# Version closeout

This document defines the work that must be finished before a version tag is
created, as required by R69 and ADR-0036. A version is not ready while one of
these steps is missing.

## Compacting the documentation

Read `docs/requirements.md`, `docs/roadmap.md`, `docs/milestone-issues.md` and
the ADR index. Shorten completed roadmap slices to the decision and the
evidence that closed them. Shorten closed problems to the same evidence and
keep every problem that still lacks evidence in the register with its current
status. When a requirement or ADR was superseded, add an explicit pointer in
both directions rather than rewriting history. Remove duplicated statements
and keep one canonical place for each fact. Preserve the verbatim wording of
maintainer directives in the requirements file. Compaction never weakens a
rule that is still in force and never deletes an open question.

## Writing the changelog

Collect every change that ships in the version from the commits and the closed
slices. Write one entry in `CHANGELOG.md` with the structure defined in
`docs/changelog-template.md`. State what a user can do after the upgrade, then
list the changes under the headings of the template. Record known limitations
truthfully, including the provider gap in P24 while it remains outside the
release. Include the verification evidence for all five targets. Work that is
not part of the version stays out of the entry.

## Publishing the news

Run `dart run tool/version_news.dart --version X.Y.Z` to extract the entry for
the tag. The release workflow writes that text into the GitHub release body,
so the news is the changelog entry rather than generated commit notes. The
extractor fails when the version has no section, which blocks a release with
no news. A GitHub release is created only from a version tag whose artifacts
were built by `release.yml` for Linux, macOS, Windows, Android and iOS.
