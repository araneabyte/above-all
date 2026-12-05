# Above All

Above All is an offline-first portrait arcade RPG for Godot 4.7. The game uses original approved pickup artwork, procedural scenery, and synthesized audio.

## Play locally

```sh
godot --path game
```

On macOS, use `/Applications/Godot.app/Contents/MacOS/Godot` if Godot is outside your PATH.

- Drag to steer. Your crew fires automatically. Use Skill or Space when your character’s ability is charged.
- Fly in Free Flight or Assist. Both have local records. Your crew, coins, upgrades, incubator, expeditions, and milestones work without signing in.
- Open **Quests → Boss trials** or **Raids → Choose a boss** to practice any of the 15 original encounters. Trials save best damage and clears in their own records.
- Local flights and boss trials use `flight-0.12.0`. Three hidden lives and delayed boss targeting are part of that ruleset. The verifier still accepts `flight-0.10.0` through `flight-0.11.0`. Online flights and the eight verified raid slots use `flight-0.9.2` and a separate server wallet. See [survival and targeting rules](docs/FLIGHT_012_RULES.md) and [power-ups](docs/FLIGHT_011_RULES.md).

## Develop

```sh
godot --headless --path game --script res://scripts/intelligence/simulate.gd -- flight 3600 42 77 109
godot --headless --path game --script res://scripts/intelligence/simulate.gd -- raids 900 42
GODOT="$(command -v godot)" bash tools/test_all.sh
```

The simulator compares two flight policies and reports replay agreement, survival, defeat causes, and peak entity count. Use `assist` to sample the assisted rules or `raids` to isolate the eight bosses.

Run `bash tools/test_all.sh` for the consolidated smoke suites or `python3 tools/validate_release.py --static-only` for source checks. The manifest and logs are written under `build/validation/`. The optional `--android` release check requires matching Godot templates and the Android SDK. Physical-device QA is a separate step. Ads remain disabled.

- [Gameplay parity tracker](docs/GAMEPLAY_PARITY_TRACKER.md)
- [Sprite attachment guide](docs/SPRITE_ATTACHMENT_GUIDE.md)
- [Stabilization backlog](docs/STABILIZATION_BACKLOG_V080.md)
- [Backend staging](docs/BACKEND_STAGING.md)

## Guest play and online setup

Continue as Guest to play offline. Drag on Home to start the first-flight lesson, or replay training from Settings. The device journal stores your crew, coins, records, profile picture and settings. The server maintains a separate competitive wallet. Signing in leaves the device journal available, and manual practice uploads never credit the server wallet.

Characters opens the equipped Guardian and offers a separate Companion showcase and collection. Earned coins buy and upgrade Guardians. Open Mystic Fruits in Inventory to discover companions, using the same saved fruit counts and companion odds. The staging Store uses Gems for pets, pet skins and additional fruits, and Raid Tokens for single-use practice boosts. Promotional codes are entered under Settings after sign-in.

For a disposable staging build, supply `above_all/online/project_url` and `above_all/online/publishable_key` in project settings at build time. Use only a public publishable key. See [Backend staging](docs/BACKEND_STAGING.md) for the account lifecycle and remaining release gates.

Launch the desktop editor build with `godot --path game -- --lab --perf`. Press F10 to open Flight Lab. It uses a separate journal and disables online play. The diagnostics report CPU callback timing and entity counts.
