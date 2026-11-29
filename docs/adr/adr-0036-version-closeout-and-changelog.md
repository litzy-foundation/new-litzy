# ADR-0036: Version closeout with a compacted changelog as release news

## Status

Accepted on 2026-11-29. This decision implements R69 and refines the release
workflow of R58 without changing the artifacts or the required pull request
check.

## Context

The maintainer stated: "prima di ogni versione va compattata la documentazione per far spazio alle nuove cose , le modifiche fatte nella versione vanno nel changelog , che farà anche da news in github , definiscilo con relativo template". The requirements, roadmap and problem register grow with every slice. If history is never compacted, new directives become hard to find and a reader cannot tell which facts are current. The release workflow generated notes from commits, which produced a list of commit subjects rather than a user-facing account of the version. A project that publishes a version needs one text that says what changed and is reused as the public announcement.

## Decision

Before a version tag, the maintainer and the agent compact the documentation. Completed roadmap slices and closed problems become short historical entries, superseded decisions point to the decision that replaced them, and duplicated facts are removed in favour of one canonical statement. Every change that ships in the version is written to `CHANGELOG.md` using the structure in `docs/changelog-template.md`. The procedure is described in `docs/version-closeout.md`. At tag time a tool extracts the section for that version and gives it to the release workflow as the body of the GitHub release, replacing generated commit notes. The changelog is therefore the only source of the news text. A version tag is not created while the documentation for that version is still scattered across conversations or unrecorded files.

## Consequences

A reader finds current requirements first and old history in compact form. A user reads one consistent account of a version on GitHub and in the repository. A release has one explicit checklist, so a missing changelog entry is visible before the tag instead of after publication. Compaction is deliberate work at version time and must not silently delete an unresolved problem or a requirement that is still in force. The extractor fails when a tagged version has no changelog section, so a release cannot publish empty news.
