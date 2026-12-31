---
name: cs16-ship-turning
description: Change set cs16 -- ships turn by their real size and weight, and within what a crew can stand; the autopilot, the fights and the chance of winning know it. Read it before you change how a ship turns, or how the autopilot flies or fights.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-28
---

# cs16: ships turn like real ships

| | |
| --- | --- |
| **Change set** | cs16 |
| **Work item** | B-093, [issue 297](https://github.com/mrchriswanderson/pioneer/issues/297) |
| **Status** | `COMMITTED` |
| **Touches** | `src/DynamicBody.h`, `src/DynamicBody.cpp`, `src/Ship.cpp`, `src/Space.cpp`, `src/ShipAICmd.h`, `src/ShipAICmd.cpp`, `src/ship/Propulsion.h`, `src/ship/Propulsion.cpp`, `src/ship/PlayerShipController.cpp`, `src/lua/LuaShip.cpp`; new: `src/ship/ShipTurning.h`, `src/ship/ShipTurning.cpp`, `src/test/TestShipTurning.cpp`; ours: `data/modules/AIBridge/Scan.lua` |
| **Related** | [cs08](cs08-scan-and-pilots.md), the chance of winning |

## 1. Why (Chris, 2026-12-28)

"When the ship is flying, it seems like it turns very fast, like not possible physics." And: "More important the physics need to be part of the
fighter and fighting design."

It was so. A turn did follow a force and a weight, but the forces were far too strong, and every ship was a ball of half its size. A small ship
turned around in 1 to 2 seconds and reached 280 degrees a second. That is about 47 turns a minute.

## 2. How a ship turns now

**Its shape.** A ship is a box with the size of its model, equally heavy everywhere. So a long ship is hard to pitch and yaw, and easy to roll. A full
hold makes it slower. The thrusters that roll it sit at its sides and have a shorter lever.

**Its thrusters.** Since [cs23](cs23-thruster-placement.md) the nozzles in the model decide, and this is only for a model without any. 35% of `angular_thrust` in the ship files is used (`TURNING_THRUST` in `src/ship/ShipTurning.cpp`). **This is the number to change** when ships
should turn faster or slower. It was chosen so that a small loaded ship needs 6 to 8 seconds.

**Its crew.** The flight computer never asks for more than this:

| Limit | Value | From |
| --- | --- | --- |
| Turning | 6 turns a minute, 36 degrees a second | NASA, OCHMO brief: most people stand that without training, and above it most get sick |
| Starting and stopping a turn | 115 degrees/s in each second | NASA-STD-3001 Vol. 2 Rev. A, V2 6066 |
| Force at the seat, near the bow | 1 g | The same standard, V2 6064, sideways for a long time |

The seat is far from the middle in a long ship, so a long ship must turn more slowly. The limits bind the flight computer, not the physics: a collision can still
spin a ship faster.

Sources: [NASA-STD-3001 Vol. 2 Rev. A](https://standards.nasa.gov/sites/default/files/standards/NASA/B/0/Historical/nasa-std-3001_vol_2_rev_a.pdf) (an older edition),
[OCHMO acceleration brief](https://www.nasa.gov/sites/default/files/atoms/files/acceleration_technical_brief_ochmo.pdf).

## 3. What depends on turning

| What | Now |
| --- | --- |
| Flying by hand | The same code and the same limits |
| Autopilot, long flights | It turns around for braking as early as the ship needs. Before, it was always 1 second at normal speed |
| Docking and landing | Not changed. It waits until the ship points the right way |
| Missiles | **Not changed** here. Since [cs23](cs23-thruster-placement.md) they have a real shape, weight and fuel |
| The copilot's order to escape | Not changed. It flies to the nearest station with the autopilot |
| Collisions | A hit turns a ship by its real shape |
| Saved games | No new data. The shape comes from the model when a game loads |

**Left out:** a spinning long body wobbles in reality (its axes influence each other). That needs smaller time steps than the game has when time runs faster.

## 4. Fights

- **Aim** needed no change. The autopilot aims with the same code that turns the ship.
- **A ship that turns 1.3 times as fast** as its target flies past it, turns around first, and stays behind it (`UseTurning` in `src/ShipAICmd.cpp`). It passes at a safe distance.
  Beginners do not know this.
- **A slow ship that keeps its distance** was tried at 1.5, 2.5 and 3.5 km. It gained nothing, because the faster ship comes closer anyway. It is not in the code.
- **The chance of winning** counts half of the hits of a ship that turns 1.3 times as slowly as its target. The scan report has a new value, `turn_around_s`.
- Scripts can ask any ship: `ship:GetTurnTime()`.

## 5. Tests (2026-12-28, hidden test copies on a Mac; the test clock ran up to 60 times as fast)

**Seconds to turn around, 180 degrees.** Empty is without cargo and with 10% fuel. Full is with all cargo and fuel.

| Ship | Empty: weight, before, now | Full: weight, before, now |
| --- | --- | --- |
| `bowfin` | 22 t, 1.0, **5.3** | 44 t, 1.4, **5.6** |
| `xylophis` | 6 t, 0.9, **5.1** | 18 t, 1.7, **5.7** |
| `coronatrix` | 23 t, 1.1, **5.4** | 60 t, 1.9, **6.1** |
| `kanara_civ` | 10 t, 1.2, **5.4** | 22 t, 1.8, **6.2** |
| `varada` | 4 t, 1.1, **5.2** | 12 t, 2.1, **6.2** |
| `kanara` | 11 t, 1.3, **5.5** | 23 t, 1.8, **6.2** |
| `skipjack` | 99 t, 1.3, **6.0** | 281 t, 2.2, **6.3** |
| `lunarshuttle` | 18 t, 1.3, **5.5** | 47 t, 2.2, **6.7** |
| `pumpkinseed` | 14 t, 1.9, **6.0** | 27 t, 2.6, **7.1** |
| `wave` | 43 t, 2.2, **6.4** | 69 t, 2.8, **7.3** |
| `deneb` | 115 t, 1.6, **6.3** | 477 t, 3.2, **8.1** |
| `sinonatrix` | 44 t, 1.8, **6.2** | 117 t, 3.0, **8.4** |
| `bluenose` | 133 t, 1.4, **5.8** | 671 t, 3.2, **8.6** |
| `molamola` | 27 t, 1.4, **5.6** | 135 t, 3.2, **8.6** |
| `ac33` | 385 t, 1.9, **6.3** | 1411 t, 3.7, **9.3** |
| `venturestar` | 313 t, 1.7, **6.1** | 1879 t, 4.3, **10.3** |
| `molaramsayi` | 191 t, 1.7, **5.9** | 1063 t, 4.1, **11.1** |
| `storeria` | 291 t, 1.9, **7.3** | 1845 t, 4.8, **11.7** |
| `malabar` | 779 t, 2.0, **7.5** | 3127 t, 4.0, **12.1** |
| `natrix` | 129 t, 2.5, **7.7** | 433 t, 4.6, **13.8** |
| `nerodia` | 395 t, 2.3, **6.8** | 2498 t, 5.9, **13.9** |
| `vatakara` | 790 t, 2.0, **7.5** | 4791 t, 5.0, **15.1** |
| `lodos` | 787 t, 3.2, **8.6** | 5318 t, 8.3, **20.2** |
| `dsminer` | 493 t, 3.8, **10.4** | 5358 t, 12.7, **34.5** |

The police ships turn within 0.5 seconds of the same ship without police equipment.

**The autopilot** flew `coronatrix`, a loaded `malabar` and a loaded `lodos` to a station in orbit, to one on the ground, back to orbit, and to another planet. All docked with
100% hull. For the first two the old game flew the same routes: a trip took about as long, and the last 16 km up to a minute and a half longer. That was before `master` with the r3 work came in.

**Missiles:** 24 fired at dodging ships in each version, all hit.

**A game saved with the old turning,** with a flight and a fight in it, loaded, and the flight docked.

**Fights:** the same 30 fights between random ships ended 17 to 13 with the old and with the new turning, before the tactic. Then equal pilots without a winner, 6 pairs of
each for 200 seconds. The hits are a share of what the guns could do at best:

| Nimble against heavy | Nimble hits: without, with the tactic | Heavy hits: without, with |
| --- | --- | --- |
| `coronatrix`, `malabar` | 26%, 25% | 1.9%, 1.5% |
| `sinonatrix`, `natrix` | 15%, 12% | 8.6%, 4.6% |
| `kanara`, `vatakara` | 26%, 28% | 1.0%, 0.6% |
| `bowfin`, `ac33` | 20%, 19% | 6.6%, 3.5% |

Without the tactic some small ships crashed into the big one, also in the old game. In all runs with the tactic at its final values, none did.

**The chance of winning,** with the true guns, shields and pilots known:

| Fights | Error (log loss) without turning | With it | Right side called |
| --- | --- | --- | --- |
| 145, from which the number was chosen | 0.27 | 0.24 | 89% |
| 74 others | 0.33 | 0.28 | 91% |

**Not tested:** flying by hand with keys, mouse or joystick; a gunfight flown by a person; the practice fights, pirate types and masks, which were balanced on the old turning.

## History

| When | What |
| --- | --- |
| 2026-12-28 | First version, for Chris to judge. |
