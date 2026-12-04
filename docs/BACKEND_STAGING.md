# Backend staging

The 0.8.6 candidate uses the existing Supabase Edge function and a separate trusted replay worker. No hosted project was changed. The schema and Edge function still need a disposable staging run.

- Apply `backend/sql/above_all_schema.sql` to a fresh, dedicated staging database. For an existing 0.8.5 staging database, apply `backend/sql/above_all_v086_staging.sql` after draining prior-rule replay jobs. Run both SQL smoke fixtures against a disposable database.
- Deploy `supabase/functions/above-all-api/index.ts` with gateway JWT verification disabled only for this opaque-token endpoint. The endpoint verifies the bearer token. Set `AA_PIN_PEPPER` in the Edge environment. Keep service credentials in the service and replay worker environment.
- Deploy the worker from the same `flight-0.8.6` ruleset as the issuer. It replays the server loadout and seed, including the ranked time limit or authorized raid boss. Drain old-ruleset verification jobs with their original worker before a cutover. The current leaderboard displays current-ruleset scores.
- Raid deadlines apply at submission. Staging uses eight catalog slots and requires 80 seconds remaining before another attempt can start. Worker completion uses the queued submission timestamp so worker lag can cross the close time. Verify shared HP, concurrent claims, queue expiry, account isolation, and duplicate submissions.
- Offline records, wallets, crew, practice and quests use local storage. Manual practice uploads bind receipts to the signed-in project and username. Those receipts never credit the server wallet. Active and finished online attempts may be managed independently of the local journal.
- Android offers opt-in remembered sign-in using Android Keystore-backed AES/GCM through Godot’s Java bridge. The vault is separate from profile snapshots. Desktop sign-in is held in memory. Android hardware testing remains open.
- Validate custom PIN and recovery rate limits, session expiry, and credential rotation before public access. Revive ads remain disabled pending a provider and verified receipt testing.

Batch 4 adds a guarded local validation runner and bumps Android version code to 13. The candidate schema has the raid energy ledger and signed AIME envelope read path, but remains unpublished/undeployed. No live keys, ad provider callbacks, or admin publish controls. Do not use the fresh schema as a migration on a populated database.


## Account lifecycle in 0.8.5

- Deactivate revokes all sessions and hides the account in ranks, friend listings and friend lookup. Enter the current PIN to reactivate. Recovery while inactive replaces the PIN and returns a new recovery code with no session.
- Permanent deletion requires a valid session for the same account, the current PIN and an explicit confirmation. The transaction removes credentials, sessions, wallet, personal results, friends, claims and attributed raid contributions. It preserves aggregate raid HP so other players keep raid outcomes. The separate on-device flight journal remains available.
- The candidate schema and both SQL smoke fixtures passed in a disposable embedded PostgreSQL database. The TypeScript Edge handler also passed against that database with a local RPC adapter, including recovery while inactive, request throttling, cross-account deletion rejection and token revocation. Hosted gateway, network behavior, backup handling and concurrent transactions still require dedicated staging.
- Before a hosted rollout, approve the privacy notice, treatment of provider backups, support contact, and any data-retention requirements. For a populated environment, prepare a forward migration for the lifecycle column and function updates before deploying the matching Edge function.
## Practice backup and identity in 0.8.6

- A player can explicitly back up or restore a practice journal under an authenticated account. The server checks the expected backup revision. Restore saves a separate copy of the device journal, retains receipt IDs, and preserves the on-device session, settings, and online attempts. A device journal already backed up under one account cannot be uploaded into another account.
- Online rankings list verified scores and the player's selected emblem. Uploaded PNG avatars and private practice journals live in account-scoped tables and are removed on successful account deletion. Competitive wallet, raid contributions and ranks derive from verified server transactions.
- Game reminders check local expedition and milestone state and signed-in event and raid records while the app is open. Android notifications require system permission. Background scheduling and remote push delivery still need device and provider integration.
- No hosted Above All staging project was identified. Hosted rollout requires a dedicated project, approved Terms and Privacy Policy, and an owner decision on provider backup retention and account deletion handling.

## v0.9.0 backup and operator workflow

