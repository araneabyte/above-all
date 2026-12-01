#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
suites=(foundation_smoke combat_smoke progression_smoke advanced_smoke systems_smoke online_smoke integration_smoke raid_smoke visual_smoke boss_pacing_smoke boost_smoke)
markers=("PASS: foundation smoke tests" "PASS: combat smoke tests" "PASS: progression and boss smoke tests" "PASS: advanced mechanics and adaptive progression tests" "PASS: replay, economy and offline systems tests" "PASS: online contract and multi-seed simulation tests" "PASS: account UI and trusted replay integration tests" "PASS: raid damage and durable online attempt tests" "PASS: mobile presentation and benchmark tests" "PASS: boss entrance, telegraph and victory pacing tests" "PASS: rush, blast and power-up mechanics tests")
for i in "${!suites[@]}"; do
  if ! output=$("$GODOT" --headless --path game --script "res://tests/${suites[$i]}.gd" 2>&1); then
    printf '%s\n' "$output"
    exit 1
  fi
  printf '%s\n' "$output"
  if ! grep -Fxq "${markers[$i]}" <<< "$output" || grep -Eq 'SCRIPT ERROR|Parse Error|FAIL:' <<< "$output"; then
    echo "FAIL: suite ${suites[$i]} did not produce a clean pass"
    exit 1
  fi
done
echo "PASS: all consolidated smoke suites"
