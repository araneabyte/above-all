# Above All — Gameplay Parity Tracker

Status baseline: 2026-12-01. Owner-approved direction: faithfully reproduce the breadth and feel of EverWing's gameplay using independently implemented code and original creative content. Statuses distinguish partial, implemented and verified features.

Source: [Notion research and development plan](https://app.notion.com/p/429fc50fd4bc81cca8b6efd4f00cf53d), especially §§2–4 and 7. Historical observations are version-specific; do not invent exact values or copy protected assets, characters, names, audio, UI, or code. Exact timings, spawn probabilities, hitboxes, score formula and balance are open research/tuning items. Original additions and product constraints override historical parity.

**Status lifecycle:** PLANNED → IN_PROGRESS → IMPLEMENTED → VERIFIED. BLOCKED / NEEDS_RESEARCH where applicable. Mark VERIFIED only with reproducible test evidence (commit, test/device, result). P0 = core prototype; P1 = RPG progression and content; P2 = online/live/social. P0/P1 means basic coverage first and polish later. Priorities are proposed implementation sequencing.

## CORE — P0

| ID | Mechanic | Acceptance criteria | Status | Reference |
| --- | --- | --- | --- | --- |
| CORE-01 | Portrait scrolling playfield | Responsive aspect ratio; stable world coordinates and scrolling. | IMPLEMENTED | §2.1, §3.6 |
| CORE-02 | Drag steering | Touch and mouse; clamp bounds, handle release and activation locks without jumps. | IMPLEMENTED | §2.1, §3.6 |
| CORE-03 | Automatic fire | Independent fire cadence, damage and hit feedback; no tap required. | IMPLEMENTED | §2.1, §3.6 |
| CORE-04 | Collision and defeat | Readable hitboxes; standard fatal enemy, projectile or meteor contact; explicit exceptions. | IMPLEMENTED | §2.1, §3.6 |
| CORE-05 | Score and personal best | Deterministic combat/pickup scoring; clean and assisted records separate. | IMPLEMENTED | §2.1, §3.6 |
| CORE-06 | Run lifecycle | Loadout, active flight, boss, natural death, termination and idempotent settlement. | IN_PROGRESS | §2.1, §3.6 |
| CORE-07 | Difficulty and waves | Seeded escalating waves; post-boss escalation; preserve reachable escape lanes. | IN_PROGRESS | §2.1, §3.6 |
| CORE-08 | Coins and drops | Collect once; show run earnings; settle atomically. | IMPLEMENTED | §2.1, §3.6 |
| CORE-09 | Input and feedback | Touch responsiveness, hit flash, sound cues, accessible visual warnings. | IN_PROGRESS | §2.1, §3.6 |

## ENC — P0

| ID | Mechanic | Acceptance criteria | Status | Reference |
| --- | --- | --- | --- | --- |
| ENC-01 | Normal enemy rows | Configurable formations, health, speed, gap and progression; historical reference has 12 normal entries. | IN_PROGRESS | §2.2 |
| ENC-02 | Elemental enemy variants | Original ice, toxic, shadow and fire behavior; test each. | IN_PROGRESS | §2.2 |
| ENC-03 | Reward-marked enemy | Readable cue for bonus drops; predictable collection opportunity. | IMPLEMENTED | §2.2 |
| ENC-04 | Meteor hazard | Fast descending hazard; warning, collision, rush/clearing interactions. | IMPLEMENTED | §2.2 |
| ENC-05 | Explosive flying enemy | Destroy the bomb to clear its own row, preserve armored targets and settle each kill once. | IMPLEMENTED | §2.2 |
| ENC-06 | Treasure chest target | Optional destructible reward; configurable loot. | IMPLEMENTED | §2.2 |
| ENC-07 | Armored loot encounter | Durable special enemy with distinct reward and pacing. | IMPLEMENTED | §2.2 |
| ENC-08 | Seasonal spawned targets | Companion-triggered themed enemies; original content, explicit trigger. | IN_PROGRESS | §2.2 |

## PWR — P0

| ID | Mechanic | Acceptance criteria | Status | Reference |
| --- | --- | --- | --- | --- |
| PWR-01 | Temporary attack level | Pickup increases run-only bullet level, configurable cap; reset on new run. | IMPLEMENTED | §2.6 |
| PWR-02 | Extra bullets | Timed multi-shot; stacking and expiration defined. | IMPLEMENTED | §2.6 |
| PWR-03 | Magnet | Timed pickup attraction; persistent character/passive variants. | IMPLEMENTED | §2.6 |
| PWR-04 | Rush | Temporary speed, invulnerability and clearing; restore normal state cleanly. | IMPLEMENTED | §2.6 |
| PWR-05 | Time slowdown | Bounded slow effect; define simulation clocks and expiration. | IMPLEMENTED | §2.6 |
| PWR-06 | Screen clearing blast | Remove eligible enemies/projectiles and meteor interaction; award rules explicit. | IMPLEMENTED | §2.6 |
| PWR-07 | Gem/crystal pickups | Multiple reward tiers, original presentation, configurable values. | IMPLEMENTED | §2.6 |
| PWR-08 | Raid energy | Boss drops feed raid attempts; defer online settlement until raid milestone. | IN_PROGRESS | §2.6 |
| PWR-09 | Shield or second chance | Proposed original protection variant; not asserted as universal EverWing rule. | IMPLEMENTED | §2.6 |
| PWR-10 | Effect composition | Test overlaps, refresh, duplicate skills, death and restart. | IN_PROGRESS | §2.6 |

## BOSS — P0

| ID | Mechanic | Acceptance criteria | Status | Reference |
| --- | --- | --- | --- | --- |
| BOSS-01 | Boss encounter director | Entry, telegraph, HP, attack scheduler, phases, defeat and reward; avoid impossible patterns. | IN_PROGRESS | §2.5 |
| BOSS-02 | Spread and aimed shots | Wide slow spreads, faster targeted attacks and later rebounds. | IMPLEMENTED | §2.5 |
| BOSS-03 | Asymmetric arcs | One-sided arcs escalating into wider volleys. | IMPLEMENTED | §2.5 |
| BOSS-04 | Splitting boss | Large body divides into smaller threats; clear all required targets. | IN_PROGRESS | §2.5 |
| BOSS-05 | Summoner and vortex | Subordinate spirits with distinct attacks and area hazard. | IMPLEMENTED | §2.5 |
| BOSS-06 | Ice hazards | Splitting snowballs and ceiling/floor attacks with warning. | IMPLEMENTED | §2.5 |
| BOSS-07 | Ice-themed phase boss | Original phase design; historical exact timings unresolved. | IMPLEMENTED | §2.5 |
| BOSS-08 | Mechanical boss | Aimed missiles, descending explosives, rotating weapon patterns. | IN_PROGRESS | §2.5 |
| BOSS-09 | Boss scaling and variants | Elemental weakness, later-stage pattern changes, original enhancements. | IMPLEMENTED | §2.5 |
| BOSS-10 | Roster reconciliation | Research summary counts eight bosses while detailed table has seven named entries; resolve eighth before claiming coverage. | NEEDS_RESEARCH | §2.5 |

## CHAR — P1

| ID | Mechanic | Acceptance criteria | Status | Reference |
| --- | --- | --- | --- | --- |
| CHAR-01 | Four starter archetypes | Fairy, Mech, Crossbreed, Steampunk; original names, art and lore. | IN_PROGRESS | §2.3, §7.3 |
| CHAR-02 | Character leveling | Permanent XP and upgrades separate from run attack level. | IMPLEMENTED | §2.3, §7.3 |
| CHAR-03 | Training specialist | Companion XP bonus. | IN_PROGRESS | §2.3, §7.3 |
| CHAR-04 | Quest specialist | Reduced dispatch duration. | IN_PROGRESS | §2.3, §7.3 |
| CHAR-05 | Coin specialist | Configurable income boost. | IN_PROGRESS | §2.3, §7.3 |
| CHAR-06 | Attraction specialist | Persistent pickup attraction. | IN_PROGRESS | §2.3, §7.3 |
| CHAR-07 | Second-chance specialist | Defined recovery state and score eligibility. | IN_PROGRESS | §2.3, §7.3 |
| CHAR-08 | Charged invulnerability | Active charged damage/protection ability. | IN_PROGRESS | §2.3, §7.3 |
| CHAR-09 | Companion synergy ability | Temporary companion copies or loadout-dependent ability. | IN_PROGRESS | §2.3, §7.3 |
| CHAR-10 | Elemental flexibility | Flexible elemental attack behavior. | IN_PROGRESS | §2.3, §7.3 |
| CHAR-11 | Pickup-triggered rush | Collect themed items to charge rush. | IN_PROGRESS | §2.3, §7.3 |
| CHAR-12 | Piercing/freezing ability | Line attacks and controlled status effects. | IN_PROGRESS | §2.3, §7.3 |
| CHAR-13 | Returning projectile | Catch returning projectile for partial recharge. | IN_PROGRESS | §2.3, §7.3 |
| CHAR-14 | Character acquisition | Starter, milestones, clean score plus earned coin premium unlock; no cash purchases. | IN_PROGRESS | §2.3, §7.3 |

## PET — P1

| ID | Mechanic | Acceptance criteria | Status | Reference |
| --- | --- | --- | --- | --- |
| PET-01 | Two companion slots | Proposed; enforce ownership and allowed loadouts. | IMPLEMENTED | §2.4, §7.3 |
| PET-02 | Eight initial companions | Original designs, distinct roles; expand catalog after MVP. | IN_PROGRESS | §2.4, §7.3 |
| PET-03 | Independent firing | Companion damage cadence and projectile positions. | IMPLEMENTED | §2.4, §7.3 |
| PET-04 | Homing and multi-shot | Seeking projectile and multiple projectile roles. | IMPLEMENTED | §2.4, §7.3 |
| PET-05 | Piercing and poison | Hit-through and damage-over-time, with explicit stacking. | IN_PROGRESS | §2.4, §7.3 |
| PET-06 | Elemental system | Fire, light, nature, shadow, water and flexible counterpart; test weakness matrix. | IN_PROGRESS | §2.4, §7.3 |
| PET-07 | Boss damage specialist | Configurable bonus against bosses. | IMPLEMENTED | §2.4, §7.3 |
| PET-08 | Pickup and treasure specialist | Magnet, item chance/duration, gems or chest bonuses. | IN_PROGRESS | §2.4, §7.3 |
| PET-09 | Quest and projectile utility | Quest speed and projectile removal skills. | IN_PROGRESS | §2.4, §7.3 |
| PET-10 | Egg acquisition and hatch | Original pools and disclosed odds; earned gameplay only. | IMPLEMENTED | §2.4, §7.3 |
| PET-11 | Rarity and XP | Data-driven tiers, levels and damage curves. | IN_PROGRESS | §2.4, §7.3 |
| PET-12 | Evolution | Duplicate-based staged evolution; original matching trait system; atomic consumption. | IN_PROGRESS | §2.4, §7.3 |
| PET-13 | Duplicate passive composition | Explicit diminishing effect rules and deterministic calculation. | IN_PROGRESS | §2.4, §7.3 |
| PET-14 | Catalog expansion | Reference index 71 historical lines, not a mandate to copy names or designs; cover skill families. | IN_PROGRESS | §2.4, §7.3 |

## META — P1

| ID | Mechanic | Acceptance criteria | Status | Reference |
| --- | --- | --- | --- | --- |
| META-01 | Inventory and equipment | Owned characters, companions, eggs and equipped selection. | IMPLEMENTED | §4, §7.4 |
| META-02 | Run settlement ledger | Integer coins, unique event IDs, exactly-once rewards. | IMPLEMENTED | §4, §7.4 |
| META-03 | Premium score gate | Clean qualifying personal best plus earned coins; atomic purchase. | IMPLEMENTED | §4, §7.4 |
| META-04 | Quest dispatch | Timed character/companion assignments, unavailable while dispatched, claim once. | IMPLEMENTED | §4, §7.4 |
| META-05 | Economy simulation | Test earn rates, gates, hatch odds, duplicates and inflation. | IN_PROGRESS | §4, §7.4 |
| META-06 | Local saves | Versioned atomic saves, restart and migration recovery. | IMPLEMENTED | §4, §7.4 |
| META-07 | Offline provisional rewards | Outbox, sync receipts and conflict handling; never replace server balance blindly. | IN_PROGRESS | §4, §7.4 |
| META-08 | Boss trials | All eight opponents available offline with independent damage and clear records. | IMPLEMENTED | Above All 0.8 |
| META-09 | Offline milestones | Claim earned goals once with no request to a server. | IMPLEMENTED | Above All 0.8 |

## ONLINE — P2

| ID | Mechanic | Acceptance criteria | Status | Reference |
| --- | --- | --- | --- | --- |
| ONLINE-01 | Account and recovery | 3–6 ASCII alphanumeric username; seven-digit PIN as string; secure sessions, recovery code, throttling. | IN_PROGRESS | §2.5, §4, §7.5–7.8 |
| ONLINE-02 | Sync and backend authority | Idempotent events, server-side economy checks, multi-device reconciliation. | IN_PROGRESS | §2.5, §4, §7.5–7.8 |
| ONLINE-03 | Score validation | Versioned rules and seeds; clean/assisted/provisional labels; no claim of offline tamper-proofing. | IN_PROGRESS | §2.5, §4, §7.5–7.8 |
| ONLINE-04 | Leaderboards and friends | Eligible scores, comparisons and shareable results. | IN_PROGRESS | §2.5, §4, §7.5–7.8 |
| ONLINE-05 | Cooperative boss raid | Shared boss health, contributions, expiry, rewards and single claims; no real-time dependency initially. | IN_PROGRESS | §2.5, §4, §7.5–7.8 |
| ONLINE-06 | Raid progression and reset | Configurable scheduling, participation rules, tier rewards and reconnect tests. | IN_PROGRESS | §2.5, §4, §7.5–7.8 |
| ONLINE-07 | Referral and events | Optional referrals, limited events, original rewards; avoid forced invitations. | IN_PROGRESS | §2.5, §4, §7.5–7.8 |
| ONLINE-08 | Rewarded revive | Optional verified ad completion after defeat; decline/no fill/failure paths, no forced ads or IAP. | IN_PROGRESS | §2.5, §4, §7.5–7.8 |
| ONLINE-09 | Player intelligence and Assist | Bounded adaptive encounter selection; fixed Challenge rules unaffected. | IN_PROGRESS | §2.5, §4, §7.5–7.8 |
| ONLINE-10 | Telemetry and simulation | Minimal events, deterministic replay and automated player bots. | IN_PROGRESS | §2.5, §4, §7.5–7.8 |
| ONLINE-11 | Experiments, analytics and privacy | Consent, fairness floors, rollback, separate ad analytics from combat. | IN_PROGRESS | §2.5, §4, §7.5–7.8 |

## UX — P0/P1

| ID | Mechanic | Acceptance criteria | Status | Reference |
| --- | --- | --- | --- | --- |
| UX-01 | Gameplay HUD | Score, coins, boss HP, active boosts, exit and clear warnings. | IN_PROGRESS | §3, §7.9 |
| UX-02 | Menus and results | Title, home, loadout, collections, upgrades, defeat, results, retry, settings and sync states. | IN_PROGRESS | §3, §7.9 |
| UX-03 | Scrolling environments | Five procedural zones, independent parallax, gradient transitions and reduced motion. Device readability and final backgrounds pending. | IMPLEMENTED | §3, §7.9 |
| UX-04 | Original character assets | AI-assisted original art, transparent atlases, pivots, flight/attack/hit/defeat animation. | IN_PROGRESS | §3, §7.9 |
| UX-05 | Combat VFX and audio | Original bullets, pickups, damage, boss cues and effects; music/SFX controls. | IN_PROGRESS | §3, §7.9 |
| UX-06 | Mobile performance | Object pooling where justified, frame profiling, touch device tests and offline smoke test. | IN_PROGRESS | §3, §7.9 |
| UX-07 | Sprite attachment | Object and state clips, timed sequences and sheets, anchors, one-shots and overlays independent of combat rules. | IMPLEMENTED | [Sprite guide](SPRITE_ATTACHMENT_GUIDE.md) |

## Release gates

- Core prototype: all essential P0 combat paths tested with placeholder art; no backend dependency per frame.
- Content/progression milestone: initial four archetypes and eight companions, all selected boss/hazard and power-up patterns, durable local progression.
- Full parity: every row verified or an explicit owner-approved difference recorded, with open historical questions reconciled or documented. No claim of 1:1 historical numerical accuracy until measured.
- Production: original art/audio license records, Android device performance, security/privacy validation and backend reconciliation tests.

Total tracker rows: 92. See docs/VALIDATION_LOG.md for dated implementation and test evidence.

## Consolidated offline prototype v0.1.0

The v0.1.0 consolidated smoke suites passed on the owner's Mac at commit f83ef64; row statuses remain conservative because smoke coverage does not establish every row's full acceptance criteria. See the validation log for exact coverage. Seven original boss patterns are represented with simplified behavior; split, ice, summoner/vortex and mechanical patterns are partial, not historical parity. Four free archetypes and one premium prototype, eight companions, local save, earned wallet, score gates, eggs, evolution and a simple dispatch timer are present. Companion evolution uses a simplified per-family stage rather than individually staged duplicates. Quest does not lock loadouts. Equal hatch odds across eight pets are provisional. Assist is a static difficulty setting, not a player-intelligence engine. No actual rewarded-ad provider, online accounts, sync, competitive validation, multiplayer raids, or complete original audiovisual assets. Do not mark those complete.

## v0.2.0 expansion

Source-level additions: twelve character entries, twelve companion families, charged echo/frost/returning blade, coin/XP/quest specialists, distinct elemental attacks, telegraphed boss zones, same-stage duplicate evolution and crew lock, rarity odds, local bounded Assist relief, procedural vector sprites and synthesized audio, collection/shop and audio toggles. Family-level XP is still simplified; only initial run difficulty adapts; full historical boss phases, individual companion levels and trait matching, final art/audio, complete UI and all online services remain open. All four consolidated smoke suites passed on the owner's Mac at commit 99af869 on 2026-12-01. See validation log for tested paths; row-level acceptance criteria and untested behavior remain open.

## v0.3.0 checkpoint

Prototype additions: 13 character entries, 20 companion families, eighth original boss (not historical roster reconciliation), seasonal target/star rush, diminishing matching passive roles, split fragments and new lane pattern, gem tiers and bomb zone telegraph, local opt-in last-run replay, seeded bot/economy smoke, durable provisional run-summary outbox, records/privacy UI, layered background and projectile glow. Backend contract is a draft only. No server, network sync or final anime art generated. Individual companion XP/traits, full UI, advanced boss coverage, real performance profiling and full parity remain open. Five consolidated suites passed on the owner's Mac at 188a345 on 2026-12-01. See validation log for exact scope and bot/hatch sample; row-level acceptance criteria remain open.

## v0.4.0 checkpoint

Candidate Supabase schema, private RLS tables, service-only auth/game RPCs, Edge API, opaque expiring sessions, recovery rotation, provisional sync, friendship requests, verified-only leaderboard read, raid list and transactional eligible claim, event list and fail-closed revive; client transport and pure receipt helpers, six-seed bot test. None deployed; auth screen/secure storage, server-issued attempts and authoritative replay/contribution worker, actual ads, full client sync/receipt persistence, referral behavior, and production integration remain open. No live test or provider selected for ads. No final artwork or Android validation.

All six v0.4.0 Godot smoke suites passed on the owner's Mac at 77a059a. See validation log for exact scope; candidate backend code has not been executed, deployed or security-certified. Tracker statuses remain conservative.

## v0.5.0 checkpoint

Online panel and account-bound practice receipts, starter Challenge issuance and replay submission/status, service-only leased worker and transactional verified wallet settlement candidate, Android debug preset and build script. Seven Godot suites pending. No hosted deployment, secure persistent sessions, actual raid contributions, final art/audio, device export or live security verification. Offline game remains usable; source-level statuses conservative.

## v0.6.0 checkpoint

Candidate async shared raid HP contribution through trusted replay boss damage, account-scoped durable finished replay and submission status, local discard, candidate SQL generation defect repair, Android version bump. All eight Godot suites passed at 73ddc12 per owner terminal evidence on 2026-12-01. SQL fixtures and live service tests remain unexecuted. Row acceptance criteria remain conservative. Not real-time multiplayer, no distinct raid arena, no live deployment or secure persistent login. No final art or ad provider.

## v0.7.0 checkpoint

Mobile home and collection refresh, separate settings, preview/results, clearer HUD, four-phase procedural animation/fallback asset bank, bounded visual effects, optional RGBA asset import, experimental bot benchmark and debug export preparation. No competitive balance/ruleset changes, final art/audio, physical device profiling or live backend. Nine Godot suites pending execution.

## v0.7.1 boss encounter polish

Pre-boss warning and retreat, protected entrance, post-entry attack clock, attack telegraph, name/phase HP bar, hit flash, victory cue and recovery. Deterministic new ruleset and tenth test suite. Phase two retains existing attack patterns; no distinct final boss illustrations. Source pending runtime/visual validation.

## v0.7.2

Larger boss draw box and collision core, bounded arena movement and aligned HUD/telegraph. Source pending consolidated runtime validation.

## v0.7.3 reference-based scale

See [EverWing visual spec](EVERWING_VISUAL_SPEC.md) for historical public reference sources, provisional screen ratios and measurement gaps. Boss and crew enlarged; original art only. Consolidated tests pending.

## v0.7.4 flight polish

Rush/Speed Rush, accelerated waves and scenery, wide magnet, double-shot, blast, separate hit grace, original icons/trails, stable object and animation IDs; tests pending. Speed Rush is free pickup, not a paid consumable. Final artwork remains pending.


## v0.8.0 development batch

- Combat now runs staggered formations, target-lock meteors, post-boss escalation, armored windups and loot, phase breaks, boss-specific tells and a reward burst. The labelling and cues are original Above All tuning.
- Local flight now has expanded settlement records, expeditions, collection tabs, an incubator, earned upgrades, milestone claims, boss trials, and previous-snapshot recovery.
- Sprite sheets, sequences, duration lists, pivots, layers and animation transitions render through the existing art bank. Procedural art fills missing clips.
- Source for timed cooperative raid flights, ranked replay limits, ruleset-specific leaderboard, and Android remembered sessions is present. SQL, Edge, device and multi-device behavior remain open.
- Targeted Godot checks cover selected paths. Full acceptance evidence, current known limitations, and external dependencies are in the [stabilization backlog](STABILIZATION_BACKLOG_V080.md).

## v0.8.0 consolidated validation

Owner-provided terminal output confirms 11/11 suites passed at c66c5d1. Ranked replay verification succeeded with six boss defeats. This is a macOS headless smoke milestone, not complete gameplay parity, physical-device acceptance, final art, or hosted backend validation. See the stabilization backlog for remaining acceptance checks.

## v0.8.0 presentation enhancement

Flight HUD and boost bars, bounded rewards/damage feedback, boss health trailing bar, motion-aware banking and rush trail, split audio channels. All effects remain independent of replay and combat logic. New source awaits visual and consolidated validation.

## v0.8.0 minimal flight HUD

Owner-directed normal flight uses coin counter and pause only, temporary pickup cues and boss-attached health. Timed modes and ready skills retain essential controls. Existing stats and deterministic rules unaffected; visual acceptance pending.

## Research-first checkpoint (2026-12-02)

The [EverWing Mechanics Master Reference](EVERWING_MECHANICS_MASTER.md) adds 183 reference entries across 16 domains, source keys, confidence distinctions and proposed acceptance criteria. It complements existing tracker IDs, does not mark new gameplay verified, and is research-only. Complete the measurement backlog before tuning combat as historical parity.

## Batch 1 candidate — 2026-12-02

Implemented source changes (not verified): ATK cadence and swept collision, ENC wave/meteor director, PWR localized beam and duration modifier, BOSS independent pattern sequences and stage scaling, three-boss scenery cycle. New deterministic ruleset flight-0.8.1. See [batch scope](research/BATCH_1_GAMEPLAY_CANDIDATE.md). Existing split root and phase protection remain; true recursive split and complete reachability/footage tuning are pending. Economy, RPG, revive and advertising are not part of this change.

Batch 1 follow-up: recursive split hierarchy is now implemented in source (not verified), with separate fragment bodies, aggregate HP accounting, bounded generation depth, and no root collision after division. Remaining: runtime, raid, balance and historical visual/sequence acceptance.

## Batch 2 candidate — 2026-12-02

Collection-driven score, source-based marked drops, instance progression/evolution, guardian score-gate recalibration, quest snapshots, 60-second raids and new companion effects implemented in source. See [Batch 2 candidate](research/BATCH_2_PROGRESSION_CANDIDATE.md). Runtime, balance, migration and server validation pending.

Batch 2 follow-up: raid energy policy implemented in fresh candidate SQL with server clock, transaction lock and ledger; no deployment. Historical complete roster, exact reward matrices, social events and full UI acceptance remain open.

## Batch 3 candidate

[AIME implementation checkpoint](research/BATCH_3_AIME_CANDIDATE.md): policy/experiment core, disabled provider and mock lifecycle, durable defeat settlement, signed config transport candidate and local diagnostic counters. Source only; native SDK, real reward verification, launch policy and stabilization pending. No commercial influence on difficulty.

## Batch 4 stabilization checkpoint

[Release candidate validation](research/BATCH_4_STABILIZATION.md): source repairs and a consolidated local validation gate. Do not mark mechanics or release verified until exact-commit runtime evidence and physical acceptance are recorded. Ads and proposed +2% difficulty remain disabled/unapproved.

## Owner gameplay feedback correction — 2026-12-02
Candidate 0.8.3/code 14, ruleset flight-0.8.3. Rush and speed rush suppress guardian/companion attacks and clear existing shots/blade; dash preserves split fragments and boss spirits; blast applies bounded damage to split bodies. Normal boss HP first 325 vs 151, new progressive curve capped 16000; raid HP unchanged at 410. Lethal hits cannot skip phase two. Death 66 ticks vs 46, pattern-colored multi-burst and local shake, delayed global reward attraction (12 ticks); existing rewards and recovery duration retained. Cache sprite-state resolution including absent optional art. No measured FPS gain yet. No economy, inventory, ad or production deployment changes. Old score archive/checkpoint support remains; drain old online attempts and coordinate verifier before deploying new SQL. Regression assertions added; actual Godot validation and device gameplay pending. Exact boss pacing remains provisional.

## v0.8.3 consolidated owner validation — 2026-12-02
Exact tested SHA 7301a3f5155197f22a7c7b5f628ace3a19cd60c6, Godot 4.7.2.stable.official.ed1daf0bf, version 0.8.3/code 14/ruleset flight-0.8.3. Static contract and import PASS, all 12 smoke suites PASS, extended flight/Assist/raid simulations PASS, Android debug export/signing PASS. Ranked sample score 139, wave 12, bosses 1, ticks 3365, verification true (previous 0.8.2 sample score 602, wave 34, bosses 5, ticks 7918); difficulty is materially higher in this sample, human balance not established. Extended three-seed comparison baseline score 470/10565 ticks, candidate 613/10800 ticks, six bosses, peak 48, verified true. Assist seeds 42/77 scores 201/209, damage 715 each, consistent true. All eight raid replays consistent; seven victories, Iron Orbit impact defeat (368/410 damage). APK build/above-all-debug.apk SHA-256 9160506ccaf2f57a74f22fc8d4d1428ba69368dd2b7582024a837c7943ba8cef. Owner manifest build/validation/7301a3f51551-20261202T064042Z/manifest.json. Missing app icon and ADB refusal during export were non-blocking. Post-build adb install FAILED: emulator-5554 not found; new APK not installed/launched yet. Reconnect or start intended test emulator and install existing APK without rebuilding. Human rush, boss victory, audio and FPS acceptance, physical-device QA and staging backend remain pending. No production deployment or release approval.

## Owner feedback: boss attacks and offscreen homing — 2026-12-02
Candidate 0.8.4/code 15/flight-0.8.4. Cinematic boss first volley after 36 active ticks (0.6s, modest Assist delay), telegraph 24 ticks; existing subsequent attack intervals retained. Short opening HP floor prevents phase changes/defeat and split body removal until 54 ticks after first volley, preserving readable attacks for high-DPS crews. Existing rush/clear interactions still protect the player; no claim every volley hits. Homing acquisition and normal/power projectile collision require target center inside screen bounds; bosses additionally require completed entrance. Tests cover first/second phase opening and off-screen/visible projectile targeting. Previous collection records and pending checkpoint settlement explicitly accept 0.8.3; old replay verification stays versioned. Existing economy and raid HP unchanged. No live SQL deployment. Runtime and playtest pending; candidate attack window is original tuning, not measured historical EverWing timing.


## 0.8.5 mobile application checkpoint

The [implementation commit](https://github.com/araneabyte/above-all/commit/b427451e9ae2256bd687cacf8b329361789f7f86) retains `flight-0.8.4`. The approved minimal flight HUD, saved progression and economy rules carry forward.

| Area | Implemented and exercised | Remaining acceptance |
| --- | --- | --- |
| Combat and bosses | Existing off-screen target filter, opening boss volley, split-body health and dash suppression passed the consolidated suite. The raid listing now returns credited damage and open status without a SQL alias collision. | Human boss pacing and balance, touch responsiveness and sustained low-end Android performance. |
| Guest and first flight | Offline entry, device journal and a skippable, replayable eight-step flight lesson. Smoke test completes all steps and checks that training grants no rewards or records. | Fresh-install Android flow and interactive crew, progression and upgrade lessons. |
| Lobby and settings | Profile and Settings, Store, Characters, Home, Quests and Ranks. Local picture or default emblem, profile stats, volume persistence, motion and effects controls. | Android picker and cropping controls, safe-area acceptance, approved Terms and Privacy, and scheduled and server notifications. |
| Accounts and online | PIN sign-in, registration and recovery views, session expiry feedback and server-confirmed lifecycle actions. Disposable SQL and local Edge tests pass. | Hosted staging, authenticated profile and avatar sync, guest-to-account reconciliation and competitive synchronization end to end. |
| Store and collection | Existing earned-coin Guardian transactions and companion equipment, XP and evolution. Mystic Fruit inventory and reveal use the existing count and odds. | Detailed character views and separately authored final character art. No unsupported items are exposed as purchasable. |
| Art and effects | All 27 approved drop concepts packed, gem and chest states checked. Five procedural zones, raised-weapon Rush fallback, native splash and bounded effects. | Human readability checks, final environment/enemy art, additional combat VFX and final audio. |
| Flight Lab | Isolated desktop debug session, spawn controls, preview, entity diagnostics, collision shapes and test coins/XP. Rehearsal verified with no online start or trial awards. | More tuning controls and a rendered device pass. |
| Android | 0.8.5 code 16 arm64 debug APK exported and signature verified. All 12 Godot smoke suites and flight, Assist and raid simulations passed. | Emulator and physical-device sessions, sustained FPS and production signing. |


## 0.8.6 application and flight update

- Live idle field uses the equipped flight crew, six island shortcuts, a safe-area layout and intentional drag entry. The combat arena remains 480 × 854 in every portrait layout.
- Guardian and companion grids, previews, independent equipment, upgrades and evolution use the existing practice journal. Store and inventory continue using earned coins and existing Mystic Fruit odds by rarity.
- Eight bosses have sequenced moves and telegraphs. Phase 2 preserves in-flight threats and cancels incompatible attacks. The server and client share the new `flight-0.8.6` replay ruleset.
- Mouse, Cat, Dog, Bird and Capybara join the existing companion pool. Same-family copies keep individual stages and XP. Capybara shares Crossbreed's bonus hit and has one short-lived emergency shield to limit stacking.
- Previous 0.8.5 scores and continuation receipts are retained. Practice backups and private profiles are available in the dedicated staging schema. See [backend staging](BACKEND_STAGING.md) for the migration and remaining integration gates.
- Remaining acceptance covers physical Android visuals, safe areas, touch, audio, the photo picker and notification delivery. Final art remains a separate deliverable. Closed-app notifications and hosted staging are still open.

## v0.9.0 candidate

| Area | Implemented and exercised | Open |
| --- | --- | --- |
| CORE-07 / ENC-01 | Mixed staggered, swept and wedge rows from wave eight after a boss defeat. Fast flanks and protected lanes leave an entry gap. Normal and ranked add telegraphed ranged support after two boss defeats. Assist uses lighter mixed rows. Seeded replay and formation regression passed. | Human readability and difficulty across loadouts. |
| PWR-10 / BOSS-01 | Overlapping Rush, Shield, Slow and Magnet regression. All eight raids replay consistently. Content Studio can inspect both boss phases, restart a volley and advance individual ticks. | Human pacing and projectile density across all equipment. |
| META | Daily and weekly objectives, completion history, a 10-coin daily reward, roster counts and new lifetime milestones. Existing expedition durations, eligibility and settlement remain in use. | Evaluate objective rewards and score gates after human playtests. |
| UX-02 / UX-04 | All six full-screen destinations, nested inventory and character pages, live idle return, and Store and Characters scroll restoration rendered at two portrait sizes. Studio imports optional art by stable ID. | Final original assets and physical-device touch acceptance. |
| Online and operations | Backup revision retry, cloud conflict review, account-scoped practice receipts, reviewer and operator permissions, event and raid scheduling. Local PostgreSQL and Edge fixtures passed. | Dedicated staging, closed-app notifications, verified push delivery and concurrent hosted acceptance. |

The replay issuer and verifier use `flight-0.9.0`. Historical 0.8.5 and 0.8.6 scores stay in their existing archives. The economy simulation records provisional observations using fixed sample profiles. [Validation log](VALIDATION_LOG.md)

## Original roster and economy checkpoint

| Boss | Element | Normal projectile | Signature attack |
| --- | --- | --- | --- |
| Octopus | Water | Black ink | Tentacle Slam |
| Tortoise | Wind | Compressed air | Neck Snap |
| Jellyfish | Water | Translucent jelly | Aerial Dive |
| Fat Dragon | Fire | Flame | Focused Flame Sweep |
| Scorpio | Earth | Stinger spike | Rising Spikes |
| Black Cat | Shadow | Claw slice | Slice Rush |
| Banana Capybara | Water | Saliva droplet | Stun Saliva |
| Frost Bear | Ice | Ice crystal | Frozen Field |
| Thornback Gorilla | Plant | Thorn seed | Vine Trap |
| Thunder Butterfly | Lightning | Electric spark | Electric Wing Pulse |
| Toxic Toad | Poison | Toxic droplet | Toxic Pollution |
| Radiant Axolotl | Light | Light orb | Flash Bloom |
| Steel Porcupine | Metal | Metal quill | Iron Ball Rush |
| Astral Manta Ray | Gravity | Gravity orb | Gravity Vortex |
| Sonic Bat | Sound | Echo wave | Sonic Scream |

- Free Flight, Assist and solo boss trials use the original roster under `flight-0.10.0`. Original boss specials share the tracking, lock, active and recovery timeline. Its hit geometry drives both the warning and the active effect, and Flight Lab can inspect it. Target locks, representative dodge routes, stun recovery, frost slow, and steerable gravity pull have automated coverage. Staged Raid Token boosts affect practice only. The online ranked and raid rules remain at `flight-0.9.2`.
- The initial release list enables Fairy (Neutral), Mech (Wind/Lightning), Crossbreed (Fire/Earth), Glacier (Water/Ice), Treasurer (Plant/Poison), Echo (Light/Shadow), Ascendant (Gravity/Sound), Steampunk (Metal/Fire), Scout (Shadow/Wind), and Mentor (Light/Water). Saved owners can still use Guardians outside the release list. Damage uses 150%, 100%, or 75%, with 70/30 weighting for dual affinities and direct advantage taking precedence for Light and Shadow. Cadence, damage, boss timing, drop rates and release availability are provisional.
- Characters opens the equipped Guardian with a live projectile preview and upgrade comparison. The optional collection, Companion showcase and both equipment slots remain available. The Store has dedicated Guardian details plus Pets, Skins, Mystic Fruits, and Boosts. Gem offers and Raid Token boosts use the staging server wallet. Existing companion hatching, evolution and saved fruit counts are preserved. The former coin fruit offer has moved to Gems. See [backend staging](BACKEND_STAGING.md) for the promotional reward and audit flow.
- Approved coin spin and Rush artwork are retained. Each gem retains one approved perspective pose selected by a presentation-only RNG. The new living meteor and original boss roster use replaceable procedural drawings. Flesh out the final sprite clips, sound, recovery and defeat animations in Content Studio. Toxic clouds use exposure buildup to fit the single-hit combat model. Flash Bloom uses a gradual low-opacity gold haze with a reduced-effects border.
- Consolidated Godot smoke checks and disposable PostgreSQL fixtures cover migration, combat, replays and transactional rewards. The Guardian and Store flow, all 15 boss specials, the reduced Flash Bloom effect and the meteor/drop separation were rendered at 480×854 and 432×936. Physical-device touch, audio, accessibility acceptance and hosted staging are still pending.

## 2026-12-05 flight presentation pass

- CORE-03 and CORE-09 gain travel-based visual scaling, separate crew recoil and elemental trails. Projectile speed, cadences, damage, collision geometry, formation anchors and visible-target rules continue on `flight-0.10.3`.
- PWR-04 gains a tapered track, smoother transition to accelerated scenery and white smoke at individual defeat positions. The existing swept contact and reward paths still determine when an enemy dies and drops loot.
- BOSS-01 and BOSS-09 gain elemental side trim, weakness labels, a 182 px body-relative health bar for original bosses, and original fallback idle and hit poses. Regression checks exercised both phases and all fifteen original signatures with damage enabled.
- The original five biomes have two baked terrain layers and cloud-masked transitions. Home landmarks, destination plaques, Store offer cards, the crew showcase, fruit reveal, upgrade ribbon and results received presentation updates.
- Captures cover both requested portrait sizes on Linux. The direct historical footage comparison, hand-authored character and boss packs, full navigation art pass and physical Android playtest remain open. See the [validation log](VALIDATION_LOG.md#2026-12-05--flight-presentation-pass).


## 2026-12-05 flight ruleset 0.11.0

- CORE-05 and CORE-06 separate completed, terminated and revived outcomes. Local interruption settles the durable coin checkpoint and returns to Home. Only a finalized natural death without a revival advances eligibility.
- ENC-02 removes ordinary projectile attacks in the expanded local ruleset. BOSS-01 uses a seeded 15-entry rotation, and BOSS-09 retains encounter-count scaling and explicit trials. Boss warnings use red geometry with separate tracking and lock treatments.
- PWR-04 now appears as Storm Rush. Arcane Laser retains its legacy behavior and uses a distinct orb. The local roster adds Arcane Barrage, Celestial Judgment and a persistent Ricochet Bonus.
- See the [power-up and replay rules](FLIGHT_011_RULES.md) and the [validation log](VALIDATION_LOG.md#2026-12-05--gameplay-corrections-and-special-power-ups).

## 2026-12-05 flight ruleset 0.12.0

- CORE-04 and CORE-09 add three hidden base lives, post-hit protection, boss restoration and reduced-motion feedback in eligible local flight.
- BOSS-01 uses delayed, bounded tracking and keeps one reachable route through the locked signature when adding compatible volleys. Original rotation and encounter progression carry forward.
- CORE-05 and CORE-06 show live score and distinguish local completed, revived and terminated history with the stored score, coins and boss count.
- UX retains the six full-screen destinations. Store and character states, fruit reveal, local and verified ranks, and event and raid availability use the existing catalog and access rules.
- [Flight and replay rules](FLIGHT_012_RULES.md) and [validation](VALIDATION_LOG.md#2026-12-05--guardian-survival-and-boss-tracking).
