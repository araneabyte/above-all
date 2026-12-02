# EverWing gameplay reference and parity targets

Research checkpoint: 2026-12-02. Above All baseline: a9890b7, ruleset flight-0.8.0. This document distinguishes historical reference evidence from proposed original tuning. Do not interpret current Above All constants as recovered EverWing source values.

## Evidence sources

- Official item and progression descriptions: https://www.playeverwing.com/
- Historical play guide, January 2017: https://www.appspy.com/features/everwing-the-complete-guide/
- Early arcade scoring and rows: https://www.appspy.com/features/everything-about-everwing-part-1-the-basics/
- Historical enemy/hazard/boss behavior: https://www.appspy.com/features/everything-about-everwing-part-2-enemies-and-bosses/
- Late-run acceleration: https://www.appspy.com/features/everything-about-everwing-part-5-quests-and-advanced-tips/
- Community item and skill details (version-dependent, lower confidence than official): https://everwing.fandom.com/wiki/Items ; https://everwing.fandom.com/wiki/Mushroom ; https://everwing.fandom.com/wiki/Sidekicks/Skills ; https://everwing.fandom.com/wiki/Tips_%26_FAQ
- Community boss and enemy detail: https://everwing.fandom.com/wiki/Bosses ; https://everwing.fandom.com/wiki/Monsters
- Footage candidates for future frame counting, not measured in this session: https://www.youtube.com/watch?v=Qjyr4L8uNX0 (2017 Spike encounter); https://www.youtube.com/watch?v=xTmWbZxsjxQ (later full run). Record version/date when sampling; do not merge different eras silently.
- Some community page opens were unavailable; the indexed text provided the cited details. A historical research PDF could not be retrieved and is not used as evidence.

## Combat timing comparison

All current distances use a 480 x 854 logical arena and fixed 60 ticks/s. Historical logical coordinate scale is not established.

| Parameter | Historical evidence | Current Above All | Proposed next action |
| --- | --- | --- | --- |
| Guardian auto fire | continuous; exact cadence unknown | 8 ticks = 7.5 shots/s; rush 4 ticks = 15/s | measure ordinary footage; distinguish visual trail from individual shots |
| Companion fire | community reports 10 shots/s | rapid 12 ticks = 5/s; other 20 ticks = 3/s | candidate base 6 ticks; preserve role DPS and rebalance HP rather than blindly multiply output |
| Projectile speed | not measured | 780 logical px/s (default) | measure displacement as fraction of viewport height/s |
| Steering | drag follows finger; exact speed unknown | 1740 px/s, rush 2200 | measure drag responsiveness and latency; maintain replay movement constraints |
| Enemy rows | five monsters; tougher and faster later | 5 enemies in 6 lanes, 1 empty lane; 150 ticks (2.5 s), reduced after bosses | test whether automatic gap removes the need to shoot an escape opening; preserve fair dodge path |
| Normal enemy tiers | community lists 12 normal and 4 elemental health tiers | tier increases every three waves, capped 14; HP 2+tier | use relative durability rather than literal HP from another damage scale |
| Enemy speed | escalates after bosses | normal 104+9*tier px/s | isolate post-boss speed progression; tune alongside firing and wave cadence |
| Meteor | follows player then locks; ordinary bullets ineffective; clear escape path | 75-tick warning; lock final 35 ticks; initial 490 px/s, max 690 | measure tracking/lock/fall; verify simultaneous warnings cannot block all escape paths |
| Meteor interval | exact unknown | 420 ticks initially, later minimum 240 | measure stage-by-stage; avoid false exact parity |
| Boss attack timing | patterns accelerate in later encounters | phase one 108 ticks, phase two max(72,90-boss_count); 24-tick tell | separate pattern-specific cadence from phase and encounter scaling |
| Mushroom | community 10 seconds | 600 ticks, doubled bullets | already matches base duration |
| Clover | official +1 bullet level to 70 | +1 to 70 | retain |
| Magnet | all items pulled; duration not established | 360 ticks, wide radius | measure original duration and item attraction |
| Rush Flower | official invulnerability and enemy clearing; duration unknown | 240 ticks, 48-tick accelerated rows | sample duration, screen scroll, drop retention and boss interaction |
| Speed Rush | historically purchased start boost; community reports 40 waves and first boss skip | free 360-tick pickup | intentional F2P adaptation; consider earned long-run boost only after economy review |
| Arcane Blast | laser clears enemies and meteors | 90 ticks, global clear and periodic boss damage | verify visual footprint matches actual effect; no invented original duration |
| Time Freeze | temporary slow; community booster wording suggests additional speed change | 360 ticks, movement rate 0.45 | distinguish booster from companion passive; don't assume both affect same entities |
| Poison | community 2s, total 5x shot damage, refresh not stack | 90 ticks, flat 1 damage each global 30 ticks | use deterministic fixed-point/tick accumulation and separate enemy/boss support |
| Chilling/charm | community 35%/50% enemy movement reduction | one frozen status at 50% speed | separate distinct effects; ordinary slow aura must not slow item falling or boss shots unless justified |
| Power shot / snow cone | community periodic 5s projectile with obstacle-clearing ability | no direct equivalent for these skills | original companion variants with distinct cadence and fair effects |

