# Above All — Development Plan

Working title: Above All. Owner direction recorded 2026-12-01: replicate the full breadth and feel of EverWing gameplay with original creative content and independently written code. See [Gameplay Parity Tracker](GAMEPLAY_PARITY_TRACKER.md) and [Notion research](https://app.notion.com/p/429fc50fd4bc81cca8b6efd4f00cf53d). The title is a working title; commercial clearance remains open.

## Product constraints
- Portrait vertical scrolling arcade RPG, offline-first.
- Four initial archetypes (Fairy, Mech, Crossbreed, Steampunk) and eight original companions are MVP targets; no copied artwork, characters, music, branding or source code.
- Free-to-play; no IAP, paid currency or forced ads. Optional rewarded revive only after defeat. Clean competitive scores cannot depend on ads.
- Premium characters require both a qualifying clean score and earned coins.
- Username 3–6 ASCII alphanumeric characters; exactly seven numeric PIN digits, secure recovery code and persistent session. Backend authentication, rate limits and secure storage required for online accounts.
- Godot 4/GDScript and Python tooling proposed; Android first proposed; backend provider remains undecided.

## Proposed repository structure
```text
game/
  project.godot
  scenes/{gameplay,characters,enemies,ui}/
  scripts/{core,combat,encounters,progression,economy,persistence,sync}/
  data/{characters,companions,enemies,bosses,waves,powerups,economy}/
  assets/{source,sprites,atlases,backgrounds,vfx,audio}/
tools/{art_pipeline,audio_pipeline,build}/
tests/{unit,integration,replay,device}/
docs/
backend/  # create when provider and contracts are selected
```

## Milestone sequence
| Milestone | Exit criteria |
| --- | --- |
| Day 1: foundation | Godot project boots locally, portrait viewport, input abstraction, fixed-step simulation and seed, game-state transitions, data definitions, placeholder art, export/toolchain check. |
| Day 2: core combat | Touch/mouse steering, auto-fire, enemy rows, damage, meteors, collectible drops, collision, score, defeat/retry; deterministic smoke tests. |
| Day 3: encounter content | Power-ups (attack level, multishot, magnet, rush, slowdown, blast), first distinct boss patterns and telegraphs; initial archetype/companion data and expandable roster. |
| Day 4: progression | Character and companion XP, inventory, earned coins, premium score-gated purchases, local atomic saves, basic evolution/hatching. |
| Day 5: intelligence and testing | Seeded replay, automated simulation, fixed Challenge mode and bounded Assist mode; tests ensure no impossible patterns and no ad-dependent combat. |
| Day 6: accounts and sync | Define backend contracts, secure session/recovery, idempotent outbox, anti-cheat boundaries, optional revive test adapter. Integration may be deferred if service not ready. |
| Day 7: validation | Local Android APK, device smoke test, performance checks, offline/restart tests, documented defects and actual parity coverage. |
| Post-MVP | Complete remaining boss and skill patterns, full content/quest/evolution systems, backend hardening, leaderboards, raids, live events, original art/audio polish and release readiness. |

Seven days is a target for a playable MVP, not a full parity or production promise.

## Architecture and test rules
- Simulation owns gameplay truth; presentation consumes events. Do not depend on network per frame.
- Data-driven encounter, boss, skill and economy configs with explicit units and schema versions.
- Keep fixed challenge rules immutable by assist/monetization. Rewarded revive status must be explicit.
- Use versioned atomic saves; online economy settlement must be idempotent, authenticated and server-validated.
- Every tracker item needs acceptance tests; log seed, ruleset, device/build and result. Do not mark implemented/verified based on planning.
- Historical unknowns (exact spawn timing, damage formulas, collision constants and roster discrepancies) are research/tuning tasks, not invented historical facts.
- Keep asset provenance and license records. Use placeholder assets until functional combat is stable.
- No paid tools without approval.

## Local setup (macOS)
Check existing tools rather than reinstalling:
```bash
git --version
python3 --version
ffmpeg -version
/Applications/Godot.app/Contents/MacOS/Godot --version
```
Godot app path may vary. VS Code can be opened from Applications. Verify Android SDK/JDK and matching Godot export templates before export. Use a project virtual environment for Python asset tooling; select a Python version supported by the required packages rather than assuming the newest Python is compatible.

## v0.9.0

Desktop Content Studio covers sprite drafts, animation timelines, collision inspection, companion combinations, boss rehearsal, projectiles, and backgrounds. The economy simulator uses seeded flights and the actual practice journal methods. Both tools work with isolated profiles. [Studio workflow](SPRITE_ATTACHMENT_GUIDE.md)

Flights add mixed formations and telegraphed support fire after the first bosses. Daily and weekly objectives, collection counts and additional lifetime milestones use the existing progression journal. Daily rewards reset at 00:00 UTC and weekly objectives reset on Monday UTC. Skipping a day carries no penalty. The app still opens on the live idle field, and all six destinations remain full-screen.

Practice backup retries carry the original journal and revision. A conflicting revision opens a review for each copy. The local backend candidate adds authenticated reviewer and operator workflows for inspection, draft rules, announcements, events, raids and audit history. [Backend staging](BACKEND_STAGING.md)

Next acceptance work includes original character and environment art, human testing of the late formations and all eight bosses, progression tuning with observed play, Android notification scheduling, physical-device QA, and dedicated Above All staging. Terms, Privacy Policy, provider backup retention and any production rollout need owner decisions. [Validation results](VALIDATION_LOG.md)
