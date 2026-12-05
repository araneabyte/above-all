# Sprite attachment guide

Artwork resolves by object ID and state. Gameplay keeps its own hitboxes, motion, durations, and replay rules. All art loads from `game/assets/sprites/`; Android exports include textures and clip metadata.

| Object | ID | Live states |
| --- | --- | --- |
| Guardian | `guardian_<catalog ID>` | `idle`, `flight`, `attack`, `hit`, `rush`, `blast`, `skill`, `death`, `victory` |
| Companion | `companion_<catalog ID>`, optional `companion_<catalog ID>_s2` / `_s3` | Guardian states plus `hatch`, `evolve` |
| Normal and special enemies | `enemy_normal`, `enemy_ice`, `enemy_toxic`, `enemy_shadow`, `enemy_fire`, `enemy_bomb`, `enemy_chest`, `enemy_armored`, `enemy_fragment`, `enemy_lantern` | `flight`, `hit`, `windup` (armored), `death` |
| Verified raid boss | `boss_spread`, `boss_arc`, `boss_split`, `boss_summon`, `boss_ice`, `boss_freeze`, `boss_mechanical`, `boss_labyrinth` | `enter`, `idle`, `tell`, `attack`, `hit`, `phase_transition`, `phase2`, `death` |
| Original practice boss | `boss_<pattern>` from `scripts/data/original_bosses.gd`, plus `boss_octopus_tentacle` and `boss_tortoise_neck` | `enter`, `idle`, `flight`, `tell`, `attack`, `recovery`, `phase_transition`, `death`. Parts use `attack`. |
| Pickup | `pickup_attack`, `pickup_multi`, `pickup_magnet`, `pickup_rush`, `pickup_speed_rush`, `pickup_slow`, `pickup_blast`, `pickup_shield`, `pickup_coin`, `pickup_gem`, `pickup_gem20`, `pickup_gem40`, `pickup_energy`, `pickup_star` | `idle` |
| Projectile | `projectile_<element>` (`normal`, `fire`, `light`, `nature`, `water`, `shadow`, `prismatic`); `projectile_blade`, `projectile_hostile`, and hostile variants `projectile_spark`, `projectile_ember`, `projectile_arc`, `projectile_ice_seed`, `projectile_frost`, `projectile_solar`, `projectile_missile` | `flight` |
| Roster projectiles | `projectile_guardian_<id>` and `projectile_boss_<projectile>` from an original boss entry | `flight` |
| Meteor hazard | `hazard_living_meteor`, `fx_meteor_warning`, `fx_meteor_trail` | `flight`, `tracking` / `locked`, `flight` |
| Sky | `sky_aerie`, `sky_ember`, `sky_glacier`, `sky_umbra`, `aerie_island`, `ember_ridge`, `glacier_shard`, `umbra_island`, `sky_cloud`, `sky_mote` | `idle` |
| Active effect | `fx_magnet`, `fx_slow`, `fx_shield`, `fx_grace`, `fx_blast`, `fx_rush`, `fx_speed_rush`, `fx_echo` | `active` |
| Hazard and transient effects | `fx_vortex`, `fx_ice_spire`, `fx_impact`, `fx_hazard`; `fx_pickup_<kind>`, `fx_rush_start`, `fx_skill`, `fx_shield_break`, `fx_boss_defeat`, `fx_boss_arrival`, `fx_boss_rewards` | `tell` / `active` for hazards, `burst` for transient effects |
| Mystic Fruit | `fruit_common`, `fruit_rare`, `fruit_epic`, `fruit_legendary` | `idle` |

## Add a clip

Supply up to 64 consecutive RGBA PNGs, starting with `00.png`, or an RGBA sheet with cells ordered left to right, top to bottom. All frames in a sequence share dimensions. Keep the artwork’s anchor consistent. Friendly projectiles point up. Hostile projectiles point down. Authored sprite pivots are fractions of the draw rectangle measured from the top left.

```sh
python3 tools/import_sprites.py guardian_fairy ~/Art/Fairy/flight --state flight --durations 6
python3 tools/import_sprites.py boss_spread ~/Art/StormCrown/phase.png --state phase_transition \
  --sheet 192 192 --frames 4 --durations 7 7 12 15 --pivot .5 .6 --scale 1.05 --once --next phase2
python3 tools/import_sprites.py boss_spread ~/Art/StormCrown/phase_glow.png --state phase_transition \
  --layer overlay --sheet 192 192 --frames 4
```

The importer writes metadata to `clip.cfg`. One duration applies to all frames. A list applies in order. Durations use 60 ticks per second. A clip loops by default. A one-shot holds its final frame unless a `next` state is present. An encounter or character can switch states before a clip ends, so match the art timing to the cue in the game. `underlay` and `overlay` share the base clip’s layout and timing. Use `--replace` to replace an existing clip and reimport through Godot.

The renderer looks for the requested state, then `idle`, then the legacy frames in the object root, followed by procedural art. Enemy death checks for its dedicated clip before using procedural particles. Legacy character art folders such as `fairy/00.png` still work. Existing fallback art remains available during incremental replacement.

