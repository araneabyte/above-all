# Above All

Original portrait arcade shooter RPG. Current milestone: v0.0.2 core combat (prototype; placeholder graphics).

- [Development plan](docs/DEVELOPMENT_PLAN.md)
- [Gameplay parity tracker](docs/GAMEPLAY_PARITY_TRACKER.md)

## Run on macOS
From the repository root:

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path game
```

Click Start, then drag inside the playfield. Release to hold position. Pause/Resume is available via the HUD or Escape. No internet connection is needed. Auto-fire, enemy rows, marked loot enemies, meteor warnings and hazards, run coins, score and retry are included. Bosses, boosts, permanent wallet and online systems are not yet included. Personal best is session-only.

## Open editor
```sh
/Applications/Godot.app/Contents/MacOS/Godot --editor --path game
```

## Headless smoke test
```sh
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --script res://tests/foundation_smoke.gd
```

Run the combat suite too: `/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --script res://tests/combat_smoke.gd`. The foundation suite passed on the original v0.0.1 commit; the updated build requires regression testing. Android export templates and SDK compatibility still need verification. All visual assets are procedural placeholders.
