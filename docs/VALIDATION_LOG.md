# Validation log

## 2026-12-01 — v0.0.1 foundation
- Source: b1f54b598b0e1ef8f32a7a6741933760f249a21a.
- User-provided macOS terminal evidence: Godot 4.7.2, Apple M1 Max, OpenGL Compatibility; project starts without reported runtime errors.
- Command: `/Applications/Godot.app/Contents/MacOS/Godot --headless --path game --script res://tests/foundation_smoke.gd`
- Result: PASS: foundation smoke tests.
- Verified by that suite: run phase transitions, pause/defeat tick behavior, steering target clamp, seeded background repeatability, reset. Manual touch, visual behavior, resizing and Android remain unverified.

## v0.0.2 core combat
- Implemented fixed-tick auto-fire, five-enemy rows with a seeded gap, reward-marked enemies, health and hit flashes, drops, score and run coins, meteor warning/spawn, fatal enemy/meteor contact, session best and retry.
- Proposed tuning: 60 ticks/s, 8-tick shot interval, 150-tick row cadence, 420-tick meteor cadence, 75-tick warning. These are not authenticated EverWing values.
- Combat smoke suite written; not executed yet. Run foundation and combat suites against the new commit and manually play. No claim of validated fairness, complete parity or Android support.
- Deferred: enemy projectiles, boss phases, boosts, permanent wallet, audio, clean/assisted score eligibility, full encounter catalog and persistence.

## v0.1.0 consolidated prototype
- Owner requests implement before testing; no intermediate runtime validation requested.
- Added source for seven boost pickups, seven rotating boss patterns, hostile projectiles, enemy variants, four free character archetypes plus gated premium, eight companions, local wallet and progression, egg hatch/evolution, quest timer, fixed Assist and separate best, menu and HUD.
- New tests cover boost expiry, hazard clearing, boss spawn/defeat rotation, second chance, idempotent local settlement, score-gated unlock, loadout, hatch, quest and save reload. Runner executes three suites once.
- No consolidated execution yet. Local save and UI behavior, difficulty, reachability, Android, full historical mechanics and production systems are unverified.
- Simplifications: seven boss patterns rather than exact historical attacks; per-family evolution; quest timer without character lock; static Assist; provisional prices and balance. Online integrations and final assets/audio remain open.

## 2026-12-01 — v0.1.0 consolidated execution result
- Tested source: f83ef643917116bb8890208458306a7f7b317496 (owner terminal reports fast-forward to f83ef64).
- Environment: owner-reported Godot 4.7.2 on macOS, Apple M1 Max.
- Command: `bash tools/test_all.sh`.
- Reported output: PASS: foundation smoke tests; PASS: combat smoke tests; PASS: progression and boss smoke tests; PASS: all consolidated smoke suites.
- Result: 3/3 smoke suites passed, based on the owner-provided terminal transcript, not an independently executed run by the assistant.
- Covered: run-state transitions, steering clamp and seeded backgrounds; initial auto-fire, enemy defeat, bonus pickup and no duplicate collection, enemy/meteor collision, meteor warning timing, deterministic row generation and retry reset; attack pickup, multishot activation, rush clearing and expiry, seven boss spawn/defeat cycles, second chance, local settlement deduplication, premium purchase, duplicate-slot rejection, earned egg hatch, quest timing/claim and save reload.
- This supersedes the earlier pending execution note for this exact source. It does not establish full parity, complete boss attack behavior, all boost combinations, manual GUI interaction, touch behavior, Android support, final art/audio, performance, or production/backend readiness. No game code modified by this validation record.

## v0.2.0 source checkpoint
- Consolidated expansion requested after v0.1.0 test pass. Added new advanced smoke suite and included in single runner; no intermediate user testing requested.
- Implemented prototype-level combat, crew/progression, local adaptive relief, procedural presentation and collection additions described in tracker. Original procedural assets require visual review. New prices, odds, durations and patterns are proposed tuning; not measured EverWing values.
- Runtime pending. Four suites must be run on the consolidated commit. Final sprites/music, complete parity, Android and online services remain unverified/open.

## 2026-12-01 — v0.2.0 consolidated execution result
- Tested source: 99af869369037887405e1b380057ea9e5f0800fc (owner terminal reports fast-forward to 99af869).
- Environment: Godot 4.7.2 on owner's macOS development machine.
- Command: `bash tools/test_all.sh`.
- Reported output: PASS: foundation smoke tests; PASS: combat smoke tests; PASS: progression and boss smoke tests; PASS: advanced mechanics and adaptive progression tests; PASS: all consolidated smoke suites.
- Result: 4/4 suites passed according to owner-provided terminal transcript; not independently executed by the assistant.
- New tested paths: bounded Assist relief and Challenge independence, echo and returning-blade activation, coin specialist scoring, telegraphed hazard activation, legacy inventory migration, same-stage evolution, quest crew restriction and release, procedural sprite generation and valid hatch IDs. Earlier three suites passed again.
- No game source modified by this validation record. Full historical parity, visual/audio quality, interactive GUI, Android, balancing, complete boss/character abilities, security and online services remain unverified. Tracker row statuses remain conservative.

## v0.3.0 source checkpoint
- Expanded original offline mechanics, local replay capture and deterministic bot, provisional run-summary outbox, records UI and draft backend contracts. Eighth boss is original, not evidence of eighth historical boss. New tests authored but not executed.
- Five consolidated suites expected; runner now rejects missing success markers and reported script/parse errors. No independent runtime or device validation. No live backend, final anime assets or production release.

