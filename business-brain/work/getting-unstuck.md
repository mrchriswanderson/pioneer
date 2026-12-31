---
name: getting-unstuck
description: Slow moves without the autopilot in Pioneer -- getting a stuck ship free, flying out of a station by hand, and staying in one place. Read it when the autopilot fails inside or beside a station.
metadata:
  status: draft -- the moves were tried in the running game, by a test script
  owner: Chris
  written: 2026-12-31
---

# Getting a stuck ship free

**What this is.** How a captain moves the ship a few metres at a time with `pioneer_move`. **What this is not:** a way to travel. For everything else the autopilot flies, with `pioneer_fly`.

## 1. When

- The ship touches a wall, or the autopilot pushes against one.
- The autopilot turns around or flies back and forth inside or right beside a station.
- The ship should wait in one place: `still`.

It works within 20 km of a station in orbit, or low above the ground. It needs fuel, and time at 1x.

## 2. How

1. **`look`.** It shows the size of the ship, the free metres **from the hull** in six directions, what comes then, what the ship touches, and where the exit is.
2. **Away from the wall:** `push` 5 to 10 m to the side with the most room. If the answer says that the ship does not get any farther, try another side.
3. **Still between walls, with less than about 10 m on every side?** Then the ship is inside a part of the station. Do not push back and forth. `push` 25 m with `careless`, `forward` or `back`, whichever points more to the exit. It squeezes through at 2 m/s and costs less than 1% of the hull. Then `look` again.
4. **`turn` with way `exit`.** If the nose or the tail would hit something, the turn stops before it. Push to where there is more room, and turn again.
5. **Out:** if the exit has a free way, `go` to its point. If not, go to a place beside the wall first, and then to the exit. `go` takes up to 20 points, each with its own speed.
6. **`look` after each move.** Then `pioneer_fly` again, once the ship is outside.

**1 to 5 m/s is right between walls.** 20 m/s is the most.

## 3. Points

`point` in `look` is where the ship is, in metres from the middle of the station, along the station's own axes. `nose` and `top` say how the ship points in the same axes: 10 m ahead is `point` plus 10 times `nose`.
Beside a station that turns, the points turn with it, and so does the ship.

## 4. What the ship does by itself

- It brakes early enough to stop 2 m before something in the way, with its real thrusters and its real weight.
- A move ends when it is done, at a touch, when the hull loses 3%, and when the ship is stuck. The answer of `pioneer_wait` says which. Then the ship holds still.
- **It does not see everything.** A thin pole can be missed, and it does not know where another ship will be in ten seconds.
- **`careless` switches the looking off,** at 2 m/s at most. Only for a ship that is caught between walls (sec. 2, step 3).

## Where this was read

`data/libs/SlowMoves.lua`, `src/ShipAICmdMove.cpp`.
