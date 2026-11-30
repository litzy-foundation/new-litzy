#!/bin/sh
# Copyright (c) 2026 Alessio Attilio and the litzy contributors
# Builds the Android application with a bounded Gradle dependency retry.

set -eu

: "${ANDROID_BUILD_ATTEMPTS:?ANDROID_BUILD_ATTEMPTS must be set}"
: "${ANDROID_RETRY_WAIT_SECONDS:?ANDROID_RETRY_WAIT_SECONDS must be set}"

attempt=1
while true; do
  if mise exec -- flutter pub run melos run build:apk; then
    exit 0
  fi
  if [ "$attempt" -ge "$ANDROID_BUILD_ATTEMPTS" ]; then
    echo "Android dependency build failed after $attempt attempts"
    exit 1
  fi
  delay=$((ANDROID_RETRY_WAIT_SECONDS * attempt))
  echo "Dependency resolution failed; retrying the Android build in ${delay}s"
  sleep "$delay"
  attempt=$((attempt + 1))
done
