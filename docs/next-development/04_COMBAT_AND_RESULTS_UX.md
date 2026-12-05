# 04 — Combat HUD and results UX (P1)

These refinements are included in the next batch; preserve the approved minimalist flight interface. Inspect current UI and only change what is missing or inconsistent.

## Combat HUD

- Score at upper left; coins at upper right.
- No pause control, health bar, hearts or remaining-life counter.
- Boss HP visible only during relevant encounter states, using existing readable body-relative placement where appropriate.
- Small contextual active-power-up duration cue only if needed; avoid persistent additional HUD clutter. Use existing presentation system, not a new permanent status dashboard.
- Boss restoration feedback uses the brief healing aura in `02`; optional unobtrusive message only if it improves readability without revealing a life counter.
- Retain readable warning, countdown and boss transition states.
- Ensure safe-area positioning, adequate contrast, touch drag continuity and minimal obstruction of threats.
- Do not add final projectile, pickup or biome artwork in this batch.

## Results and termination

| Natural finish | Terminated flight |
|---|---|
| Final score | Recorded score at interruption if available |
| Coins earned | Collected/durably settled coins |
| Bosses defeated | Recorded bosses defeated if available |
| Existing authorized revive opportunity | No revive |
| Play Again | Play Again when viewing a result |
| Return Home | Return Home |

Retain actual existing outcome labels, including revived finish and mode-specific records where relevant. Do not fabricate uncheckpointed score or boss statistics on hard interruption. Distinguish terminated history from completed history.

**Important precedence:** On backgrounding, closing, force-kill recovery or interrupted launch, return directly to idle Home; do not force a results popup or resume the run. A terminated result may be inspected through an existing history/results route or an explicit foreground end-flight flow where appropriate. Do not introduce a new mandatory stop screen. Play Again starts a fresh run through the established flow; keep idle Home drag-to-start semantics.

Keep existing revive eligibility and settlement behavior. Prevent multiple taps from submitting rewards or launching duplicate runs. Minimize unnecessary confirmations. Retain confirmations for genuinely destructive or paid actions.

## Acceptance

Verify natural death, available/unavailable revive, revived finish, manual termination, app backgrounding, hard restart and Home return. Inspect score/coin consistency and reduced-motion presentation. No new mandatory HUD elements or visible base lives. Test touch and safe-area layouts where device access permits.
