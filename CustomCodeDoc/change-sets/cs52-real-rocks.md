---
name: cs52-real-rocks
description: Change set cs52 -- mined rocks have the weight of their size, fly and crash like it, and must be caught gently. How the tons, the speed and the catch are calculated, what the radar and the AI see, and what an hour earns. Read it before you change mined rocks, loose cargo or the mining autopilot.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs52: rocks with real weight

| | |
| --- | --- |
| **Change set** | cs52 |
| **Work item** | B-217 |
| **Release** | r3.2 (Chris, 2026-12-30) |
| **Status** | `LIVE-VERIFIED` in hidden games, and a real AI mined with it (r3.2 test 2). The cleaning of sec. 5.1 not yet by a real AI |
| **Files of ours** | `src/MinedPiece.h`, `src/MinedPiece.cpp`, `src/ShipAICmdMine.cpp`, `src/GroundAhead.h`, `GetHeightAt` in `src/lua/LuaBody.cpp` and `data/meta/CoreObject/Body.meta.lua`, `data/libs/Rocks.lua`, `data/lang/module-mining/en.json`, `data/modules/AIBridge/Mining.lua`, `data/modules/AIBridge/AIBridge.lua`, `copilot/src/server.ts`, the stones in `data/models/misc/mined_rocks/`, the tests `real-rocks`, `ai-rocks` and `rubbish` |
| **Touches, upstream's** | `src/CargoBody.h`, `src/CargoBody.cpp`, `src/ModelBody.h`, `src/ModelBody.cpp`, `src/Projectile.cpp`, `src/Beam.cpp`, `src/Ship.h`, `src/Ship.cpp`, `src/Ship-AI.cpp`, `src/ShipAICmd.h`, `src/ShipAICmd.cpp`, `src/enum_table.cpp`, `src/lua/LuaCargoBody.cpp`, `src/lua/LuaShip.cpp`, `src/Sfx.h`, `src/Sfx.cpp`, `data/modules/Mining.lua`, `data/libs/Ship.lua`, `data/modules/FuelScoop.lua`, `data/pigui/modules/radar.lua`, `data/pigui/themes/default.lua`, `data/pigui/views/game.lua` |
| **Related** | [cs51](cs51-mined-rocks.md), the look; [cs32](cs32-ai-mining.md), the mining by the AI; [densities](../2026-12-29-sensor-parts.md) sec. 12.2 |

## 1. Why

Chris, 2026-12-30: "Let us adjust the weight for the rock to match the true size, and also we need to match the physics of the rock and the Velocity and inertia", and "so the pieces we have are not a
ton but 2+ tons each for their size". Until then each piece was 1 t in the hold, 2.5 m wide, and as heavy as an empty box when it flew.

## 2. The rocks

| | |
| --- | --- |
| **Rocks for each shot** | 1 to 3 with 5 MW, 3 to 6 with 17 MW |
| **Tons** | 7 of 10 have 2 to 5 t. 3 of 20 have 1 t. 3 of 20 are big: 6 to 12 t with 5 MW, 6 to 28 t with 17 MW |
| **Precious metals** | Always 1 t, so that one lucky shot is not worth ten times more |
| **Size** | From the tons and the density: metal ore 5.0, alloys 7.8, precious metals 2.8 (nearly all quartz), carbon ore 1.8, rubbish 2.7 t for a cubic meter. So 3 t of ore are 1.0 m wide, and 3 t of rubbish 1.3 m |
| **Speed** | A shot is the cannon's power for 1.5 seconds: 7.5 MJ with 5 MW. A tenth of it goes into the flight of the rocks, shared at random. So a rock of 1 t leaves with 20 to 45 m/s, and one of 10 t with 5 to 15 m/s. Never more than 60 |
| **Mass** | 1,000 kg for each ton, for the flight, the turning and every crash |

A shot at a rock of more than 1 t breaks it into 2 to 4 smaller ones, which fly apart with up to 12 m/s. No ton is lost. A rock of 1 t is destroyed.

**The tenth and the 1.5 seconds are chosen,** not measured, so that the rocks can be caught. All these numbers are at the top of `src/MinedPiece.cpp`.

