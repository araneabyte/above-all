# Block Blast-inspired advertising and continuation — discussion draft

Date: 2026-12-02. PROPOSED / NOT FINAL / NOT APPROVED FOR IMPLEMENTATION.

Owner clarification: Block Blast is the reference for advertising and revival opportunities, not the baseline difficulty algorithm. EverWing remains the gameplay/difficulty reference. The separate proposed 2% repeated-revive challenge modifier is undecided and must never be controlled by ad consumption, ad bids or ad revenue.

## Evidence

- Hungry Studio, [Tips for Improving Player Experience in a Casual Mobile Game](https://www.linkedin.com/pulse/5-tips-improving-player-experience-casual-mobile-game-52lhc): describes adjusting frequency of revival opportunities to balance experience and ad exposure.
- Hungry Studio, [How Block Blast! Approaches Player-First Advertising](https://www.linkedin.com/pulse/how-block-blast-approaches-player-first-advertising-xppwc): describes rewarded videos at natural assistance opportunities.
- [March 2025 independent monetization analysis](https://balancy.co/blog/2025/03/26/how-could-block-blast-by-hungry-studio-earn-more-monetization-and-gameplay-deconstruction/): describes interstitial and rewarded placements; not proof of identical behavior in every build.
- [October 28, 2026 reporting](https://www.thestar.com.my/tech/tech-news/2026/10/28/is-block-blast-rigged-a-developer-decompiled-the-viral-game-to-find-out): reports third-party reverse-engineering allegations about ad-driven loss generation. Not independently verified here; do not reproduce engineered losses or ad-value-driven combat.

## Proposed Above All flow

Normal flight proceeds uninterrupted. After an organic defeat, freeze simulation and keep the run snapshot. If a continuation is eligible and a rewarded ad is ready, show a voluntary watch-to-revive option and an immediate finish option. Verified reward completion restores the same flight, with safe recovery. Declining, closing the ad without reward, no-fill, timeout, provider failure or offline operation must never block results, settlement or starting a new game. An ad callback must not grant duplicate continuation or currency. No interstitial is approved in this draft; any future interstitial discussion must remain at natural post-results boundaries with explicit limits.

The advertising director may manage offer availability, cooldown, frequency cap, provider readiness, consent and whether the player has already used an offer in the current run. Combat does not receive ad metrics. No intentional loss generation, near-record manipulation, forced ads or ad targeting through difficulty. A player who declines an offer must not receive harder gameplay. Revived scores must be distinguished from clean ranked attempts.

## Open decisions

Number of offers per run, initial ad-free period, minimum time between offers, whether some continuations are free, optional earned offline revival, provider selection, age-appropriate ad treatment and consent, and whether to use optional post-results interstitials. No cap, provider or final monetization policy is approved. Preserve offline play and no paid progression.

Research only. No source code, production advertising configuration, database, save or ruleset changes.
