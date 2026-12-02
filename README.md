# Above All

Above All is an offline-first portrait arcade RPG for Godot 4.7. Version 0.8.5 uses combat ruleset `flight-0.8.4`. The game uses original approved pickup artwork, procedural scenery, and synthesized audio.

## Play locally

```sh
godot --path game
```

On macOS, use `/Applications/Godot.app/Contents/MacOS/Godot` if Godot is outside your PATH.

- Drag to steer. Your crew fires automatically. Use Skill or Space when your character’s ability is charged.
- Fly in Free Flight or Assist. Both have local records. Your crew, coins, upgrades, incubator, expeditions, and milestones work without signing in.
- Open **Quests → Boss trials** to practice any of the eight encounters. Trials save best damage and clears in their own records.
- Online flights and raids use a separate server wallet and verified records. The staging server must use the same combat ruleset as the game. Practice summaries only upload when requested.

## Develop

```sh
godot --headless --path game --script res://scripts/intelligence/simulate.gd -- flight 3600 42 77 109
godot --headless --path game --script res://scripts/intelligence/simulate.gd -- raids 900 42
GODOT="$(command -v godot)" bash tools/test_all.sh
```

The simulator compares two flight policies and reports replay agreement, survival, defeat causes, and peak entity count. Use `assist` to sample the assisted rules or `raids` to isolate the eight bosses.

Run `python3 tools/validate_release.py --android` for the consolidated source contract, import, 12 smoke suites, three simulation groups and one gated Android debug export. The manifest and logs are written under `build/validation/`. Use `bash tools/test_all.sh` for smoke-only validation or `python3 tools/validate_release.py --static-only` for source checks only. Export requires matching Godot templates and Android SDK; a successful export is not physical-device QA. Ads remain disabled.

- [Gameplay parity tracker](docs/GAMEPLAY_PARITY_TRACKER.md)
- [Sprite attachment guide](docs/SPRITE_ATTACHMENT_GUIDE.md)
- [Stabilization backlog](docs/STABILIZATION_BACKLOG_V080.md)
- [Backend staging](docs/BACKEND_STAGING.md)

## Guest play and online setup

Continue as Guest to play offline. Choose Play for the first-flight lesson, or replay training from Settings. The device journal stores your crew, coins, records, profile picture and settings. The server maintains a separate competitive wallet. Signing in leaves the device journal available, and manual practice uploads never credit the server wallet.

The Store sells Guardian unlocks for earned coins. Open Mystic Fruits in Inventory to discover companions. Saved fruit counts use the earlier egg field and the same companion odds.

For a disposable staging build, supply `above_all/online/project_url` and `above_all/online/publishable_key` in project settings at build time. Use only a public publishable key. See [Backend staging](docs/BACKEND_STAGING.md) for the account lifecycle and remaining release gates.

Launch the desktop editor build with `godot --path game -- --lab --perf`. Press F10 to open Flight Lab. It uses a separate journal and disables online play. The diagnostics report CPU callback timing and entity counts.
