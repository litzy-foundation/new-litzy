---
name: litzy-version-closeout
description: REQUIRED before tagging a version and when writing release news. Compacts documentation and publishes the changelog entry as GitHub release news.
---

# Litzy version closeout

A version tag is created only after the closeout in `docs/version-closeout.md`
is complete, as required by R69 and ADR-0036. Nothing in this procedure
removes a rule that is still in force or an open problem without closure
evidence.

First compact `docs/requirements.md`, `docs/roadmap.md`,
`docs/milestone-issues.md` and the ADR index. Completed slices and closed
problems become brief historical entries with their evidence. Superseded
decisions point at their replacement in both directions. Duplicated facts are
removed in favour of one canonical statement. Verbatim maintainer wording
stays in the requirements file.

Then write every change that ships in the version into `CHANGELOG.md` with the
structure of `docs/changelog-template.md`. State what a user can do after the
upgrade, include known limitations truthfully, and record the verification
evidence for all five targets. Work that is not in the version stays out.

Run `dart run tool/version_news.dart --version X.Y.Z` to extract the section.
The release workflow writes that text into the GitHub release body with
`body_path`, so generated commit notes are never used as news. A missing
section is a failure, not an empty announcement.

When adding a marker to code or data, use a named key from `data/format` or add
one there, as required by R57, R70 and ADR-0037. Never write an asterisk as a
wildcard, catch-all or substitution marker in Dart source. Arithmetic
multiplication and a regular expression quantifier stored in YAML are not
markers.
