#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
mkdir -p build
"$GODOT" --headless --path game --editor --import
"$GODOT" --headless --path game --export-debug "Android Debug" "$(pwd)/build/above-all-debug.apk"
test -s build/above-all-debug.apk
echo "APK: $(pwd)/build/above-all-debug.apk"
