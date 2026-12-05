# 02 — Hidden Guardian survival system (P0)

## Owner-approved behavior

Every new eligible local flight starts with three hidden base lives. No HP bar, hearts, life counter, or permanent low-health HUD. First two valid unprotected damaging hits are nonfatal; third defeats the Guardian unless existing survival protection prevents it. Restore all missing base lives immediately after each successful boss defeat. No automatic regeneration during normal waves.

| Event | Base lives | Result |
|---|---:|---|
| New run | 3 | Normal flight |
| First valid damaging hit | 2 | Damage feedback; grace |
| Second valid damaging hit | 1 | Damage feedback; grace |
| Third valid damaging hit | 0 | Existing death/survival flow |
| Boss defeated with missing lives | 3 | Healing feedback |
| Boss defeated at full lives | 3 | No extra life |

## Damage resolution

Use one authoritative deterministic hit pipeline. Existing invulnerability and Shield protection must be respected before base life consumption. Existing Storm Rush and special immunity gates remain. Preserve Crossbreed, Capybara and existing boost survival effects, including their usage limits and current non-stack constraints; avoid unintentionally consuming their extra-life benefit while the Guardian still has base lives. Inspect the existing branches before integrating. Treat base-life depletion and extra survival as separate concepts.

**Proposed integration detail:** reserve existing extra-life effects for otherwise lethal damage when compatible with their current semantics. Document exact ordering and any necessary exceptions; do not silently multiply benefits.

Nonfatal hits grant **1.5 seconds** of invulnerability (90 ticks at 60 Hz if the simulation retains that tick rate). Do not refresh grace from ignored hits. Continuous overlap, simultaneous attacks and persistent hazards cannot consume multiple lives inside the grace window. Non-damaging boss effects remain non-damaging. Respect existing explicit protection and recovery logic. Do not clear the whole enemy field on every ordinary nonfatal hit unless required by an existing protection ability.

## Feedback

- Brief red screen-edge vignette for every base-life loss.
- Short screen shake; second hit slightly more noticeable.
- Subtle Guardian blinking or equivalent temporary invulnerability cue.
- Green healing aura only when missing lives are restored.
- Avoid full-screen flashing, persistent low-life tint and unreadable effects.
- Respect reduced-motion/effects preferences; keep a readable static cue when shake is reduced.
- Presentation effects must not alter world coordinates, hitboxes, input mapping or replay outcomes.
- Handle lethal hit feedback and results transition without accepting extra hits.

## Boss restoration

Restore exactly once per unique successful boss defeat event, including normal phase completion/recovery flow. Never heal on warning, spawn, phase shift, failed encounter or repeated callbacks. Do not refresh Shield or consumed companion/Guardian bonus lives unless existing rules already do so. No restoration above three base lives.

## Lifecycle and replay

Reset base lives on new run. Existing revive behavior must remain meaningful and must not create infinite recovery loops. **Provisional:** a successful authorized revive restores three base lives, without refreshing consumed limited survival abilities; validate and document this choice, including any mode-specific exception. A revived run retains its existing completion/reward classification.

Include lives, protection timing and deterministic restoration in new local replay state and tests. Historical replays use historical rules. Never resume an interrupted local flight.

## Required tests

- Three unprotected separated hits, grace boundary, simultaneous collisions.
- Shield, Storm Rush, existing survival abilities and non-damaging effects.
- Restoration from one, two and three lives; duplicate defeat event.
- Hit and boss defeat in same simulation tick: define stable existing-compatible event ordering.
- Revival, termination, restart, new run and legacy save/replay behavior.
- Reduced-motion and touch-coordinate invariance during shake.
