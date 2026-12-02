# Progressive difficulty and revive response — discussion draft

Date: 2026-12-02. Status: PROPOSED / NOT FINAL / NOT APPROVED FOR IMPLEMENTATION. Owner clarified that this is brainstorming. No runtime configuration, game code, backend, economy, or replay changes authorized by this draft.

## Baseline direction

Endless ordinary Free Flight should progress through successive waves and bosses until defeat; no arbitrary standard-flight finish. Historical EverWing references describe increasing enemy durability and speed after boss encounters and increasingly complex boss attacks. Community reports later pattern changes and three-boss environment cycles. See [combat research](COMBAT_AND_BOSS_SEQUENCES.md) and [timing reference](../EVERWING_GAMEPLAY_REFERENCE.md). Exact original escalation coefficients, ceilings and encounter spacing have not been measured. Do not call a proposed curve the recovered original.

Current Above All flight-0.8.0 already escalates some enemy tiers, row timing, meteor cadence, and boss HP, with bounds, but several parameters flatten or use generic attack clocks. Existing Assist relief is an optional separate mode, not part of the original reference difficulty. Preserve original roster and offline-first behavior.

## Proposed flow (subject to owner review)

1. Start a fresh flight using the versioned baseline difficulty for the current stage and selected loadout. No revive-based modification.
2. Advance the stage after bosses; enemy durability, movement speed, encounter density and attack complexity follow calibrated per-stage curves. Different axes may plateau at safe limits while progression continues through new pattern combinations.
3. On ordinary defeat, show results or the applicable optional revive choice. No revive means no revive modifier.
4. If a revive succeeds, restore a safe playable state with explicit protection and no immediate unavoidable collision. Keep the run's stage, rewards and counters.
5. If repeated revives satisfy a future agreed trigger, consider a single +2% challenge modifier relative to that stage's baseline, applied at the next safe encounter boundary rather than abruptly during an attack.
6. For a run without repeated revives, retain baseline multiplier 1.00. A proposed repeated-revive multiplier is 1.02, non-compounding by default. No +2% per death or per advertisement. Do not carry a penalty into fresh runs by default.

D(stage, run) = baseline(stage) × modifier(run), where 1.00 or 1.02 is a proposed modifier, not a verified historical EverWing rule or an approved configuration.

Illustration only: if a stage's calibrated enemy speed is 200 logical units/s, baseline remains 200 and the proposed modifier gives 204. Do not automatically multiply HP, speed, spawn density and cadence simultaneously: their compounded effect would be more than a nominal 2% overall challenge. A 2% speed increase corresponds to dividing an affected interval by 1.02, not increasing the interval.

## Open decisions

- Meaning of repeated revives: two in one flight, several in one flight, or across recent flights? Prefer run-local count to avoid persistent disadvantage. No threshold approved.
- Which axis receives 2%: movement, durability, or pacing? Need measurement and playtests; no axis chosen.
- Whether modifier persists until run end, expires after an encounter or is opt-in. No duration approved.
- Interaction with Assist, timed trials and raids. Keep official/competitive rules fixed; revived or modified attempts should not silently share clean-score rankings.
- Revive source: free or rewarded continuation must use the same gameplay policy. Never use advertisement views, purchase history or predicted spending as difficulty inputs. Disclose any extra challenge before accepting continuation; don't create a feedback loop to induce more revives.
- Baseline scaling coefficients, pattern transitions, minimum warning/reaction windows, and late-stage reachability remain research items.

## Future acceptance checks (not executed)

- Normal run and fresh run after a revived run reproduce the same baseline at equal seed, loadout and stage.
- Long endless simulation progresses beyond early bosses; no overflow, unsafe projectile density or runaway entity allocation.
- Repeated revives, if approved, affect only designated parameter and cannot exceed the declared modifier cap; no modification before a safe encounter boundary.
- Recovery clears immediate hazards without granting duplicate rewards.
- Replay records include any permitted continuation events and ruleset parameters; ranked integrity remains intact.
- No network requirement, forced ad, purchase or hidden persistent difficulty penalty.

Implementation requires explicit later approval, measured or explicitly chosen original baseline tuning, a deterministic test plan, and a new combat ruleset if rules change.

## Reference clarification

Owner clarified that Block Blast refers to advertising/revive placement, not difficulty. See [separate advertising draft](AD_REVIVE_FLOW_DRAFT.md). EverWing remains the gameplay baseline; both drafts are unapproved.
