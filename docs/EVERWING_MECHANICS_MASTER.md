# EverWing Mechanics Master Reference — Above All

Research inventory, 2026-12-02. 183 reference entries across 16 domains. Baseline source 1398bf82d7cb66b6d9014cf5323cdbdea1711419, ruleset flight-0.8.0. Research only: this checkpoint does not modify gameplay, balance, assets, saves, or server.

## How to use this guide

This is a behavior and acceptance catalog for independent implementation, not recovered EverWing code or an assertion of exact historical parity. Original names are research labels only. Preserve original Above All art, names, audio, code and story. Use early 2017 arcade behavior as baseline, later documented additions as optional, version-aware extensions. O and H sources provide stronger evidence than C; C values are provisional until cross-checked. M means not measured; A means original project requirement. Mixed references can support different portions of a row. The implementation/acceptance column is proposed engineering guidance, not historical fact. Stable REF IDs complement, rather than replace, the existing gameplay parity tracker.

**Research gate:** Do not implement uncertain numeric values as verified originals. Record evidence and version before changing rules. For each REF entry, future work records implementation file, associated existing tracker ID, status (research-needed / ready / implemented / verified), exact commit and test/playtest evidence. Current inventory status is research/reference only; some mechanics already exist in Above All. See [existing parity tracker](GAMEPLAY_PARITY_TRACKER.md) for implementation state and [timing comparison](EVERWING_GAMEPLAY_REFERENCE.md) for baseline values.

## Source registry

