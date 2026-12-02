# Batch 1 — Gameplay replication candidate

Status: implemented source subset, validation pending. Parent 7ac66b3. Ruleset flight-0.8.1. Original historical sources in COMBAT_AND_BOSS_SEQUENCES.md; no claim of exact EverWing numeric fidelity.

| Scope | Candidate implementation | Remaining |
| --- | --- | --- |
| Attack | normal companions 6 ticks (10 Hz), rapid 5 ticks (original variant); swept projectile hits | guardian speed/cadence and DPS balance measurements |
| Movement | existing two-axis drag and speed retained | original horizontal bounds unresolved |
| Enemy director | five enemies, early gap/late distributed formation, explicit next spawn deadline, bounded progressive tier/speed | full roster, measured row cadence, formal reachability |
| Meteor | progressive interval/speed, track and lock; separate coincident double warning lanes | footage timings, device playtest |
| Boosts | 40% duration passive; beam destroys hazards on its visible lane, mushroom remains 10s, rush keeps independent cadence | exact original rush/magnet duration, overlap/loot balance |
| Bosses | separate fan/aimed, four half/three full arc sequence, two persistent distinct spirits, snowball/spike/meteor cycle, missile/drone/rotating volley; stage-specific intervals, late pattern complexity | true recursive Fracture split, exact ceiling spike, summon choreography, rotating weapon motion, historical Ice Queen loop |
| Progression | post-boss scalar escalation with safety caps; endless waves remain; location every three bosses | long simulations and tuning |
| Ruleset | client replay and candidate SQL flight-0.8.1; previous records not erased | staging migration and handling old queued attempts before rollout |

Existing economy formulas, coin balance, saved inventory, raid duration, Guardian RPG upgrades, and ad/revive policies unchanged. Local best still aggregates historical versions until Batch 2 score migration. A new ruleset must not be deployed to a live database without coordinating server verifier and in-flight older attempts. No production services modified.

Targeted test assertions added for cadence, wave stage, meteor lock, blast reach, fan/aimed sequence and persistent spirits; old split fixtures retained. No actual Godot execution in this session. Run tools/test_all.sh on owner Mac; visual and Android acceptance deferred to consolidated batch. Further implementation needed before claiming Batch 1 fully complete.
