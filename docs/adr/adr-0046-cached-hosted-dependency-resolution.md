# ADR-0046: Cached hosted dependency resolution

## Status

Accepted on 2026-11-30. This decision refines R16, R56 and R67. It records the
hosted Android failure in P44 and is tracked by S42.

## Context

The Android application acceptance job on pull request 87 failed while Gradle
resolved Kotlin artifacts from Maven Central. The decisive response was HTTP 429
for `kotlin-gradle-plugins-bom:2.2.20`, which disabled the Gradle plugin portal
repository for that run and then prevented the Flutter plugin loader from
resolving. Flutter retried the build after a short wait and received the same
rate-limit response. The Android binary build job on the same commit succeeded
later without a repository change, showing that the application was not at
fault. The shared setup action cached the toolchain but not Gradle dependencies,
so many concurrent pull request jobs fetched the same artifacts through the same
runner egress addresses.

## Decision

The shared setup action gains an opt-in Gradle dependency cache. Both Android
jobs enable it. The dependency-backed `build:apk` command runs inside a bounded
retry with an increasing delay, and every retry is visible in the job log. Only
that build command is retried. Acceptance tests, assertions, formatting,
analysis and test suites still run once, so a code failure cannot be hidden by
the dependency retry. The retry lives in standalone POSIX scripts because the
Android emulator runner splits a multiline `script` input into separate shell
commands and would otherwise execute the loop fragments independently. Each
workflow job invokes one script as a single command. The cache and retry
settings live in versioned workflow YAML, and a local guard checks that the
wiring and the single-command invocation remain present.

## Consequences

A rate-limit response at first contact no longer fails a pull request before
acceptance starts, and later runs avoid most dependency downloads. A cold cache
still requires network access, and a prolonged Maven Central outage can still
fail the job after the declared attempts. Because the retry wraps only the
dependency-backed build, a green acceptance result still proves that the tests
passed once. No credential is added to an argument, environment value, file or
log, and the change does not relax the five-target acceptance requirement.
