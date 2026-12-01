# Above All

Original portrait arcade shooter RPG. Current milestone: v0.0.1 foundation (prototype; placeholder graphics).

- [Development plan](docs/DEVELOPMENT_PLAN.md)
- [Gameplay parity tracker](docs/GAMEPLAY_PARITY_TRACKER.md)

## Run on macOS
From the repository root:

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path game
```

Click Start, then drag inside the playfield. Release to hold position. Pause/Resume is available via the HUD or Escape. No internet connection is needed. This is a foundation only: combat, bosses, hazards and rewards are not yet implemented.

## Open editor
```sh
/Applications/Godot.app/Contents/MacOS/Godot --editor --path game
```

## Headless smoke test
```sh
/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --script res://tests/foundation_smoke.gd
```

The smoke test must pass before marking the foundation verified. Android export templates and SDK compatibility still need verification. All visual assets are procedural placeholders.
