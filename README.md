# Above All
v0.2.0 offline prototype — original procedural sprite art, audio, expanded character skills, progression and encounter hazards. Not production or complete historical parity.

- [Development plan](docs/DEVELOPMENT_PLAN.md)
- [Gameplay parity tracker](docs/GAMEPLAY_PARITY_TRACKER.md)
- [Validation log](docs/VALIDATION_LOG.md)

## Run on macOS
```sh
/Applications/Godot.app/Contents/MacOS/Godot --path game
```
Select character and two different available companion families (or empty slots). Drag to steer; firing is automatic. Collect boosts and defeat bosses. Space or Skill activates charged abilities on supported characters. Collection shows owned characters, score/coin unlocks and companion stage counts. Hatch odds: common 40%, rare 45%, epic 15%, uniform within each tier. Evolution consumes two matching same-stage copies; XP is still tracked per family. Dispatch locks selected crew until claim. Assist adapts initial run difficulty using recent local run summaries; Challenge is independent of history. SFX and music can be disabled separately.

## Consolidated test
```sh
bash tools/test_all.sh
```
Four suites. v0.1.0 passed three suites on the owner's Mac; v0.2.0 has not yet been run. Use GODOT to override executable path.

## Limits
Procedural artwork and synthesized sounds are prototype assets, not final anime illustrations or a polished soundtrack. Boss patterns, content balance, full UI, replay validation and AI simulation remain partial. Backend auth, sync, ads, multiplayer and Android release remain open. Local saves are untrusted for online rewards.
