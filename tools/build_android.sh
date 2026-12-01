#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
if [[ ! -x "$GODOT" ]]; then
  echo "Godot executable not found: $GODOT" >&2; exit 1
fi
mkdir -p build
rm -f build/above-all-debug.apk
"$GODOT" --headless --path game --editor --import
"$GODOT" --headless --path game --export-debug "Android Debug" "$(pwd)/build/above-all-debug.apk"
test -s build/above-all-debug.apk
echo "APK: $(pwd)/build/above-all-debug.apk"

if command -v shasum >/dev/null 2>&1; then shasum -a 256 build/above-all-debug.apk; fi
