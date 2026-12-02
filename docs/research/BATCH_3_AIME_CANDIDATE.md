# Batch 3 — Intelligence and monetization candidate

Status: source candidate; runtime and staging validation pending. Owner requested continuation after Batches 1 and 2. No live ad provider, signing key, experiment rollout or commercial configuration approved.

## Implemented

- Typed Traits and Arms registry with allowlisted values, compatibility/expiry checks, normalized 10,000-weight assignment, stable consented install-scoped arm selection and safe holdout. Policy snapshot freezes at run start. No combat difficulty traits.
- RSA/SHA-256 exact-payload signature verification, atomic last-known-good cache, expiry fallback and explicit authenticated refresh adapter. Bundled public key is intentionally empty; the app never requests config automatically. Candidate SQL serves published envelopes through a rate-limited read-only action with private tables and service-only grants. No publishing UI or signing keys committed.
- Disabled provider by default; explicit mock injection is headless debug only. No native SDK, real ads, ad IDs, consent SDK or live interstitials. Test values are not launch defaults.
- Pending organic defeat freezes combat. Explicit accept/finish, provider callbacks tied to unique attempt ID, close-before-reward bounded grace, no reward on error/skip/no-fill/timeout, offer/cooldown/session caps. Durable local receipt before same-run recovery. Hazards cleared without generating extra loot; stage, counters, enemies, drops and RNG retained; 120-tick grace is provisional recovery tuning.
- Local pending-defeat checkpoint and idempotent settlement. If killed during offer or continuation, next launch settles only the most recent durable defeat checkpoint, not full simulation restoration. Continued earnings after that checkpoint are not recoverable. No replay frames or credentials in checkpoint. Continued best and Assist continued best separated from clean records; no sync/replay submission or Assist training from continued runs. Ranked/raid/trial excluded.
- Consent-controlled bounded in-memory diagnostic event counts, default off; opt-out clears counts. No ad values, user vulnerability metrics, network analytics or user identifiers sent. Stable installation identifier only created with separate optional experiment participation; no fingerprinting.
- Added twelfth smoke suite with signed payload, cache, invalid traits, stable arm, mock callback order, timeout, crash settlement, consent and scene continuation fixtures. Runtime execution pending.

## Boundaries

Combat ruleset remains flight-0.8.2 for ordinary, clean runs. The proposed +2% difficulty modification is not implemented. Live provider selection, legal/age consent, approved offer limits, native Android SDK, signed key provisioning and rotation, authoritative provider callback verification, admin publication/rollback tooling, remote telemetry and staging migration are not complete. Config refresh is disabled in the shipped candidate; no production backend modified. Existing Edge and SQL changes are source-only. No Godot or database executable available in this editing environment; no new test pass claimed.

Batch 4 should consolidate all 12 smoke suites, validate legacy saves and checkpoint failures, fix parser/runtime issues, run long seeded gameplay and economy balance, verify clean competitive replay, and perform physical Android QA. Keep ads disabled until separate provider and launch policy approval. Final artwork follows stabilization.
