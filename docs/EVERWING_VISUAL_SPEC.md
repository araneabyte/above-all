# EverWing reference: gameplay proportions

Historical public references, not an official engine specification. Use ratios of visible gameplay width (excluding Messenger chrome), not image canvas dimensions. Keep Above All artwork, names, code and sound original. Do not import the reference screenshots into the game.

## Evidence

- Official gameplay guide: https://www.playeverwing.com/ — guardian + two sidekicks, automatic combat, power-ups, raid energy.
- Historical screenshots, October 2017: https://tinhte.vn/thread/meo-choi-everwing-diem-cao-va-huong-dan-tao-group-moi-nguoi-choi-khong-gay-phien-nguoi-khac.2737979/ — paired full gameplay screenshots of pumpkin boss and split boss, companion formation.
- Illustrated boss guide: https://www.appspy.com/features/everything-about-everwing-part-2-enemies-and-bosses/ — cropped boss examples; useful for silhouette and pattern references, not full playfield measurement.
- Community boss mechanics: https://everwing.fandom.com/wiki/Bosses — reported attacks and stage variation.
- Research analysis (2018): https://hoyung.wordpress.com/wp-content/uploads/2018/11/research-analysis-everwing.pdf — Figure 2 was inspected in the published PDF. It documents the visible warning, fight, and collection beats.

## Initial measured-style targets

Approximate visual estimates from published gameplay screenshots, rounded and treated as provisional rather than exact EverWing dimensions. The observed Guardian size varies with pose and shield; boss size varies by boss and split phase. Re-measure using full uncropped frames and record precise pixel bounds before locking final tuning.

| Subject | Visible width target | Above All 480-wide draw box |
| --- | --- | --- |
| Guardian | 18–22% | 112 × 118 |
| Each companion | 10–12% | 58 × 58 |
| Large boss | 65–75% or larger where appropriate | 384 × 384 |
| Normal monster | approximately 9–13% | existing 46 × 46, revisit formations |
| Boss HP bar | clearly separated from the silhouette; historical examples often use a bar near the boss | existing named top bar; review later |

Draw boxes include transparent padding. The new original boss path spans roughly 118 of 128 SVG units (plus stroke), so its visible width is approximately 354 pixels, about 74% of the playfield. Final imported sprites must be reviewed for alpha bounds and pose. Player collision core remains 14 logical px for forgiving dodging; boss core is 132, not the whole art silhouette. No claim these hitboxes are original EverWing values. Companion positions and bullet origins share an edge-clamped function.

## Next visual reference pass

Capture full gameplay examples at a fixed aspect ratio, then measure bounding boxes and screen-relative positions, formation spacing, projectile width/speed, elapsed times between rows/bosses, entrance animation, HP placement, drops, camera motion and recovery. Mark each metric observed, inferred or original target; do not claim timing parity until measured from timestamped footage. Do not use cropped pictures for timing. Compare on actual device with equivalent viewport. This milestone changes proportions and boss art fallback only; further pacing and original finished artwork remain pending.

## Power-ups and flight feel (v0.7.4)

Public mechanic reference: https://www.playeverwing.com/ (official item guide); https://everwing.fandom.com/wiki/Items (community details). Rush is invulnerable forward flight, Speed Rush is historically a separate purchase-triggered rush; Above All deliberately uses a free pickup instead of a purchase. Clover bullet cap 70, mushroom double shot, magnet pulls pickups, time slow, beam blast. All Above All timings and probabilities are provisional original tuning: 4s rush, 6s speed rush, 10s multi, 6s magnet/slow/shield, 1.5s blast. Faster wave cadence, 2.4× enemy motion and 3.2× visual scroll during rush; pause/transition rules still deterministic. No claim of exact original timing. Distinct pickup symbols, effect trails, aura, beam and audio remain procedural.


## v0.8.0 reference pass

