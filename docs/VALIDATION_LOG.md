# Validation log

## 2026-12-01 — v0.0.1 foundation
- Source: b1f54b598b0e1ef8f32a7a6741933760f249a21a.
- User-provided macOS terminal evidence: Godot 4.7.2, Apple M1 Max, OpenGL Compatibility; project starts without reported runtime errors.
- Command: `/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --script res://tests/foundation_smoke.gd`
- Result: PASS: foundation smoke tests.
- Verified by that suite: run phase transitions, pause/defeat tick behavior, steering target clamp, seeded background repeatability, reset. Manual touch, visual behavior, resizing and Android remain unverified.

## v0.0.2 core combat
- Implemented fixed-tick auto-fire, five-enemy rows with a seeded gap, reward-marked enemies, health and hit flashes, drops, score and run coins, meteor warning/spawn, fatal enemy/meteor contact, session best and retry.
- Proposed tuning: 60 ticks/s, 8-tick shot interval, 150-tick row cadence, 420-tick meteor cadence, 75-tick warning. These are not authenticated EverWing values.
- Combat smoke suite written; not executed yet. Run foundation and combat suites against the new commit and manually play. No claim of validated fairness, complete parity or Android support.
- Deferred: enemy projectiles, boss phases, boosts, permanent wallet, audio, clean/assisted score eligibility, full encounter catalog and persistence.