## 2026-12-01 — v0.3.0 consolidated execution result
- Tested source: 188a3452e38cb89a4f5d65a5b66b9407e27370aa (owner terminal reports fast-forward to 188a345).
- Environment: Godot 4.7.2 on owner's Mac. Command: `bash tools/test_all.sh`.
- Result: 5/5 suites passed according to owner-provided terminal transcript, including foundation, combat, progression/boss, advanced mechanics/adaptive progression and replay/economy/offline systems. The assistant did not independently execute these tests.
- Bot sample: score 760, coins 20, energy 0, wave 6, bosses defeated 0, 863 ticks (14.38 seconds at 60 Hz), defeated true, peak entities 42. Single seeded sample, not a performance benchmark or proof of balanced difficulty.
- Hatch sample: 5000 trials, common 1967 (39.34%), rare 2296 (45.92%), epic 737 (14.74%). Target 40/45/15%; all pass configured smoke tolerance.
- New suite exercises seasonal rush, matching passive stacking, split boss fragments, deterministic bot replay, altered result rejection, provisional outbox persistence, local replay consent/deletion and hatch distribution. No proof of production anti-cheat, full gameplay coverage or real server synchronization.
- No gameplay source changes in validation record. Manual GUI/audio/touch, sustained performance, Android export, all boss patterns, final artwork and live backend remain open.

## v0.4.0 source checkpoint
- Added candidate Supabase database/Edge source, local Godot API adapter and receipt rules, database smoke fixture and sixth Godot suite (six seeded bot runs).
- No hosted database identified for Above All; no migration or Edge deployment attempted. No database, Edge, or v0.4.0 Godot execution evidence. Explicitly practice-only unsigned client events; no authoritative credits from local runs. See BACKEND_STAGING.md for blockers.

## 2026-12-01 — v0.4.0 consolidated execution result
- Tested source: 77a059adcbc7b2eeaf8069259fcae1d887f45c9a (owner terminal reports fast-forward to 77a059a).
- Environment: Godot 4.7.2 on owner's Mac; command: `bash tools/test_all.sh`.
- Result: 6/6 Godot suites passed, according to owner-provided terminal transcript. Assistant did not independently execute them.
- New suite covers credential formatting (including leading zero PIN), rejected plaintext endpoint and secret key, unauthenticated transport guard, receipt copying, retained conflicts, acknowledged-event filtering and deterministic replay verification across six seeds.
- Multi-seed bot sample: six runs, total score 5685, average score 947.5, peak entity count 51. Earlier single-seed sample unchanged (760 score, 20 coins, 6 waves, 0 bosses, 863 ticks, peak entities 42). Hatch sample unchanged: common 1967, rare 2296, epic 737 of 5000. These are smoke samples, not a device performance benchmark or proof of balance.
- SQL smoke, database grants and RLS behavior, Edge runtime, hosted authentication, concurrency, network integration, secure session persistence, authoritative run issuance and settlement, real raids/ads, GUI, final assets and Android remain unvalidated. No hosted project modified. No game or backend source changed by this documentation update.

## v0.5.0 source checkpoint
- Added optional online panel, account-bound receipt persistence, fixed starter online Challenge, trusted replay queue/worker candidate and Android debug export preset. No live service or device build executed. Seven consolidated Godot suites authored, pending execution. Final assets, secure persistent sessions and raid contributions remain open. See INTEGRATION_V050.md.

## v0.6.0 source checkpoint
- Owner asked to continue before v0.5.0 validation. Reconstructed malformed candidate SQL (duplicate replacement text and damaged dollar delimiters); source structural checks only. Added raid-tagged attempt, trusted boss damage computation, transactional capped shared HP update, account-scoped durable replay state, new local and SQL tests. No Godot v0.5/v0.6, SQL or live execution evidence. No hosted database modified. See RELEASE_V060.md.

## 2026-12-01 — v0.6.0 partial execution and targeted fix
- Owner tested cb073da8a6d572101e999ba6ada9945bbf92cd34 on Godot 4.7.2. First six suites passed; integration_smoke failed to parse because constant Panel shadows the native Panel class at line 5. Raid suite was not reached. Bot sample and hatch counts unchanged; six-seed total score 5685, peak entities 51.
- Targeted repair: rename alias to OnlinePanelScript, explicitly type online panel/client with their script types, and extend integration smoke to instantiate actual main scene with temporary profile path and start offline practice. No balance, SQL, or network behavior changes. Re-run consolidated tests; fix is not independently executed. Backend and Android remain unvalidated.

## 2026-12-01 — v0.6.0 consolidated retest
- Tested source: 73ddc12441c58eb04aa6cc778965511a9fb10d22; owner reports fast-forward from cb073da and runs bash tools/test_all.sh on Godot 4.7.2 (macOS).
- Result: all 8 Godot suites passed according to owner-provided terminal output. Previous native Panel naming conflict resolved. Assistant did not independently execute the tests.
- New passing suites cover account-bound practice sync and receipt persistence, trusted starter replay validation and tampering rejection, standalone online panel and gameplay scene initialization, practice startup without network, actual boss damage excluding overkill, trusted computed boss damage, account-scoped durable attempt reload, wrong-attempt refusal, receipt persistence, replay removal and discard.
- Prior six suites passed again. Single-seed score 760, coins 20, wave 6, bosses 0, ticks 863, peak entities 42; hatch counts 1967/2296/737 of 5000; six-seed total score 5685, peak entities 51.
- No gameplay/backend source changes in this documentation checkpoint. PostgreSQL fixtures, Edge API, worker process, actual server auth and raid transactions, network concurrency, security review, GUI/touch/audio, final artwork and Android export/device tests remain pending. No hosted project modified.

## v0.7.0 source checkpoint
- Presentation and asset import pipeline, bounded effects, experimental comparison bot and ninth suite added. Android debug preset bumped; no build performed. No competitive ruleset or backend changes. Source only; no new runtime evidence. See PRESENTATION_V070.md.

