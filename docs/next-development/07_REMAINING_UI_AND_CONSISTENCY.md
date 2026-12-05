# 07 — Remaining UI and consistency (P4)

## Existing destination refinement

Inspect existing Quests, Events, Ranks and Raids screens. These are presentation improvements, not permission to invent backend features.

- Quests: readable progress, clear available/completed/claimed states, unambiguous rewards and claim action; preserve eligibility and exactly-once reward handling.
- Events: clear active/upcoming/ended states, actual dates and availability; do not simulate live events as real.
- Ranks: distinguish local versus verified competitive scores; preserve current online ruleset and offline states.
- Raids: clear boss selection, eligibility, rewards, existing mode restrictions and entry flow; do not change verified raid rules.
- Provide honest empty, loading, error and unavailable states where applicable. No hosted service deployment, fake data or mandatory new network dependency.

## Shared UI/UX

Reuse shared UI components and existing fantasy design language. Make button shape, typography, spacing, radius, currency labels and state styling consistent without major rebranding. Preserve existing assets; only necessary temporary functional feedback is in scope.

- Readable text, clear affordances, adequate contrast and sensible touch targets.
- Adapt to portrait aspect ratios and Android safe areas.
- Lightweight transitions; no unnecessary loading screens.
- Consistent pressed, disabled, selected and focus states.
- Reduced-motion compatibility and no intense flashes.
- Avoid expensive idle animations, excessive layered effects or unnecessary re-rendering.
- Retain current screen state and avoid double-submission from rapid input.
- Do not accidentally expose developer controls or internal counters in normal gameplay.

## Acceptance

Render every destination and representative nested screen with populated, empty and relevant unavailable/error fixtures. Test back navigation, touch bounds, overflow, safe areas and scroll restoration. Verify no backend or economy changes were made solely for presentation.
