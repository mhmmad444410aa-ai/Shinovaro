#!/usr/bin/env bash
# Use the Godot editor binary to load exported resources, with an external test driver.
set -euo pipefail
project=$(cd "$(dirname "$0")/.." && pwd)
apk=$(realpath "${1:?pass a locally built debug APK}")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
unzip -q "$apk" 'assets/*' -d "$work"
cd "$work/assets"
timeout 90 "${GODOT:-godot}" --headless --fixed-fps 60 --main-pack assets.sparsepck --script "$project/tests/run.gd" |& tee "$work/result"
if grep -E 'SCRIPT ERROR|^ERROR:|^FAIL ' "$work/result"; then exit 1; fi
grep -q 'PASS v1 import and negative clamp' "$work/result"
timeout 90 "${GODOT:-godot}" --headless --fixed-fps 60 --main-pack assets.sparsepck --script "$project/tests/pass.gd" |& tee "$work/pass"
if grep -E 'SCRIPT ERROR|^ERROR:|^FAIL ' "$work/pass"; then exit 1; fi
test "$(grep -c 'PASS bridge duel' "$work/pass")" = 2