## v0.7.0 design refinement
- Owner requested less generic game design. Reworked home hierarchy, theme, celestial chart decoration, crew dialog and labels; preserved offline/online actions and combat rules. Expanded existing visual smoke suite. Not runtime-tested; no final art or device screenshot. No backend changes.

## v0.7.1 boss pacing checkpoint
- Owner reported abrupt boss arrival. Added 90-tick alert, retreat/no reward for surviving enemies, 90-tick protected eased entrance, attack clock starts after entry, readable warning/name/phase/HP and impact flash, distinct palette and audio cues, 150-tick victory recovery with existing pickups. No full-screen interruption or ad influence. New ruleset boss-0.7.1; old saved replays are incompatible (not converted); existing candidate SQL seed issuance updated, not deployed. Added tenth Godot suite; v0.7.0 and v0.7.1 tests pending. No final art or visual/device validation.

## v0.7.2 boss scale checkpoint
- Boss sprite draw box increased from 124 to 240 logical pixels (half of arena width), collision radius 42 to 88. Fully offscreen entry, lower arena position, bounded drift, updated fragment and warning positions. Ruleset boss-0.7.2; old replays incompatible, candidate server SQL updated but not deployed. Tests expanded but not executed. Procedural art remains temporary.

## v0.7.3 visual proportion checkpoint
- Owner asked to use EverWing reference proportions rather than arbitrary scaling. Added docs/EVERWING_VISUAL_SPEC.md with public sources, approximate targets and limits. Boss draw box 384, visible fallback silhouette ~74% of playfield, core radius 132; Guardian 112×118, sidekicks 58×58, shared clamped companion firing/visual positions, distinct original boss fallback vector. Ruleset boss-0.7.3; old replays incompatible, candidate SQL updated but not deployed. No runtime or device validation.

## v0.7.4 flight and asset checkpoint
- Added Rush/Speed Rush mechanics, double-shot, magnet, beam blast, separate post-hit grace, pickup event and deterministic ruleset flight-0.7.4. Added original visual effects and state-based sprite attachments with fallbacks and 1–16 frame importer. Eleven Godot suites pending; no device/runtime/backend deployment. Previous replay versions incompatible. See SPRITE_ATTACHMENT_GUIDE.md.

## 2026-12-02 — v0.8.0 owner validation and fixture repair
- Owner terminal shows fast-forward to 0217d89 and Godot 4.7.2 on macOS. Foundation, combat, progression and advanced suites passed. systems_smoke failed at `split cleared`; six later suites not reached. Seed 42 sample: score 765, coins 60, wave 6, ticks 1200, not defeated, peak entities 31. Hatch counts 1967/2296/737.
- Source review: phase-two transition now protects the boss for BOSS_PHASE_TICKS; ordinary field clear preserves fragments. Replaced stale synthetic HP fixture with damage-driven phase change, explicit invulnerability/fragment-lock assertions, actual projectile kills, and exact cumulative damage check. No gameplay/ruleset/backend edits. Consolidated runner now continues through all eleven suites and reports failed suite names while retaining nonzero failure status.
- GUI launched with Apple M1 Max Compatibility renderer; owner observed warning `2 ObjectDB instances were leaked at exit`. Cause not identified; verbose shutdown diagnostic needed. New test fixture and runner pending owner execution; no Android validation.

## 2026-12-02 — consolidated v0.8.0 retest and ranked fixture repair
- Owner retested e619e32: 10/11 suites passed, including split boss, raids, visual smoke, boss pacing, boosts, replay/economy and online contracts. Only integration_smoke failed at `sample completes` and `trusted starter replay`. Six-seed total score 5820, max entities 42; three-seed comparison baseline 2649 vs candidate 2695, both 3600 ticks, replay agreement true, peak entities 39. These are smoke samples, not balance or device proof.
- Integration fixture used an unranked practice run truncated at 1800 ticks; the updated bot survived that interval. Replaced it with a server-spec-shaped ranked flight that completes naturally by defeat or the existing 18000-tick time cap. Tests independently issued config, actual unfinished replay rejection, completed replay verification and existing tamper checks. No changes to gameplay, ruleset, verifier acceptance logic, production data or backend. Pending retest.
- Verbose GUI log confirms main scene loaded and audio/renderer initialized, but ends before shutdown. It does not identify the previously reported leaked instances; shutdown diagnostics remain pending.

## 2026-12-02 — sprite renderer compatibility repair
- Source review found that the shared sprite layer painter accepted Node2D although the hangar SpriteView extends Control. Both extend CanvasItem. Generalized painter argument to CanvasItem, guarded failed atlas loading, and return false for missing base frames so procedural fallback remains visible. No changes to combat, imported clip metadata or replay rules. Runtime check with actual art and GUI shutdown remains pending; this is not a confirmed ObjectDB leak fix.

## 2026-12-02 — v0.8.0 consolidated validation passed
- Owner-provided macOS Godot 4.7.2 terminal output confirms fast-forward to c66c5d17687b0ca2da70564013efc2c0087ee21e and all 11 consolidated smoke suites passing. No independent assistant execution.
- Ranked replay sample: score 27631, coins 966, energy 6, wave 42, bosses 6, ticks 8478, defeated true, verification true. Six-seed simulation total score 5820, max entities 42. Three-seed benchmark baseline 2649 vs candidate 2695, both 3600 ticks, verified true, peak entities 39. Smoke samples only, not proof of balance or device performance.
- The supplied verbose GUI shutdown ends with accessibility teardown and no reported ObjectDB leak; earlier intermittent warning remains unresolved rather than conclusively fixed. Actual sprite rendering, physical Android touch/offline persistence, production signing, staging SQL/Edge/worker and live network verification remain open.
- Documentation-only checkpoint; no combat, save, replay, or backend changes.

