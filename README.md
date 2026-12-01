# Above All

v0.1.0 consolidated offline gameplay prototype. Original placeholder graphics; not production or complete historical parity.

- [Development plan](docs/DEVELOPMENT_PLAN.md)
- [Gameplay parity tracker](docs/GAMEPLAY_PARITY_TRACKER.md)
- [Validation log](docs/VALIDATION_LOG.md)

## Run
```sh
/Applications/Godot.app/Contents/MacOS/Godot --path game
```
Pick a character and two different owned companions, choose Challenge or Assist, then Start. Drag to steer, auto-fire, collect boosts and coins, avoid enemies and meteors, fight rotating bosses. Pause via button/Escape. Ascendant skill: Space or Rush button after charge. Defeat settles local rewards; retry starts a new run. The menu supports eggs, evolution, premium unlock and a basic quest timer. Eight pets have equal hatch odds; earned egg or 30 coins. Premium requires clean best 1500 and 250 coins. All tuning is provisional.

## One consolidated test
```sh
bash tools/test_all.sh
```
Optional GODOT environment variable overrides the executable. Tests do not require online services. All three consolidated smoke suites passed on the owner's Mac at commit f83ef64 (Godot 4.7.2). See the validation log for scope; manual gameplay and Android validation remain open.

## Limitations
No production backend, account/recovery, secure competitive validation, online sync, live ads, co-op raids, final assets/audio or Android package yet. Local save is not tamper-proof. Assist is a fixed easier mode. No promised exact EverWing constants. See tracker for partial mechanics.
