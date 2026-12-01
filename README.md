# Above All
v0.7.0 mobile presentation prototype with optional online Challenge and asynchronous raid candidate. Original procedural artwork/audio; not full historical parity or production.

- [Development plan](docs/DEVELOPMENT_PLAN.md)
- [Gameplay parity tracker](docs/GAMEPLAY_PARITY_TRACKER.md)
- [Validation log](docs/VALIDATION_LOG.md)
- [Backend contract draft](docs/BACKEND_CONTRACT.md)

## Run on macOS
```sh
/Applications/Godot.app/Contents/MacOS/Godot --path game
```
Choose character, companion families and mode. Drag to steer; auto-fire. Space/Skill activates supported charged abilities. Festival automatically rushes after five star pickups. Collection displays inventory and score/coin purchases. Hatch odds: 40% common, 45% rare, 15% epic, uniform within each tier. Quest locks dispatched crew. Records & privacy displays separate bests and pending local run summaries. Local replay capture is optional; off deletes the saved replay. Online panel explicitly connects to a configured staging project; practice upload is opt-in, not online wallet credit.

## Consolidated test
```sh
bash tools/test_all.sh
```
Eight v0.6.0 suites passed at 73ddc12; nine v0.7.0 suites pending. Backend execution remains pending. See [validation scope](docs/VALIDATION_V030.md).

## Limitations
13 character entries, 20 companion families and 8 original boss designs (eighth is an original addition, not an identified historical boss). Prototype mechanics and original procedural graphics are not final anime assets. Same-stage evolution still uses family XP. Local replay consistency and pending run summaries do not provide server authority. Candidate backend and client transport source added; live deployment, online UI manual validation, secure session storage, deployed server replay worker, multiplayer gameplay, verified ads, final artwork/audio, mobile UX and Android release remain open. See docs/BACKEND_STAGING.md.

See [v0.5.0 integration handoff](docs/INTEGRATION_V050.md) for online UI, trusted worker and Android debug export instructions.

See [v0.6.0 release scope](docs/RELEASE_V060.md). The candidate SQL was reconstructed; no live DB execution, final artwork or APK export yet.

See [presentation and asset workflow](docs/PRESENTATION_V070.md) for optional approved sprite frames, UI and Android build instructions.

Sprite attachment and animation handoff: [SPRITE_ATTACHMENT_GUIDE.md](docs/SPRITE_ATTACHMENT_GUIDE.md). v0.7.4 has eleven consolidated test suites pending; ruleset flight-0.7.4.