- The two October 2017 screenshot sets and the archived example frame show broad boss silhouettes, smaller companions, and readable horizontal gaps around the player. The split-boss frame shows two smaller bodies in staggered positions. The B3nch player remained at 0:00 in the session browser, so there are no frame-by-frame timing measurements. [Screenshot set](https://tinhte.vn/thread/2736472) · [B3nch footage and preview](https://www.youtube.com/watch?v=Qjyr4L8uNX0)
- The 2018 research PDF shows a warning followed by fight and reward collection. Public player guides describe a moving meteor warning that locks, reward-bearing armor, and successful full-row clears. Above All uses original formation spacing, tracking/lock times, visual cues, boss behavior, and reward values. [Research PDF](https://hoyung.wordpress.com/wp-content/uploads/2018/11/research-analysis-everwing.pdf#page=5) · [Illustrated player guide](https://rojaklah.com/2017/07/03/everwingtipsyl030717/)
- The baseline 384-pixel boss draw box is retained and now hosts distinct original silhouettes. The crew previews include both companions. Nameplate, path tells, health, parallax and impact effects can be compared on Android during stabilization. The [Notion research](https://app.notion.com/p/429fc50fd4bc81cca8b6efd4f00cf53d) keeps historical claims separate from these implementation values.

## Minimal flight HUD — owner correction

Historical 2017 gameplay screenshots show a compact coin count, sometimes a last-high-score reference, and a boss-attached purple HP bar. See https://tinhte.vn/thread/meo-choi-everwing-diem-cao-va-huong-dan-tao-group-moi-nguoi-choi-khong-gay-phien-nguoi-khac.2737979/ and https://www.appspy.com/features/everything-about-everwing-part-2-enemies-and-bosses/ . Owner explicitly requests only coins and pause during ordinary flight. Hide permanent mode/score/wave/firepower/boost timers and top panel; retain short pickup feedback and direct visual boost effects. Move boss HP to the lower silhouette. Exceptions: essential timed raid/trial clock and a skill activation control only when ready for skill-enabled guardians. Final scores and detailed statistics remain on results. These are Above All presentation choices, not claims that all historical EverWing releases had identical HUDs.

### Owner HUD clarification
The normal flight header is profile emblem + previous high score on the left, earned coins on the right, no visible pause button. The local emblem is original and works offline. The previous high-score reference is taken from the local Free Flight or Assist record, not live score; no network profile lookup. Keyboard and focus-loss pause and the paused resume menu remain functional. Timed-mode clock remains an exception. This supersedes the earlier coins-and-pause layout.

For source-backed combat timing, obstacle, boost, scoring and boss-pattern comparisons, see [EverWing gameplay reference](EVERWING_GAMEPLAY_REFERENCE.md).

## 2026-12-05 flight presentation

The [master Notion specification](https://app.notion.com/p/42dfc50fd4bc81d4b2cbf13210219fae) records historical observations and estimates from five recordings. The original video files were unavailable for this pass. The following figures describe Above All's own logical playfield and are suitable for reproducing the captures.

| Item | Above All presentation |
| --- | --- |
| Guardian | About 97 × 108 logical px draw box on the 480 × 854 reference field. Default center is (240, 700), about 82% down the field. |
| Companions | 58 × 58 draw boxes. Default centers sit 76 px to either side and 4 px below the Guardian. The local continuous preset retains the true formation at both boundaries. |
| Friendly shots | Graphic scale eases from 88% to 117% across the first 22 ticks. The simulation's existing size and position still determine hitboxes. The core remains anchored to the projectile. |
| Rush | A tapered track follows recent Guardian positions. The aura, weapon raise and drop reactions use existing simulation cues. Scenery eases toward the configured Dash scroll rate. |
| Arena | The original roster uses compact attached bars, weakness text and elemental edge trim. Decoration stays behind the simulation-linked hazard overlay. |
| Biomes | Two vertically tiled terrain strips per zone, driven by separate scroll rates. A cloud mask covers the fallback silhouette change during biome blends. |
| Interface | Illustration-led offer cards across the existing categories, a crew strip, a fruit pedestal with configured tier odds, a before-and-after upgrade ribbon, and crew portraits on results. |

Guardian, Companion, enemy and boss fallback drawings are provisional art. The same view supports authored sprite clips as they arrive. Confirm reference proportions by loadout and inspect the highest-motion effects on a physical device before accepting the visuals.
