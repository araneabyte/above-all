# EverWing reference: gameplay proportions

Historical public references, not an official engine specification. Use ratios of visible gameplay width (excluding Messenger chrome), not image canvas dimensions. Keep Above All artwork, names, code and sound original. Do not import the reference screenshots into the game.

## Evidence

- Official gameplay guide: https://www.playeverwing.com/ — guardian + two sidekicks, automatic combat, power-ups, raid energy.
- Historical screenshots, October 2017: https://tinhte.vn/thread/meo-choi-everwing-diem-cao-va-huong-dan-tao-group-moi-nguoi-choi-khong-gay-phien-nguoi-khac.2737979/ — paired full gameplay screenshots of pumpkin boss and split boss, companion formation.
- Illustrated boss guide: https://www.appspy.com/features/everything-about-everwing-part-2-enemies-and-bosses/ — cropped boss examples; useful for silhouette and pattern references, not full playfield measurement.
- Community boss mechanics: https://everwing.fandom.com/wiki/Bosses — reported attacks and stage variation.
- Research analysis (2018): https://hoyung.wordpress.com/wp-content/uploads/2018/11/research-analysis-everwing.pdf — search excerpts located; full PDF was not retrieved or inspected. Do not treat it as an internal specification.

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
