# AIME — Intelligence, monetization and continuation architecture

Status: PROPOSED / NOT FINAL. December 2, 2026. Planning only. Baseline ef08f95d73f704e22792b93f2e62cb85a6a7de34. No ads, provider credentials, deployment, game rules, production database or player data changes.

## Historical references and intent

EverWing used selective video-ad testing, confirmed by its [official FAQ](https://www.playeverwing.com/index.html). October 2017 reporting describes rewarded video and interstitial formats in the early Instant Games rollout: [GamesBeat](https://gamesbeat.com/facebook-starts-to-monetize-instant-games-on-messenger/), [PocketGamer](https://www.pocketgamer.biz/monetisation-instant-games-facebook-messenger/), [one-year review](https://www.pocketgamer.biz/facebook-instant-games-one-year-on/). Community documentation reports an optional Silver Egg ad ([Eggs](https://everwing.fandom.com/wiki/Eggs)), two video-gated quest routes ([Quests](https://everwing.fandom.com/wiki/Quests)), later gem ads ([Update Log](https://everwing.fandom.com/wiki/EverWing_Update_Log)), and boost ads ([2020 player report](https://www.reddit.com/r/EverWing/comments/f5xsyg)). These describe particular versions, not a recovered monetization engine. No reliable evidence here confirms the original EverWing used an identical revive-ad flow, Block Blast-style proprietary traits/arms, or ad-driven difficulty. Above All should preserve earned offline alternatives for all core progression. Do not copy historical ad-gated content.

[Owner-provided Block Blast teardown](https://ayoships.com/breakdowns/block-blast) (Oct 15, 2026): third-party investigation; indexed extracts previously retrieved, direct page unavailable. Study modular policies, variants, remote configuration, reward flow and aggregate operational measurement. Do not implement intentional loss generation, ad-value-driven combat, targeting based on vulnerability, near-record traps or hidden penalties. EverWing remains the gameplay/difficulty baseline. The separate tentative +2% repeat-revive concept is not final and must not depend on ad views or revenue.

## Integration gap

Current run_state.gd has READY, RUNNING, PAUSED, DEFEATED. game_root.gd immediately settles on defeat or submits online replay. Introduce an explicit suspended-defeat state before settlement; never undo a settled run to revive it. Current candidate SQL has revived mode but revive returns provider_not_configured. Existing player_model.gd is Assist-oriented. Do not feed ad metrics into combat or replay verifier. The following are proposed modules, not implemented files.

## Architecture and contracts

| Module | Responsibility |
| --- | --- |
| policy_registry | Typed allowlisted traits, arm variants, compiled defaults, schema validation, dependency resolution |
| policy_snapshot | Immutable per-run policy; separate live emergency ad disable (no new offers; honor earned rewards) |
| experiment_assignment | Stable random install-scoped assignment and holdout, eligibility and consent; no device fingerprint |
| gameplay director | Versioned deterministic progressive difficulty, seed, stage and loadout; no commercial input |
| player intelligence | Skill/performance history for noncommercial Assist only; opt-out and local processing |
| revive director | Organic defeat eligibility, user choice, one-time continuation, safe recovery and final settlement |
| ad director | Consent, readiness, caps, cooldown, placement, provider lifecycle |
| ad provider | Provider-neutral preload/show/close/reward API; opaque attempt ID; NullProvider and MockProvider before SDK |
| reward ledger | Idempotent callback receipt, durable local transaction, optional authoritative verification for online entitlement |
| telemetry | Bounded consent-aware queue; aggregate ad and satisfaction metrics; no identity secrets |
| config service | Optional signed versioned declarative config; compatibility, expiry, staged rollout, rollback; no downloaded scripts |
| admin (later) | Draft, validate, preview, approval, publish, rollback, aggregate reports; restricted roles and audit |

### Traits/arms

Illustrative candidates only: revive_limit {disabled, one, two}; intro_ad_free {three runs, ten minutes}; rewarded_cooldown {60,120,180 seconds}; offer_layout {compact, results overlay}; preload {start, safe transition}; provider {disabled,mock,native}; post_results_interstitial {disabled, limited}; telemetry {off,minimal,consented}; difficulty {versioned baseline, opt-in Assist}. Initial default for all live ads disabled. Test settings are not launch approval. Difficulty config is versioned and separate; no ads/experimental assignment can modify competitive mechanics.

Config includes schema_version, config_id, supported_app_range, issued_at, expires_at, trait values, experiment id/arm/weight and kill switch. Validate ranges, total arm weights, compatibility, signature and expiry before atomic activation. Invalid/offline config => bundled safe defaults or unexpired last-known-good. Freeze policy at run start, not mid-fight. Emergency disable stops new offers regardless of snapshot. No executable trait payloads.

## Revive state machine

RUNNING → ORGANIC_DEFEAT_PENDING → ELIGIBILITY → OFFER (if ready) → USER_ACCEPTS → AD_SHOWING → VERIFIED_REWARD → RECOVERY → RUNNING. Decline, no fill, skip, timeout, failure, disabled provider, offline or unsupported mode => FINAL_DEFEAT → SETTLE_ONCE → RESULTS. App closure during pending offer restores finalizable snapshot or valid earned continuation, never grants both. Define crash behavior before enabling offers. Freeze simulation during offer/ad, restore stage, score, coins, loadout, RNG and clocks; clear immediate hazards and grant bounded recovery grace according to a separately approved ruleset. Prevent duplicate callbacks and duplicated loot via unique run_id + offer_id + attempt_id; verified reward is consumed once. Reward/close callback order may vary, use bounded resolution window and no UI hang. Do not award revive solely for opening an ad.

Offline game continues with no ad SDK/network requirement. NullProvider returns unavailable. Optional earned offline revival is a separate decision. Clean ranked and shared raid attempts do not receive ad revive by default; any permitted revived replay requires versioned continuation event and isolated records. Never silently change accepted competitive run policy. Preserve previously earned currency and owned content.

## Advertising and experiments

Initially evaluate optional revive only. Historical EverWing alternatives (egg bonus, optional boost, optional quest bonus) are research candidates for later product review; all must have ordinary earned paths and must not be required to play. Interstitials not approved; if considered later, only at natural post-results breaks and limited by transparent caps. No banner in combat. Explicit accept/decline, no countdown pressure. Never choose ad exposure based on how close someone is to their record, ad valuation, losses engineered by generation, or predicted vulnerability. Do not use commercial data to set difficulty; aggregate revenue metrics may compare placement experiments only.

Record minimal events: policy_assigned, eligible/blocked(reason), offer_shown, accepted, declined, load_ready/no_fill/error, show_started, reward_received/verified, closed, revive_applied, settlement_completed, optional feedback. Include opaque IDs, policy version, timestamps, duration and placement; no raw PIN, contact details, location, advertising identifiers in game analytics. Explicit consent/retention/delete policies required. Track opt-out, error rate, acceptance, completion, successful continuation and crash/duplicate rates; aggregate ad impressions and revenue by placement/arm with retention and satisfaction guardrails. Stop experiment for reward errors, excessive interruption or adverse user feedback; don't optimize revenue alone. Cap queue, use batching and idempotent upload, never block offline game on telemetry.

## Future optional Supabase backend

Proposed private tables: policy_versions, policy_publish_audit, experiment_definitions, experiment_aggregates, reward_attempts, reward_receipts, consent_state (only if needed). RPCs: get_public_policy, record_consented_events, verify_reward, claim_reward; admin routes separately authorized. Public config contains no secrets. Service role only on trusted backend, least privilege, rate limits, row access and audit. Provider callback verification authenticates signature and placement, deduplicates provider transaction ID, validates opaque attempt mapping and reward status. Do not accept client revenue estimates as entitlement proof. Remote config service failure must not disable offline flight. Provider choice, callback contract and retention periods remain pending; use official provider docs at implementation time. No database deployed.

## Phases and acceptance gates

1. Approve product rules: number of offers, ad-free intro, caps, cooldown, mode restrictions, offline revival, reward types, consent/age protections. Research only until owner approval.
2. Local core: typed configs, deterministic assignment, NullProvider/MockProvider and unit tests. No real ad calls. Reject malformed config and verify offline fallback.
3. Lifecycle: pending defeat and journal/settlement refactor, mock reward success/decline/timeout/no-fill/duplicate/out-of-order/process kill, safe recovery, versioned replay if necessary. Test uninterrupted normal flight and exactly-once reward/currency.
4. Android SDK: select provider after checking current requirements, build a Godot-compatible bridge and test IDs only. Physical device testing for focus, back, resume, rotation, consent, network changes and reward timing. No production IDs.
5. Staging backend: signed config, validated publish/rollback, provider verification, restricted admin, aggregate metrics, account/session separation. Disposable staging only; parallel callback and tamper tests.
6. Experimentation: bounded test variants, stable assignment, holdout, minimum sample plan, consent and satisfaction criteria; feature flags default off.
7. Release approval: store/privacy/ad policies, age-appropriate treatment, physical offline QA, crash-safe reward claims, clean leaderboard integrity, one consolidated test/build. Enable only after approval. No ad-dependent difficulty changes.

## Open decisions

Provider (AdMob or alternative), ad frequency/limits, thresholds, intro period, paid vs earned mechanics (owner prefers no purchases), optional offline revival, reward types, post-results placements, telemetry consent/retention, admin UI, precise recovery effects and compatibility with future combat parity ruleset. Original exact difficulty values remain research gaps. All numerical examples are provisional. No code or runtime configuration changes in this checkpoint.

## Batch 3 checkpoint

See [Batch 3 AIME candidate](BATCH_3_AIME_CANDIDATE.md) for implemented foundation and remaining launch blockers. Draft ad caps, +2% modifier and production provider remain unapproved.