## 3. The catch

- **The one number is `CATCH_SPEED` in `src/CargoBody.h`: 20 m/s.** What touches the ship more slowly goes into the hold, and the ship takes over its momentum. This is for all loose cargo.
- **Faster, it is a crash.** The rock hits the hull, bounces off and cannot be caught for 2 seconds. A line in the ship's log says how fast it was.
- **The damage** follows from the real mass. The game's own number for that, `KINETIC_ENERGY_MULT`, fits as it is. In a test a rock of 7 t at 80 m/s took 2.5% off the hull of the starter ship. A rock of 1 t at 20 m/s does almost nothing.
- **A rock with more tons than the room in the hold** bounces off. It has to be broken first.

**Boxes that ships drop** have the weight of their content now too: that was the same simple change. **Old saved games load,** and each loose piece in them keeps its 1 t. A rock of an old save is therefore small now.

## 4. What the player sees

- **In space** each rock has a label: "Metal ore, 1.2 m, 5 t".
- **On the radar** the mouse shows kind, size, tons and distance, and "(too heavy for the hold)" if it is. A bigger rock has a bigger dot. The color is the kind:

| Metal ore | Metal alloys | Precious metals | Carbon ore | Rubbish |
| --- | --- | --- | --- | --- |
| Rusty red | Silver white | Gold | Violet, because black does not show | Dim gray |

- **`Rocks.kindOf` in `data/libs/Rocks.lua` is the only place that decides whether the kind is known.** The radar, the labels, the mining and the AI ask it. For the mineral scanner of r4 (B-225) it can answer nil,
  and then a rock is an "Unknown rock", which the mining looks at.

## 5. The mining, and the AI

