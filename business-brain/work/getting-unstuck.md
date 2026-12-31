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

1. **`still` first,** right after the game runs again. If it is paused, start it with `pioneer_time` 1x. A stuck ship often drifts and spins, and in a few seconds it is somewhere else.
2. **`look`.** It shows the size of the ship, the free metres **from the hull** in six directions, what comes then, what the ship touches, where the exit is and how far the straight way to it is free, and `way_out`: points around the walls that lead out of the station.
3. **`go` with way `exit`.** The ship finds `way_out` once more and flies it, up to a point outside, before the entrance. That takes 2 to 3 minutes. If a wall has to be squeezed through, it does that at 2 m/s. If the move stops early, `look`, and order the same again: the way is new each time.
4. **No `way_out`, or it stops at the same place twice?** Then by hand: `push` a few metres to the side with the **most room**, `look` again, and then the next side. From one real case: back 4 m, then 208 m were free above; up 45 m, then the exit was free. `turn` with way `exit`, and `go` to its point.
5. **Then `pioneer_fly` again,** once the ship is outside.

**A side with no room is the wrong side,** also when it points to the exit. A push with `careless` in that direction can end in a closed room inside the station.

**After a hard hit the ship may fly away fast.** `pioneer_fly` `stop` only switches the autopilot off. `still` brakes, from up to 1000 m/s. The other moves need less than 50 m/s against the station.

**1 to 5 m/s is right between walls.** 20 m/s is the most.

## 3. Points

`point` in `look` is where the ship is, in metres from the middle of the station, along the station's own axes. `nose` and `top` say how the ship points in the same axes: 10 m ahead is `point` plus 10 times `nose`.
Beside a station that turns, the points turn with it, and so does the ship. So `pioneer_status` can show 4 m/s for a ship that holds still there: it measures against the middle of the station.

## 4. What the ship does by itself

- It brakes early enough to stop 2 m before something in the way, with its real thrusters and its real weight.
- A move ends when it is done, at a touch, when the hull loses 3%, and when the ship is stuck. The answer of `pioneer_wait` says which. Then the ship holds still.
- **It does not see everything.** A thin pole can be missed, and it does not know where another ship will be in ten seconds.
- **`careless` switches the looking off,** at 2 m/s at most. Only when every side is closed, and `way_out` finds nothing. Then go back the way the ship came in.

## Where this was read

`data/libs/SlowMoves.lua`, `src/ShipAICmdMove.cpp`.
