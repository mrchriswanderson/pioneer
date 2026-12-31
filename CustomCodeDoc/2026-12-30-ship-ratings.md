---
name: 2026-12-30-ship-ratings
description: The fuel formulas for turning and for trips, a rating for every ship with details, which ships need a redesign since r3 and how, the test flights, and a design for how the autopilot and the AI copilot know what a ship can do. Read it before you design or change a ship, its thrusters or its fuel, or teach the autopilot about ships.
metadata:
  status: partly decided -- Chris chose the redesigns and r4 (2026-12-30). All 28 ships have flown the tests (sec. 5.1), and the redesigns of r4 too (sec. 5.2)
  owner: Chris
  written: 2026-12-30
---

# How good is a ship, and who knows it?

**What this is.** Four things that belong together: the fuel formulas (sec. 2), the rating of all ships (sec. 3), a proposal which ships to redesign (sec. 4, B-111, [issue 308](https://github.com/mrchriswanderson/pioneer/issues/308)), test flights (sec. 5, B-337, [issue 309](https://github.com/mrchriswanderson/pioneer/issues/309)),
and how the autopilot and the AI copilot learn what a ship can do (sec. 6, B-338, [issue 310](https://github.com/mrchriswanderson/pioneer/issues/310)). **What this is not:** the repair of the autopilot's fuel use. That is B-251, [issue 170](https://github.com/mrchriswanderson/pioneer/issues/170).

> **Chris, 2026-12-30:** "Do we need to change the ship design? [...] So we might want to have a test run for ships we design to have a run and fuel usage formula, and or test suite like the landing and the other factor to make a good ship. A rating and details about this would be helpful.
> Maybe we need to redesign some of the ships we have as we change the physics a bit. Also how should the AI Agent and Autopillot know how to handle this."

## 1. In short

- **The high fuel use is not the ship's fault.** The Coronatrix of issue 170 lost 3.8% of its tank in 68 seconds of braking. By the formula, one turn around costs 0.14%. It burned as much as 27 turns, or as thrusters that pitch the ship at 84% for the whole time. A redesign would not cure that.
- **Some ships need a redesign for another reason:** since r3 they turn too slowly. Four are bad (`ac33`, `venturestar`, `bluenose`, `dsminer`), and three small ones are slow for their size (`bowfin`, `pumpkinseed` with its police version, `molamola`).
- **The change is small:** larger side nozzles in the model. A ship that turns faster uses more fuel for each turn, up to 0.5% of the tank.
- **All 28 ships have flown now** (sec. 5.1). Trips take the calculated time, and about half the calculated fuel. Two faults of the autopilot came to light: ships ram each other in front of a station, and it cannot fly the `varada`.
- **The autopilot already knows the turning time.** It doesn't know what a trip should cost, and the AI copilot knows neither.

## 2. The formulas

From the code of `9db3e4b13`: `src/ship/Propulsion.cpp` and `src/ship/ShipTurning.cpp` ([cs16](change-sets/cs16-ship-turning.md), [cs23](change-sets/cs23-thruster-placement.md)). Mass `m` in kg, speed in m/s.

| What | Fuel in kg |
| --- | --- |
| **Change the speed by `dv`** | `m * (1 - exp(-k * dv / Ve))`. `Ve` is the exhaust speed in the ship file. `k` is 1 for the main engines, and forward thrust / thrust of that side for the others ([issue 185](https://github.com/mrchriswanderson/pioneer/issues/185)) |
| **Turn and stop again** | `2 * w * I / T * (Fs / 10000 + Fm / Ve)` |
| **A trip over `D` meters, from rest to rest** | A change of speed by `2 * v`, and two turns by 180 degrees |

- `w` is the top speed of the turn, `sqrt(angle * T / I)`, but no more than the crew can stand. `I` is the inertia. `T` is the torque of the nozzles that turn the ship, `Fs` the force of the side nozzles among them, and `Fm` that of the main and reverse ones.
- `v` is the top speed of the trip, `sqrt(2 * D * a * 0.81 / 1.81)`, because the autopilot plans to brake with 81% of its thrust. On a long trip it coasts, because it keeps a quarter of a full tank back.
- **Why turning costs so much:** the side thrusters' exhaust is 10 km/s, that of the main engines 7,900 to 18,900 km/s. One turn of a full Coronatrix costs as much as 6 km/s with the main engines.
- **Left out:** gravity, air, equipment, and the fuel that burns away on the way.

**Compared with flights that others have made:**

| Flight | Measured | Formula |
| --- | --- | --- |
| `coronatrix`, 67 t, 68 s of braking (issue 170) | 3.35% a minute | At most 4.0% a minute with the pitch thrusters fully open. Braking alone: 0.03% in all |
| The same ship, 28 s into an orbit (issue 170) | 3.2% a minute | The same |
| `kanara`, 1.23 AU, Mars to Earth ([issue 303](https://github.com/mrchriswanderson/pioneer/issues/303)) | 76% when it came near | 72% |

The first two show thrusters that work nearly all the time. The third shows that the formula for a trip is about right. Its load is not known, but hardly matters there.

## 3. The rating

A ship gets 0 to 100 points for each part. The weights and limits are **(Proposed)**. A ship with a FAIL gets 49 points at most.

| Part | Weight | 100 points | 50 points |
| --- | --- | --- | --- |
| Turn by 180 degrees, the slower of pitch and yaw. Small, medium, heavy | 25 | 7, 10, 15 s | 12, 20, 30 s |
| Stop from 1 km/s, the faster way, with the turn | 20 | 45 s | 110 s |
| Thrust up | 15 | 1.5 g | 1.1 g |
| Speed from a full tank | 15 | 8,000 km/s | 4,000 km/s |
| Thrust to the side, for docking | 10 | 0.8 g | 0.2 g |
| Docking size | 10 | under 20 m. Under 33 m: 80 | under 50 m |
| Fuel for one turn by 180 degrees | 5 | 0.15% | 0.5% |

Small is below 150 t with a full load, medium below 2,000 t. **FAIL:** less than 1 g of thrust up, or 1.5 times slower to turn than the 50 points. A: 85 and more, B: 70, C: 55, D: 40.

**All ships with a full load, calculated.** "Before r3" and "in the game" are seconds for a turn sideways, measured in cs16 and cs23.

| Ship | Grade | Points | Turn, slower way | Before r3 | In the game | Stop | Up | One turn, % | Moon to moon, % |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `skipjack` | A | 99 | 6.5 s | 2.2 | 6.0 | 38 s | 2.60 g | 0.17 | 1.4 |
| `sinonatrix` | A | 98 | 6.3 s | 3.0 | 5.8 | 43 s | 2.00 g | 0.14 | 1.1 |
| `sinonatrix_police` | A | 97 | 5.9 s | - | - | 32 s | 2.11 g | 0.15 | 1.6 |
| `coronatrix` | A | 97 | 5.9 s | 1.9 | 5.5 | 39 s | 2.10 g | 0.13 | 1.6 |
| `coronatrix_police` | A | 97 | 5.9 s | - | - | 39 s | 2.10 g | 0.13 | 1.6 |
| `natrix` | A | 95 | 8.6 s | 4.6 | 7.2 | 51 s | 1.80 g | 0.21 | 1.3 |
| `molaramsayi` | A | 94 | 6.0 s | 4.1 | 5.7 | 52 s | 1.92 g | 0.41 | 1.6 |
| `kanara_civ` | A | 93 | 5.9 s | 1.8 | 5.2 | 37 s | 2.00 g | 0.11 | 2.0 |
| `deneb` | A | 93 | 9.6 s | 3.2 | 7.6 | 54 s | 2.00 g | 0.52 | 1.9 |
| `wave` | A | 93 | 8.3 s | 2.8 | 6.0 | 31 s | 1.80 g | 0.24 | 2.0 |
| `lunarshuttle` | A | 93 | 7.8 s | 2.2 | 5.6 | 57 s | 1.80 g | 0.10 | 1.4 |
| `varada` | A | 92 | 5.4 s | 2.1 | 5.2 | 46 s | 2.21 g | 0.06 | 1.4 |
| `malabar` | A | 90 | 14.7 s | 4.0 | 9.3 | 68 s | 2.00 g | 0.17 | 0.9 |
| `vatakara` | A | 87 | 18.1 s | 5.0 | 11.2 | 60 s | 1.70 g | 0.17 | 1.1 |
| `xylophis` | A | 87 | 5.4 s | 1.7 | 5.1 | 68 s | 2.00 g | 0.09 | 1.7 |
| `kanara` | A | 86 | 5.8 s | 1.8 | 5.2 | 35 s | 2.22 g | 0.14 | 4.0 |
| `pumpkinseed` | B | 85 | 12.1 s | 2.6 | 5.4 | 36 s | 3.02 g | 0.11 | 1.6 |
| `bowfin` | B | 85 | 10.9 s | 1.4 | 6.3 | 41 s | 2.50 g | 0.11 | 2.0 |
| `pumpkinseed_police` | B | 84 | 12.7 s | - | - | 36 s | 3.06 g | 0.10 | 1.5 |
| `lodos` | B | 83 | 19.2 s | 8.3 | 12.3 | 66 s | 1.53 g | 0.40 | 1.5 |
| `storeria` | B | 82 | 12.1 s | 4.8 | 8.7 | 68 s | 1.20 g | 0.29 | 1.3 |
| `nerodia` | B | 78 | 9.9 s | 5.9 | 8.5 | 78 s | 1.00 g | 0.26 | 1.4 |
| `molamola` | B | 77 | 12.8 s | 3.2 | 6.6 | 56 s | 1.81 g | 0.14 | 1.7 |
| `ac33` | **D** | 49 | 52.3 s | 3.7 | 39.1 | 57 s | 2.10 g | 0.09 | 1.0 |
| `bluenose` | **D** | 49 | 30.6 s | 3.2 | 13.8 | 64 s | 1.82 g | 0.10 | 1.1 |
| `venturestar` | **D** | 49 | 30.2 s | 4.3 | 23.0 | 51 s | 2.50 g | 0.20 | 1.4 |
| `dsminer` | **E** | 37 | 51.7 s | 12.7 | 40.7 | 168 s | 0.25 g | 0.10 | 0.9 |

"Moon to moon" is 40,000 km. The three police ships with "-" were not measured. The formula is 2 to 11 s too slow in yaw for `wave`, `deneb` and `dsminer`, so the game may be kinder to some ships than this table.

## 4. Which ships to redesign

**Decided by Chris on 2026-12-30 (form Mac-1230-97bb): all of them, in r4, `venturestar` with 2.5 times.** The change is on the branch `cs/78-side-nozzles`, not merged. It has flown (sec. 5.2). The numbers are calculated, and the game gives the same turning times: "nozzles" is how much larger the nozzle points that push up, down and sideways become in the model. Their flames get longer by as much.

| Ship | Why | Change | Turn | One turn, % | Grade |
| --- | --- | --- | --- | --- | --- |
| **`ac33`**, a heavy fighter | 52 s to turn. Its two main nozzle points have size 30, twice that of its sister `venturestar`, so each small one counts for little | Main nozzle points of size 15, as in `venturestar`. The others 2.4 times | 52 to 13 s | 0.09 to 0.45 | D to A |
| **`venturestar`** | 30 s. Only 4 small nozzles on top against 76 below | 1.55 times, or 2.5 times | 30 to 20 s, or to 15 s | 0.20 to 0.31, or 0.50 | D to B, or A |
| **`bluenose`** | 31 s in pitch, 13 s in yaw. Small nozzles beside big engines | 2.15 times | 31 to 15 s | 0.10 to 0.22 | D to B |
| **`dsminer`** | 52 s. Tiny nozzles for 5,358 t | 2.05 times | 52 to 30 s | 0.10 to 0.22 | E to D |
| `bowfin`, a fighter | 11 s, slow for a fighter | 2.05 times | 11 to 7 s | 0.11 to 0.17 | B to A |
| `pumpkinseed`, and its police version | 12 to 13 s | 2.15 and 2.2 times | 12 and 13 to 7 s | 0.11 to 0.16 | B to A |
| `molamola` | 13 s | 1.8 times | 13 to 8 s | 0.14 to 0.21 | B to A |

- **The first four are the ones that suffer most from r3.** `ac33` turned around in 3.7 s before, and needs 39 s in the game now.
- **Not on the list:** `lodos`, `vatakara`, `storeria` and `malabar` need 12 to 19 s. That is fair for a freighter of their weight.
- **`dsminer` stays at D for another reason:** full, it pushes up with 0.25 g, so it cannot leave a planet. That is from the original game, and fits a ship that mines asteroids. `nerodia` has just 1.00 g, so with equipment it cannot leave Earth when it is full.
- **Fights change** when `ac33`, `bowfin` and `pumpkinseed` turn faster. Pirates fly them too, so the fights have to be measured again with `measure-fights.sh`.
- **More nozzles at bow and stern** would look better than large ones on some ships, and save fuel, because a long lever needs less force. That is work on the model itself.
- **Another way, for all ships at once:** the exhaust speed of the side thrusters (`SIDE_EXHAUST_VELOCITY`, 10 km/s). Twice as much nearly halves the fuel for turning. Not proposed now: first the autopilot's fault has to go, or it hides what is right.

## 5. The tools

| Tool | What it does | State |
| --- | --- | --- |
| `ship-rate.ts`, beside `ship-check.ts` in our skill for new ships | The rating, the fuel for turns and trips, what to change, for one ship or all. Less than a minute | Works. All numbers here come from it |
| [measure-ships.sh](../CustomCodeBuildScripts/measure-ships.sh) | Flies every ship in one hidden game: 100 km to a station in orbit at 1x, docking, a landing on the ground and a take-off at 10x, and leaving the station. Time, fuel, damage, and with cs74 the degrees turned | Works. All ships take about an hour and a half |
| `ship-rate.ts --flights` | Puts those flights beside the formulas. More than twice the fuel that a trip should cost needs a look | Works |

**A new ship is good when** it has no FAIL, a grade that fits its price, and docks and lands without damage.

**What each value holds of the autopilot's fault:**

| Value | Holds it? |
| --- | --- |
| Everything in sec. 3, also "Docking size" | No. It is calculated from the ship files |
| The flights "trip" and "land" | Much less than before, with the gentler autopilot |
| **The flight "dock", at a station in orbit** | **Yes, for every ship.** Beside a turning station the ship still jitters around its long axis. That took about 2.5% of a `kanara`'s tank in one docking. So its fuel says nothing about the ship until that is repaired. Its time and damage do |

That table was written before the flights. In them, docking took 0.15 to 2.8% of the tank for the 19 ships that no other ship touched (sec. 5.1).

**Not measured by either:** fights, flying by hand, and how it feels.

### 5.1 The flights of 2026-12-30

`master` at `51a876dfb`, with the new mining ship `heterodon`, at Mars High, Olympus Mons and Cydonia. Every ship full of fuel and cargo, one flight of each kind, all ships with the nozzles of today. Each cell: seconds, and % of the tank.

| Ship | Trip, 100 km | Docking | Landing | Take-off | Leaving the station |
| --- | --- | --- | --- | --- | --- |
| `ac33` | 139 s, 0.07 | 247 s, 0.60, **hull -1%** | 868 s, 0.94 | 139 s, 0.18 | 90 s, 0.12 |
| `bluenose` | 162 s, 0.13 | 194 s, 0.73, **hull -45%** | 2,306 s, 1.65 | 198 s, 0.29 | 99 s, 0.17 |
| `bowfin` | 117 s, 0.14 | 96 s, 0.25 | 1,234 s, 2.38 | 132 s, 0.24 | 57 s, 0.17 |
| `coronatrix` | 128 s, 0.16 | 95 s, 0.50 | 1,960 s, 2.73 | 116 s, 0.40 | 66 s, 0.35 |
| `coronatrix_police` | 128 s, 0.12 | 88 s, 0.46 | 1,370 s, 1.95 | 116 s, 0.40 | 98 s, 0.40 |
| `deneb` | 140 s, 0.58 | 120 s, 2.79 | 1,218 s, 3.57 | 144 s, 0.49 | 62 s, 0.63 |
| `dsminer` | 336 s, 0.17 | 222 s, 0.15 | refused | 292 s, 0.23, **hull -42%** | 96 s, 0.20 |
| `heterodon` | 142 s, 0.52 | 152 s, 15.93, **hull -41%** | 998 s, 4.33 | 141 s, 0.39 | 64 s, 1.04 |
| `kanara` | 118 s, 0.34 | 82 s, 0.31 | 1,250 s, 4.53 | 141 s, 0.64 | 56 s, 0.69 |
| `kanara_civ` | 123 s, 0.21 | 97 s, 0.74 | 1,048 s, 2.42, **hull -49%** | 166 s, 0.11 | 58 s, 0.39 |
| `lodos` | 156 s, 0.28 | 196 s, 1.41 | 1,784 s, 2.58 | 161 s, 0.19 | 153 s, 0.40 |
| `lunarshuttle` | 146 s, 0.16 | 104 s, 0.22 | 1,709 s, 2.12 | 239 s, 0.40 | 71 s, 0.27 |
| `malabar` | 158 s, 0.16 | 212 s, 2.51, **hull -8%** | 1,844 s, 1.98 | 170 s, 0.15 | 78 s, 0.24 |
| `molamola` | 142 s, 0.19 | 215 s, 4.27, **hull -85%** | 929 s, 0.99 | 144 s, 0.15 | 64 s, 0.34 |
| `molaramsayi` | 147 s, 0.51 | 100 s, 1.69 | 1,060 s, 4.58 | 138 s, 0.44 | 62 s, 0.68 |
| `natrix` | 140 s, 0.18 | 206 s, 4.71, **hull -8%** | 761 s, 1.34 | 142 s, 0.20 | 60 s, 0.23 |
| `nerodia` | 186 s, 0.19 | 128 s, 0.88 | 2,929 s, 2.84 | 170 s, 0.23 | 118 s, 0.67 |
| `pumpkinseed` | 119 s, 0.12 | 94 s, 0.25 | 1,087 s, 3.12 | 107 s, 0.35 | 55 s, 0.20 |
| `pumpkinseed_police` | 109 s, 0.10 | 136 s, 0.38 | 1,391 s, 3.00 | 106 s, 0.32 | 52 s, 0.18 |
| `sinonatrix` | 138 s, 0.19 | 138 s, 2.21 | 2,070 s, 1.94 | 132 s, 0.17 | 90 s, 0.47 |
| `sinonatrix_police` | 126 s, 0.26 | 123 s, 1.78 | 964 s, 1.80 | 123 s, 0.19 | 62 s, 0.49 |
| `skipjack` | 128 s, 0.24 | 91 s, 0.46 | 1,906 s, 2.92 | 129 s, 0.21 | 62 s, 0.60 |
| `storeria` | 158 s, 0.34 | 180 s, 4.24, **hull -46%** | 1,216 s, 2.53 | 164 s, 0.23 | 80 s, 0.40 |
| `varada` | 145 s, 5.77 | lost | 3,335 s, 32.99, **hull -17%** | 188 s, 0.12 | 95 s, 0.36 |
| `vatakara` | 147 s, 0.13 | 170 s, 0.95 | 2,104 s, 2.74 | 164 s, 0.16 | 138 s, 0.17 |
| `venturestar` | 138 s, 0.19 | 143 s, 0.60 | 1,280 s, 3.43 | 146 s, 0.43 | 114 s, 0.21 |
| `wave` | 114 s, 0.33 | 110 s, 1.78 | 769 s, 5.13 | 91 s, 0.68 | 111 s, 0.79 |
| `xylophis` | 161 s, 0.19 | 144 s, 5.71, **hull -44%** | 881 s, 1.31 | 196 s, 0.16 | 86 s, 0.42 |

**A loss of hull while docking is no fault of the ship:** at every recorded hit another ship was within 42 m. How the `varada` was lost was not recorded.

| What was found | Details |
| --- | --- |
| **The formulas hold** | Trips took 0.60 to 1.13 times the calculated time, in the middle 0.98, and 0.3 to 0.8 times the calculated fuel, in the middle half of it. Without the `varada` |
| **The `dsminer` is too heavy for Mars** | Full, it lifts with 2.4 m/s2 and Mars pulls with 3.7. The autopilot refuses to land, and at a take-off it lost 42% of its hull. Sec. 3 gave it a FAIL for that |
| **Ships ram each other in front of a station** | The autopilot sends all to the same point, about 1.6 km from the station, as if each were alone. With 60 seconds between two arrivals, 8 ships were damaged. With all 28 at once, 24 were destroyed |
| **The autopilot cannot fly the `varada`** | It circles 15 km above its port for a long time, uses a third of its tank for a landing, and hits the ground at 55 m/s. One docking had not ended after 900 seconds. The cause is not known |
| **The `heterodon` hung above its pad** | Its collision body ended 1.25 m above its feet. A port on the ground takes a ship only when that body touches the pad. Repaired, and flown again |

**What these flights can't say:** one flight is one try. The docking of the `heterodon`, flown four times without a collision, took 0.55, 0.77, 1.78 and 6.1% of its tank. The `kanara_civ` lost its hull while 27 others landed, probably to one of them.

**To do it again:** `measure-ships.sh --test land,takeoff`, then `--test trip --gap 60` and `--test leave --gap 45`. The gap keeps the ships apart.

### 5.2 The larger nozzles for r4, 2026-12-31

The eight ships of sec. 4 with `cs/78-side-nozzles`, on the same game. **Nothing speaks against them.**

| Ship, full | Turn by 180 degrees, before | With larger nozzles |
| --- | --- | --- |
| `ac33` | 52.3 s | 13.0 s |
| `venturestar` | 30.2 s | 14.9 s |
| `bluenose` | 30.6 s | 15.0 s |
| `dsminer` | 51.7 s | 30.0 s |
| `bowfin` | 10.9 s | 7.0 s |
| `pumpkinseed` | 12.1 s | 6.9 s |
| `pumpkinseed_police` | 12.7 s | 7.1 s |
| `molamola` | 12.8 s | 8.0 s |

These are the answers of the game (`GetTurnTime`). They are the same as the calculated ones.

| Checked | Result |
| --- | --- |
| **Flights** | All eight fly the trip, dock, take off and leave the station. Seven land. The full `dsminer` still refuses Mars, and lost 11% of its hull at take-off. No other ship lost any |
| **Time and fuel** | A trip of 100 km takes as long as before, within 3%, because its turns are short. Docking took 82 to 204 s and 0.4 to 1.2% of the tank |
| **Fights,** 540 before and 540 after, with a `coronatrix` against the usual pirates | We win 71% before and 69% after, which is chance. Raids of two to four looked harder at first, and were flown again, see below. The `ac33` never came up |
| **Flames** | Looked at in pictures, with all nozzles open at once. The side flames are 1 to 6 m long, and none looks wrong. **The two main flames of the `ac33` are half as long as before,** 15 m instead of 30, as in its sister `venturestar` |

**Do raids get harder?** `bowfin` and `pumpkinseed` are common among raiders. Raids of two to four, without allies, share won:

| Setting | First try, 120 fights each | Second try, 360 new fights each |
| --- | --- | --- |
| Nozzles of today | 53% | 57.5% |
| Larger nozzles | 39% | 51.1% |
| Larger nozzles, raiders from weaker ships (threat 15 to 33 instead of 40) | - | 64.4% |
| The same, threat 15 to 27 | - | 55.8% |

**Not shown.** In the second try the gap is 6 points, and chance alone makes one that large in about 1 of 12 such tests. If raids do get harder, then by little. The weaker raiders give no clear order either: the weakest were not the easiest. **So the raiders stay as they are.** If raids feel too hard in play, `threat` of the raider in `PirateTypes.lua` is the number to lower.

## 6. How the autopilot and the AI copilot know a ship (B-338)

**Decided by Chris on 2026-12-30:** the card of abilities comes in r4. How it works is **(Proposed)**.

**Today:** the autopilot asks for the turning time before it brakes (cs16), and with cs53 for the braking. It turns with full thrusters for the smallest error. The AI copilot sees fuel, speed and engines with cs74, but not what a trip should cost.

**One card of abilities for each ship,** in `ShipData.lua` (cs74), next to what the ship does now. So the copilot, the ship computer and outside programs read the same names and units. The game works it out, and again when the load, a part or damage changes it:

| On the card | From |
| --- | --- |
| Seconds and fuel for a turn by 90 and 180 degrees | `GetTurnTime`, and the formula of sec. 2 |
| Thrust each way, in g. Can it hover and take off here? | The ship and the gravity of the place |
| Distance and seconds to stop from the present speed, and by which engines | Sec. 2, with the turn |
| Fuel, time and top speed for the trip to the target, and what is left at the end | Sec. 2 |
| **Measured on this ship:** what its last turns and trips really took | The flight recorder. When that differs by more than a quarter, the measured value counts |

**What each one does with it:**

| Who | Acts so |
| --- | --- |
| **The autopilot,** many times a second | Starts to brake a turn earlier, as now. Brakes with the reverse thrusters when that is faster than turning around. Leaves an aiming error alone that costs more to correct than it does harm: a slow ship needs a wider margin. Keeps the fuel for its last turns |
| **The time warp** | Slows down earlier for a ship that needs long to turn |
| **The AI copilot,** before a trip | Asks for the plan, and tells the captain when less than a quarter of the tank would be left. It chooses the goal, and never works the thrusters itself |
| **The AI copilot,** on the way | Compares fuel used with fuel planned. At twice the plan it looks into the flight recorder, and tells the captain. That would have shown issue 170 within half a minute |
| **When it buys a ship** | Reads the grade and the weak parts, and says them in plain words |
| **Pirates and other captains** | Use the same card, so no ship knows more than it could |

**Order of work:** (1) the card in C++ and `ShipData.lua`, and the short form in `pioneer_status`. (2) The plan before a trip, and the warning at twice the plan. (3) The autopilot's margin for each ship. (4) The measured values. All of it in r4, after r3.2 is published.

**The script `AIBridge.lua` is nearly full** ([issue 299](https://github.com/mrchriswanderson/pioneer/issues/299)), so the card belongs in `ShipData.lua`, not there.

## 7. Open, for Chris

- Are the weights of the rating right? They favor turning and braking.

## History

| When | What |
| --- | --- |
| 2026-12-31 | Sec. 5.2: raids flown again. The first result, that they get much harder, did not hold. |
| 2026-12-31 | Sec. 5.2: the larger nozzles have flown and fought. |
| 2026-12-31 | Sec. 5.1: the first flights of all ships, compared with the formulas. |
| 2026-12-30 | Chris chose all redesigns and the card of abilities, for r4. |
| 2026-12-30 | Sec. 5: which flights still hold the fault of the autopilot. |
| 2026-12-30 | First version (Chris). |