## v0.8.0 presentation enhancement checkpoint
- New compact flight HUD separates score, coins, mode/wave and live boost countdown bars. Boss delayed health trail, bounded damage/coin/formation feedback, motion-aware steering lean and rush trail. Separate rate-limited coin and hit audio channels prevent routine cues from cutting off boss/boost cues. Explicit audio shutdown cleanup. No gameplay rules, economy, persistence or server changes; ruleset flight-0.8.0 remains unchanged. Expanded visual smoke coverage; runtime and actual visual quality pending. The prior 11/11 baseline was c66c5d1, not this new source.

## v0.8.0 minimal flight HUD correction
- Owner requested EverWing-style unobstructed flight. Removed persistent dashboard counters, boost timer bars and top panel; coin counter top-right, small pause top-left, boss-attached HP bar. Normal flight retains transient pickup effects, short coin feedback and visual tells; special timed encounter clock and ready-only active skill control preserve playability. Hidden score and wave values still persist and appear in results. Source-only update; no ruleset, save, backend or balance changes; visual smoke updated, execution pending.

## v0.8.0 profile-score HUD correction
- Owner clarified that normal flight should show profile, score reference and coins without visible pause. Implemented original local avatar emblem with previous mode-specific high score and earned coins. Hidden pause control; existing keyboard/focus pause and resume menu retained. Updated visual smoke assertions. Source-only change, no combat/save/backend rules changed; runtime and visual acceptance pending.

## Batch 1 gameplay candidate (2026-12-02)
Source-only changes: stage-aware tuning, five-enemy distributed rows, explicit row deadlines, meteor lock separation, companion cadence, swept shot collision, localized blast, duration modifier, distinct boss attacks, persistent spirits, ice/drone hazards, three-boss environment cycle. New ruleset flight-0.8.1; candidate SQL and replay tests updated together. No production deployment. No Godot runtime available in this editing session; all tests pending. Historical exact timing remains unmeasured. Recursive split/raid aggregate refactor remains open. Prior 11/11 result applies only to c66c5d1.

Batch 1 follow-up: Fracture root now transitions to recursive two/four/eight bodies; aggregate HP and actual damage conserved, no invisible root collision, no duplicate fragment score/loot; tests updated. Still unexecuted. Supersedes the earlier split-refactor-open note.

## Batch 2 progression candidate (2026-12-02)
Collection-based score, direct +2 row bonus, reward-marked loot, new skill families and two-second poison, 60-second raid, per-instance companion inventory/XP/traits/evolution, score archive, capped firepower, new quest routes with reward snapshots. Ruleset flight-0.8.2. Tests adjusted in source, not run. Existing legacy ownership/balances preserved through additive migration. No production deployment.

Batch 2 raid follow-up: candidate fresh schema adds authoritative one-energy attempt debit, natural 20-minute recovery/cap seven, and duplicate-charge fixture. Not deployed or executed. Legacy score/archive and inventory migration fixtures expanded.

## Batch 3 AIME candidate
Disabled-by-default local policy engine, signed config/cache candidate, test-only continuation, separate records and durable checkpoint settlement, opt-in in-memory diagnostics. Added 12th smoke suite; not run. No actual ads, provider key, production SQL or difficulty changes.

## Batch 4 source stabilization — 2026-12-02

Fixed profile structure validation/fallback, effective firepower cap, separate collection-score archive for future ruleset changes, retry-safe crew snapshot, continuation receipt order, close/reward synchronization, isolated foundation fixture and worker output checks. App 0.8.2 / Android code 13, clean combat ruleset remains flight-0.8.2. Added source-contract and timeout-bounded consolidated validation runner. Godot, ADB and database executables unavailable in the assistant environment; Above All is not configured in AppDateManager. Runtime and Android evidence pending. No production deployment. Prior 11/11 evidence pertains to old c66c5d1 only.

## Batch 4 import repair — 2026-12-02
Owner validation at fa8a15c: fast-forward succeeded, static contract passed (v0.8.2/code 13/flight-0.8.2), Godot 4.7.2 import failed while preloading profile.gd. Smoke/simulation/export gates did not execute. Source inspection identifies a reserved GDScript keyword used as the _create_instance parameter (`trait`); renamed parameter to `trait_index` without altering persisted "trait" keys or behavior. Import failure now triggers bounded direct dependency parse diagnostics to surface the underlying file/line. Runtime confirmation pending on the owner Mac. No ruleset, save schema, or backend deployment change.

## Batch 4 type-inference repair — 2026-12-02
Owner validation at fe2ab60: static contract passed; direct parsing passed for catalog, flight tuning, combat, replay, policy registry, policy store, revive director and online panel. Remaining reported parser errors: profile.gd:554 (rating inferred from untyped loop variable) and game_root.gd:129 (had_checkpoint inferred from dictionary value). Explicit int/bool declarations and integer conversion resolve the reported source constructs. No combat, storage or backend policy changes. Import also reported an ADB daemon connection refusal; Android export was not reached. Runtime confirmation, all smoke tests and APK export remain pending.

## Owner validation — 2026-12-02, 12:19 PHT

Tested commit `902747084a461138e0aab0daf7548882cf6f10d2` on macOS with Godot 4.7.2.stable.official.ed1daf0bf. Static contract and import PASS; all 12/12 smoke suites PASS (including AIME). Extended flight, Assist and raid simulations PASS. Ranked sample: score 602, coins 602, energy 5, wave 34, bosses 5, ticks 7918, defeated true, verified true. Flight comparison: three seeds, 10,800 ticks per policy, baseline score 650, candidate 757 (+16.46%), six candidate bosses, peak 52, verified true. Assist seeds 42/77 each 3600 ticks, scores 231/242, consistent true. Eight raid samples replay-consistent; seven victories (410 damage each), Iron Orbit impact defeat (368 damage). This is not proof of full balance or visual parity.