## Boss behavior gaps

Historical descriptions support patterns, not exact projectile velocities or time intervals. Retain original Above All identities.

| Reference | Current analogue | Gap to address |
| --- | --- | --- |
| Monster King | Storm Crown | distinct slow cone and fast aimed burst, vary pattern choice; later rebound and projectile density |
| Mildred | Arc Weaver | alternating half-screen sprays followed by repeated full-width bursts; later vary sides and count |
| Fluffy | Fracture | original moves down, dives and recursively divides after defeat; current half-HP fragment protection is a different mechanic. A genuine split encounter requires aggregate health/damage accounting and raid verification changes |
| Monster Queen | Hollow Regent | distinct persistent summon roles with independent aimed, tracking and falling projectiles; replacement summon when destroyed, marked vortex |
| Spike | Frost Spire | alternating snowball split and upper/lower ice hazard sequence; current seeds/meteor are simplified |
| Ice Queen | Winter Veil | exact historical sequence not established; keep current original fight until footage supports refinement |
| Dr. Mekaniak | Iron Orbit | aimed missile pairs, drifting drones with explosion zones, rotating hazards and position changes |
| No historical equivalent verified | Solar Labyrinth | retain original encounter |

## Scoring and drops

2017 guide describes collection-driven score, with a direct two-coin reward for a complete five-enemy row. Community item table assigns 1/10/20/40 score and corresponding coins to collected coin/crystal denominations. Reward-marked monsters are item sources. Exact version-specific drop weights, whether all enemies may produce ordinary coins and full score/coin multiplier interactions need further verification.

Current source instead credits 10 x maximum HP per normal kill, 5 x maximum HP per clear, boss maximum HP x 10, and a separate 3-coin pickup for row completion. A random boost appears every 210 ticks independently of kills. This substantially changes incentives compared with collection-driven play. Prioritize an independently defined economy migration: collect-to-score, direct row reward, source-aware item spawning and separate analytics for kills. Revisit character unlock thresholds, local records and server leaderboards before applying changes. Do not erase existing player progress.

## Footage measurement protocol

Use genuine public gameplay recordings with known playback speed, no edits in the sampled interval. Record video URL, timestamp range, frame rate, Guardian/sidekick build and stage. Measure repeated muzzle emissions, enemy row leading edges, meteor warning onset/lock/entry, boss tell/emission intervals, pickup start/end and reward fall. Normalize speed by visible playfield width/height per second; convert seconds to 60 Hz ticks. Use medians and ranges across multiple samples rather than one frame. Mark obscured or variable cases unknown.

Implementation order: (1) measure cadence and scoring, (2) deterministic attack and drop rework, (3) safe obstacle sequencing and post-boss difficulty, (4) boss-specific attack state machines, (5) companion effects, (6) consolidated replay/economy/Android tests. Keep offline flight complete, avoid paid boosts, retain original media and IDs. Any combat-affecting change requires a new ruleset and synchronized candidate SQL/server verifier. No gameplay changes or runtime tests in this documentation checkpoint.

The cross-system [mechanics master reference](EVERWING_MECHANICS_MASTER.md) inventories broader gameplay, RPG, raid and offline requirements. This file remains the current-value/timing comparison.
