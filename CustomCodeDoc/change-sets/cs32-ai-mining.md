---
name: cs32-ai-mining
description: Change set cs32 -- the AI copilot mines asteroids with one order. How the shot, the catching and the stops work, what an hour earns, and what was tested. Read it before you change Mining.lua, ShipAICmdMine.cpp or the prices of ore.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs32: the AI mines asteroids

| | |
| --- | --- |
| **Change set** | cs32 |
| **Work item** | B-156 |
| **Release** | r3 (Chris, 2026-12-29) |
| **Status** | `LIVE-VERIFIED` in test copies |
| **Touches** | New: `src/ShipAICmdMine.cpp`, `data/modules/AIBridge/Mining.lua`, `CustomCodeBuildScripts/tests/mining.sh`. Upstream's: `src/ShipAICmd.h`, `src/ShipAICmd.cpp`, `src/enum_table.cpp`, `src/Ship.h`, `src/Ship-AI.cpp`, `src/lua/LuaShip.cpp`. Ours: `data/modules/AIBridge/AIBridge.lua`, `copilot/src/server.ts` |
| **Related** | [cs03](cs03-ai-bridge.md), [the captain's page about mining](../../business-brain/work/mining.md), [programs that mine, in r4](../2026-12-29-ship-computer-and-sensors.md) sec. 5.5 |

## 1. Why

Chris, 2026-12-29: "Let us allow AI to aim the cannon at the ground and catch the pieces." The original game has mining for a player who flies by hand: a mining cannon breaks
pieces off the ground of an asteroid, they fly off at 100 to 200 m/s, and a cargo scoop catches what touches the ship. A language model is too slow for that, so the game does the flying.

## 2. The design

**Two flight commands that decide nothing**, so that a program of the ship computer can use them in r4:

| Command in Lua | What it does |
| --- | --- |
| `ship:AIShootGround(asteroid)` | Flies there, goes to 1,500 m above the ground with the bow down, fires the mining cannon once, and ends when the shot must have hit. New, in `src/ShipAICmdMine.cpp` |
| `ship:AICatch(piece)` | Flies into the piece. Ends when it is gone. This is the autopilot that the game uses for ramming (`AICmdKamikaze`); it was only closed to scripts for anything but ships |

**The decisions** are in `data/modules/AIBridge/Mining.lua`:

- After each shot it takes the nearest piece within 10 km. **Rubbish stays where it is,** because it costs money to get rid of it.
- A piece that is not caught after 60 seconds, or is 20 km away, is given up and counted as `missed`.
- **It ends by itself** when the hold is full, the tons asked for are on board, the fuel is at 25%, somebody shoots near the ship, a station is within 60 km (weapons are a crime within 50),
  or six shots in a row break nothing. After that, and after **Take controls**, the ship brakes and hovers. If it held its speed, it could fly into the ground.
- When the ship is hit, the standing order decides, as on every flight.
- **Time goes at 1x** below 6 km. Faster, one step is longer than the ship, and the pieces would fly through it.

**For the AI** it is `mine` in `pioneer_fly`, with `tons` if it should stop earlier. It returns at once. `mined` in the program has the goods, the shots and the missed pieces.
`pioneer_nearby` marks asteroids. A refusal says what is missing. The AI may not sell the ore without a question, because it did not buy it.

**Nothing in the rules or prices of the game has changed.**

**Since [cs52](cs52-real-rocks.md)** (r3.2) a shot gives several rocks of different weight, the catch is gentle, and a piece is given up after 120 seconds. What it earns is there too.

## 3. What it earns, before cs52

**Measured once:** a hold of 16 tons at Adrastea took 425 seconds of game time, 75 of them for the last 48 km of the way. That is **22 seconds for each shot**. No piece was missed, the hull
stayed at 100%, and 3.7% of the fuel was used. At a station near Jupiter the load was worth about **$600**: 13 t metal ore, 1 t alloys, 2 t rubbish. There was no precious metal in it, and that is where the money is.

**Calculated** from the chances in `data/modules/Mining.lua` and the usual prices, for good ground (metallicity 0.7):

| | |
| --- | --- |
| A ton that the ship keeps | $150 on average, $110 of it from precious metals |
| An average hold of 16 t | $2,400. But 4 holds in 10 have no precious metal, and are worth about $700 |
| An hour that is only mining | About 160 shots, $17,000, with a hold of 115 t or more. In poor ground a small part of that |
| Cannon and scoop | $6,600, about three average holds |

**A small ship is limited by its hold**, because it must fly to a station after 6 minutes of mining. **A big ship is not:** an AI that never tires could fill 100 t while the player does something else.
The flights to and from the station are not measured, so what a whole evening earns is not known. Nothing was changed for this. The rare precious metals are the place to change it, if it is too much.

## 4. Tests

In hidden test copies, 2026-12-29, with the Coronatrix of a new game at Mars, the 5 MW cannon and the scoop:

| Tried | Result |
| --- | --- |
| Fill a hold of 16 t at Adrastea | 16 shots, 16 pieces caught, none missed, hull 100%. It also caught 2 t of rubbish, which was a bug. Fixed, and the test `mining` checks it |
| Six catches in a ship without shields | The hull lost 0.00002%: some pieces touch the ship twice in one step, and the second touch counts as a bump. Too little to matter |
| `tons: 1` | Stopped after one ton, and the ship hovered |
| A game saved while the ship catches a piece, and loaded | The ship catches that piece and hovers. The order is gone, as with every program, and a new one works |
| No cannon, no scoop, hold full, 20% fuel, Ganymede, Earth, Phobos and Deimos with their stations, no permission to fly | Refused, each with its reason |
| Fuel falls below 25% on the way | Stopped |
| **Take controls** on the way to the asteroid | Stopped |
| The AI's `stop` during the mining | Stopped, and the ship hovered at 1.6 km |
| A pirate shoots near the ship, on the way to the asteroid | Stopped |
| **Take controls** in the middle of the mining, close to the ground. In the packed app, after the merge | Stopped, and the ship hovered |
| An enemy shoots near the ship in the middle of the mining, close to the ground. In the packed app, after the merge | Stopped, and the ship hovered |

The test `mining` in the test suite mines one ton.

**Not tested:** what the standing order does when the ship is hit in the middle of the mining, such as an escape from close to the ground; other ships, above all big and slow ones; the 17 MW cannon; an asteroid with strong gravity or high mountains; a real AI that mines from a player's words; a mining trip with
the flight there and back; several weapons on one ship.

## History

| When | What |
| --- | --- |
| 2026-12-29 | **Take controls** and an enemy, both close to the ground, are tested (sec. 4). |
| 2026-12-29 | First version. |
