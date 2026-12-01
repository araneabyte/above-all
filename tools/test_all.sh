#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
for suite in foundation_smoke combat_smoke progression_smoke advanced_smoke; do
  "$GODOT" --headless --path game --script "res://tests/$suite.gd"
done
echo "PASS: all consolidated smoke suites"
