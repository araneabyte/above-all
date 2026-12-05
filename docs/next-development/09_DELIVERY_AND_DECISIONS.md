# 09 — Delivery and decision register

## Owner-approved

- Three hidden lives, red screen feedback and screen shake on hits.
- Full base-life restoration after successful boss defeat.
- Slower, less accurate, dodgeable boss tracking.
- Include UI/UX refinements in the same development package.
- Preserve minimalist HUD, no pause, six independent full-screen destinations.
- Defer final visual overhaul; do not rebuild APK in this batch.

## Proposed defaults to validate

| Item | Proposed choice |
|---|---|
| Nonfatal protection | 1.5 seconds |
| Target tracking / lock / recovery | 0.8 s / 0.5 s / 0.6–1.2 s, adapt per boss |
| Healing visual | Brief green aura when missing lives restored |
| Extra survival ordering | Preserve existing limits; prefer base lives before lethal-only extra protection |
| Authorized revive | Restore three base lives without resetting used bonus protection, subject to existing mode rules |
| HUD duration cue | Contextual, optional, unobtrusive |
| Terminated results | Inspectable history/foreground result if appropriate; recovery returns directly to Home |

The owner requested the core behavior, not exact tuning numbers or an exhaustive new UI specification. These defaults and UI refinements are implementation proposals; document any changes. Existing Ricochet values are provisional baseline, not a new tuning task.

## Update repository documentation

Update the current gameplay parity tracker, new local flight rules, replay/version documentation and validation log. Record the final values and mode boundaries. Do not assume a particular application/export version number without inspecting current release contracts.

## Final report format

1. Remote commit SHA and selected ruleset.
2. Gameplay changes and measured tracking/protection values.
3. UI/UX changes by destination and existing behavior retained.
4. Automated test results, seed counts and replay results.
5. Rendered evidence paths/links and viewport sizes.
6. Save/revive/termination and economy regression results.
7. Decisions made without explicit owner approval.
8. Known issues, unavailable environments and pending physical device acceptance.
9. Confirmation that no APK was rebuilt, no hosted services were changed and no final art overhaul was undertaken.

Do not report code changes, visual inspection, physical testing or remote push as successful unless actually performed.

## Known baseline limitations

Previous documentation reports hard-kill coin loss of up to the current durable checkpoint interval (12 ticks), provisional power-up art, and pending physical Android lifecycle validation. Preserve checkpoint correctness; do not claim these are resolved by UI changes. Online competition remains on its older ruleset. New work requires its own validation.
