# Above All
v0.3.0 offline systems prototype. Original procedural artwork/audio; not full historical parity or production.

- [Development plan](docs/DEVELOPMENT_PLAN.md)
- [Gameplay parity tracker](docs/GAMEPLAY_PARITY_TRACKER.md)
- [Validation log](docs/VALIDATION_LOG.md)
- [Backend contract draft](docs/BACKEND_CONTRACT.md)

## Run on macOS
```sh
/Applications/Godot.app/Contents/MacOS/Godot --path game
```
Choose character, companion families and mode. Drag to steer; auto-fire. Space/Skill activates supported charged abilities. Festival automatically rushes after five star pickups. Collection displays inventory and score/coin purchases. Hatch odds: 40% common, 45% rare, 15% epic, uniform within each tier. Quest locks dispatched crew. Records & privacy displays separate bests and pending local run summaries. Local replay capture is optional; off deletes the saved replay. No network or data upload.

## Consolidated test
```sh
bash tools/test_all.sh
```
All five suites passed on the owner's Mac at v0.3.0 commit 188a345 (Godot 4.7.2). See [validation scope](docs/VALIDATION_V030.md).

## Limitations
13 character entries, 20 companion families and 8 original boss designs (eighth is an original addition, not an identified historical boss). Prototype mechanics and original procedural graphics are not final anime assets. Same-stage evolution still uses family XP. Local replay consistency and pending run summaries do not provide server authority. Online accounts, sync transport, multiplayer, verified ads, final artwork/audio, mobile UX and Android release remain open.
