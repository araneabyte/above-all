#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ -z "${GODOT:-}" ]]; then
  if [[ -x /Applications/Godot.app/Contents/MacOS/Godot ]]; then
    GODOT=/Applications/Godot.app/Contents/MacOS/Godot
  else
    GODOT="$(command -v godot || command -v godot4 || true)"
  fi
fi
if [[ -z "$GODOT" ]] || ! command -v "$GODOT" >/dev/null; then
  echo "Set GODOT to a Godot 4.7 executable with Android export templates." >&2
  exit 1
fi
mkdir -p build
staging="$(mktemp -d "$(pwd)/build/.android.XXXXXX")"
trap 'rm -rf "$staging"' EXIT
"$GODOT" --headless --path game --editor --import
"$GODOT" --headless --path game --export-debug "Android Debug" "$staging/above-all-debug.apk"
test -s "$staging/above-all-debug.apk"
mv "$staging/above-all-debug.apk" build/above-all-debug.apk
echo "APK: $(pwd)/build/above-all-debug.apk"
if command -v shasum >/dev/null; then shasum -a 256 build/above-all-debug.apk; fi
