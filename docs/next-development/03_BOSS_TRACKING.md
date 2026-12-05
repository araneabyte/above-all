# 03 — Dodgeable boss tracking (P0)

## Goal

Boss attacks remain challenging but must not perfectly follow the Guardian until impact. The owner specifically identified excessive tracking accuracy as a source of difficulty. Apply changes to actual attack scheduling/collision, not merely visual markers.

## Targeting phases

| Phase | Required behavior | Provisional target |
|---|---|---|
| Tracking | Gradual, delayed, bounded following | 0.8 s |
| Lock | Fixed final danger geometry, no following | 0.5 s |
| Impact | Strike exact locked geometry | Attack-specific |
| Recovery | Readable opportunity before next attack | 0.6–1.2 s |

Values are tuning targets, not universal hard requirements. Adapt to each attack's established timing and movement. Bound tracking speed and acceleration, sample/delay target movement deterministically, and ensure ordinary Guardian movement can outrun or escape a tracking marker. Use logical playfield units and deterministic ticks, not render frames or wall-clock time.

Once locked, positional attacks must not reacquire or drift toward the player. Fixed sweeps, moving physical hazards and deliberately directional attacks may continue along their committed path; warnings must represent that path accurately. Homing hostile projectiles need finite turn rates, with no instant U-turn or teleporting acquisition. Preserve non-targeted mechanics where tracking is irrelevant.

## All 15 bosses

Inspect both phases and layered attacks of each boss. Preserve original signature identities.

| Boss | Review focus |
|---|---|
| Octopus | Tentacle impact marker follows slowly, locks exact zone |
| Tortoise | Neck-snap target/path locks before strike |
| Jellyfish | Offscreen dive and locked landing zone |
| Fat Dragon | Mouth sweep lane and committed coverage |
| Scorpio | Eruption targets and spike timing |
| Black Cat | Committed dash/slash path |
| Banana Capybara | Saliva targeting; retain nonlethal stun behavior |
| Frost Bear | Ice field and shatter geometry |
| Thornback Gorilla | Vine trap tracking and safe lanes |
| Thunder Butterfly | Wing pulse and layered lightning |
| Toxic Toad | Cloud placement and persistence |
| Radiant Axolotl | Bloom patterns, reduced-flash cues |
| Steel Porcupine | Rolling lane and committed movement |
| Astral Manta Ray | Gravity pull retains nondamaging behavior |
| Sonic Bat | Directional wave paths |

Use actual roster identifiers and existing implementation as authority for exact names and mechanics.

## Progression and fairness

- Early encounters are more forgiving regardless of randomized boss identity.
- Scale tracking aggressiveness and attack cadence conservatively with encounter count, within bounded fair limits.
- Preserve existing HP and signature attacks; no blanket HP nerf.
- Avoid layered combinations with no physically reachable safe route, including meteor overlap and movement restrictions.
- Keep existing warning contrast: red dashed tracking outline, solid lock outline, stronger active fill, or equivalent accessible cues.
- Do not fake a safe zone by showing a marker smaller than the actual danger area.
- Arcane Barrage retains its deliberate movement-lock trade-off; do not silently grant immunity.

## Validation

Test every boss in both phases, with damage enabled. Test stationary, delayed, reversing and edge-to-edge steering, locked targets, repeated attacks and overlapping hazards. Exercise early and later encounter scaling, both 480×854 and 432×936 portrait layouts, reduced effects and deterministic replay. Report actual safe-route results; protected rehearsals alone do not establish fairness. If an attack remains unavoidable, fix scheduling/geometry before delivery or explicitly record the blocker.
