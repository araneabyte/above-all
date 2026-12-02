# Above All

Above All is an offline-first portrait arcade RPG for Godot 4.7. Development candidate uses combat ruleset `flight-0.8.2` (v0.8.2 candidate; Batch 4 validation pending). The game uses original procedural art and sound.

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

## App interface completion (first source batch)

First launch offers Continue as Guest or the existing account panel. Returning journals are preserved. Home now has separate Characters and Store shortcuts; earned-coin character purchases require confirmation. The local player profile supports a display name and a center-cropped 128 px PNG avatar imported from a PNG/JPEG. It does not sync identity to the server. Android photo picker behavior requires device testing.

Normal players never see endpoint/key input fields. To configure online access, set project settings `above_all/online/project_url` and `above_all/online/publishable_key` at build time (public publishable key only). For staging diagnostics, run Godot with `-- --dev-online` to expose the existing manual fields. Without configuration, guest play remains available. Existing username/PIN/recovery contract is unchanged.

Source candidate only: run the existing progression smoke suite and full validation on the owner Mac. Interactive onboarding, full home redesign, backend profile sync, real account deletion/deactivation/reactivation, notification delivery, guest/account reconciliation and Android photo-picker QA remain open. No hosted backend or economy/combat rules changed.