| Key | Reference | Evidence level |
| --- | --- | --- |
| O | [Official EverWing FAQ](https://www.playeverwing.com/) | Primary descriptions; undated and may describe later version |
| H1 | [AppSpy: basics, Jan 9 2017](https://www.appspy.com/features/everything-about-everwing-part-1-the-basics/) | Historical first-hand guide |
| H2 | [Manila Millennial, May 22 2017](https://manilamillennial.com/2017/05/22/everwing-101-how-to-play-bonus-tips-and-why-everyones-playing-it/) | Historical controls |
| H3 | [AppSpy: enemies and bosses, Jan 10 2017](https://www.appspy.com/features/everything-about-everwing-part-2-enemies-and-bosses/) | Historical patterns |
| H4 | [AppSpy: dragons and characters, Jan 12 2017](https://www.appspy.com/features/everything-about-everwing-part-4-dragons-and-characters/) | Historical progression |
| H5 | [AppSpy: quests and advanced tips, Jan 13 2017](https://www.appspy.com/features/everything-about-everwing-part-5-quests-and-advanced-tips/) | Historical acceleration and quests |
| H6 | [Beginner guide](https://discover.hubpages.com/games-hobbies/EverWing-Beginners-Guide) | Secondary overview |
| H7 | [Developer interview, Mar 22 2017](https://www.pocketgamer.biz/blackstorm-labs-everwing-interview/) | Developer interview about co-op and onboarding |
| C1 | [Monsters](https://everwing.fandom.com/wiki/Monsters) | Community |
| C2 | [Bosses](https://everwing.fandom.com/wiki/Bosses) | Community; indexed extract, direct open blocked |
| C3 | [Sidekick skills](https://everwing.fandom.com/wiki/Sidekicks/Skills) | Community |
| C4 | [Guardians](https://everwing.fandom.com/wiki/Guardians) | Community |
| C5 | [Items](https://everwing.fandom.com/wiki/Items) | Community; indexed extract, direct open blocked |
| C6 | [Eggs](https://everwing.fandom.com/wiki/Eggs) | Community; indexed extract, direct open blocked |
| C7 | [Sidekicks](https://everwing.fandom.com/wiki/Sidekicks) | Community |
| C8 | [Crystals](https://everwing.fandom.com/wiki/Crystals) | Community |
| C9 | [Update log](https://everwing.fandom.com/wiki/EverWing_Update_Log) | Community; version history |
| C10 | [Sidekick catalog](https://everwing.fandom.com/wiki/List_of_Sidekicks) | Community |
| C11 | [Tips and FAQ](https://everwing.fandom.com/wiki/Tips_%26_FAQ) | Community |
| C12 | [Quests](https://everwing.fandom.com/wiki/Quests) | Community |
| C13 | [Boss Raids](https://everwing.fandom.com/wiki/Boss_Raids) | Community; indexed extract, direct open blocked |
| C14 | [EverWing overview](https://everwing.fandom.com/wiki/EverWing) | Community |
| C15 | [Levels](https://everwing.fandom.com/wiki/Levels) | Community |
| M | Measurement/research required | Unknown; no verified numeric target |
| A | Above All owner/project requirement | Original design, not historical evidence |


## Mechanics inventory

### CORE — Flight lifecycle and controls

Related existing tracker: CORE, UX.

| Reference ID | Mechanic | Evidence | Historical behavior / constraint | Proposed implementation and acceptance |
| --- | --- | --- | --- | --- |
| REF-CORE-01 | One-finger steering | H1,H2 | Direct drag; auto fire | Measure input-to-motion response and both axes. Test touch release, edge handling, device focus. |
| REF-CORE-02 | Portrait vertical flight | H1 | Descending opponents in scrolling arena | Maintain stable aspect ratio; measure viewport-relative movement. |
| REF-CORE-03 | Continuous automatic combat | H1,H2 | No separate shooting gesture | Fire independently of touch and rendering; deterministic shot timestamps. |
| REF-CORE-04 | Two accompanying units | H6 | Two optional sidekicks | Stable formations and muzzle anchors; collision applies to guardian only. |
| REF-CORE-05 | Fatal player contact | H3 | Enemy and hazard contact ends ordinary flight | Explicit exceptions for invulnerability and second life; avoid visual/hitbox mismatch. |
| REF-CORE-06 | Companion collision immunity | H3 | Sidekicks survive obstacle contact | Check hazard overlap with companion versus guardian. |
| REF-CORE-07 | Start and transition | M | Exact countdown and entry timing unknown | Measure first control frame, first shot, first enemy and boss intro. |
| REF-CORE-08 | End and retry | A | Offline settlement, results, retry | Credit once; reset temporary effects; preserve permanent inventory. |
| REF-CORE-09 | Pause behavior | A | Owner wants no visible normal-flight pause | Retain focus/OS safety and resume; measure historical touch release behavior rather than assuming pause. |
| REF-CORE-10 | Standard mode duration | H5 | No ordinary boss encounter time limit in early guide | Keep standard flight endless; isolate timed ranked/raid rules. |

### ATK — Weapons and damage

Related existing tracker: CORE-03, PET-03/04/05/06.

| Reference ID | Mechanic | Evidence | Historical behavior / constraint | Proposed implementation and acceptance |
| --- | --- | --- | --- | --- |
| REF-ATK-01 | Guardian cadence | M | Exact rate unverified | Count consecutive muzzle emissions for at least 5 seconds at baseline and upgraded levels. |
| REF-ATK-02 | Sidekick cadence | C3 | 10 shots/s reported | Candidate 6 ticks at 60 Hz; recalibrate damage to avoid unintentional DPS multiplication. |
| REF-ATK-03 | Projectile speed | M | Unmeasured | Sample velocity in viewport heights/s by projectile type. |
| REF-ATK-04 | Base damage curve | C4 | Historical formula 10 + 5 × level | Separate permanent level and temporary bullet level; preserve relative difficulty and migrate economy. |
| REF-ATK-05 | Weapon level limits | C4,O | Permanent cap 50; run cap 70 | Define effective level and reset semantics; test cap and temporary upgrades. |
| REF-ATK-06 | Standard aim | H1 | Straight upward fire | Keep accurate origin and trajectory; independently simulate sidekick shots. |
| REF-ATK-07 | Enemy homing | C3 | Seeking attack family | Choose deterministic valid target; test loss/reacquisition and no offscreen targeting. |
| REF-ATK-08 | Boss-only homing | C3 | Boss-seeking shot | Target boss hierarchy only; define behavior when none exists. |
| REF-ATK-09 | Piercing | C4 | Ice guardian piercing attacks | Prevent duplicate hit on same target unless explicitly periodic. |
| REF-ATK-10 | Spread variants | C3 | Two/three projectile families; reduced damage per projectile | Use configurable spread angles, count and per-shot multiplier. |
| REF-ATK-11 | Elemental weaknesses | O | Six elements; matched weakness +50% | Data-driven table for enemies and bosses; exact integer damage rounding. |
| REF-ATK-12 | Universal element | O | Prismatic +50% across boss elements | No double counting of universal and matched bonuses. |
| REF-ATK-13 | Damage stacking | O,C3 | Duplicate companion effects at half strength for second copy | Define order, caps, rounding, stacking category; verify server replay. |
| REF-ATK-14 | Hit reaction and projectile termination | M | Exact hitbox and flash timing unknown | Test swept collision at high velocity, piercing history, feedback independent from hit rules. |

### WAV — Formation director and difficulty

Related existing tracker: CORE-07, ENC-01/02.

| Reference ID | Mechanic | Evidence | Historical behavior / constraint | Proposed implementation and acceptance |
| --- | --- | --- | --- | --- |
| REF-WAV-01 | Five-enemy rows | H1 | Full row of five gives bonus | Explicit row IDs; test all-five completion exactly once. |
| REF-WAV-02 | Escape through enemies | H3 | Later players shoot a passage through dense rows | Compare historical spacing; do not assume fixed empty lane always existed. |
| REF-WAV-03 | Formation variants | M | Exact layouts and sequence unknown | Inventory straight/staggered/special formations from footage. |
| REF-WAV-04 | Wave interval | M | Unmeasured | Measure row spawn intervals across early and late stages. |
| REF-WAV-05 | Health escalation | C1 | Stronger enemies after bosses | Stage-linked curves separate from player upgrades. |
| REF-WAV-06 | Velocity escalation | H5,C1 | Later enemies and boss attacks accelerate | Measure stage multipliers; validate reachable dodge windows. |
| REF-WAV-07 | Boss insertion cadence | M | Exact waves per boss unverified | Count waves between consecutive bosses; stop ordinary spawn during intended intro. |
| REF-WAV-08 | Difficulty separation | A | Fixed Challenge, optional Assist | Never use adaptive relief in competitive score; separate records. |

### ENM — Enemy roster and encounters

Related existing tracker: ENC-01/02/03/05/06/07/08.

| Reference ID | Mechanic | Evidence | Historical behavior / constraint | Proposed implementation and acceptance |
| --- | --- | --- | --- | --- |
| REF-ENM-01 | Normal tier roster | C1 | 12 listed normal tiers | Build original escalating silhouettes and health data, not copied art. |
| REF-ENM-02 | Elemental variants | C1 | Ice, toxic, shadow, fire | Measure whether element changes attack or just damage matchup; don't assume custom projectiles are original. |
| REF-ENM-03 | Reward-bearing enemy | C1 | Glowing belly identifies loot-bearing target | Mark reward sources before firing; separate loot policy from kill analytics. |
| REF-ENM-04 | Bomb-Bat | C1 | Explosive flying variant listed | Verify row-clear scope and protected targets; no double settlement. |
| REF-ENM-05 | Treasure chest | O,C8 | Destructible source of crystals | Test burst direction, denomination distribution and capture opportunity. |
| REF-ENM-06 | Armored loot target | C1 | Special durable monster, variable HP | Measure movement, hit rewards, death loot; parameterize rather than copy raw HP. |
| REF-ENM-07 | Seasonal pumpkin | C1,C3 | Companion-triggered themed target | Original seasonal equivalent with distinct drop table. |
| REF-ENM-08 | Seasonal ghost | C1 | Listed special entity; behavior unresolved | Research source footage before defining collision/loot. |
| REF-ENM-09 | Enemy health indicators | H3 | Different durability visible via HP bar | Use readable compact bars; measure size and visibility. |
| REF-ENM-10 | Reward-mark distribution | M | Base marking probabilities unknown | Sample marked targets per row by stage and loadout. |

### OBS — Hazards and safety

Related existing tracker: ENC-04, CORE-04.

| Reference ID | Mechanic | Evidence | Historical behavior / constraint | Proposed implementation and acceptance |
| --- | --- | --- | --- | --- |
| REF-OBS-01 | Indestructible ordinary meteor/bird | H3 | Fast falling hazard; ordinary attacks ineffective | Normal shots cannot remove; explicit special-skill exceptions. |
| REF-OBS-02 | Tracking warning | H3 | Warning tracks guardian before lane locks | Measure onset, track speed, lock time, final lane. |
| REF-OBS-03 | Meteor travel | H3,H5 | Faster in later stages | Measure viewport transit and radius, acceleration by boss count. |
| REF-OBS-04 | Safe passage | H3 | A dodge route remains | Reachability check for combinations of warnings and enemy bodies. |
| REF-OBS-05 | Multiple meteor patterns | M | Exact spacing, count, cadence unknown | Measure simultaneous versus successive hazards and later stages. |
| REF-OBS-06 | Obstacle destruction | O,C3 | Blast and selected companion attacks can destroy hazards | Explicit collision masks; avoid granting extra damage from visual-only particles. |
| REF-OBS-07 | Boss area hazards | H3,C2 | Vortex, spikes and drones | Telegraph, active window, decay; compute real escape time. |

### BST — Boosts, run items and state composition

Related existing tracker: PWR.

| Reference ID | Mechanic | Evidence | Historical behavior / constraint | Proposed implementation and acceptance |
| --- | --- | --- | --- | --- |
| REF-BST-01 | Clover | O | Run bullet level +1, cap 70 | Retain across waves, reset between runs; no exceeding cap. |
| REF-BST-02 | Mushroom | O,C5 | Double guardian shots, reported 10 s | 600 ticks at 60 Hz; define refresh and composition with weapon skills. |
| REF-BST-03 | Magnet | O | Attracts all pickups | Measure duration, speed, reach; preserve collectible values. |
| REF-BST-04 | Rush Flower | O | Protected rush clears enemies in path | Measure duration, scrolling, accelerated spawn cadence, drop retention and boss interaction. |
| REF-BST-05 | Time Freeze | O,C5 | Brief slowing; later booster description includes flight-speed change | Distinguish temporary world slowdown from permanent booster adjustment; measure target-specific clocks. |
| REF-BST-06 | Speed Rush | O,C5 | Purchased start booster; wiki reports 40 waves/first boss skip | Translate only into earned F2P mechanic, not real-money purchase. |
| REF-BST-07 | Arcane Blast | O,C5 | Laser clearing enemies and meteors | Measure duration and footprint; actual collisions must match visible laser. |
| REF-BST-08 | Shield | A | Above All original protection | Define consumption and grace independently of rush. |
| REF-BST-09 | Candy rush | C4 | Themed pickup-triggered rush archetype | Measure charge threshold and raid behavior; original equivalent. |
| REF-BST-10 | Guardian skill pickups | C3 | Skill item drop modifier exists | Research per-guardian charge triggers; keep deterministic meter. |
| REF-BST-11 | Temporary damage/attack speed pickups | C3 | Periodic companion-produced buff items | Separate timed damage from rate; explicit cooldown and no stacking ambiguity. |
| REF-BST-12 | Item effect composition | O,A | Half-strength second matching companion bonus; other refresh rules uncertain | Specify overlap precedence, phase transitions, expiry, death and restart. |
| REF-BST-13 | Invulnerability behavior | O,M | Rush protection known; exact collision interactions unknown | Test every hazard during rush, blast and grace; document what happens at expiration. |
| REF-BST-14 | Spawn source | C1,M | Marked targets drop items; exact weights unknown | Move toward source-driven loot; measure independent timed spawns before removal. |

### BOS — Boss encounters and patterns

Related existing tracker: BOSS.

| Reference ID | Mechanic | Evidence | Historical behavior / constraint | Proposed implementation and acceptance |
| --- | --- | --- | --- | --- |
| REF-BOS-01 | Encounter director | H3,M | Boss interleaved with waves | Measure retreat, entrance, settle, first attack, defeat and next wave. |
| REF-BOS-02 | Monster King / Storm Crown | H3,C2 | Large slower shots and quicker staff attacks | Two distinct attack states; measure projectile sizes, velocity, order and rebound behavior. |
| REF-BOS-03 | Mildred / Arc Weaver | C2,H3 | Four alternating half-field volleys, then three full-field volleys | Build sequence scheduler; later randomized sides and denser spread; measure intervals. |
| REF-BOS-04 | Fluffy / Fracture | H3,C2 | Body descends and divides into smaller bodies | Implement recursive split tree with aggregate damage conservation; no premature victory. |
| REF-BOS-05 | Fluffy later behavior | C2 | Side-to-side descent later | Measure descent and return paths; verify contact threat and safe gaps. |
| REF-BOS-06 | Monster Queen / Hollow Regent | H3,C2 | Different summoned spirits and marked vortex | Independent summon lifecycles, aimed/tracking/falling shot families; measure replenishment. |
| REF-BOS-07 | Spike / Frost Spire | C2 | Snowball, floor-spike, ceiling-spike sequence | Track warning and actual active bounds; measure splitting and raid differences. |
| REF-BOS-08 | Ice Queen / Winter Veil | O,M | Ice weakness known; exact full attack loop unresolved | Collect complete fight footage before declaring fidelity. |
| REF-BOS-09 | Dr Mekaniak / Iron Orbit | C2 | Missile pair, explosive drones, revolving weapons, changing positions | Separate tell/attack/recovery state for each weapon and motion pattern. |
| REF-BOS-10 | Solar Labyrinth | A | Original eighth Above All boss | Do not claim it is a verified historical boss; keep unique design. |
| REF-BOS-11 | Roster reconciliation | M | Seven historical names documented here, other variants not fully enumerated | Research seasonal and raid-only bosses separately. |
| REF-BOS-12 | Stage-dependent attacks | H5,C2 | Faster and more complex patterns in later encounters | Separate encounter index, pattern and phase; don't force same interval across all bosses. |
| REF-BOS-13 | Element matchup and variants | O | Weaknesses and raid modifiers vary | Use explicit element mapping, display matchup outside crowded flight HUD. |
| REF-BOS-14 | Boss HP and phases | M,A | Exact historical HP/phase formulas unknown | Measure and tune; phase protection is original until verified. |
| REF-BOS-15 | Boss defeat and rewards | H1,O | Loot capture and raid energy | Animate defeat, release pickups and resume flight safely; count all components. |

### ECO — Rewards, score and currency

Related existing tracker: CORE-05/08, META-02/03/05.

| Reference ID | Mechanic | Evidence | Historical behavior / constraint | Proposed implementation and acceptance |
| --- | --- | --- | --- | --- |
| REF-ECO-01 | Collection-based score | H1,C5 | Coins/crystals supply run score | No arbitrary kill score; separate kill counters and migrate old scores by ruleset. |
| REF-ECO-02 | Ordinary coin | C5 | 1 score and coin | Collect once, distinguish visual representation from value. |
| REF-ECO-03 | Crystals | O,C5 | Purple/red/aqua 10/20/40 | Typed denominations, score and wallet ledger. |
| REF-ECO-04 | Complete-row bonus | H1 | +2 coins immediately | One award for all five destroyed; confirm score treatment from footage. |
| REF-ECO-05 | Missed drop | H1 | Collection matters | Despawn uncollected items without reward; no hidden auto credit except defined bonuses. |
| REF-ECO-06 | Boss loot | O,H1 | Rewards and raid energy | Define quantity/denominations and collection path by encounter. |
| REF-ECO-07 | Treasure bursts | C8 | Crystal rain | Measure drop count and scatter; keep player control. |
| REF-ECO-08 | Loot probability | M | Exact table unknown | Sample many rows; distinguish fixed drops from weighted RNG. |
| REF-ECO-09 | Income specialization | O,C4 | Coin multiplier archetype | Define wallet versus score multiplication; test bonus interaction. |
| REF-ECO-10 | Currency versions | C9 | Later conversion/removal of trophies reported | Don't mix old trophy and newer coin prices; use original earned wallet only. |
| REF-ECO-11 | Spending | H1,H4 | Upgrades, unlocks, eggs | Atomic debit, adequate balance, no duplicate purchase. |
| REF-ECO-12 | Economy balancing | A | Existing Above All kill-score gates not comparable | Version score records, preserve unlock ownership and existing balances, tune thresholds with simulation. |

### GRD — Guardian acquisition and ability families

Related existing tracker: CHAR.

| Reference ID | Mechanic | Evidence | Historical behavior / constraint | Proposed implementation and acceptance |
| --- | --- | --- | --- | --- |
| REF-GRD-01 | Starter generalist | C4 | Alice default | Original starter baseline with clear damage and movement. |
| REF-GRD-02 | Training specialist | C4 | Fiona: double companion XP | Award XP to equipped instances only, once. |
| REF-GRD-03 | Quest specialist | C4 | Sophia: half-time quest | Snapshot speed modifier at dispatch. |
| REF-GRD-04 | Income specialist | C4 | Lily: double coins | Separate quest and flight modifiers; verify score relation. |
| REF-GRD-05 | Attraction specialist | C4 | Aurora persistent attraction | Measure pickup radius and velocity; distinguish active magnet. |
| REF-GRD-06 | Second chance | C4 | Lenore ghost/life mechanic | Research exact trigger and post-hit behavior; consume once per run. |
| REF-GRD-07 | Charged shadow ability | C4 | Jade protection and double damage | Measure charge, activation, duration, cooldown and allowed collisions. |
| REF-GRD-08 | Companion spell synergy | C4,C10 | Arcana clones and selects spells by companion ability | Independent temporary instances; spell mapping categories; no double settlement. |
| REF-GRD-09 | Elemental cannon | C4,O | Lyra multi-element capability | Define attack mapping rather than assuming all shots universal. |
| REF-GRD-10 | Candy specialist | C4 | Trixie rush from candy | Charge by eligible pickups; separate raid rules. |
| REF-GRD-11 | Ice specialist | C4 | Lucia pierces and freezes | Distinct damage/freeze states with immunity and duration. |
| REF-GRD-12 | Returning weapon | C4 | Neve bouncing axe, catch refunds charge | Measure path, contact rules, catch window; original equivalent. |
| REF-GRD-13 | Additional archetypes | A | Above All has original mech/steampunk etc. | Preserve original roster, don't copy historical identity. |
| REF-GRD-14 | Guardian upgrades | C4 | Historical max 50; next upgrade cost (level+1)×100 reported | Treat cost and damage as reference, not mandatory economy. |
| REF-GRD-15 | Unlock path | C4,A | Historical level/coin and event acquisition | Above All owner requires earned unlocks; clean score and coins for premium-equivalent characters. |

### PET — Companion combat skills and passives

Related existing tracker: PET-01/02/03/04/05/06/07/08/09/13/14.

| Reference ID | Mechanic | Evidence | Historical behavior / constraint | Proposed implementation and acceptance |
| --- | --- | --- | --- | --- |
| REF-PET-01 | Amplify | C3 | +40% item duration | Data-driven duration modifier. |
| REF-PET-02 | Bombastic | C3 | +60% bomb-target chance | Separate relative chance from percentage points; cap. |
| REF-PET-03 | Boss homing / general homing | C3 | Targeting skill families | Define target selection and shot damage. |
| REF-PET-04 | Boss killer / named boss killer | C3 | +50% against applicable boss | Filter by stable boss identity, not display name. |
| REF-PET-05 | Brute force / monster killer | C3 | +10% universal / +30% normal enemy damage | Damage category and rounding. |
| REF-PET-06 | Champion | C3 | Cup bonus and boss/loot target damage | Map to earned reward economy if useful. |
| REF-PET-07 | Charm | C3 | 50% slower, 3 s | Distinct status clock; validate boss immunity. |
| REF-PET-08 | Chilling breath | C3 | 35% slower, 2 s | Separate status from charm; explicit stacking. |
| REF-PET-09 | Deep freeze | C3 | 2.5 s freeze, 4 s on water weakness; 10% max-HP shatter | Check boss exceptions before use; cap against aggregate raid damage. |
| REF-PET-10 | Dual / triple spread | C3 | 2×60%, 3×50% bullet damage | Keep total DPS and spread tradeoff. |
| REF-PET-11 | Flower power / heart buffs | C3 | 6 s roll, 50% chance, 4 s buff | Separate drop probability and collected duration. |
| REF-PET-12 | Goldsmith / Magpie / Pay Day | C3 | Coin, crystal chance and chest reward modifiers | Per-source loot pipeline; test probability bounds. |
| REF-PET-13 | Lucky / Madcap / Magnetic / Rush Hour / Scavenger | C3 | Item-specific or general drop-rate modifiers | Use independently configured weighted tables. |
| REF-PET-14 | Pathfinder / Scout | C3 | Quest speed modifier family | Define duration multiplication vs rate; snapshot at dispatch. |
| REF-PET-15 | Poison breath | C3 | 5× shot damage over 2 s; repeated hit refreshes | Use deterministic accumulated damage; no multiplicative stacking. |
| REF-PET-16 | Power shot | C3 | 5 s interval, 10× damage; destroys nearby meteors | Separate special projectile collider; check exact area. |
| REF-PET-17 | Snow cone | C3 | 5 s interval; chill, clears hazards/projectiles | Define blast shape and eligible objects. |
| REF-PET-18 | Slow aura | C3 | 10% monster slowdown | Affects intended enemies, not every simulation clock. |
| REF-PET-19 | Sticky claws | C3 | Collection reach modifier, +40 on base 80 reported | Normalize to playfield width; exact original unit scale unknown. |
| REF-PET-20 | Synergy / Wild Card | C3 | Guardian ability and item synergy | Data-driven allowed combinations; no circular modifier feedback. |
| REF-PET-21 | Treasure hunter | C3 | Chest spawn chance modifier | Measure base occurrence; cap and avoid recursive spawning. |
| REF-PET-22 | Trick or Treat | C3 | 12 s pumpkin spawn; 50% reward chance | Original thematic target; seeded RNG. |
| REF-PET-23 | Passive duplicates | O | Second equivalent effect at 50% effectiveness | Match effect keys across different companions; define compound math. |
| REF-PET-24 | Roster catalog | C10,A | Large historical line catalog and multi-skill combinations | Cover skill families using original creatures; exhaustive individual roster mapping remains separate research. |

### EVO — Companion inventory, eggs, progression

Related existing tracker: PET-10/11/12, META-01.

| Reference ID | Mechanic | Evidence | Historical behavior / constraint | Proposed implementation and acceptance |
| --- | --- | --- | --- | --- |
| REF-EVO-01 | Rarity tiers | C6 | Common, rare, epic, legendary, mythic | Original rarity tables, earned eggs only. |
| REF-EVO-02 | Egg acquisition | C6,C7 | Purchase or earn as quest/raid/social loot | Offline gameplay sources; no cash-only egg. |
| REF-EVO-03 | Egg odds | C6 | Multiple egg grades with different distributions | Document selected era, disclose odds; verify normalization and pool availability. |
| REF-EVO-04 | Hatching | C6 | Reveal creature and element | Consume egg once; save before reveal; offline RNG. |
| REF-EVO-05 | Individual instance | C7,A | Evolution uses distinct matching creatures | Persistent unique ID, own XP/trait/element/stage and equipped/dispatched flags. |
| REF-EVO-06 | Level caps | C7 | 10/20/30 at stages 1/2/3 | Level data, damage curve, cap and stage gates. |
| REF-EVO-07 | Combat XP | C11 | Reported 1 per monster, 50 per boss | Measure special kill sources and quest XP; ensure credit per eligible creature. |
| REF-EVO-08 | First evolution | O,C7 | Two maxed stage-one matching units | Atomic consume one partner and promote selected primary. |
| REF-EVO-09 | Second evolution | O,C7 | Two maxed stage-two matching units | Same species/stage check; preserve selected identity. |
| REF-EVO-10 | Matching trait | O | 12 zodiacs; +25% first, +60% second bonus | Use original trait names and matching system; confirm second stage primary already bonus. |
| REF-EVO-11 | Evolution restrictions | C7,A | Irreversible; both maxed | Preview stats, confirm, reject dispatched/locked duplicates. |
| REF-EVO-12 | Selling | O,C7 | Historical sale currency depended on levels | Optional earned-currency sale; prevent sale of equipped/dispatched units. |
| REF-EVO-13 | Legendary bonus | O,C6 | Social hatch odds uplift, version-dependent | Do not recreate pressure or paid boosts; optional free event bonuses only. |
| REF-EVO-14 | Inventory and duplicates | A | Existing family-level storage needs richer records | Migrate without destroying ownership; keep equipped highest-stage selection valid. |

### QST — Expeditions and quests

Related existing tracker: META-04.

| Reference ID | Mechanic | Evidence | Historical behavior / constraint | Proposed implementation and acceptance |
| --- | --- | --- | --- | --- |
| REF-QST-01 | Dispatch | O,C12 | Guardian with zero to two optional companions | Lock assigned units and snapshot attributes. |
| REF-QST-02 | Quest duration | C12 | Different route lengths, including 2 h and 24 h examples | Data-driven route table; offline timers. |
| REF-QST-03 | Reward formula | O,C12 | Level-dependent coin and XP rewards | Original curve; snapshot route, levels and modifiers. |
| REF-QST-04 | Speed and income abilities | H5,C3,C4 | Specialists improve duration or reward | Explicit composition and rounding. |
| REF-QST-05 | Completion and claim | O | Return later to collect | Persist deadline and claim receipt, no double credit. |
| REF-QST-06 | Multiple routes and availability | C12,M | Quest unlocks; exact concurrency varies | Specify slots, requirement and unavailable unit states. |
| REF-QST-07 | Offline clock manipulation | A | Local time is not trusted competitive evidence | Recover interrupted claim; isolate local rewards from server wallet. |

### RAI — Raids and cooperative play

Related existing tracker: ONLINE-05/06, PWR-08.

| Reference ID | Mechanic | Evidence | Historical behavior / constraint | Proposed implementation and acceptance |
| --- | --- | --- | --- | --- |
| REF-RAI-01 | Shared boss | O,H7 | Group attacks same high-health opponent | Server-authoritative shared HP; offline solo trials separate. |
| REF-RAI-02 | Energy cost | O,C13 | Raid attempts consume energy; normal bosses drop energy | Atomic debit per attempt; retries don't double charge. |
| REF-RAI-03 | Energy recovery | C13 | Reported 20 min regen, natural cap 7 | Verify selected era; server timestamps and explicit overflow. |
| REF-RAI-04 | Raid modifiers | O,C13 | Elemental and difficulty variants | Data-driven weakness/speed/HP modifiers; no client-authoritative overrides. |
| REF-RAI-05 | Contribution | O,C13 | Group damage aggregates before deadline | Verify replay; cap contribution to remaining HP; concurrent settlement. |
| REF-RAI-06 | Reward condition | O | Full defeat required for shared rewards | Eligibility, expiry, once-only claim and no reward on failure unless separate design. |
| REF-RAI-07 | Damage tiers | C13 | Contribution-based loot grades | Original thresholds; define late contributions, ties and minimum participation. |
| REF-RAI-08 | Bonus chests | C13 | Best run and contributor awards reported | Server-side award rules with tie breaker. |
| REF-RAI-09 | Weekly reset | O | Historical Monday 11am Pacific reset | Choose explicit UTC schedule for Above All; preserve history. |
| REF-RAI-10 | Raid-only loot/characters | C6,C13 | Exclusive rewards | Earned content only; provide offline alternatives for core progression. |
| REF-RAI-11 | Solo trial mode | A | Above All offline boss practice | Separate trial damage/clear records; no fake shared raid claims. |

### SOC — Social progression and events

Related existing tracker: ONLINE, META.

| Reference ID | Mechanic | Evidence | Historical behavior / constraint | Proposed implementation and acceptance |
| --- | --- | --- | --- | --- |
| REF-SOC-01 | Leaderboard | C14 | Friend/group competition and periodic rewards | Versioned clean scores; separate Assist and local scores. |
| REF-SOC-02 | Challenges | C5,C14 | Friend challenges and pass rewards | Optional sharing, no external account prerequisite for flight. |
| REF-SOC-03 | Player level | C15 | Account XP and unlocks | Separate account, guardian and companion progression. |
| REF-SOC-04 | Missions and events | C9,C14 | Historical event challenges and clan content | Original mission rules; track completion once; no invented historical roster. |
| REF-SOC-05 | Revive | A | Optional rewarded revive allowed by owner | No mandatory ads, no ranked advantage; offline death/results always usable. |
| REF-SOC-06 | Monetization exclusion | A,O | Original had premium currency; Above All does not | No cash purchase or paid boosts; no network gate on core game. |

### VIS — Visual, animation and audio reference

Related existing tracker: UX.

| Reference ID | Mechanic | Evidence | Historical behavior / constraint | Proposed implementation and acceptance |
| --- | --- | --- | --- | --- |
| REF-VIS-01 | Flight header | A | Owner: profile + last high score + coins | No permanent pause/score/wave/boost dashboard. |
| REF-VIS-02 | Boss-attached health | M,A | Reference layout in visual spec | HP follows body; avoid obscuring incoming threats. |
| REF-VIS-03 | Proportions and formation | M | Visual estimate only | Measure guardian, companion, enemy and boss visible bounds in uncropped footage. |
| REF-VIS-04 | Enemy warning | H3 | Hazard warning before impact | Readable icon/lane tell and lock distinction. |
| REF-VIS-05 | Boss telegraphs | H3,C2 | Pose, cues and weapon preparation | Per-pattern animations tied to actual attack state. |
| REF-VIS-06 | Sprite lifecycle | A | Attachable independent art | Stable IDs, atlas or frame clips, pivots, overlays, one-shot/loop states. |
| REF-VIS-07 | Pickup and rush presentation | M,A | Timing and visual footprint require footage | Use original icons, trail and sound; keep collision logic independent. |
| REF-VIS-08 | Hatch, evolve, death and victory | A | Original animated feedback | State-driven playback, interruption and reduced-motion options. |
| REF-VIS-09 | Audio | M,A | Historical cue timing unmeasured | Measure cue relation to action; original sound only, offline assets. |

### OFF — Offline-first and replay integrity

Related existing tracker: META-06/07, ONLINE.

| Reference ID | Mechanic | Evidence | Historical behavior / constraint | Proposed implementation and acceptance |
| --- | --- | --- | --- | --- |
| REF-OFF-01 | Launch without account/network | A | Mandatory offline core | Fresh install airplane-mode flight; no remote assets or authentication gate. |
| REF-OFF-02 | Local progression | A | All core RPG systems offline | Play, earn, hatch, evolve, upgrade, quest, claim, restart. |
| REF-OFF-03 | Atomic storage | A | Durable save and backup | Crash during each transaction; no duplicated rewards or lost confirmed state. |
| REF-OFF-04 | Versioned replay | A | Fixed 60 Hz deterministic rules | New ruleset for gameplay changes; server trusted spec and identical replay. |
| REF-OFF-05 | Network boundaries | A | Optional online only | Isolate local and competitive wallets; idempotent sync and account scope. |
| REF-OFF-06 | Performance | A | Android first | Measure frame time, input latency, memory and dense rush on low-end devices. |
| REF-OFF-07 | Privacy | A | Optional replay recording | No secrets in profile/replay; remove opted-out evidence including backups. |

## Numerical evidence and unresolved measurements

| Known reference quantity | Source | Qualification |
| --- | --- | --- |
| Five enemies per row; direct +2 coins on full clear | H1 | 2017 guide |
| Coin/crystal values 1/10/20/40 | O, C5 | distinguish collected crystals from premium Gems |
| Clover cap 70; guardian permanent cap 50 | O, C4 | historical progression, not the current Above All damage scale |
| Mushroom 10 seconds; companion cadence 10/s | C5, C3 | community; cross-check footage |
| Companion matched elemental bonus 50%; second same effect half effective | O | specific official description |
| Evolution cap 10/20/30; trait bonuses 25%/60% | O, C7 | matching and selected primary rules apply |
| Raid energy every 20 min, natural cap 7 | C13 | later community version; not mandatory offline restriction |

No frame-counted original values yet for guardian muzzle interval, projectile velocity, enemy wave interval, meteor warning/lock/velocity, scroll rate, Rush Flower and Magnet durations, base drop weights, boss attack timing, collision radii, exact phase HP, original score multipliers or post-boss scaling. These are explicit research gaps, not implementation targets. Existing Above All 60 Hz timing values remain provisional and unchanged.

## Measurement sheet protocol

One row per measured sample: REF ID, video URL, upload date/game era, unedited timestamp start/end, playback rate, FPS if known, guardian/companion level and build, boss/stage, visible viewport width and height, observed count/distance, calculated seconds and normalized velocity, confidence, ambiguity. Normalize x to viewport widths/s and y to viewport heights/s. Use repeated samples, median and range; convert to 60 Hz ticks only after measurement. Check that skill modifiers are not mistaken for base rates. Separate frames with an edited transition or uncertain playback rate. Historical video candidates in [timing reference](EVERWING_GAMEPLAY_REFERENCE.md) are not measured; [2017 sidekick footage](https://gamingph.com/2017/07/everwing-sidekick-new-rare-dragon-kiin-kigi-and-kiwig/) can help corroborate special skills. No frame-by-frame video extraction or PDF inspection was performed in this checkpoint.

## Research and later implementation order

1. Research pass: fill missing core timing, hazard and drop evidence; select historical era.
2. Core parity batch: ATK/WAV/ENM/OBS/BST. Derive original data-driven constants, test fair escape paths.
3. Boss director batch: per-pattern attack sequences, movement, phase behavior, split damage accounting.
4. Economy batch: collection-driven scoring, row bonus, source-aware drops, score ruleset migration preserving existing balances and unlocks.
5. RPG batch: individual companions, skill modifiers, traits, hatching and quests.
6. Raid and social batch: authoritative contribution and claims; never compromise offline play.
7. Presentation and validation batch: original assets, sprite attachment, physical-device gameplay/offline/save/Android checks and replay compatibility.

Do not blindly reproduce historical cash purchases, Messenger-specific features, old currency prices or event-exclusive constraints. Keep Above All free-to-play, offline-first, and original. No live backend changes in this research phase.

## Open coverage

Detailed historical roster by individual dragon line, all seasonal/raid-only bosses, item-drop weights, all egg/quest reward matrices, exact damage stacking and player-level schedules are not exhaustively verified. Some Fandom direct reads returned access errors; indexed excerpts are lower confidence. Community tables vary by update, and some egg probability descriptions conflict. The master inventory is a broad coverage map, not proof every mechanic of every release is captured. Unknowns stay unknown until evidence is available. The earlier visual spec and timing reference have separate measurement limitations; they should be reconciled during the footage pass.

## Follow-up evidence pass — 2026-12-02

- [Combat and boss state-machine requirements](research/COMBAT_AND_BOSS_SEQUENCES.md)
- [Economy, abilities, quest and raid details](research/ECONOMY_ABILITIES_PROGRESSION.md)
- [Machine-readable reference parameters](research/reference_parameters.json): 106 entries with provenance, units and confidence, including explicit nulls for unavailable measurements. Not a runtime config.
- [Measurement sheet](research/measurements.csv): schema only, no measured video rows. Video metadata located but frames not retrieved.

This supplements the original 183-entry inventory without inflating its count. Reconciles horizontal-only control evidence, three-boss environment cycles, recursive split hierarchy, 60-second raid reference, historical evolution gates versus December 2018 limit break. Official facts and community reports remain distinct. No gameplay changes.

## Difficulty discussion draft

[Progressive difficulty and revive response](research/PROGRESSIVE_DIFFICULTY_DRAFT.md) records the owner's tentative endless-flight progression and +2% repeated-revive idea. This is not final or approved for implementation; thresholds, affected parameters and duration remain open. No historical exact scaling is claimed.

## Advertising discussion draft

[Block Blast-inspired advertising and continuation](research/AD_REVIVE_FLOW_DRAFT.md) separates optional rewarded revival placement from combat difficulty. Owner clarified this is the intended Block Blast reference. Not final; no implementation.

## Proposed intelligence and monetization architecture

[AIME architecture draft](research/AIME_ARCHITECTURE_DRAFT.md) adds an implementation plan for optional ad/revive, traits/arms, configuration, analytics and validation. It distinguishes historical EverWing ad formats from the Block Blast teardown. Draft only, no implementation approval or code changes.
