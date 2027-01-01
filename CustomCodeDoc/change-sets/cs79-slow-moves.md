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
| **Work item** | B-346, [issue 334](https://github.com/mrchriswanderson/pioneer/issues/334), and B-353, [issue 342](https://github.com/mrchriswanderson/pioneer/issues/342). For r3.2 |
| **Status** | `LIVE-VERIFIED` |
| **Touches** | `src/ShipAICmd.h`, `src/ShipAICmd.cpp`, `src/enum_table.cpp`, `src/Ship.h`, `src/Ship-AI.cpp`, `src/Player.h`, `src/Player.cpp`, `src/Space.cpp`, `src/lua/LuaShip.cpp`, `src/collider/Geom.h`, `src/collider/Geom.cpp` |
| **Our own files** | New: `src/ShipAICmdMove.cpp`, `data/libs/SlowMoves.lua`, `CustomCodeBuildScripts/tests/slow-moves.sh`. Changed: `AIBridge.lua`, `copilot/src/server.ts` |
| **Related** | B-347 (programs of the ship computer) and B-350 (a proximity sensor), both r4. [cs53](cs53-autopilot-arrival.md) corrects the autopilot itself |

## 1. Why

On 2026-12-31 a ship stuck to the inside of an orbital station. The autopilot pushed it against the wall, and the AI copilot could only start the autopilot again. Chris: "In this case, why would it not been possible for the AI to say got to X,Y,Z at speed 1m/s and then A,B,C?" And: "So the AI Agent can control, and also knows when near or hitting something."

## 2. The moves

`pioneer_move` of the copilot, and `SlowMoves.lua` for scripts:

| Action | What |
| --- | --- |
| **`look`** | Changes nothing. The ship's size, its place, the free metres from the hull in six directions and what comes then, what it touches, the exit of the station, and a way out around its walls |
| **`push`** | 0.5 to 5000 m forward, back, left, right, up or down, without turning |
| **`go`** | To 1 to 20 points one after the other, each with its own speed. Without turning. With way `exit`: along the way out that the ship finds by itself |
| **`turn`** | 1 to 180 degrees left, right, up, down or rolling, or the nose to the exit |
| **`still`** | Stops, and stays there |

- **Speed:** 0.1 to 20 m/s, 5 if the order names none. The limit is in C++ (`SlowMove::MAX_SPEED`).
- **Each move ends by itself:** `going`, then `done` or `stopped` with the reason. An order that cannot be done is refused, and nothing changes.
- **Measured from the station.** Points are in metres from its middle, along its own axes. In a station that turns, points and ship turn with it. At a station on the ground the same. Elsewhere low above the ground there are no points, only `push`, `turn` and `still`.
- **Refused:** far from any station or ground, at more than 50 m/s against it (1000 for `still`), in a dock, with an empty tank, and where the thrusters are too weak to stay.

## 3. How

- **`AICmdMove`** is a command of the autopilot's kind, so it runs in each physics step, stands in saved games, and **Take controls** ends it. It uses only the real thrusters.
- **The way ahead** (`SlowMove::FreeWay`): 49 lines from the real surface of the hull, and the height of the ground. The open entrance of a station does not count as a wall. Measuring is apart from the moves, so that r4 can tie it to a sensor (B-350).
- **Braking:** the speed never goes above what the ship can still stop from, `v * v = 2 * a * s`, less 2 m. `a` is 40% of what the ship's **weakest** direction gives at its present weight, less gravity and the pull of a turning station, and at most 2 m/s per second. The way is measured again in each step.
- **Turning:** at most 10 degrees a second. Points on all six sides of the hull are followed 25 degrees ahead, and the turn ends before one of them hits something. Since r4 the whole hull is also tested against the station in each degree, as in a real collision, because an edge of a wall could come in between two points (B-413, [issue 459](https://github.com/mrchriswanderson/pioneer/issues/459)). A ship that has just left its pad still touches it, so the pad does not count then, and it must not hide a wall: a real collision stops looking after 8 contacts, this test after 64. A ship that touches a wall already is caught, and has to turn anyway: then only the points count.
- **After a move** the ship holds still with the game's own speed control, relative to the station.
- **It also stops** at a touch once the ship was free for 2 s, at 3% less hull, when it does not get any farther for 8 s, and when it takes too long. Time stays at 1x.
- **`careless`** does not look ahead and goes at 2 m/s at most, for a ship that is stuck so tightly that every push is refused. One point of `go` can have it alone.

### 3.1 The way out

`SlowMove::FindWayOut` searches through a grid along the ship's axes, with cells of 8 m or half the ship, for the shortest way of the whole hull to a place from which a straight line leads to a point before the entrance. The ship keeps its attitude on the way.

- A step close beside a wall counts as 20 m more, and one through a wall as 100 m more. So it goes through a wall only when all else is much longer, or when the ship is already in one. That part is flown with `careless`, at 2 m/s.
- It gives up after 6,000 cells. Measured with a ship of 18 m in Clarke's Station: 16 to 87 ms.
- **Why it exists:** a side with more room is not always the way out. A real AI pushed the ship forward through the wall, as an earlier handbook page said, and ended in a closed room inside the station.

## 4. The wall of a station that turns (B-353)

| | |
| --- | --- |
| **What the original does** | `hitCallback` in `src/Space.cpp`, the branch in which one body cannot move: it uses only the speed of the ship, for the push, the damage and the friction. Compared at upstream `5aa96504b`. Their report pioneerspacesim/pioneer#6172 looks like it |
| **Why we changed it** | The wall moves at 4 m/s and more, 100 m from the axis. A ship that turned along and only touched it was kicked again and again: 3% of the hull in 22 s for holding still |
| **What ours does** | For a ship that moves along on purpose (`MovesAlongWith`: a slow move, or the game's own control when it follows the turning of the station) only the speed between the two counts |
| **Not for the autopilot** | It stands still in space. With the wall's speed in every touch the wall hit it for real, and it lost 14% instead of 3% and did not come free. So for all other ships nothing changes |

Two smaller changes for slow moves only: a ship that pushes itself away at less than 0.3 m/s is no longer set to 0 at each touch, or it sticks to the wall for good. And the thrusters work at once after a launch (`AITimeStep` in `src/Ship-AI.cpp`), or the ship sinks into the pad.

**The autopilot still does not know how to get out of a structure that turns.** The AI copilot gets a warning when it orders a flight with a ship that is caught. A correction is a work item of its own: B-354, [issue 345](https://github.com/mrchriswanderson/pioneer/issues/345).

## 5. Limits

- The lines are about a seventh of the ship's width apart. A thin pole between two of them is not seen.
- Other ships count where they are now, not where they will be.
- In a turn the ground is not looked at.
- `CMD_MOVE` is a number in saved games. A game that is saved during a move does not open in an older version.
- The copilot does not remember the move after loading. The ship finishes it, or its present part.

## 6. Tests

| What | Result |
| --- | --- |
| Unit tests, `lua-names`, the copilot's tests, `verify-fork.sh` | Passed on 2026-12-31 |
| `slow-moves`, a hidden game | Passed on 2026-12-31: a ship of 81 t in and out of a station, above a port, and saved in the middle of a move |
| A saved game with a ship that is stuck in Clarke's Station: `go` with way `exit`, in a hidden game | 2 km from the station's middle after about 2 minutes, with one order. 0.2% of the hull lost |
| The same ship, after the autopilot pushed it deeper in: dock, stop after 6 s, dock again, stop | Outside after about 3 minutes, with one order and through one wall. 0.3% lost |
| A fresh AI with only the copilot's tools, the same saved game | Outside after 2.5 minutes: `still`, `look`, `go` with way `exit`. An earlier version without the way out, and with a wrong handbook page, did not get out in 9 minutes |
| A player's own AI in the running game, by hand | Free: back 4 m, up 45 m, turn to the exit, go |
| `still` at 378 m/s, 2 km from the station, in a hidden game | Stands after 32 s, 11 km out. No damage |
| The autopilot alone, dock, stop, dock again | As before the change: 3% lost, free after about 20 s |

## History

| When | What |
| --- | --- |
| 2026-12-31 | First version (Chris). |
