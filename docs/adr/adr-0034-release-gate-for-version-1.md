# ADR-0034: Release gate for version 1.0.0

## Status

Accepted on 2026-11-29. This decision implements R65 and refines the release
closeout of R59 and ADR-0030.

## Context

The five-target continuous-integration workflow is green on the stacked pull
requests, and the release workflow can build artifacts for Linux, macOS,
Windows, Android and iOS. Two application slices were still incomplete:
explicit and automatic transfer, and the settings, onboarding and sync-status
baseline of a real application. OAuth-only providers have no
provider-agnostic registration mechanism, so that gap cannot be closed inside
this release. The maintainer was asked what version 1.0.0 should contain and
chose "Solo quando baseline e import/export sono chiusi".

## Decision

Version 1.0.0 is tagged only after P16 and P22 have closure evidence and the
five-target continuous-integration workflow is green. `release.yml` then
builds and publishes distributable artifacts for every target from that tag.
The OAuth-only provider gap in P24 is recorded as a known limitation and does
not block the tag. The former `litzy-foundation/litzy` repository is deleted
only after the artifacts exist, as required by R59. S23 tracks the closeout
and P35 stays open until it is finished.

## Consequences

The release is held even though hosted builds already pass, because passing
builds do not make an incomplete application complete. Documentation and
tests for transfer and for the baseline must land before the tag, and the
artifact run is the evidence used for the repository deletion. Keeping P24
outside the release avoids inventing a provider table, which R10 forbids.
No local checkout or bare mirror is removed as part of the closeout unless
the maintainer explicitly names it.
