#!/usr/bin/env bash
# Check the installed Above All package without rebuilding or clearing app data.
set -euo pipefail
cd "$(dirname "$0")/.."
serial="${1:?Usage: bash tools/check_android_startup.sh DEVICE_SERIAL}"
pkg=com.araneabyte.aboveall
adb_cmd=(adb -s "$serial")
[[ "$("${adb_cmd[@]}" get-state)" == device ]]
"${adb_cmd[@]}" shell pm path "$pkg" | grep -q '^package:'
mkdir -p build
out="$(mktemp -d "$(pwd)/build/android-startup.XXXXXX")"
echo "Evidence: $out"
git rev-parse HEAD > "$out/local-source-sha.txt"
"${adb_cmd[@]}" shell dumpsys package "$pkg" > "$out/package.txt"
"${adb_cmd[@]}" shell dumpsys activity exit-info "$pkg" > "$out/exit-before.txt"
"${adb_cmd[@]}" shell am force-stop "$pkg"
"${adb_cmd[@]}" shell am start -W -n "$pkg/com.godot.game.GodotAppLauncher" | tee "$out/launch.txt"
grep -q 'Status: ok' "$out/launch.txt"
initial="$("${adb_cmd[@]}" shell pidof "$pkg" | tr -d '\r')"
[[ -n "$initial" ]]
echo "Initial PID: $initial"
sleep 30
final="$("${adb_cmd[@]}" shell pidof "$pkg" | tr -d '\r' || true)"
"${adb_cmd[@]}" shell dumpsys window | grep -E 'mCurrentFocus|mFocusedApp' > "$out/focus.txt" || true
"${adb_cmd[@]}" shell dumpsys activity exit-info "$pkg" > "$out/exit-after.txt"
if [[ -n "$final" ]]; then
  "${adb_cmd[@]}" logcat -d --pid="$final" -t 1000 > "$out/app-log.txt" || true
fi
echo "Final PID: $final"
cat "$out/focus.txt"
if [[ "$initial" != "$final" ]] || ! grep -E 'mCurrentFocus=.*com\.araneabyte\.aboveall/' "$out/focus.txt"; then
  echo "FAIL: process changed/disappeared or app not focused; inspect evidence." >&2
  exit 1
fi
"${adb_cmd[@]}" exec-out screencap -p > "$out/home.png"
test -s "$out/home.png"
echo "PASS: same process after 30s and Above All focused."
echo "Screenshot: $out/home.png"
echo "Manual gameplay, sound and save acceptance remain required."
