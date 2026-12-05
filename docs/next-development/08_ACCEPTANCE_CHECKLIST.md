# 08 — Consolidated acceptance checklist

Implement first; validate once coherently after changes. Mark only observed results as passed. Record command, environment, commit, evidence and limitations. No APK rebuild.

## P0 — Survival and boss tracking

- [x] New eligible local run starts with exactly three hidden base lives.
- [x] Three separated unprotected damaging hits defeat the Guardian.
- [x] First two hits generate red vignette, short shake and 1.5-second protection.
- [x] Overlapping and continuous hazards cannot consume multiple lives during grace.
- [x] Shield, Rush, special survival abilities and existing nondamaging effects remain correct.
- [x] Boss defeat restores missing lives once; green cue; no excess or bonus-life reset.
- [x] Ordinary waves never regenerate base lives.
- [x] Existing revive, termination and new-run state transitions remain correct.
- [x] All 15 bosses retain signatures and both phases.
- [x] Tracking is bounded and delayed; lock stays fixed; geometry matches real damage.
- [x] Homing projectile turning is bounded where applicable.
- [x] Damage-enabled tests establish reachable safe paths in early/later encounters and layered hazards.
- [x] All 15 boss rotation behavior, explicit trials and legacy mode behavior preserved.

## Regression — power-ups, data and replay

- [x] Ordinary enemies do not fire in expanded local rules.
- [x] Boss summons, meteors, Rush, Laser, Barrage, Judgment and Ricochet remain functional.
- [x] Barrage movement lock and aggregate boss damage cap unchanged.
- [x] Judgment boss restrictions and Ricochet eligibility/capped payout unchanged.
- [x] Completed versus revived versus terminated records stay distinct.
- [x] Durable coin recovery and exactly-once settlement pass.
- [x] Existing ownership, balance and journal migrations pass.
- [x] New ruleset replays verify; archived replay fixtures still verify.
- [x] Online competition and verified raid contracts remain unchanged.

## P1–P4 — UI/UX

- [x] No player HP/life counter or pause/resume controls.
- [x] Score and coins visible; boss HP contextual; feedback readable.
- [x] Shake does not change controls or collision coordinates; reduced motion works.
- [x] Completed and terminated history/results reflect actual stored data.
- [x] Interrupted launch opens idle Home without forced results or combat restoration.
- [x] All six shortcuts open independent full-screen destinations.
- [x] Back, nested navigation, scroll restoration and drag-to-start work.
- [x] Character and companion previews/stats match actual data.
- [x] Purchase/upgrade/fruit transactions do not duplicate or change economy.
- [x] Quest, event, rank, raid states are honest and readable.
- [ ] Shared controls, safe areas, touch feedback and transitions are consistent.

## Evidence

- [x] Existing consolidated smoke suites run, plus new focused regressions.
- [x] New seeded replays and damage-enabled boss tests cover meaningful encounter paths.
- [x] Render gameplay at 480×854 and 432×936: hit one, hit two, grace, healing, death, warning tracking/lock/impact, results and idle Home.
- [x] Render representative Home destinations and nested progression screens at both sizes.
- [x] Inspect actual rendered output, not only generated screenshots or headless assertions.
- [x] Record desktop performance diagnostics if meaningful; do not claim device FPS from desktop.
- [x] Record physical Android touch/lifecycle/performance as pending if no authorized device or compatible installed build is available.
- [x] No new APK export, hosted deployment or player-data reset.
- [ ] Updated documentation, pushed `main` commit, verified remote SHA.


## Desktop evidence and remaining checks

The [validation log](../VALIDATION_LOG.md#2026-12-05--guardian-survival-and-boss-tracking) records the commands, rendered viewports and test cases. Safe-area calculations and simulated touch passed desktop checks. Physical device behavior, production wallet transactions and other hosted paths were outside the validation environment. The delivery report carries the verified remote SHA.
