# ADR-0049: An unlocked keychain for the hosted macOS session

## Status

Accepted on 3 December 2026. This decision refines ADR-0047 and addresses P49.
It does not close P49 until a hosted macOS GUI acceptance run reports the stored
stage.

## Context

ADR-0047 moved the GUI keychain adapter to the file-based keychain with an item
readable after the first unlock of the device. The hosted check kept failing.
Run 47107024098 job 144255440439 on pull request 100 reported
`app.oauth-failure=storage_failed` with four passing cases and one failing case,
and runs 47107479798, 47109068313 and 47109198056 repeated the same job on pull
requests 101, 102 and 103. The staged codes `registering`, `awaiting_browser`
and `redeeming` were all printed, so discovery, registration, the loopback
fixture, redirect validation and the code exchange work on that runner. Only the
write to the operating system keychain fails.

With `usesDataProtectionKeychain` false, the plugin targets the file-based
keychain, and the security framework adds a new item to the default keychain of
the current session. A macOS security session keeps its own view of every
keychain: a keychain that the desktop reports as unlocked can still answer
"user interaction is not allowed" in a session that never unlocked it. The
hosted job prepared no keychain at all, while the Linux GUI acceptance job
starts a keyring daemon and a D-Bus session before running the same test. The
asymmetry matches the failure, because the Linux and Windows GUI checks in the
same runs pass.

The adapter code already carries the non-secret `storage_failed` status, so the
plugin exception reported an operating system status that the current output
does not print. The cause recorded here is therefore a hypothesis supported by
the passing stages and by the missing preparation, not an observed status code.

## Decision

The `macos-gui-e2e` job prepares a keychain inside the session that runs the
compiled client, after the application is built and before acceptance starts. It
creates an ephemeral keychain with an empty password, disables its lock timeout,
unlocks it, makes it the default keychain and the only entry of the user search
list, and prints its settings. The empty password keeps every credential out of
arguments, environment values, files and logs, as R56 requires. The client keeps
storing secrets in the operating system keychain, as R35 and R37 require, and no
product code changes.

The test target stays unchanged: the job still runs the compiled binary once.
No rerun, no longer budget and no `continue-on-error` is added, so R74 and R86
stay in force. A guard test in `packages/core` fails when the preparation
disappears, when it moves after acceptance, or when a password variable appears.

## Consequences

A hosted session now owns an unlocked default keychain, so a write from the
compiled client no longer depends on the login keychain of a session that never
unlocked it. The runner is ephemeral, so no state is restored afterwards and no
machine keeps the temporary keychain. Secrets written during acceptance belong
to a throwaway keychain on a throwaway runner, which is the minimum exposure
that a real keychain check needs.

P49 stays open until a hosted macOS GUI acceptance run prints the stored stage
and finishes green. If the next run still fails, the remaining cause lies in the
operating system status that the failure line does not yet print, and a later
slice must surface that non-secret status before proposing another change.
P24 also remains open because no real provider authorization has been exercised.