The sheet import, atlas region, overlay, pivot, and one-shot timing passed a small headless fixture. Confirm alpha bounds, scale, readability, performance, and transitions on a portrait device as you attach production art.

## Presentation feedback

The flight HUD, damage/coin feedback and boss trailing health bar are procedural UI, independent of imported artwork. Guardian steering lean applies the same rotation to imported and fallback sprites. Existing object IDs and state clips remain unchanged; no combat/replay settings are embedded in these effects.

## Batch 2 companion additions

New original IDs: `companion_rime`, `companion_siren`, `companion_moss`, `companion_bolt`, `companion_trine`. They use the same stage/state conventions and existing elemental projectile families. Batch 1 new hostile variants include `projectile_spirit_wind`, `projectile_spirit_water`, `projectile_drone`. Art remains procedural until final sprite integration.


## Approved drop atlas

The three `above_all_drops_source_*.zip` archives contain the 27 source images. Extract the PNGs into one folder and run `python3 tools/pack_approved_drops.py /path/to/pngs` with Pillow installed. The tool checks alpha, crops source poses and centers them in fixed cells without stretching. It prints one receipt per source. The compiled atlas is checked in for normal Godot builds.

The five gem colors each use three approved perspective cells. Combat selects one cell per drop with a separate visual RNG and keeps it fixed while falling or being attracted. Coins still cycle through their approved spin. The normal chest and boss chest each have closed and open cells. The chest target opens when destroyed. Boss recovery opens the chest just before reward attraction. The approved meteor Rush pickup uses `pickup_speed_rush`; the living hazard has a separate attachment and procedural fallback.

Scenery supports Forest, Canyon, Frost, Volcanic and Abyss with procedural layers. For authored far layers, use `sky_<zone>` and vertically tile the texture. Layers scroll independently. Flight Lab can preview zone scrolling or an imported object ID, state and frame on desktop.

## Content Studio in v0.9.0

```sh
godot --path game --resolution 1040x820 -- --studio
```

Content Studio opens on desktop debug builds. F10 reopens it, F6 toggles flight playback, and F7 advances one flight tick. Rehearsals use an isolated practice journal and the same combat code as the game.

1. Open Assets & animation and select the entity and state. Import or drop a PNG or WebP. A matching filename preselects a known ID, and you can assign another ID manually before saving. Use the separate `collection` state for roster artwork.
2. For a sheet, set columns and rows, then fill the timeline or add individual cells. Drag frames to reorder them. Select a frame to edit its duration and marker. At 60 ticks per second, six ticks are 100 ms. Set the pivot, position, scale, rotation, playback and next clip while watching the game-size preview. Markers label frames for art review.
3. Save Clip keeps a draft in `user://content_studio/sprites`. Asset Report lists IDs using fallback art and duplicate draft images. Export Clip writes the chosen ID and state, a PNG, and its `clip.cfg` into the chosen folder. Review the output before adding it under `game/assets/sprites`. The existing pickup atlas and available fallback art continue to load.
4. Combat rehearsal exposes collision, companion and boss settings. Choose an original boss, start at Phase 1 or Phase 2, or rehearse the full entrance. Use Hitboxes and Step tick to inspect the body or active special. Adjust the original boss collision radius and projectile origin in tuning. The attack timeline and locked shapes come from the combat implementation. Original boss and meteor drawings are development visuals that can be replaced per state and attachment.
5. Projectiles uses live game shots against a stationary or moving target. Backgrounds shows two portrait ratios. Assign textures using the stable IDs under Backgrounds in Assets & animation.
6. Save tuning keeps a validated `tuning.json` in the draft workspace. Import tuning previews a preset, Export tuning writes a portable JSON file, and Defaults resets the current preview. Reopen the Studio to load the saved tuning again.

The [development plan](DEVELOPMENT_PLAN.md) records which areas still need artwork or balancing decisions.

## Flight pose and terrain attachments

- `flight_pose.gd` uses simulation fire ticks for recoil and a separate phase per crew slot for hover and bank. Authored state clips keep their configured pivot and size. The projectile originates at the combat anchor even when the body offsets for animation. Cosmetic shot age comes from its spawn tick and never enters the hit test.
- Original fallback enemy fins and animal wings animate independently of the body. The existing authored `death` clip takes precedence over the procedural smoke. The Rush pose falls back to a raised-weapon drawing when a Guardian has no authored Rush clip.
- `biome_terrain.png` is a local atlas of the procedural foreground strips. Columns follow Forest, Canyon, Frost, Volcanic and Abyss. The two rows contain far and near strips. Backgrounds in Content Studio and live flight call the same painter. Existing `sky_<zone>` overrides continue to use vertically tiled art.
- Rebuild the terrain atlas with `godot --path game --script res://scripts/dev/bake_biomes.gd` under a graphical display, then let Godot reimport the PNG. The canvas and the bake use the same cell size, pivot and biome order.
