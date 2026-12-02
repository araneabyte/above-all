# Above All 0.8.0 stabilization backlog

- Starting state on `main` was [a21fc3b9](https://github.com/araneabyte/above-all/commit/a21fc3b9d95a59bdb009a505ad2526b039c21232), v0.7.4.
- The first development batch is [2a9abb4a](https://github.com/araneabyte/above-all/commit/2a9abb4a6bbd37f73809d2eb86ad4cc78b7892d8). This handoff accompanies the follow-up batch.
- App version `0.8.0`, Android version code `12`, ruleset `flight-0.8.0`. Local files still use profile schema `1` with additive fields and load-time defaults. Source remains on `main`.

## Evidence this session

- Godot 4.7.2 headless boot and targeted checks covered combat, boss entrance and reward pacing, legacy progression and journal fallback, server-side raid replay, and the hangar and collection paths. These checks did not exercise rendering or touch on an actual phone.
- Seed 42 ran through all eight raid bosses for up to 900 ticks each. Each resulting replay matched. This covers deterministic execution, with full encounter clears and balance still open.
- The sprite fixture exercised two atlas cells, an overlay and metadata for frame duration, pivot, scale, and one-shot behavior. Art and music in the game are still original procedural assets.
- No hosted Supabase project was modified. The SQL fixtures, Edge requests, live replay worker and Android debug export were deferred. The execution environment reported missing Android build-tools.

## 2026-12-02 consolidated checkpoint

Owner reports all 11 smoke suites passed at c66c5d1 on macOS Godot 4.7.2. Ranked flight replay verified after 8478 ticks and six boss defeats. Automated smoke gate is complete for that source checkpoint; remaining acceptance work below is still open. The earlier intermittent ObjectDB warning did not appear in the supplied verbose shutdown. No cause established. See VALIDATION_LOG.md.

## P0 — device and saves

| Check | Evidence to collect |
| --- | --- |
| Android install and offline launch | Build one APK. With airplane mode on and no account, install, start a fresh run, finish a boss, spend coins, hatch, evolve, dispatch, claim, and restart. Repeat with a v0.7.4 save. |
| Interrupted writes | Kill the process around settlement, hatch, due expedition, and sync receipt persistence. Confirm surviving balances and duplicate prevention. The backup can recover the previous successful snapshot. |
| Offline privacy | Check that disabling local replay strips the primary and backup replay; verify Android sign-out, expiration, reinstall/backup restore, damaged ciphertext, and Keystore key invalidation. No PIN, recovery code, or bearer token belongs in the flight journal. |
| Touch and aspect | Verify drag, release, resume, safe areas, focus loss, viewport clipping, hall menus and skill button overlap on small and tall devices. Check motion toggle and low-DPI warning legibility. |
| Combat fairness | Play all eight trials and late flight stages. Tune usable dodge lanes, collision cores, meteor lock duration, armor windup, phase invulnerability, split fragments, hazard overlaps, and recovery reward attraction. |
| Performance and audio | Measure a dense rush, stacked boss attacks and long offline runs on lower-end Android. Inspect allocator churn, texture and atlas cache growth, remaining UI redraw work, and music transitions with rapid pause/resume. |

## P1 — game feel and progression

- Replace procedural assets and cues with finished original art and audio. Verify pivots, per-state timing, frame layering, stage-specific companion portraits, warning colors, and attack and death visibility.
- Review hatch/evolution and results animation on-device. Tune XP, egg odds and the score/coin gates, and decide how individual companion XP and traits should replace family-level XP.
- Balance expeditions, upgrades and milestones. Expedition elapsed time currently uses the local clock, so manipulated wall time can affect local rewards. The competitive wallet has a separate authority.
- Add enemy attack/recovery variety and more roster depth where playtests show repetition. Historical exact match for formation timing, attack probabilities, or hitboxes remains open.
- Expand bot samples across skill bands, seeds and platforms. Verify all replay paths, long-session storage growth and cross-platform determinism before ranking players. Treat current Assist weighting as provisional.

## P2 — staging and release

- Apply the candidate schema in disposable staging and exercise registration, PIN limits, recovery, logout, account switching, revoked sessions, practice receipt conflicts, replay abandonment and queue retries. Validate Android JNI and SDK behavior on hardware.
- Exercise parallel raid submissions and claims around final HP and deadline. Damage applied to shared HP is capped at remaining HP. Decide whether verified attempts that arrive after another contribution clears the raid should still qualify for rewards.
- Confirm production signing, upgrade/install path, Android export templates and store release requirements. A debug preset and script are present.
- Multi-device local wallet reconciliation, real-time social play, season scheduling, signed Android release, final media and optional rewarded-revive provider are open. Offline flight must continue to work if these services are unavailable.
