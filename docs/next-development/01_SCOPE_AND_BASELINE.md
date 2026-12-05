# 01 — Scope and baseline

## Current known baseline

At `1dcd62bcabab3fc07bbea53ee13776476d3f3af0`, local gameplay uses `flight-0.11.0`; online competitive rules remain `flight-0.9.2`. Repository documentation reports 19 regression suites passed, 120 tested boss-order seeds, and 24 replay-verified flights. These are prior reported results, not validation of this new batch.

The owner observed that boss encounters remain too difficult, especially because target tracking is too accurate. Source inspection of `_take_hit()` in `game/scripts/combat/combat_world.gd` confirmed default fatal damage after existing protection branches.

## Preserve

- Seeded non-repeating rotations of all 15 original bosses; no boundary duplicate; stable warning/entrance identity; explicit raid and Flight Lab selection.
- Ordinary enemies use movement and contact, without regular projectile attacks in expanded local flight. Boss attacks, summons and meteors remain.
- Boss signature identities, current HP progression and encounter phases. Do not globally nerf HP or delete attacks in this batch.
- Existing deterministic replay compatibility, wallet and save migration, coin settlement, terminated/completed distinction and Ricochet qualification.
- No user pause or suspended-flight resume; interrupted runs return to idle Home with durable collected coins settled once. Developer-only Flight Lab controls remain.
- Existing live Home and six dedicated full-screen destinations.
- Existing original names, lore, art and code.

## Existing power-ups (retain verified mechanics)

| Power-up | Baseline |
|---|---|
| Storm Rush | Swept contact, 240/360 base ticks; boss gate and stored charge |
| Arcane Laser | Existing `blast`; 90 ticks, 85 logical px corridor; existing boss damage and encounter rules |
| Arcane Barrage | 180 ticks; movement lock; 13% aggregate max boss HP cap; companions and existing shots continue |
| Celestial Judgment | Instant eligible enemy snapshot; no boss damage or activation during boss lifecycle |
| Ricochet Bonus | Eligibility after three qualifying natural deaths; one token in eligible local unboosted run from wave 3; retained if missed |

Ricochet baseline provisional tuning: eight seconds, up to 40 bonus enemies, two coins each, maximum 80 coins. Do not rebalance these values without evidence or owner approval. Preserve the current overlap policy and existing other power-ups.

## Out of scope

Final asset production, elemental backgrounds, full projectile art redesign, economy overhaul, hosted deployment, APK build, major navigation redesign and unrelated feature expansion. Temporary effects necessary for damage, restoration and readable targeting are in scope.

## Versioning

New deterministic local ruleset required. Select a consistent version newer than `flight-0.11.0` after inspecting the current repository. Archive historical behavior and replay routing; do not modify online rules. Record the selected version and migration behavior.