Android export FAILED: matching 4.7.2.stable android_debug.apk and android_release.apk templates missing from Godot export_templates directory; ADB connection refusal also reported. No new APK produced. Install matching templates via Editor > Manage Export Templates. Since the exact code already passed the full runtime gate, retry only `bash tools/build_android.sh` on the same code (documentation-only descendants are equivalent); verify output before installation. Physical Android QA, staging backend and real ads remain unverified/disabled. Owner manifest: build/validation/902747084a46-20261202T041954Z/manifest.json. No source changes needed for this checkpoint.

## Android export configuration repair — 2026-12-02
Owner retry at 96b5173 progressed past missing Android templates. Godot export now rejects disabled ETC2/ASTC texture compression. Enabled `textures/vram_compression/import_etc2_astc=true` in project.godot; existing Compatibility renderer, gameplay, ruleset and save data unchanged. Android export must be retried on owner Mac; no APK confirmed yet.

## Android debug export success — 2026-12-02
Owner terminal log confirms successful stash of local project settings, fast-forward to d4932f8, Godot 4.7.2 Android export, debug signing and export verification completion. APK path: build/above-all-debug.apk. Reported SHA-256: 9ee570e5c69b20c0a0483cae7fc6db3318774a70d8ddefc72b539558f6b0dfde. Missing project icon emitted an error message but did not block export; final icon/artwork pending. Runtime gate previously passed 12/12 at 9027470; subsequent code change enabled ETC2/ASTC import only. No independent APK inspection, installation, physical QA or production deployment confirmed. Preserve the local Git stash until its contents are reviewed. Next: device installation and offline gameplay/save acceptance.

## Android native audio crash — 2026-12-02
Owner log: debug APK installs and Godot main loop starts under emulator-5554 (Compatibility/ANGLE), but three launches terminate with native SIGSEGV (status 11); two captured backtraces are on AudioTrack in libgodot_android.so, same BuildId 379cc52e73d31af89517a529d3bbc6108b808986. Crash follows main loop start by ~3.7 seconds, consistent with the home WAV loop duration of 8 x 0.46 s. Existing _track used loop_end equal to the entire uncompressed PCM frame count; upstream issue https://github.com/godotengine/godot/issues/119778 reports inclusive decode at this boundary and validates an appended copy of the initial sample as a workaround. Add one guard frame while retaining the original loop end; original sound, settings, renderer, gameplay and save format unchanged. This is a targeted candidate fix, not yet confirmed on Android; symbolication not performed. Next: rebuild once, install over existing APK, verify foreground/process survives >=30 seconds and music loops, then gameplay and physical-device QA.

## Android startup recovery — 2026-12-02, 13:58 PHT
Owner built 5fe8d34 with Godot 4.7.2; export and debug signing completed. APK SHA-256: 969c768f2ee4fd6c607e0fbb3dc363186f17dfaadd6318d0731e58d5beb48663. First installation was blocked by ADB offline; reconnect succeeded, install -r returned Success, direct cold launch returned Status: ok (1081 ms). Subsequent owner screenshot at 13:58 shows Above All home screen behind Android's first-use fullscreen notice and pid 4635, surviving the prior ~7-second crash window. Startup recovery and initial menu render pass on emulator; sustained music/scene transitions, actual gameplay, offline saves and physical hardware still require acceptance. The 12/12 headless suites were run on 9027470, before the Android config and audio guard changes; do not describe them as a fresh run on 5fe8d34. No release approval. Added non-destructive local launch gate `bash tools/check_android_startup.sh emulator-5554` for 30-second foreground/PID validation and scoped evidence. It does not build, install, clear saves or touch TSKR.