- **The ship keeps 120 m above the ground, below it and ahead of it** (B-359, [issue 354](https://github.com/mrchriswanderson/pioneer/issues/354), 2026-12-31). While it catches or breaks a piece, it looks along the way it wants to fly and the way it
  drifts, every 15 m (`src/GroundAhead.h`), and takes the highest ground. It climbs when it is too low, and slows down in front of a hill until it has climbed enough. A piece that is lower than 120 m and does not rise above that within a minute is left. Before, it only stopped sinking at 120 m: over the cliffs of
  Amalthea, more than 2 km high, it flew sideways into the ground and stayed there. **The game did no damage then,** because it takes "straight up" as the direction of every slope, and does no damage below 30 m/s. That is still so: [issue 369](https://github.com/mrchriswanderson/pioneer/issues/369).
- `ship:AICatch(piece)` flies gently into a piece, with about 10 m/s at the touch. New: `ship:AIBreak(rock)` stays 150 m away and shoots. Both decide nothing, so that programs of the ship computer can use them in r4. A script can end
  a catch at any time and distance with `ship:CancelAI()`.
- **The engines work while the ship turns** (`EndAISequentialThrusters`, as in fights). Before that a big ship turned so long that the next rock drifted away.
- **All good rocks of a shot are caught before the next shot.** Rocks that fit come first. One that is too heavy is broken.
- `mine` in `pioneer_fly` knows `keep` (kinds), `max_tons` (break what is heavier) and `clean` (sec. 5.1).
- `pioneer_radar` gives each loose piece a handle, its tons, size, speed and distance, and `catch` and `break` in `pioneer_fly` take that handle.

## 5.1 Rubbish: shoot it, and sometimes find something (B-254, Chris, 2026-12-30)

| What is shot | What happens |
| --- | --- |
| Rubbish up to 5 t (`DUST_TONS` in `src/CargoBody.h`), or any rock of 1 t | A puff of gray dust, and it is gone |
| Heavier rubbish | It breaks into 2 to 4 smaller ones, with the same tons together |
| Rubbish of less than 5 t, **1 in 100** | All of it is precious metals, with the weight that the rock had. In any ground |
| Rubbish of 5 t or more, **1 in 10** | It holds 1 to 2 t of what this ground gives. Precious metals: always 1 t |

- **Chosen once,** when the rock leaves the ground (`inside` in `data/modules/Mining.lua`, where all the chances are), and saved with the rock. Loading a game or shooting the parts gives no second try. The radar, the labels and the scripts
  see plain rubbish until it breaks. Then the ship's log and the AI are told.
- **The mining program cleans up:** first the good rocks of a shot, then the rubbish within 2 km, then the next shot. At most 45 seconds for one piece. When the hold is full, it cleans for at most 3 more minutes. `clean: false` in
  `pioneer_fly` skips it. `cleaned_t` in the status counts the tons.
- **It holds its fire** while a ship, a station, a box or a good rock is in the line, also behind the target, as far as the shot flies (`LineIsFree` in `src/ShipAICmdMine.cpp`). That holds for `break` too. A player who shoots by hand has to look.

## 6. What it earns

**No price has changed.** The value of a shot is calculated from the chances in `data/modules/Mining.lua` and the usual prices, for good ground (metallicity 0.7). The time of a shot, with the catching, is measured once for each cannon,
in game time: 3 shots for 16 t in 57 seconds with 5 MW, and 4 shots for 50 t in 163 seconds with 17 MW.

| | Before (cs32) | 5 MW | 17 MW |
| --- | --- | --- | --- |
| Good rocks for each shot | 0.7 | 1.4 | 3.2 |
| Tons for each shot | 0.7 | 5.3 | 15.6 |
| Worth of a shot | $105 | $390 | $1,050 |
| Time for a shot | 22 s | 19 s | 41 s |
| **An hour that is only mining,** with a hold that never fills | $17,000 | **About $75,000** | **About $90,000** |
| **A full hold of 16 t** | $2,400, in 6 minutes | **$1,200, in 1 minute** | |

So a small ship earns half as much for each load, because heavy ore fills the hold before there is gold in it, but it is full six times as fast. A big ship earns 4 to 5 times as much for each hour. An hour with the 5 MW cannon would be about 1,000 t, more
than nearly every hold, so the flights to the station decide. They are not measured. **If it is too much,** `RollTons` in `src/MinedPiece.cpp` is the place to change it.

**With cleaning (sec. 5.1),** 5 MW, one flight of 150 seconds each, in game time, with a hold that never fills:

| | Cleaning on | Cleaning off |
| --- | --- | --- |
| Shots, and the time for one | 8, 19 s | 10, 15 s |
| Mined | 32 t | 34 t |
| Cleaned | 16 t in 21 s, nothing left | 9 pieces left |
| **An hour that is only mining,** calculated | **About $80,000** | **About $94,000** |

The finds are in these numbers. They add about 6% to a shot in good ground, and up to 32% in poor ground, nearly all of it from the small rubbish. One flight each is a small sample, and 17 MW is not measured with cleaning.

**Keeping only the best goods pays far more** (`keep`). The table above is for a miner that catches everything. The AI copilot kept precious metals and alloys at Amalthea on 2026-12-30, in r3.2 test 2, which had no cleaning, at normal time:
225 shots in 12 minutes, one every 3.3 seconds, gave 19 t of precious metals and 13 t of alloys, worth about $33,000 at the station's last prices. That is about $160,000 an hour of only mining, and about $80,000 with the flights
to the station and back. A hold of 32 t of ore brought $1,556. The chances are as designed: 17 t of precious metals from the 196 shots that kept nothing else, where 14 t were expected.

Cleaning slows this down. **Calculated, not flown:** about $100,000 an hour when it takes the rubbish.

## 7. Tests

In hidden games, 2026-12-30:

| Tried | Result |
| --- | --- |
| A starter ship fills 16 t at Adrastea with 5 MW: the test `real-rocks` | 3 shots, 16 t, one rock broken, none missed, hull 100% |
| A Venturestar with 17 MW | 50 t in 163 seconds. Earlier runs hung at the third shot: the autopilot waited for a turn that never ended (B-233). Fixed |
| A rock of 7 t hits the ship at 80 m/s | 2.5% of the hull is gone, and the rock bounces off. Before a fix, a rock of 6 t hit again and again, took 5.8%, and was then caught |
| The packed app "r3.2 test 2" starts, and loads a copy of a saved game with 44 loose pieces | No warning on the start screen, and all pieces are there |
| A shot at a big rock | It breaks, and the parts have its tons together |
| The AI lists the rocks, breaks one and catches one: the test `ai-rocks` | Passes |
| The radar and the labels, seen in pictures | The colors, sizes and tons are there |
| Saved with rocks in space, and loaded: the test `mined-rocks` | All pieces, with their look and tons |
| Copies of two saved games of Chris, with 44 and 83 loose pieces, 17 of them rocks of cs51 | Load, and each piece keeps 1 t |
| All 18 tests, on this version with the published r3.1 in it | Pass |

| A real AI in the packed app, at Amalthea | It listed the rocks, caught 5 t in about 10 seconds with no damage, broke a rock of 10 t, and mined with `keep`. It thought that the 10 t became 20 t, but two of the four rocks came from an earlier shot |
| Ground full of rubbish with something in all of it: the test `rubbish` | 14 pieces turned to dust, 5 broke, 8 finds had the right tons, no good rock was hit, nothing was left within 2 km. A find survived saving and loading |
| The chances, drawn 200,000 times | 1.07% of small rubbish, 9.9% of big rubbish |
| The answers after a stop and a break, and the speed in the status (B-250): `ai-rocks` | Right |

Near the ground of Amalthea, 2026-12-31, the test `mining-height`:

| Tried | Result |
| --- | --- |
| r3.2 test copy 8, without the correction | In 2 of 2 runs the ship was at 0 m after one or two rocks, with its hull at 100% |
| With the first form of the correction, looking every 60 to 115 m at high speed | One run never came below 113 m, but 2 of 4 catches took more than 60 s, because the ship kept away from hills behind the rock. In another run the ship was at 0 m for a moment: it flew through a thin ridge |
| Looking every 15 m, and only as far as the rock | 8 of 8 rocks in 19 to 27 s each, never below 187 m |
| 594 calculated flights against ridges of 15 to 300 m, in the unit tests (`src/test/TestGroundAhead.cpp`) | The first form flew into ridges of up to 60 m. Now all pass |
| Two more hidden runs with that form | The first passed: 7 of 8 rocks, never below 108 m. In the second the ship was at 0 m on its seventh flight, at a wall more than 600 m high, with its hull at 100% |
| 400 calculated flights over landscapes of cliffs, with the thrusters of a starter ship | With that form 51 went into a wall. Each axis of the ship was cut to its thrust by itself, so a tilted ship that climbed hard also pushed itself sideways. Now the change keeps its direction, and a ship that is too fast sideways brakes first: none goes in |
| 3 hidden runs with that, 24 flights | Never below 100 m, hull 100%. The first 2 passed. In the third only 4 of 8 rocks were reached: 3 had come lower than 120 m (83, 92 and 119 m) and were rightly given up, at 1 the ship stayed 60 to 100 m above the rock, most likely because it looked 50 m to the side and found a slope there |
| 9 calculated flights to a rock right below the ship, 25 to 45 m from a wall | 2 took 42 s, now all take less than 30 s: only the way along the ground to the rock is looked at. The test now flies another rock for each one that came lower than 120 m, up to 6 |
| 3 more hidden runs in a row, 24 flights, with the station correction and the new warp times | All passed: 24 of 24 rocks reached in 20 to 30 s, none replaced, never below 119 m, hull 100%. In 3 places a slope beside the rock came nearer than 120 m, and the ship went on to the rock |
| A copy of a saved game with the ship inside the ground, and `mining`, `rubbish`, `loose-ore`, `real-rocks`, `ai-rocks` | The ship climbed out by itself and went on mining, never below 448 m in the 36 heights noted after that. The five tests passed. Hull 100% where they look at it |
| Copies of two saved games with the ship inside the ground | It climbs out by itself, and the AI is warned |

**Not seen yet:** the dust in a picture, and a shot that is held back for a ship or station in the line.

**Not tested:** the tooltip with the mouse; `keep` and `max_tons` in a whole mining trip; a rock too heavy for the hold with a real AI; an asteroid with strong gravity; a rock that hits a ship of somebody else; a saved game of this version in an older one.

## History

| When | What |
| --- | --- |
| 2026-12-31 | The ship keeps its height above the ground ahead of it (B-359). |
| 2026-12-30 | First version. |
