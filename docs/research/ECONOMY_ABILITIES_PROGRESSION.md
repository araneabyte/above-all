# Research deep dive: rewards, abilities and progression

Date: 2026-12-02. Supplemental historical references, not a runtime balance mandate.

## Scoring

[2017 basics](https://www.appspy.com/features/everything-about-everwing-part-1-the-basics/) establishes pickup-based scoring and immediate row bonus. [Official FAQ](https://www.playeverwing.com/) establishes crystal denominations. Separate pickup value, wallet award, score award, kill count, boss count, and XP events. Existing Above All adds HP-weighted kill and boss scores. Changing this requires versioned records, recalibrated unlocks and migration that never removes owned units or existing earned balances. Exact historical interaction between coin multiplier and score is unresolved.

## Weapon and companion effects

[Guardian formula](https://everwing.fandom.com/wiki/Guardians): community reports linear damage of 10 + 5×level, permanent cap 50 and temporary cap 70. The level 50 historical damage would be 260 and level 70 would be 360. These are historical units, not values to insert into the much smaller Above All HP scale.

[Skill table](https://everwing.fandom.com/wiki/Sidekicks/Skills) and [player calculation, October 2019](https://www.reddit.com/r/EverWing/comments/dfvzd5/) both report a 10-Hz companion cadence. They are community evidence, not independent instrumented measurements. At 60Hz this suggests a six-tick cadence. Preserve existing relative role DPS through separate damage tuning. Poison is a refreshing status that adds five single-shot damage units over two seconds, not stacking per hit. With sustained ten shots/s this implies 25% additional base DPS under the reported model; isolated impacts and rounding need verification. Implement via fixed-point remainder and per-target duration; do not reset accrued fractional damage on refresh. Distinguish normal, boss, hazard and loot targets. Full numerical findings are in reference_parameters.json.

[Official stacking and elements](https://www.playeverwing.com/): apply the second equivalent ability at half effect, even across different creatures. Use canonical effect keys; different abilities can coexist. Confirm elemental modifier once per hit, not twice for prismatic. [Skill table](https://everwing.fandom.com/wiki/Sidekicks/Skills) identifies distinct spread, slowing, freeze, treasure, attraction, timed buff and hazard-clearing families. They require dedicated status/trigger definitions rather than one generic role.

[Arcana-related spell catalog](https://everwing.fandom.com/wiki/List_of_Sidekicks): community distinguishes cloned companion spells by skill category: shockwave (damage), gradual time restoration, crystal spawning, two-second protected rush. Do not confuse that short rush with ordinary Rush Flower timing. Wild-card ability can trigger multiple spell categories. [Returning axe](https://everwing.fandom.com/wiki/Neve%3A_Guardian_of_Rage) reports 15× Nature damage per second and 50% charge refunded on catch; exact definition of damage basis and trajectory still uncertain.

## Progression and version conflicts

[Official FAQ](https://www.playeverwing.com/) gives first evolution with same creature at level 10, second at level 20; matching traits boost damage 25% and 60% at respective stages. The first-selected primary must already have the first matching bonus to continue it at the next evolution; second partner must share its trait but does not require the prior bonus. [Companion wiki](https://everwing.fandom.com/wiki/Sidekicks) lists cumulative XP gates at levels 10/20/30 of 21,400/62,800/125,800. It explicitly warns base damage column is not universally accurate, so use it only as a curve reference. [December 4, 2018 update](https://everwing.fandom.com/wiki/EverWing_Update_Log) adds later limit breaking up to level 50, egg slots, Dragonfruit and removal of trophies. Do not combine these automatically with 2017 progression; make later expansion optional. Current family-level XP and 100/200 evolution gate require a per-instance migration if pursuing the historical lifecycle.

## Quest timing

[Quest wiki](https://everwing.fandom.com/wiki/Quests) lists six ordinary route examples with duration/reward-weight pairs: 24h/10, 1h/1, 2h/4, 4h/8, 8h/16, 24h/48. Other routes historically require video; Above All must not gate offline content behind advertisements. Use original route names and tune the actual economy separately.

[Quest timing](https://everwing.fandom.com/wiki/Tips_%26_FAQ) and quest wiki describe time = base duration / (1 + sum of speed modifiers). For a one-hour quest with the double-speed guardian and one +25% companion, the reported formula gives 1600 seconds (26m40s), before considering duplicate rules. Two identical speed bonuses may require half-strength on the second; sources do not reconcile the quest formula with official duplicate-effect rule. Test both and choose one explicit original policy. Quest wiki presents more than one reward formula and unclear variables; no exact economy implementation target is justified. Snapshot loadout, modifier, seed, deadline and reward entitlement at dispatch.

## Raid lifecycle

[Official guide](https://www.playeverwing.com/) describes shared boss defeat as a precondition for claim. [Raid wiki](https://everwing.fandom.com/wiki/Boss_Raids) describes 60s attempts, one energy per attempt, recovery per 20min up to seven naturally regenerated units. Current Above All uses 90s. Historical pre-May-20-2017 exclusive loot threshold differs from post-update minimum reward share (10% vs 1% in community descriptions); choose a single era/policy, not a blended table. [FAQ](https://everwing.fandom.com/wiki/Tips_%26_FAQ) reports a general raid drop opportunity per 10,000 damage with 24% clover and 6% mushroom chances. [Boss wiki](https://everwing.fandom.com/wiki/Bosses) separately reports Queen drops on spirit defeat or 20,000 damage. Their interaction is not established, and literal thresholds are incompatible with current Above All damage scale. Preserve source-specific uncertainty, use original normalized raid economy and never restrict offline solo practice by server energy. Validate one-time claims and concurrent damage accounting in staging before release.

## Scope

This pass retrieved official FAQ text and historical/community indexed descriptions. Some source pages cannot be opened directly. No claims of measured engine timings, full historical roster, exact egg rates, or complete raid variant tables. No game code, database, assets, or save changes.

## Batch 2 source implementation

See [Batch 2 progression candidate](BATCH_2_PROGRESSION_CANDIDATE.md). Provisional normalized numbers, not historical exact economy. Legacy balances and ownership retained. No runtime test executed.
