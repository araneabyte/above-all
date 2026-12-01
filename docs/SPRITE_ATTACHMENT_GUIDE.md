# Above All sprite attachment guide

Combat objects retain their existing IDs and deterministic collision/data model. Presentation resolves textures by object ID and state. No combat code needs changing to replace art with transparent PNGs of the same framing. This is a frame-clip attachment pipeline, not a skeletal rig or a sprite-sheet atlas parser.

## Stable IDs and live states

| Object | Folder ID | States requested in-game |
| --- | --- | --- |
| Guardian | guardian_fairy, guardian_mech, guardian_<catalog ID> | idle (home/collection), flight, attack, rush, blast |
| Companion | companion_spark, companion_wisp, companion_<catalog ID> | idle, flight, attack, rush, blast |
| Enemy | enemy_normal, enemy_ice, enemy_toxic, enemy_shadow, enemy_fire, enemy_bomb, enemy_chest, enemy_armored, enemy_fragment, enemy_lantern | flight, hit |
| Boss | boss_spread, boss_arc, boss_split, boss_summon, boss_ice, boss_freeze, boss_mechanical, boss_labyrinth | enter, idle, attack, phase2, hit |
| Pickup | pickup_attack, pickup_multi, pickup_magnet, pickup_rush, pickup_speed_rush, pickup_slow, pickup_blast, pickup_shield, pickup_coin, pickup_gem, pickup_gem20, pickup_gem40, pickup_energy, pickup_star | idle |
| Projectile | projectile_normal, projectile_fire, projectile_light, projectile_nature, projectile_water, projectile_shadow, projectile_prismatic, projectile_hostile | flight |
| Meteor | meteor | flight |

Use game/assets/sprites/<object_id>/<state>/00.png through 15.png (1–16 consecutive frames). Files must be square 128–1024px 8-bit RGBA; consistent dimensions and pivot. Transparent framing must stay consistent with the intended draw box. The frame index loops at the existing per-object animation cadence; state-specific one-shot timing, death animation, atlas packing and skeletal rigging are future work.

Example:
```bash
python3 tools/import_sprites.py guardian_fairy ~/Art/Fairy/flight --state flight
python3 tools/import_sprites.py guardian_fairy ~/Art/Fairy/rush --state rush
python3 tools/import_sprites.py boss_spread ~/Art/StormCrown/enter --state enter
python3 tools/import_sprites.py pickup_rush ~/Art/RushFlower --state idle
```

Use --replace only intentionally. The importer validates the PNG header and dimensions, not art quality or all PNG chunks. Godot editor/import step is required after adding files. Lookup: exact state, idle, legacy object folder, then original procedural fallback. Pickups/projectiles/meteors have direct drawing fallback. Existing legacy folders such as fairy/00.png still work. Texture cache capped at 128 entries; restart after asset import, or invalidate the bank in editor tools. Asset IDs are presentation-only. Do not copy EverWing art or attach images without rights.

## Validation

Consolidated Godot suite: bash tools/test_all.sh. Manually inspect imported clips at 480×854 logical resolution, ensure actual transparent bounds, alignment and alpha; check hitbox fairness, rush animation, pickup readability, boss warnings and device performance. Art can be added incrementally. Final assets have not yet been created.
