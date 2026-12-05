# Above All flight 0.11.0

## Encounters and replay

Free Flight and Assist take their boss sequence from a seeded shuffle of the 15 original bosses. The next rotation excludes the final boss of the preceding rotation from its first position. Announcements and entrances read the same selected slot. HP progression uses the number of defeated bosses and existing archetype adjustments. Offline boss trials and Flight Lab choose the requested boss directly.

Ordinary formations use movement and contact. Existing boss bolts, summoned attacks, and meteors retain their behavior. The red telegraphs use the regions calculated by the attack scheduler. Tracking uses dashed outlines, locking uses solid outlines, and the damaging frames use a stronger fill. Elemental art still identifies each attack.

Replay configuration records the run seed and whether it began eligible for Ricochet. Separate seeded random streams drive boss rotations and special drops. The local verifier retains the older rules for archived replays through `flight-0.10.3`. The online issuer, ranked verifier, and verified raids still use `flight-0.9.2`. Expanded local rewards never create a competitive submission.

## Power-ups

| Power-up | Behavior |
| --- | --- |
| Storm Rush | Existing swept contact, movement and attack suppression. The two saved variants retain their 240- and 360-tick base durations and existing duration modifiers. Boss encounters lock Rush and retain stored charge. |
| Arcane Laser | Existing `blast` effect with a temporary vertical-core orb. The 90-tick duration, 85 px base corridor, immediate 15-damage boss sweep, periodic 3-damage boss pulses and existing immunity, hazard clearing and encounter gates remain in force. |
| Arcane Barrage | Automatically locks movement for 180 ticks (3 seconds) at the point of collection. The fan and impact effects show the hits. Every six ticks it kills eligible ordinary enemies and summons, including later entrants. Valid upward rays may damage the boss up to the floor of 13% of max HP in total. Phase protection remains active. The Guardian stops normal fire while companions and existing shots continue. Hostile shots and meteors stay dangerous. |
| Celestial Judgment | Immediately snapshots eligible ordinary enemies and strikes their positions. Later entrants, protected encounter parts, bosses and meteors are unaffected. Boss lifecycle states block drops and collection. |
| Ricochet Bonus | The next eligible local unboosted flight after three qualifying deaths can receive one token from wave 3 onward. Missing it keeps eligibility. Collection resets eligibility in the same journal commit that saves the active flight. |

The **provisional** special drop rate is one draw in 32 per ordinary wave from wave 3, split evenly between Barrage and Judgment. An eligible wave reserved for the Ricochet token skips that draw. Ricochet starts an eight-second sequence with four one-hit targets every 48 ticks. An ordinary hit can start a chain of up to three jumps within 185 logical px. Each bonus enemy yields exactly two coins, with at most 40 enemies and 80 coins per activation. Remaining earned bonus coins settle automatically on expiry. Bonus coins contribute no score, charge, XP, or loot multipliers. Ordinary wave and boss scheduling waits for the sequence to end.

Storm Rush, Arcane Laser, Arcane Barrage and Ricochet take turns. When pickup positions overlap, the first eligible activation served by the existing pickup order wins and other tokens remain uncollected while blocked. Judgment can resolve alongside another power outside an encounter or Ricochet. Double Shot continues to time out normally while Guardian fire is suppressed. Magnet, Shield, Freeze and existing projectile effects keep their established behavior. Barrage grants no immunity of its own.

## Run lifetime

End flight, Back, backgrounding and closing terminate an active flight. Returning opens idle Home. Flight Lab retains its debug stepping and pause. A finalized natural death without a revival increments completed games and Ricochet progress. A later death after a revival preserves its prior reward rules and is recorded as a revived finish. Trials, tutorials and online runs use their own records and wallet rules.

The local journal saves a unique run ID at start, a changed coin balance at up to 12-tick intervals, a heartbeat every 600 ticks, and a synchronous checkpoint for Ricochet collection and orderly termination. Force-close recovery settles the latest durable checkpoint as Terminated. It never restores combat. A hard interruption can lose coins from the current interval before they reach disk. Settlement and receipt updates use the journal's atomic replacement and backup path. Terminated runs preserve checkpointed coins and history and grant no competitive record, progress toward Ricochet, or unearned rewards.