For a fresh dedicated environment, apply `backend/sql/above_all_schema.sql` followed by `backend/sql/above_all_admin.sql`. For a 0.8.6 environment, finish queued replays with the old worker, then apply `backend/sql/above_all_v090_staging.sql` and the admin SQL. Deploy the matching Edge handler and `flight-0.9.0` replay worker as one rollout. Run the account, raid and admin smoke fixtures on a disposable database.

The device stores the exact pending backup payload before requesting a write. The server recognizes a retry for the same payload and revision after a lost acknowledgement. A different payload with a stale revision opens a choice between keeping the device journal and restoring the cloud journal. Restoring retains a separate device restore point. The practice journal and verified competitive data have separate settlement paths.

Provision a role for a named Above All account through the dedicated database operator. The reviewer can inspect accounts, schedules, draft configs, verified scores, diagnostics and audit. The operator can also write validated content drafts and schedule windows. Guardian, companion, economy, reward and fruit drafts require a separate reviewed ruleset update to take effect. The scheduling endpoints publish event and announcement windows and create raid windows directly. Audit rows record the actor, time and before/after data. The CLI uses the same opaque session as the game and the project's publishable key.

```sh
python3 tools/admin.py diagnostics
python3 tools/admin.py review_scores
python3 tools/admin.py put_event --data event.json
```

Set `AA_PROJECT_URL` and `AA_PUBLISHABLE_KEY` for the dedicated environment. The CLI prompts for a current operator session, or accepts `AA_OPERATOR_SESSION` from the environment. Use an input file containing the operation fields, as shown in `backend/sql/admin_smoke.sql`.

App-open notices have independent switches for expeditions, rewards, raids, events and announcements. Android notifications check OS permission. Sign-out or account deactivation clears online categories. Closed-app scheduling and remote push registration and delivery remain open. No hosted database or Edge function was deployed for this validation.


### Off-screen enemy entrance hotfix
For existing 0.9.0 staging, drain outstanding replay jobs using their matching worker, then apply `backend/sql/above_all_v091_staging.sql` and deploy the matching `flight-0.9.1` client and verifier. For older staging, apply the previous required migrations first. Fresh schema issues the new ruleset directly. No hosted deployment is performed by this change.

### Boss approach projectile continuity hotfix
For 0.9.1 staging, drain its replay queue with the original worker, then apply `backend/sql/above_all_v092_staging.sql` and roll out the matching `flight-0.9.2` client and verifier. Older staging requires its preceding migrations. No hosted rollout performed.

The current `above_all_v092_staging.sql` also fixes a leaderboard query alias that collided with the raid record variable. Reapply it to any disposable 0.9.2 staging database that already has the earlier function. This update replaces the RPC body and preserves existing scores, games, and wallet rows.

## Promotional rewards and Store settlement

Apply `backend/sql/above_all_market_staging.sql` after the current schema and admin SQL in a disposable database. Run `above_all_smoke.sql`, `raid_smoke.sql`, `admin_smoke.sql` and `market_smoke.sql` there. The updated Edge handler adds account-authenticated wallet, offer, redemption and operator routes. The competitive verifier and raid catalog continue to use `flight-0.9.2`. Original bosses use the local `flight-0.10.0` practice ruleset.

Use `python3 tools/admin.py reward_issue --data issue.json` with an authenticated operator session. The request contains `reason` (`promo`, `event`, `compensation`, or `giveaway`), ISO 8601 `expires_at`, `max_uses` from 1 to 1,000, and a `bundle` such as `{"gems":30,"fruit":1}`. It can also include an `account` UUID and an internal `reference`. The issue response returns the generated code once. The database keeps a digest, limits, the reward definition, and an issuance record. `reward_history` lists recent code records and redemption receipts. `reward_revoke --data revoke.json` takes the code record `id` and revokes its remaining uses. Operators can issue and revoke. Reviewers can read history.

The wallet lock, row-level code lock, unique redemption journal entry, and client request receipt keep reward delivery atomic and retryable. The market journal records debits, credits and inventory grants. A verified raid reward claim awards one Raid Token in the same transaction. Pet, skin, fruit and boost receipts are applied idempotently to the device journal. Practice boosts are reserved through the server for one device and are consumed at launch.

The disposable PostgreSQL fixtures cover account isolation, expiry, revocation, request throttling, duplicate redemption, wallet debits and raid token settlement. Hosted staging end-to-end behavior and concurrent request load still need validation. Issuance is limited to the four reward reasons above. Commercial code issuance requires separate policy verification before implementation.
