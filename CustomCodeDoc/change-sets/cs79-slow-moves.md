---
name: cs79-slow-moves
description: Change set cs79 -- slow moves of the player's ship without the autopilot, for the AI copilot and later for the programs of the ship computer, with the distance from the hull to what is around it. Read it before you change SlowMoves.lua, or move the ship slowly from anywhere.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-31
---

# cs79: slow moves without the autopilot

| | |
| --- | --- |
| **Change set** | cs79 |
| **Work item** | B-346, [issue 334](https://github.com/mrchriswanderson/pioneer/issues/334). For r3.2 |
| **Status** | `IN PROGRESS` |
| **Touches** | `src/ShipAICmd.h`, `src/ShipAICmd.cpp`, `src/enum_table.cpp`, `src/Ship.h`, `src/Ship-AI.cpp`, `src/Player.h`, `src/lua/LuaShip.cpp` |
| **Our own files** | New: `src/ShipAICmdMove.cpp`, `data/libs/SlowMoves.lua`, `CustomCodeBuildScripts/tests/slow-moves.sh`. Changed: `AIBridge.lua`, `copilot/src/server.ts` |
| **Related** | B-347 (programs of the ship computer) and B-350 (a proximity sensor), both r4. [cs53](cs53-autopilot-arrival.md) corrects the autopilot itself |

## 1. Why

On 2026-12-31 a ship stuck to the inside of an orbital station. The autopilot pushed it against the wall, and the AI copilot could only start the autopilot again. Chris: "In this case, why would it not been possible for the AI to say got to X,Y,Z at speed 1m/s and then A,B,C?" And: "So the AI Agent can control, and also knows when near or hitting something."

## 2. The moves

`pioneer_move` of the copilot, and `SlowMoves.lua` for scripts:

| Action | What |
| --- | --- |
| **`look`** | Changes nothing. The ship's size, its place, the free metres from the hull in six directions and what comes then, what it touches, and the exit of the station |
| **`push`** | 0.5 to 5000 m forward, back, left, right, up or down, without turning |
| **`go`** | To 1 to 20 points one after the other, each with its own speed. Without turning |
| **`turn`** | 1 to 180 degrees left, right, up, down or rolling, or the nose to the exit |
| **`still`** | Stops, and stays there |

- **Speed:** 0.1 to 20 m/s, 5 if the order names none. The limit is in C++ (`SlowMove::MAX_SPEED`).
- **Each move ends by itself:** `going`, then `done` or `stopped` with the reason. An order that cannot be done is refused, and nothing changes.
- **Measured from the station.** Points are in metres from its middle, along its own axes. In a station that turns, points and ship turn with it. At a station on the ground the same. Elsewhere low above the ground there are no points, only `push`, `turn` and `still`.
- **Refused:** far from any station or ground, at more than 50 m/s against it (100 for `still`), with an empty tank, and where the thrusters are too weak to stay.

## 3. How

- **`AICmdMove`** is a command of the autopilot's kind, so it runs in each physics step, stands in saved games, and **Take controls** ends it. It uses only the real thrusters.
- **The way ahead** (`SlowMove::FreeWay`): 49 lines from the real surface of the hull, and the height of the ground. The open entrance of a station does not count as a wall. Measuring is apart from the moves, so that r4 can tie it to a sensor (B-350).
- **Braking:** the speed never goes above what the ship can still stop from, `v * v = 2 * a * s`, less 2 m. `a` is 40% of what the ship's **weakest** direction gives at its present weight, less gravity and the pull of a turning station, and at most 2 m/s per second. The way is measured again in each step.
- **Turning:** at most 10 degrees a second. Points on all six sides of the hull are followed 25 degrees ahead, and the turn ends before one of them hits something.
- **After a move** the ship holds still with the game's own speed control, relative to the station.
- **It also stops** at a touch once the ship was free for 2 s, at 3% less hull, when it does not get any farther for 8 s, and when it takes too long. Time stays at 1x.
- **`careless`** does not look ahead and goes at 2 m/s at most, for a ship that is stuck so tightly that every push is refused.

## 4. Limits

- The lines are about a seventh of the ship's width apart. A thin pole between two of them is not seen.
- Other ships count where they are now, not where they will be.
- In a turn the ground is not looked at.
- `CMD_MOVE` is a number in saved games. A game that is saved during a move does not open in an older version.
- The copilot does not remember the move after loading. The ship finishes it, or its present part.

## 5. Tests

| What | Result |
| --- | --- |
| Unit tests, `lua-names`, the copilot's tests, `verify-fork.sh` | Passed on 2026-12-31 |
| `slow-moves`, a hidden game | Not run yet |
| A ship that is stuck in a station | Not run yet |

## History

| When | What |
| --- | --- |
| 2026-12-31 | First version (Chris). |
