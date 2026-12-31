---
name: cs23-thruster-placement
description: Change set cs23 -- ships turn by the place and size of the thrusters in their models, missiles steer with a tilting engine and carry a small tank, and turning costs fuel. Read it before you change turning, missiles, thruster fuel, or the thrusters of a ship model.
metadata:
  status: current
  owner: Chris
  written: 2026-12-28
---

# cs23: turning from the real thrusters

| | |
| --- | --- |
| **Change set** | cs23 |
| **Work item** | B-111, [issue 297](https://github.com/mrchriswanderson/pioneer/issues/297) |
| **Status** | `COMMITTED` |
| **Touches** | `src/ship/ShipTurning.h`, `src/ship/ShipTurning.cpp`, `src/ship/Propulsion.h`, `src/ship/Propulsion.cpp`, `src/Ship.cpp`, `src/Missile.h`, `src/Missile.cpp`, `src/ShipAICmd.cpp`, `src/ShipType.h`, `src/ShipType.cpp`, `src/test/TestShipTurning.cpp`, `data/ships/missile_guided.json`, `data/ships/missile_naval.json`, `data/ships/missile_smart.json`, `data/ships/missile_unguided.json`; `wiki/` |
| **Builds on** | [cs16](cs16-ship-turning.md): size, weight, and the limits of the crew stay |

## 1. Why (Chris, 2026-12-28)

"In space, should there not be engine placement as important part of the turning?" And: "Also we need to work out fuel for thrusters, and turn if
they need to use the fuel to thrust."

cs16 used the real size and weight, but one force chosen by feel, wherever the thrusters sit. A missile was a ball with a fixed force. Turning cost no fuel.

## 2. Ships

Every model marks its nozzles with a place, a direction and a size. Until now they only drew the flames. `GetNozzles` reads them:

- **Force:** the main engines have a known thrust (`forward_thrust`). Every nozzle pushes as hard for its area as they do. No number is chosen by feel.
- **Balance** (`UseNozzles`): the nozzles that push to one side and those that push to the other must push equally hard, or the ship would slide away. So a nozzle without
  a partner does not count. Those with the longest lever fire first. Such a pair turns the ship the same around any point, so it does not matter
  where exactly the middle of the weight is.
- **All nozzles help,** also those that the model marks as `linear`, and the engines at stern and bow: push on one side, brake on the other. Without them, `dsminer` could not turn at all.
- **Both ways:** a turn has to be stopped again, so the weaker way counts.
- **Better thrusters** (improved, optimised, naval) turn the ship faster in the same measure.
- A model without nozzles turns as in cs16.

`TURNING_THRUST` of cs16 is now only for such a model.

## 3. Fuel

| What | Exhaust | From |
| --- | --- | --- |
| Main engines | 7,900 to 18,900 km/s | `effective_exhaust_velocity` in the ship file, not changed |
| Side thrusters | 10 km/s | `SIDE_EXHAUST_VELOCITY`: a very good hydrogen rocket. **The number to change** when turning should cost more or less |

Moving sideways or up and down still uses the main engines' figure. **Left out on purpose:** with 10 km/s, a loaded ship could not hover long enough to land.

## 4. Missiles

They have no crew, so no limit but their engine.

- **Shape and weight** are real: 1 t, plus 0.4 t of fuel that burns away. Before, the game filled in 5 t, which counted for nothing and lasted 8 to 16 days.
- **The engine tilts** by up to 8 degrees (`engine_gimbal`), at the place that the model marks. It steers only while it burns, so `AICmdKamikaze` now sets the thrust first.
- **Small thrusters** (`angular_thrust`, 2,000 N m) do the rest. The model marks none, so this is an assumption: 1,000 N at the nose and as much at the tail.
- **No brake:** the reverse thrust is gone, because the model has no nozzle at the nose. To slow down, a missile turns around.
- **Burn time** at full thrust: 120 s guided, 80 s smart, 60 s naval and unguided. The exhaust is 60 km/s, chosen for that.
- **Out of fuel,** it coasts, and destroys itself when it flies away from its target.

## 5. Ships that may need a redesign (B-111)

Nothing is changed in the models. **Chris decides** which ships get new thrusters. Seconds are for a full ship, 180 degrees, calculated.

| Ship | Pitch, yaw | Why |
| --- | --- | --- |
| `ac33` | 52, 39 | Small side nozzles next to huge main engines. On top only 4 small ones, against 75 that lift, many of them near the middle |
| `dsminer` | 42, 52 | Tiny nozzles for 5,358 t. The ones that push sideways sit only at the nose |
| `bluenose` | 31, 13 | Small side nozzles next to big main engines |
| `venturestar` | 30, 23 | The same layout as `ac33` |
| `lodos`, `vatakara`, `malabar` | 15 to 19, 9 to 12 | Slow in pitch, but fair for a heavy freighter |
| `molamola` | 13, 7 | Slow in pitch |
| `pumpkinseed`, `bowfin` | 11 to 13, 6 | **Fighters** that are slow in pitch: tiny nozzles |
| `wave` | 6, 8 | All nozzles that push sideways sit behind the middle, so it yaws only with its main engines |

## 6. Tests (2026-12-28, hidden test copies on a Mac, sped up)

**Seconds to turn around, 180 degrees, sideways.** cs16 first, then **cs23**.

| Ship | Empty | Full |
| --- | --- | --- |
| `dsminer` | 10.4, **12.2** | 34.5, **40.7** |
| `xylophis` | 5.1, **5.1** | 5.7, **5.1** |
| `varada` | 5.2, **5.2** | 6.2, **5.2** |
| `kanara_civ` | 5.4, **5.2** | 6.2, **5.2** |
| `kanara` | 5.5, **5.2** | 6.2, **5.2** |
| `pumpkinseed` | 6.0, **5.4** | 7.1, **5.4** |
| `coronatrix` | 5.4, **5.4** | 6.1, **5.5** |
| `lunarshuttle` | 5.5, **5.5** | 6.7, **5.6** |
| `molaramsayi` | 5.9, **5.6** | 11.1, **5.7** |
| `sinonatrix` | 6.2, **5.6** | 8.4, **5.8** |
| `skipjack` | 6.0, **6.0** | 6.3, **6.0** |
| `wave` | 6.4, **5.7** | 7.3, **6.0** |
| `bowfin` | 5.3, **5.6** | 5.6, **6.3** |
| `molamola` | 5.6, **5.2** | 8.6, **6.6** |
| `natrix` | 7.7, **6.0** | 13.8, **7.2** |
| `deneb` | 6.3, **6.3** | 8.1, **7.6** |
| `nerodia` | 6.8, **6.7** | 13.9, **8.5** |
| `storeria` | 7.3, **7.3** | 11.7, **8.7** |
| `malabar` | 7.5, **7.6** | 12.1, **9.3** |
| `vatakara` | 7.5, **7.6** | 15.1, **11.2** |
| `lodos` | 8.6, **8.0** | 20.2, **12.3** |
| `bluenose` | 5.8, **6.7** | 8.6, **13.8** |
| `venturestar` | 6.1, **9.2** | 10.3, **23.0** |
| `ac33` | 6.3, **20.6** | 9.3, **39.1** |

The table shows what the ship did in the game. For `dsminer` that is faster than the calculation in sec. 5, probably because the flight computer mixed pitch and yaw.

| Test | Result |
| --- | --- |
| 24 missiles at dodging ships | All hit, after 15.2 s on average (cs16: 10.3 s) |
| Autopilot, loaded `coronatrix` and `malabar`: station in orbit, on the ground, back in orbit, another planet | All docked, hull 100% |
| Fuel left, `coronatrix`, cs16 and then cs23 | Orbit 99.3%, **95.9%**. Ground 98.9%, **96.2%**. Another planet 27.8%, **26.9%** |
| A saved game from before | Loads, and docks with hull 100% |
| 30 fights, the same ships | 15 won, 14 lost, 1 open (cs16: 17, 12, 1). No clear change |

**Not tested:** flying by hand with keys, mouse or joystick; a gunfight flown by a person; ship models of mods.

## History

| When | What |
| --- | --- |
| 2026-12-28 | First version. Chris accepted the times for this version of the ships; a new design of some ships may follow. |
