# Backend integration contract — draft 0.1

Provider not selected. This is a specification, not a deployed backend or security certification. Client v0.3.0 persists run-summary events locally; none have been uploaded.

## Account
- Username: ASCII alphanumeric, 3–6 characters, case-normalized unique key. PIN: exactly seven digits, treated as a string, never stored raw, sent only over TLS. Recovery: random high-entropy single-use recovery code, hash at rest; rotate sessions on recovery.
- Server: Argon2id or equivalent password KDF with unique salt and server-side pepper; rate limits per account and origin, enumeration-resistant responses, bounded attempts and recovery abuse monitoring. Short-lived access token, rotating refresh token, secure platform storage. No email or phone required.
- Never trust a user ID from request body; derive it from the authenticated session. Do not embed service keys in game or public repository.

## Entities
accounts, sessions, recovery_credentials, player_wallet, wallet_ledger, character_ownership, companion_instances, run_attempts, run_replays, sync_events, leaderboards, friends, raid_instances, raid_contributions, raid_claims, ad_revive_receipts, event_definitions. Store server UTC timestamps; schema/ruleset version on every run. Foreign keys, integer amounts, unique event and claim keys, transaction boundaries, rate limits, row-level isolation.

## Client sync
POST /v1/sync receives client event IDs, type, ruleset, seed/attempt reference, bounded payload and replay reference (when consented/required); returns accepted/rejected/conflict receipts and authoritative snapshot revision. Server must deduplicate by (account_id,event_id), verify allowed state transitions, and atomically update ledger/inventory. Offline client balances provisional; local outbox cannot directly grant online coins. Old local runs without authoritative attempts are practice-only unless explicitly migrated by approved policy. Client must not remove events until receipts are durably applied. Current outbox only stores run summaries; shop, egg and quest event coverage, network transport, receipt application, revision conflict resolution are NOT implemented.

## Competitive runs
Server issues signed attempt ID, seed, ruleset and loadout snapshot; replay verifier independently re-simulates allowable input, validates timing, movement, boosts, death and exact result. Offline recordings are unsigned consistency evidence only. Challenge, Assist, revived and practice runs remain distinct; only accepted eligible attempts enter competitive rankings. Do not accept arbitrary client score, damage, time, XP or coins. Bound replay length, payload size and CPU.

## Raids
Authoritative shared HP, expiry UTC, eligible attempt and contribution caps; atomic contribution keyed by attempt ID; unique claim per account/raid; prevent contributions after expiry/defeat. No requirement for real-time networking initially. Server-issued reset schedule, rewards and eligibility. Test simultaneous damage/claim, retry, disconnect and expiry.

## Ads and privacy
Optional verified rewarded-ad completion after defeat only. Server validates provider callback and single-use receipt before revive; failure/no-fill/decline never blocks normal play. Ads never influence pre-defeat patterns or clean scores. No IAP or paid currency. Local replay capture opt-in and deletable; avoid transmitting unrelated device/user data. Define retention, deletion and consent policies before launch. Aggregate metrics and experiments behind explicit policy/consent; fixed Challenge never changes per ad or cohort. No provider selected or integration claimed.

## API contract status
All endpoints above are proposed; none live. Next step: owner selects backend and ad provider, implement and test authenticated service with real integration environment.

## v0.4.0 candidate implementation
See backend/sql/above_all_schema.sql, supabase/functions/above-all-api/index.ts and docs/BACKEND_STAGING.md. Candidate uses peppered PBKDF2-HMAC-SHA256 (600,000 iterations) and hashed opaque seven-day tokens, not Argon2id or Supabase Auth JWTs; deployment performance/security review required. No hosted project selected or modified. Practice-only sync receipts, not online reward validation. Backend remains unverified.
