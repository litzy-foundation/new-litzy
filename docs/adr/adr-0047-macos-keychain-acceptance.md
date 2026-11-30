# ADR-0047: Non-interactive macOS keychain acceptance

## Status

Accepted on 2026-11-30. This decision refines ADR-0044 and addresses P49. It
does not close P49 until a hosted macOS GUI acceptance run passes.

## Context

The hosted macOS GUI acceptance check for pull request 98 first stopped without
a final OAuth stage, in run 46398953084 job 141780103417. The compiled-binary
test was changed to fail immediately on a reported OAuth failure and to print
the sequence of non-secret stages, without extending the deadline. The next
hosted run, 46411947502 job 141824839150, reported the stages `registering`,
`awaiting_browser`, `redeeming` and `failed`, followed by the non-secret failure
code `storage_failed`. The matching Linux and Windows GUI checks and the macOS
CLI check in the same run passed, so the defect is in the GUI keychain adapter
on the hosted macOS session rather than in discovery, registration, the browser
fixture or redirect validation.

Flutter secure storage defaults macOS items to the data protection keychain and
to accessibility only while the device is unlocked. A hosted GitHub Actions
session is non-interactive and the debug application has no keychain sharing
entitlement, so writing an item can require an entitlement or an unlock
interaction that the session cannot provide. The platform exception is non-secret
and is already converted to the versioned `storage_failed` status.

## Decision

The GUI keychain adapter keeps file-based macOS keychain storage and sets the
accessibility attribute to after first unlock on this device. The secret still
lives in the operating system keychain, as R35 and R37 require, and no secret is
written to SQLite, a versioned file, an argument, an environment value or a log.
A focused test reads the versioned options from the default adapter, so a return
to interactive keychain access fails locally. The hosted compiled-binary test
continues to fail immediately on a reported OAuth failure and continues to print
only the non-secret stages and failure code.

## Consequences

A headless macOS session can store the OAuth token through the operating system
keychain without an entitlement or an interactive unlock. A device-bound item is
readable after the first unlock rather than only while unlocked, which is the
minimum accessibility that makes the hosted session deterministic. P49 remains
open until a hosted macOS GUI acceptance run reports the stored stage and
finishes green. P24 also remains open because no real provider authorization has
been exercised.
