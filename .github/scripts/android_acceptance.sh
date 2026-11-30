#!/bin/sh
# Copyright (c) 2026 Alessio Attilio and the litzy contributors
# Drives compiled Android acceptance after the bounded dependency-backed build.

set -eu

script_directory=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
sh "$script_directory/android_build.sh"
mise exec -- flutter pub run melos run test:binary:mobile
