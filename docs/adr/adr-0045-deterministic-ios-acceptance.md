# ADR-0045: Deterministic hosted iOS acceptance

## Status

Accepted on 2026-11-30. This decision refines R16, R50, R56, R67 and R86. It
supersedes the timeout-budget explanation recorded in S31 and P41. It leaves P42
open until a hosted check provides green assertion evidence and tracks the new
instability under P43.

## Context

The `ios-e2e` job started `simctl boot` in the background so that boot could
overlap the Xcode build. A later step called `bootstatus -b` and a fixed sleep,
then launched the integration test. Hosted logs show that `bootstatus` reported
"Device already booted, nothing to do" while the application launch later
stalled after its own Xcode build finished. A device can report the Booted state
before SpringBoard services are ready to install and launch an application.

When the first acceptance attempt failed, the workflow shut the device down and
booted it again, then reported the same "Device already booted" message. The
retry therefore did not create a fresh simulator state. Both attempts in run
46352698545, job 141629602337, reached the fifteen minute step timeout without
printing any test result. The earlier successful check in run 46350295448,
job 141622032873, used the same sequence and does not prove that the sequence
is reliable. Extending the budget in S31 only made a hung phase wait longer.

The integration test also had no visible phase boundary. A hang before the test
process started and a hang inside a future produced the same empty output, so a
failure could not be attributed to startup, asset loading, engine opening,
widget loading or teardown.

## Decision

The hosted job establishes simulator readiness before it launches the client.
It reads the current device state, shuts down a booted device without hiding a
shutdown failure, starts a monitored boot, and waits until the booted device
answers a service query. The first hosted run of the new lifecycle, 46392062051
job 141756691769, showed that the system launchd domain never lists
`com.apple.springboard.services`, so a host-side domain guess queried the wrong
place. A later attempt, run 46403542273 job 141795888212, failed because
`simctl spawn` launched the simulator runtime's `/bin/sh`, whose dyld could not
load a macOS `libSystem` through the simulator root. The next attempt, run
46409782684 job 141817389476, launched `/bin/launchctl` directly inside the
device and failed for the same reason: that binary also links against a
`libSystem` the simulator runtime cannot resolve. A following attempt used
`simctl listapps`, which hung for the whole readiness window because the device
services were not yet answering. The gate now calls `simctl bootstatus` with the
device identifier and the `-b` flag after a synchronous boot. It observes boot
completion through the simulator host service and starts no binary inside the
runtime. The check has a deadline and prints its phase. A device that never
reaches the observed state fails the job with the name of the readiness phase.

The acceptance command runs once through a phase runner. The runner streams the
command output, stamps every phase start and completion, applies a deadline from
job-level declarative settings, terminates the process and its descendants when
the deadline expires, and prints the last output lines with the failed phase. No
retry,
`continue-on-error`, fixed sleep or longer step budget hides the failure. The
separate `ios-build` job still provides build evidence, and the acceptance job
lets the Flutter integration runner build the application it actually drives.

The integration test prints its own phase names and bounds every await that can
stall, including engine teardown. A named phase and a deterministic error reach
the log before the test timeout can expire.

## Consequences

A stalled boot, launch, startup resource load or teardown is reported by name
and fails quickly. The hosted job has one acceptance attempt, so a green result
is evidence from that attempt rather than from an unrecorded rerun. Fixed sleeps
and swallowed shutdown errors no longer describe readiness. The runner kills a
hung process and its descendants instead of leaving an orphaned Flutter or Xcode
process for the next step. The workflow remains verifiable by inspection, and a local guard
test checks its structure and the runner's deadline behaviour. A hosted macOS
runner is still required for final acceptance evidence; the agent cannot boot an
iOS simulator on this workstation.
