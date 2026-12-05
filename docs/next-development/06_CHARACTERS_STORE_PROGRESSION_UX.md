# 06 — Characters, companions, Store and Mystic Fruit UX (P2–P3)

All refinements should reuse implemented systems and actual catalog values. No new economy, roster or asset production.

## Characters and companions

- Equipped Guardian hero preview is immediately visible; use existing animated assets and lightweight motion.
- Support existing arrows/swipe and selection navigation.
- Show actual name, level, element, ability, projectile and meaningful current/next-level stats.
- Preview real projectile behavior using an isolated non-rewarding presentation scene; do not invent stats or accidentally alter gameplay.
- Distinguish Equipped, Owned and Locked states consistently.
- Keep equip/upgrade actions reachable; clear costs and disabled reasons.
- Companion slots should be easy to inspect and swap using existing equip rules.
- Preserve inventory, ownership, XP and upgrade persistence.
- Use concise ability descriptions consistent with current code, including survival abilities affected by the new three-life system.
- Avoid misleading promised damage, rate or rarity.

## Store

Retain the existing full-screen Store and its two-column layout where appropriate. Existing tabs: Guardians, Pets, Skins, Mystic Fruits, Boosts. Respect established currency rules: coins for Guardians, gems for pets/skins/fruits, raid tokens for boosts, where these are the implemented catalog rules.

- Consistent cards, ownership status, currency icons and cost labels.
- Preview items before purchase where supported.
- Purchase confirmation must identify item, quantity, price and currency.
- Insufficient funds and locked conditions should be understandable.
- Prevent double-purchase on repeated taps; use existing transactional safeguards.
- Preserve scroll position and selected tab after returning from details.
- No new currencies, paid offers, reward odds or prices.

## Mystic Fruit

- Improve opening animation pacing using existing assets.
- Make the presentation skippable without skipping the actual reward transaction.
- Reveal actual awarded item and ownership state clearly.
- Preserve existing fruit selection, rarity, RNG and pose rules.
- Handle interrupted presentation: restore the already awarded result or inventory without re-rolling/re-awarding.
- Keep existing currency and inventory boundaries.

## Acceptance

Inspect owned/locked/equipped states, real stat comparisons, upgrades, slot swaps, successful and rejected purchases, duplicate taps, fruit reveal, skip, interruption and return navigation. Ensure identical economic results before/after presentation changes for identical transactions.
