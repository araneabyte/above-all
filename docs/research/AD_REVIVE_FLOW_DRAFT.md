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

## Owner-provided technical reference — 2026-12-02

[Ayo Omolewa, How Block Blast harvests its players for ad money](https://ayoships.com/breakdowns/block-blast), October 15, 2026. Third-party reverse-engineering investigation of Android 10.8.2 and iOS 7.4.9; the author reports server-assigned modular traits and variants (arms), ad-value estimates, variable revival eligibility, and rules linking game outcomes to ad monetization. [Independent reporting](https://www.inc.com/jelinda-montes/is-block-blast-rigged-a-developer-decompiled-the-viral-game-to-find-out/91419957) discusses the investigation. Direct page retrieval failed in this session; indexed excerpts of the exact article were available. Claims have not been independently reproduced, and observed rules should not be assumed active for every player or version.

Potential architecture to study: typed local policy defaults, separately versioned configuration, stable experiment assignment, a provider-independent optional reward/continuation state machine, consent, bounded placement frequency, and aggregated measurement of offer availability, acceptance, completion, failures and player satisfaction. Offline fallback must be complete. Keep ad availability and commercial metrics outside the combat director, and do not use intentional losses, individual vulnerability or near-record manipulation to increase ad viewing. Any optional additional challenge must be transparent, independent of ad value and separately approved. These are research candidates, not implementation decisions. No provider, thresholds, experiment or policy is approved.

## EverWing historical ad evidence and architecture plan

2017 official FAQ confirms selective video-ad testing; historical reporting confirms rewarded and interstitial rollout. Community guides document ad-earned Silver Eggs and video-gated quests, not an independently verified revive algorithm or commercial difficulty engine. See [AIME architecture draft](AIME_ARCHITECTURE_DRAFT.md) for source links, modular policy engine and implementation gates. No final policy approved.
