# Backend staging

The 0.8.5 candidate uses the existing Supabase Edge function and a separate trusted replay worker. No hosted project was changed. The schema and Edge function still need a disposable staging run.

- Apply `backend/sql/above_all_schema.sql` to a clean, dedicated staging database. Run `backend/sql/above_all_smoke.sql` and `backend/sql/raid_smoke.sql` there. If a prior candidate is in use, prepare a forward migration and preserve accounts, wallets, ledgers and verified results.
- Deploy `supabase/functions/above-all-api/index.ts` with gateway JWT verification disabled only for this opaque-token endpoint. The endpoint verifies the bearer token. Set `AA_PIN_PEPPER` in the Edge environment. Keep service credentials in the service and replay worker environment.
- Deploy the worker from the same `flight-0.8.4` ruleset as the issuer. It replays the server loadout and seed, including the ranked time limit or authorized raid boss. Drain old-ruleset verification jobs with their original worker before a cutover. The current leaderboard displays current-ruleset scores.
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
- Profile photos remain on the device. Hosted avatar storage, cloud saves, progression reconciliation and notification delivery remain open.
