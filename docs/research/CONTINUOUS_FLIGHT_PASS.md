# Above All continuous flight pass

This compares local `flight-0.10.2` at `affdba4` with `flight-0.10.3`. The timings below come from Above All’s 60 Hz simulation. They describe the current build and the previous build.

## Reference observations

- Figure 2 of the 2018 EverWing research analysis shows projectiles in the approach, battle, and reward panels. The crew has one companion on each side. The companion centers are roughly 18% of the playfield width from the Guardian in the battle still. This estimate comes from one published image. [Research analysis, pages 4–5](https://hoyung.wordpress.com/wp-content/uploads/2018/11/research-analysis-everwing.pdf#page=5)
- The official item guide describes a protective Rush that destroys enemies in the Guardian’s path. The guide also describes the effects of Magnet, Mushroom, and Time Freeze qualitatively. [EverWing official item guide](https://www.playeverwing.com/)
- The two 2017 recordings were discoverable, but playable frames could not be retrieved in the validation environment. Historical movement and projectile speeds, firing and row cadence, Rush contact timing, and boss endurance remain unmeasured. [Cure Partners recording](https://www.youtube.com/watch?v=ersXc5JMO_o) · [B3nch recording](https://www.youtube.com/watch?v=Qjyr4L8uNX0)

The rendered Above All approach, fight, and reward frames show the same broad sequence of events. Crew shots now remain visible across those beats, and companions retain their positions at the edges. Above All uses a 76 px offset on its 480 px playfield, about 16% of the width. Two-axis drag, the standard 1,740 px/s steering limit, the 780 px/s basic crew shot, and the initial 156-tick ordinary row interval remain part of Above All’s own tuning. A basic shot launched from the standard starting position takes about 55 ticks to reach the upper lifetime boundary if it hits nothing.

## Trial measurements

Each column covers 15 trials per crew, with the same seed, scripted aim, and collision protection for each baseline and revised pair. The protection lets the sample measure endurance and attack exposure independent of player deaths. Timing starts when the entrance ends and stops when the boss is defeated. Signature counts measure starts of the active attack. Separate tests execute dodge routes with damage enabled.

| Measurement | Previous | Revised |
| --- | --- | --- |
| First normal volley, all 45 trials | 38 ticks / 0.63 s | 14–22 ticks / 0.23–0.37 s |
| First signature in trials where it began | 189–475 ticks / 3.15–7.92 s | 105–155 ticks / 1.75–2.58 s |
| Trials with a signature in both phases | 18/45 | 45/45 |
| Trials with zero signatures | 26/45 | 0/45 |
| Peak simultaneous hostile projectiles per trial | 1–21 | 4–23 |
| Starter normal volley gap, median | 65 ticks / 1.08 s | 53 ticks / 0.88 s |

| Crew | Previous HP | Revised HP | Median fight, previous → revised | Revised signatures per trial |
| --- | --- | --- | --- | --- |
| Fairy with Spark and Wisp | 152–215 | 363–371 | 14.82 → 30.55 s | 6–13 |
| Mech with five upgrades, Cat and Dog | 152–215 | 482–490 | 5.22 → 14.25 s | 2–6 |
| Steampunk with 18 upgrades, Mouse and Dog | 152–215 | 1,113–1,121 | 3.73 → 7.62 s | 2 |

One continuous three-boss flight reached 553, 624, and 691 HP with its in-flight damage pickups. With the intermediate crew and attack level held constant, HP increased at every encounter from 485 on Octopus to 990 on Sonic Bat. The regression checks friendly and hostile projectile movement across approach, entrance, active combat, phase shift, and recovery, then checks that Rush is available when normal waves resume. Thirty additional runs execute a reachable dodge within normal steering limits across all 15 bosses and both phases.

In the Rush collision fixture, the first two enemies poof on ticks 2 and 5 after activation. The enemy outside the sweep survives. The 480×854 before-and-after clip shows the same input and formation, with the old immediate clear on the left. The revised screenshots also capture reduced-motion haze, companion placement at both edges, all 15 signatures, and three successive bosses in one rendered flight.

Run `godot --headless --path game --script res://tests/continuous_flight_smoke.gd` to reproduce the timing and combat checks. Each `TRIAL` line contains the pair of results, including the observed normal volley gaps. Physical-device controls and human difficulty assessment are still open.
