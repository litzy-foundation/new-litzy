# ADR-0050: Screenshot-based iOS simulator readiness

## Status

Accepted on 3 December 2026. This decision refines ADR-0045 and addresses P43.
It does not close P43 until a hosted iOS application acceptance run reaches the
integration test phase.

## Context

The readiness gate in ADR-0045 used `simctl bootstatus <device> -b` as the
launch gate. On the hosted runner of pull request 105 the device booted in
about ten seconds and the `device-services` phase then timed out after sixty
seconds without printing a single line, so `bootstatus` never returned on that
simulator. The same stall recurred across earlier runs, and the community
record for GitHub-hosted macOS runners shows `simctl bootstatus` stalling on
current Xcode releases even after a clean boot. A readiness signal that never
returns cannot be distinguished from a slow one, and a silent hang is exactly
what R86 forbids.

The first `simctl` call in a hosted job can also trigger `simdiskimaged`, which
mounts the simulator runtime images and walks a runtime tree before returning.
That walk can take minutes and is not visible as a phase, so the job prepared
nothing while it waited.

## Decision

The launch gate observes a screenshot instead of boot status. `simctl io <device>
screenshot -` returns once the simulator framebuffer is available, which
requires SpringBoard to be running, and it fails quickly with a nonzero exit code
on a half-booted device instead of stalling. The runner already kills the probe
on its deadline and retries until the readiness timeout, so a slow boot still
fails by name and time rather than by silence. The readiness command, its
arguments and the device identifier position come from `data/ci/ios_acceptance.yaml`,
as R57 requires.

The job also warms CoreSimulator before it resolves the device identifier:
`simctl list runtimes` and `simctl list devices available -j` run first, so the
runtime image walk happens in a named step rather than inside a later phase. No
fixed sleep, no retry of the whole acceptance and no longer step budget is
added, so R74 and R86 stay in force.

## Consequences

A half-booted device fails the readiness probe with a nonzero exit code and a
retained tail instead of hanging, and a ready device passes as soon as its
framebuffer exists. The warm-up step makes the cost of mounting runtime images
visible and bounded to its own job step. The local guard test now requires the
screenshot probe and the warm-up command and still forbids `bootstatus` in the
workflow text.

P43 stays open until a hosted run reaches the integration test phase. If the
screenshot probe fails, the retained tail names the operating system reason
instead of an empty timeout.
