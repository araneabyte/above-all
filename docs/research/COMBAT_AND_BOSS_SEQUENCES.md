# Research deep dive: combat and encounter director

Research date: 2026-12-02. Source baseline 1cd00fb0965832f8ac6d1f15556c9bb8b98fc45c. This supplements the 183-entry master inventory; it does not replace it. No new implementation or frame-counted measurement. Reference data is separate from runtime values.

## Original controls and wave structure

- [January 2017 basics](https://www.appspy.com/features/everything-about-everwing-part-1-the-basics/) confirms collection-centered scoring and five enemies in a complete row. A full clear automatically yields two coins.
- [January enemy guide](https://www.appspy.com/features/everything-about-everwing-part-2-enemies-and-bosses/) describes players destroying the edge targets to open a passage; this does not support treating a pre-existing empty lane as universal. The meteor/bird warning tracks before choosing its final lane. Companion contact does not kill the guardian.
- [May 2017 guide](https://manilamillennial.com/2017/05/22/everwing-101-how-to-play-bonus-tips-and-why-everyones-playing-it/) describes horizontal-only steering. Current Above All permits two-axis drag. Verify actual vertical movement limits across recordings; do not remove vertical control based on one guide alone.
- [Community locations](https://everwing.fandom.com/wiki/Levels) reports a location lasting three boss encounters, followed by a cloud transition. Current sky changes per boss. It also groups early, middle and late locations; exact selection weights are unknown.
- [Community monster roster](https://everwing.fandom.com/wiki/Monsters) describes increasing strength and velocity after bosses, and marked bellies as loot cues. Enemy type names do not independently establish unique aimed projectile attacks for normal elemental variants. Current fire/toxic/ice variants fire custom attacks; classify as original until corroborated.

## Source-backed encounter state machines (future engineering design)

Historical boss patterns: [AppSpy enemy guide](https://www.appspy.com/features/everything-about-everwing-part-2-enemies-and-bosses/), [community boss patterns](https://everwing.fandom.com/wiki/Bosses), [later-run advice](https://www.appspy.com/features/everything-about-everwing-part-5-quests-and-advanced-tips/). The following state identifiers and implementation design are original proposals. Durations, velocities, angles, HP and transition thresholds are unknown unless explicitly sourced.

| Above All boss | Proposed state sequence | Acceptance condition |
| --- | --- | --- |
| Storm Crown | telegraph → slow variable-size fan OR quick aimed shots → recover; late encounters add wider fan and wall rebound | Separate attack families; deterministic seed selection; aimed direction captured at specified firing point; no compulsory simultaneous attacks unless selected |
| Arc Weaver | 4 half-field sprays alternating sides → 3 full-field sprays alternating projectile counts → repeat | Each volley has distinct pose/tell; later sides can randomize; density increases from historical 3/4 to 5/6 where applicable |
| Fracture | descend → damage/death → split into two smaller bodies → recursive branches (up to three divisions/eight leaves) → final clear | Each descendant has distinct identity and collision; all required bodies gone before victory; aggregate damage never exceeds issued raid HP; no duplicate rewards |
| Hollow Regent | select two different spirits → spawn sequentially → independent attacks → targeted vortex; replace destroyed spirit before next vortex | Fire-like spirit aimed four-shot, wind-like spirit two slow horizontally tracking shots, water-like spirit gravity arc; summon lifecycle independent; later scheduling overlaps only if fair |
| Frost Spire | splitting snowball → bottom spike → ceiling spike → repeat (opening can vary) | Snowball wall contact creates smaller projectiles; falling spike has separate pre-impact tell; bottom spike bounds match danger |
| Winter Veil | retain existing original encounter while exact original sequence remains unresolved | Do not label current pattern exact Ice Queen replica |
| Iron Orbit | choose missile pair, descending side-drifting drone, or revolving weapons → recover/reposition | Drone contact and bottom explosion distinct; explosion approx half movement width in community description; positions and windups data-driven |
| Solar Labyrinth | original Above All boss | Explicitly original, not a missing historical boss |

Community reports later patterns from stage five, Queen from stage four onward. Treat these as provisional era-specific gates. Historical stage is a boss-ending segment, not an individual row. The current code uses six rows per boss; original row count not established.

## Implementation contracts

1. Encounter clocks: independent simulation ticks for enemy movement, shot emission, telegraphs, spawn director and pickups. A speed effect explicitly selects clocks rather than indiscriminately scaling everything. Pause must freeze simulation clocks; rendering remains separate.
2. Reachability: test lateral escape from each hazard combination given actual steering speed and radius. For dense rows, ensure an appropriately equipped player can break a route; test lower-level loadouts and avoid unavoidable sequences.
3. Reward sources: emit pickups from eligible enemies and bosses; separate direct row bonus from collected currency and independent kill analytics. The current timed random boost spawner and guaranteed empty lane need separate evaluation.
4. Damage: preserve exact, deterministic accounting on splitting bosses, periodic status effects and raid HP. Version the replay ruleset whenever gameplay changes.
5. Visual state: stable original object IDs, per-attack tells and sprite states. No original asset extraction or copying.

## Current source differences to resolve

At baseline, Guardian 7.5 shots/s, companions 3/5 shots/s, default shot 780 logical px/s, waves every 2.5s initially, boss every 6 rows, warning 1.25s with 35-tick final lock, meteor initial 490 logical px/s, rush 4s, raid 90s. These are Above All values, not historical measurements. Generic boss phase cadence and fragment protection differ from the documented patterns above. A specific initial spawn, speed, interval or damage ratio cannot be declared exact until measured or deliberately selected as original tuning.

## Footage evidence backlog

[2017-06-01 gameplay recording](https://www.youtube.com/watch?v=ersXc5JMO_o) was located with date/title metadata. No playable frame sequence was retrieved, so it has no verified timestamps or numerical observations here. Previously listed videos remain candidates, not observations. The 2018 analysis PDF could not be opened in this session; no measurements or claims derived from it. Historical AppSpy part three was not retrievable at the candidate URL. No video frame rates, sample coordinates, or timings were fabricated.

Use measurements.csv to register an actual accessible sample. Record several contiguous baseline segments before averaging; separate gear and speed effects. Distinguish projectile emission cadence from multiple simultaneous projectiles, world speed from sprite motion, warning start from lane lock, and stage index from row index. If frames remain inaccessible, implement a documented original approximation rather than labeling it recovered EverWing behavior.

## Batch 1 candidate implementation

See [Batch 1 gameplay candidate](BATCH_1_GAMEPLAY_CANDIDATE.md). Implementation targets are provisional and require consolidated validation; this does not close unknown historical timing measurements.