## Android sustained startup — 2026-12-02
Owner executed f1ffefb checker on emulator-5554 using the existing 5fe8d34 APK. Cold launch Status ok (1824 ms); initial and final PID both 4923 after 30 seconds. mFocusedApp is Above All, mCurrentFocus is Android ImmersiveModeConfirmation (consistent with owner's earlier screenshot). Process stability passes; original strict focus gate returned FAIL because the Android fullscreen notice owned the window. This is a checker false negative for process survival, not an observed crash. Updated checker with bounded ADB readiness retry and separate process and focus checks; allow only that named system overlay with matching focused app, label unobstructed gameplay pending. No game code or APK changes. Corrected checker not yet executed on owner device. Evidence folder build/android-startup.J0RBr8. Manual gameplay/audio transitions, offline save and physical QA remain pending.

## Owner gameplay feedback correction — 2026-12-02
Candidate 0.8.3/code 14, ruleset flight-0.8.3. Rush and speed rush suppress guardian/companion attacks and clear existing shots/blade; dash preserves split fragments and boss spirits; blast applies bounded damage to split bodies. Normal boss HP first 325 vs 151, new progressive curve capped 16000; raid HP unchanged at 410. Lethal hits cannot skip phase two. Death 66 ticks vs 46, pattern-colored multi-burst and local shake, delayed global reward attraction (12 ticks); existing rewards and recovery duration retained. Cache sprite-state resolution including absent optional art. No measured FPS gain yet. No economy, inventory, ad or production deployment changes. Old score archive/checkpoint support remains; drain old online attempts and coordinate verifier before deploying new SQL. Regression assertions added; actual Godot validation and device gameplay pending. Exact boss pacing remains provisional.

## v0.8.3 consolidated owner validation — 2026-12-02
Exact tested SHA 7301a3f5155197f22a7c7b5f628ace3a19cd60c6, Godot 4.7.2.stable.official.ed1daf0bf, version 0.8.3/code 14/ruleset flight-0.8.3. Static contract and import PASS, all 12 smoke suites PASS, extended flight/Assist/raid simulations PASS, Android debug export/signing PASS. Ranked sample score 139, wave 12, bosses 1, ticks 3365, verification true (previous 0.8.2 sample score 602, wave 34, bosses 5, ticks 7918); difficulty is materially higher in this sample, human balance not established. Extended three-seed comparison baseline score 470/10565 ticks, candidate 613/10800 ticks, six bosses, peak 48, verified true. Assist seeds 42/77 scores 201/209, damage 715 each, consistent true. All eight raid replays consistent; seven victories, Iron Orbit impact defeat (368/410 damage). APK build/above-all-debug.apk SHA-256 9160506ccaf2f57a74f22fc8d4d1428ba69368dd2b7582024a837c7943ba8cef. Owner manifest build/validation/7301a3f51551-20261202T064042Z/manifest.json. Missing app icon and ADB refusal during export were non-blocking. Post-build adb install FAILED: emulator-5554 not found; new APK not installed/launched yet. Reconnect or start intended test emulator and install existing APK without rebuilding. Human rush, boss victory, audio and FPS acceptance, physical-device QA and staging backend remain pending. No production deployment or release approval.

## Native Mac lag feedback — 2026-12-02
Owner reports lag also in standalone Godot, so emulator-only explanation is insufficient. Presentation-only candidate: periodic flight HUD sync updates visible controls only; HUD redraws on changed values; short WAV themes precomputed at initialization (guard frame retained); procedural boss fallback frame cache deduplicated; coin polygon tessellation replaced by one cached texture with animated width. Optional local diagnostics: `Godot --path game -- --perf` prints FPS, average/max CPU physics and draw callback times, counts and entities every five seconds; these measure CPU callbacks, not GPU frame time. No combat/replay/ruleset, saves, audio content or backend changes. Native runtime and actual FPS improvement unverified; no APK rebuild needed for native retest. Startup initialization may take slightly longer.

## Owner feedback: boss attacks and offscreen homing — 2026-12-02
Candidate 0.8.4/code 15/flight-0.8.4. Cinematic boss first volley after 36 active ticks (0.6s, modest Assist delay), telegraph 24 ticks; existing subsequent attack intervals retained. Short opening HP floor prevents phase changes/defeat and split body removal until 54 ticks after first volley, preserving readable attacks for high-DPS crews. Existing rush/clear interactions still protect the player; no claim every volley hits. Homing acquisition and normal/power projectile collision require target center inside screen bounds; bosses additionally require completed entrance. Tests cover first/second phase opening and off-screen/visible projectile targeting. Previous collection records and pending checkpoint settlement explicitly accept 0.8.3; old replay verification stays versioned. Existing economy and raid HP unchanged. No live SQL deployment. Runtime and playtest pending; candidate attack window is original tuning, not measured historical EverWing timing.


## 2026-12-02, 22:52 PHT — 0.8.5 application and Android checkpoint

- GitHub implementation `b427451e9ae2256bd687cacf8b329361789f7f86`. The build ran from local commit `a033f5299a000b45b08b55616a3d6f6c216bde0e` with the identical Git tree `c814186c620d21ff432707ae87392a3d64ca7cb1`. Godot 4.7.2.stable.official.ed1daf0bf, app 0.8.5, code 16, ruleset flight-0.8.4.
- Static contract, asset import, 12/12 smoke suites, extended flight, Assist and raids all passed. The visual fixture completed all eight training steps, checked reward isolation and persistence, and exercised gem/chest frame lookup. The ranked sample scored 42 and verified after 1,247 ticks. Three-seed extended flight sampled six candidate boss defeats in 10,800 ticks, 50 peak entities and replay agreement. All eight raid replays matched.
- Direct headless combat timing sampled 3,753 ticks on this Linux host. CPU median 43 μs, p95 124 μs and max 966 μs. It measured the combat step only. Render frame time, memory and Android FPS remain unmeasured.
- Standalone headless startup and Flight Lab boss rehearsal passed with isolated progression. Dedicated disposable PostgreSQL tests passed both account and raid fixtures. The local Edge handler passed registration, PIN sign-in, recovery, deactivation, reactivation, rate limits, deletion and cross-account/session isolation. No hosted database or function was changed.
- Debug APK `build/above-all-debug.apk`, 29,202,886 bytes. SHA-256 `94ab60f487ca72c2f566d6af4ed850b7ba6632f08c567cef245dc090a8faeb4c`. `apksigner verify` passed v2 and v3. Package `com.araneabyte.aboveall`, arm64-v8a, min SDK 24, target SDK 36. Android build-tools 35.0.1 signed the APK. The packaged Godot themed-icon resource warning did not stop signing or manifest verification. A fresh debug key was used. To update an existing debug installation signed with a different key, rebuild with that device's original signing key to preserve its save.
- No devices were attached. Android install/startup and touch, photo picker, audio, safe-area and FPS acceptance remain open. Validation manifest `build/validation/a033f5299a00-20261202T145200Z/manifest.json`.

## 2026-12-03 · Above All 0.8.6

- Godot 4.7.2 passed 13/13 smoke suites and the seeded flight, Assist and eight-raid replay simulations. The layout checks cover six simulated portrait display geometries with insets. Touch acceptance still needs a device.
- Flight Lab exercised both phases of all eight bosses with an isolated journal. Across 6,728 headless flight updates, median CPU time was 41 µs and p95 was 83 µs. These measurements exclude rendering and device input.
- Fresh and migrated disposable PostgreSQL databases passed account and raid fixtures. The local Edge handler passed account lifecycle checks, profile and backup isolation, revision conflict handling and server-wallet isolation. No hosted changes.
- One Android debug APK exported from the validated source. Package `com.araneabyte.aboveall`, version 0.8.6/code 17, arm64-v8a, min SDK 24 and target SDK 36. Android notification permission is present. APK Signature Schemes v2 and v3 verified. SHA-256 `7ff787cac1359d34dc5d8704398f93b289905b24aff87aa444fc0fb452caea7a`.
- The build uses a new debug certificate. Install over an existing build only after signing with that installation's original key, to preserve the on-device journal. Physical Android runtime, safe-area visuals, touch, audio, picker and notification delivery remain open.

## 2026-12-03 · Above All 0.9.0

- Godot 4.7.2 passed 14/14 smoke suites, seeded normal and Assist flights and eight raid replay checks. The runner verified the application version, export code 18, and `flight-0.9.0` issuer and verifier identifiers. Test source `b8c7beb3138b`. Receipt `build/validation/b8c7beb3138b-20261203T102639Z/manifest.json`.
- Rendered all six islands at 480 × 854 and 432 × 936. The fixture checked that Home disappears, Back returns to idle, Store and Characters restore their independent scroll offsets, and nested Inventory, Mystic Fruit and companion detail preserve the journal. It also rendered signed-in Events, Ranks and Raids from fixture data. The Android-back event was exercised on desktop.
- Rendered Content Studio at 1040 × 820. Imported a transparent two-frame fixture, reordered the timeline, saved and reopened the draft, reviewed the asset report, previewed moving projectiles and backgrounds, and stepped a live Phase 2 Fracture rehearsal. PNG and WebP validation, collision controls, preset round trips, overlaps and recovery also ran headless.
- Disposable PostgreSQL passed account, raid and admin fixtures on both fresh schema and upgrade from 0.8.6. A local Edge-to-SQL fixture passed account lifecycle, session revocation, backup retry and conflict, private journal isolation, operator-only scheduling and application feed reads. No hosted calls were needed.
- Desktop software-rendered rehearsal sampled one five-second interval at 85 FPS, with mean physics and draw CPU times of 0.22 ms and 1.00 ms. Scene creation through the first Studio frame took 503 ms in that run. These are desktop observations under software OpenGL. In an isolated progression workload with 300 companions and 1,600 XP awards, preserving the family XP maximum in place reduced median time from 654.3 ms to 1.8 ms across seven paired runs, with identical journals. The complete economy model did not show a verified elapsed-time gain.
- Migration tests retain existing 0.8.5 and 0.8.6 journals, owned crew, balances and archived scores. Android APK generation, physical-device performance, scheduled closed-app reminders and hosted staging validation are pending.

### Seeded economy samples

Each cell contains **coins earned / Guardians owned / companion families**. The player models resample six seeded combat flights per tier, use that tier's expedition, claim eligible objectives, upgrade the Fairy and open available Mystic Fruit.

| Profile | Play frequency | 7 days | 30 days | 90 days |
| --- | --- | --- | --- | --- |
| New | 1 flight per day, 3 days per week | 341 / 4 / 2 | 2,037 / 5 / 5 | 5,320 / 5 / 12 |
| Regular | 3 flights per day, 5 days per week | 1,792 / 6 / 7 | 7,049 / 6 / 17 | 19,530 / 6 / 26 |
| Veteran | 6 flights per day, 7 days per week | 6,305 / 12 / 14 | 26,247 / 12 / 26 | 75,978 / 12 / 30 |

By day 90 the profiles spent 3,970 / 17,950 / 61,840 coins, reached Guardian levels 16 / 31 / 50, completed 38 / 64 / 89 expeditions and opened 16 / 101 / 298 fruit. The veteran reached 12 of 13 Guardians on day 3 and its sample score never qualified for the last one. Check this gate against actual player scores before adjusting costs or odds.

```sh
godot --headless --path game --script res://scripts/dev/simulate_economy.gd
```


## Enemy entrance hotfix (flight-0.9.1)
Unified enemy eligibility across direct/homing/piercing projectiles, Rush, Blast, chain explosions, Dog splash, poison and fragment damage. Uses canonical enemy draw-box half-height plus six units of clearance. Old practice records and pending continuation receipts remain accepted. Regression cases added to combat smoke. Runtime validation pending; no APK rebuild or hosted database changes.

## Boss approach projectile continuity (flight-0.9.2)
Keep existing player projectiles and normal Guardian/companion fire moving during boss warning and entrance. No target acquisition, damage or new companion enemy spawns until the entrance completes. Preserve normal Rush suppression and boss recovery. Added regression coverage for continuity, expiry, entrance immunity and resumed damage. Runtime validation pending; no APK or hosted deployment.

## Fantasy UI startup font hotfix
Owner observed a parse error on direct macOS launch following a git pull. Replaced the hard font preload with a typed cached loader (imported Font resource, raw TTF, then built-in font fallback), and updated all known display font call sites. Added visual smoke assertions for usable cached fonts. Runtime validation pending; no combat changes or APK rebuild.

## 2026-12-05 — Flight presentation pass

**Baseline** `e6885280f62bab8452c0e3296976a94565897075`, `flight-0.10.3`. Classic EverWing reference observations came from the three Notion documents. Direct video validation was unavailable.

**Regression** Godot 4.7.2 on Linux, 18/18 consolidated smoke suites. Coverage includes 45 collision-protected boss comparisons, 30 damage-enabled signature dodges, 90 layered dodge routes, contact Rush, offscreen targeting, projectile continuity, legacy replay compatibility, profile migration and reward settlement. Three independent seeded flight comparisons (42, 77, 109, up to 3,600 ticks each) produced identical baseline and updated output. The candidate pilot defeated five bosses, recorded a peak of 50 entities, and verified its replays. Presentation changes keep existing deterministic ruleset identifiers.

**Rendered fixtures** The paired Linux screenshots use 480 × 854 and 432 × 936 portrait viewports. They cover all 15 signatures, two screen boundaries, one Rush contact fixture, boss approach, descent, phase shift, poof, rewards and trial results, all five biomes and one transition, all Home destinations, and character, store, upgrade and fruit screens. Boss phase and reward captures use protected scripted rehearsals. The fruit reward may differ between captures because each journal uses the configured random draw.

**Render profile** An isolated 659-tick seed-42 rehearsal with scripted steering, one Rush and collision protection used Mesa llvmpipe at both sizes. Peak active enemies, shots, hostile shots and drops totalled 31 in each run. The final baked terrain build reached 290 peak reported draw calls (baseline 249–251). Average CPU draw callback time in five-second windows was 1.07–1.25 ms (baseline 1.40–1.45 ms). Software-rendered frame rates and driver scheduling varied. These are desktop diagnostics.

**Manual acceptance checklist**

- [ ] Play a full touch-controlled run at both portrait sizes. Read hazards and friendlies against each biome and test both drag bounds.
- [ ] Trigger Rush into several staggered rows, watch contact and immediate drops, check attack recovery, and verify stored Rush through the next boss.
- [ ] Play every boss in both phases with damage enabled. Check tells, body origins, avoidability, health readability and rewards. Repeat with motion and effects reduced.
- [ ] Visit each destination from idle Home and check Android Back and scroll restoration. Equip left and right companions, run an upgrade, and inspect a fruit reveal and settled results.
- [ ] Profile frame pacing on a physical Android device. Review provisional artwork and compare firing and movement against the original recordings when available.

## 2026-12-05 — Gameplay corrections and special power-ups

Baseline `3de1e2fdc69f5e84244f0d3b0ec55545300f81f9`. Local ruleset `flight-0.11.0`. Godot 4.7.2 on Linux.

- **Roster** — 120 seeds, two 15-encounter rotations each. All 15 bosses appeared first, with 3–13 first slots per boss. Every rotation contained all bosses. No boundary duplicates or mismatched announcement and entrance identities. Octopus appeared first on 13 seeds and remained available as an explicit trial.
- **Regression** — 19/19 consolidated suites. The existing checks cover all 15 dodge routes in both phases, layered hostile attacks, replay compatibility and older saves. The new suite covers sample replay verification in the expanded mode, actual Barrage hits and phase gating, Judgment targeting, Ricochet overlap and payout, and completed, revived and terminated journal cases.
- **Economy sample** — 54 Barrage and 51 Judgment tokens over 3,360 eligible simulated normal-wave draws. A stationary Ricochet fixture earned 50 coins with 15 chain links. Twelve steered rehearsals earned 66–80 coins, with no bonus points and no payout above 80.
- **Extended flight** — 24 damage-enabled pilots replay-verified, with a 5,400-tick ceiling and a maximum of 103 coins in the sample. Six collision-protected two-minute pilots cleared three bosses each. Peak enemies, friendlies, hostiles and drops reached 48–55 combined.
- **Hard interruption** — Killed the game process after a durable 17-coin checkpoint. Two separate launches recovered one Terminated record, a 17-coin wallet, zero completed runs and idle Home. Journal fixtures also cover loss of eligibility only on collection, restart after collection, duplicate settlement and later death following a revival.
- **Rendered review** — 46 frames at each of 480 × 854 and 432 × 936. Captured pickup and activation states, a Ricochet chain, all 15 boss target locks and active attacks, reduced-motion Octopus, ordinary flight, and Home after terminating. These are scripted desktop captures. Physical Android, mobile lifecycle callbacks and final artwork require owner review.

## 2026-12-05 — Guardian survival and boss tracking

Baseline `1dcd62bcabab3fc07bbea53ee13776476d3f3af0`. Local ruleset `flight-0.12.0`. Godot 4.7.2 on Linux.

- `bash tools/test_all.sh` passed 20/20 suites. The survival suite checked all three lives, repeated overlaps at the 90-tick boundary, Shield and legacy rescues, boss healing and duplicate defeat, reward revival, and 16 seeded replays. Altering the reported life count caused verification to fail. Archived replay fixtures still pass.
- Damage-enabled scripted pilots escaped 60/60 boss signatures. The sample covers all 15 bosses in both phases at encounters one and nine, delayed reaction, reversal during tracking, and layered fire. Later rehearsals also introduced active and locked meteors. All scripted routes retained three lives. The suite accumulated 293 peak-in-encounter hostile counts across the 60 trials. This establishes a safe route for those inputs and encounter states.
- The expanded-flight tests also ran against the new ruleset. The 120 seeded two-rotation tests preserved boss order, 24 flights replay-verified, and six protected two-minute flights cleared three bosses each. Ricochet remained bounded at 80 coins and the steered sample paid 66–80. The power-up tests exercised the Barrage lock and damage cap and the Judgment encounter gates.
- A 17-coin journal probe used a real process kill and two restarts. Both fresh launches returned to Home with 17 coins, zero completed flights and one Terminated record under the new ruleset. The revival smoke test verified that an authorized revive restored the three lives and credited the eventual finish once. Store receipt and migration fixtures preserved balances and ownership. Reveal skip and repeated opening taps awarded one companion.
- Rendered and inspected 32 captures per viewport at 480 × 854 and 432 × 936. They include both nonfatal hits, grace, healing, lethal reduced-motion feedback, tracking/lock/impact, results, Home return, all six destinations, restored Store scroll, a locked Guardian, the Companion screen and Mystic Fruit. Signed-in Event, Rank and Raid states use local empty, unavailable and populated fixtures.
- The 480 × 854 Linux software-rendered `--perf` rehearsal used 720 scripted steps through free flight and an Octopus trial. Two five-second windows averaged 1.11–1.18 ms for the CPU draw callback and 0.17–0.24 ms for the physics callback. The rehearsal peaked at 31 tracked entities and 318 reported draw calls.
- Physical Android touch, background lifecycle and performance remain pending. The result includes no APK export, hosted changes, player-data reset or final art overhaul. See [ruleset and decisions](FLIGHT_012_RULES.md).
