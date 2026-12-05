# Above All — Next Development Package

**Target:** Existing GitHub repository `araneabyte/above-all`, branch `main`.
**Last verified baseline:** `1dcd62bcabab3fc07bbea53ee13776476d3f3af0` (`flight-0.11.0`).
**Objective:** Improve Guardian survival and boss dodgeability, then refine existing UI/UX. Final artwork and broad visual overhaul remain deferred.

## How to use

Place this folder in the repository, preferably `docs/next-development/`. Give Codex the contents of `00_CODEX_ENTRY_PROMPT.md`. Read the specifications in numerical order; `08_ACCEPTANCE_CHECKLIST.md` is the release gate.

| File | Scope | Priority |
|---|---|---|
| 00_CODEX_ENTRY_PROMPT.md | Execution instructions | Start here |
| 01_SCOPE_AND_BASELINE.md | Constraints and existing systems | P0 |
| 02_GUARDIAN_SURVIVAL.md | Three hidden lives, damage, restoration | P0 |
| 03_BOSS_TRACKING.md | Fair targeting and attack locks | P0 |
| 04_COMBAT_AND_RESULTS_UX.md | Minimal HUD, feedback, result flow | P1 |
| 05_HOME_NAVIGATION.md | Idle Home and six destinations | P2 |
| 06_CHARACTERS_STORE_PROGRESSION_UX.md | Character, companion, shop, fruit | P2–P3 |
| 07_REMAINING_UI_AND_CONSISTENCY.md | Quests, Events, Ranks, Raids; consistency | P4 |
| 08_ACCEPTANCE_CHECKLIST.md | Automated and rendered validation | Gate |
| 09_DELIVERY_AND_DECISIONS.md | Delivery, provisional decisions, limitations | Gate |

## Decision hierarchy

1. Owner-approved gameplay requirements in this package.
2. Existing compatible behavior and data contracts.
3. Proposed UI/UX refinements in this package, implemented where useful without breaking prior decisions.
4. Provisional tuning values, subject to evidence.

Do not interpret proposed refinements as proof that an existing feature is broken. Reuse working code. Read the live repository before changing it. No APK rebuild or hosted deployment in this batch.

## Related documentation

- https://github.com/araneabyte/above-all/blob/1dcd62bcabab3fc07bbea53ee13776476d3f3af0/docs/FLIGHT_011_RULES.md
- https://github.com/araneabyte/above-all/blob/1dcd62bcabab3fc07bbea53ee13776476d3f3af0/docs/VALIDATION_LOG.md
- https://app.notion.com/p/42dfc50fd4bc81d4b2cbf13210219fae (master specification)
- https://app.notion.com/p/429fc50fd4bc81cca8b6efd4f00cf53d (research)
- https://app.notion.com/p/42afc50fd4bc81faa474d69857b88bb3 (asset decisions)

This package supersedes conflicting earlier gameplay requirements concerning one-hit death and boss tracking. It does not authorize an unrelated visual redesign.
