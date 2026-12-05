# Codex execution prompt

Continue development of **Above All** directly on `main` in the existing repository https://github.com/araneabyte/above-all. Start from the latest remote commit; the last verified baseline was `1dcd62bcabab3fc07bbea53ee13776476d3f3af0` (`flight-0.11.0`).

Use Ponytail and Unslop if available in your environment. Read every Markdown specification in this folder in numerical order. Inspect relevant existing source code, repository documentation, and linked Notion specifications if accessible. Do not block development on inaccessible Notion material: the local package contains the current requested changes.

Implement the requested gameplay corrections first, then UI/UX refinements. Reuse existing working systems. Do not stop at planning, auditing, or proposing changes. Avoid redundant tests and repeated intermediate builds. Add focused tests while implementing, then perform consolidated validation.

## Execution sequence

1. Establish current baseline and identify existing damage, boss targeting, run lifecycle, replay, and navigation contracts.
2. Implement hidden three-life survival, damage feedback, boss defeat restoration, and fair boss tracking (`02`, `03`).
3. Integrate minimalist combat HUD and results flow (`04`).
4. Refine Home and existing full-screen navigation (`05`).
5. Refine character, companion, store, fruit, and progression UX (`06`, `07`).
6. Verify all acceptance gates in `08`; update ruleset and project documentation.
7. Commit and push directly to `main`, verify the remote SHA, and report actual results using `09`.

Preserve existing save data, original game identity, existing power-ups, and online competitive contracts. Do not introduce a pause/resume system, visible player HP, or a new navigation architecture. Do not deploy hosted services, rebuild the APK, or undertake the deferred final artwork pass.

Where a refinement or tuning value is not explicitly owner-approved, choose conservative reversible defaults, validate the outcome, and document the decision. If current code already satisfies a requirement, retain it and record verification. Report blockers instead of claiming unperformed tests or rendering.
