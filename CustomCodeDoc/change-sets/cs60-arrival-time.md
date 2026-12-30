---
name: cs60-arrival-time
description: Change set cs60 -- the time until the autopilot or the AI copilot arrives, in the line that names the destination. Read it before you change how that time is worked out or shown, or how the autopilot speeds up and brakes.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs60: when the ship arrives

| | |
| --- | --- |
| **Change set** | cs60 |
| **Work item** | B-256, [issue 176](https://github.com/mrchriswanderson/pioneer/issues/176), the second part. For r4 |
| **Status** | `IN PROGRESS` |
| **Needs** | [cs53](cs53-autopilot-arrival.md) and [cs57](cs57-destination.md) |
| **Touches** | `src/AutopilotArrival.h`, `src/ShipAICmd.h`, `src/ShipAICmd.cpp`, `src/lua/LuaShip.cpp`, `src/test/TestAutopilotArrival.cpp`, `data/pigui/modules/destination.lua` |
| **Files of ours** | `CustomCodeBuildScripts/tests/arrival-time.sh` |

## 1. What the player sees

The line at the destination ends with the time: "Autopilot to Deimos, 26.57 Mm, there in about 58m". In the last minute it says "there in less than a minute".

- **It is game time,** the time of the clock on the screen. At 100x it goes by 100 times as fast.
- **No time is better than a wrong one.** There is none on the way around a planet or moon, beside the station while the ship docks, while the AI mines, and when nobody flies.
- **For a station** it is the time until the ship is beside it. The docking comes on top.

## 2. How

- `AutopilotArrival::SecondsToArrive` works out the flight: speed up, coast when the fuel limits the speed, turn around, brake. The autopilot aims at 0.9 times the highest speed at which it could still stop, so it brakes with 0.81 of what the ship can do.
- `SecondsToStop` of cs53 is something else: the shortest possible time, for the time warp. It must stay on the safe side.
- `Ship:GetSecondsToArrival` gives the time to the scripts, or nil.

## 3. Tests

- `src/test/TestAutopilotArrival.cpp` compares the formula with flights in small steps.
- `CustomCodeBuildScripts/tests/arrival-time.sh` flies to a moon, a far station, into an orbit and to a port, and compares each time that was shown with the real arrival. It allows 10% or 60 seconds. **Not run yet** (2026-12-30).

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version (Chris). |
