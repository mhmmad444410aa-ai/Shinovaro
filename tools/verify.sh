#!/usr/bin/env bash
set -euo pipefail
apk=$1
bt="${ANDROID_HOME:?}/build-tools/36.1.0"
"$bt/apksigner" verify --verbose --print-certs "$apk"
"$bt/zipalign" -c -P 16 4 "$apk"
info=$("$bt/aapt" dump badging "$apk")
grep -F "package: name='com.mhmmad.shinovaro' versionCode='4' versionName='0.4.0'" <<<"$info"
grep -F "sdkVersion:'24'" <<<"$info"
grep -F "targetSdkVersion:'36'" <<<"$info"
if grep -E '^uses-permission' <<<"$info"; then echo "Review permissions"; exit 1; fi
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
unzip -q "$apk" 'lib/*/*.so' -d "$work"
for abi in arm64-v8a armeabi-v7a; do
  for name in godot_android c++_shared; do
    test -s "$work/lib/$abi/lib$name.so"
  done
done
for lib in "$work"/lib/arm64-v8a/*.so; do
  echo "$(basename "$lib")"
  mapfile -t aligns < <(readelf -lW "$lib" | awk '/ LOAD /{print $NF}')
  (( ${#aligns[@]} > 0 ))
  for align in "${aligns[@]}"; do echo "$align"; (( align >= 16384 )); done
done
sha256sum "$apk"
stat -c '%s bytes' "$apk"
