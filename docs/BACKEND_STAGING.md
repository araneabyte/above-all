# Backend staging

The 0.8.0 candidate uses the existing Supabase Edge function and a separate trusted replay worker. No hosted project was changed. The schema and Edge function still need a disposable staging run.

- Apply `backend/sql/above_all_schema.sql` to a clean, dedicated staging database. Run `backend/sql/above_all_smoke.sql` and `backend/sql/raid_smoke.sql` there. If a prior candidate is in use, prepare a forward migration and preserve accounts, wallets, ledgers and verified results.
- Deploy `supabase/functions/above-all-api/index.ts` with gateway JWT verification disabled only for this opaque-token endpoint. The endpoint verifies the bearer token. Set `AA_PIN_PEPPER` in the Edge environment. Keep service credentials in the service and replay worker environment.
- Deploy the worker from the same `flight-0.8.0` commit as the issuer. It replays the server loadout and seed, including the ranked time limit or authorized raid boss. Drain old-ruleset verification jobs with their original worker before a cutover. The current leaderboard displays current-ruleset scores.
- Raid deadlines apply at submission. Staging uses eight catalog slots and requires 110 seconds remaining before another attempt can start. Worker completion uses the queued submission timestamp so worker lag can cross the close time. Verify shared HP, concurrent claims, queue expiry, account isolation, and duplicate submissions.
- Offline records, wallets, crew, practice and quests use local storage. Manual practice uploads bind receipts to the signed-in project and username. Those receipts never credit the server wallet. Active and finished online attempts may be managed independently of the local journal.
- Android offers opt-in remembered sign-in using Android Keystore-backed AES/GCM through Godot’s Java bridge. The vault is separate from profile snapshots. Desktop sign-in is held in memory. Android hardware testing remains open.
- Validate custom PIN and recovery rate limits, session expiry, and credential rotation before public access. Revive ads remain disabled pending a provider and verified receipt testing.
