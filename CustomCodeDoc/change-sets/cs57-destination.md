---
name: cs57-destination
description: Change set cs57 -- a marker at the place where the autopilot or the AI copilot flies, with name, distance and the color of who flies, and a target frame in the color of who chose it. Read it before you change how the destination or the navigation target is drawn.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs57: where the ship is going

| | |
| --- | --- |
| **Change set** | cs57 |
| **Work item** | B-256, [issue 176](https://github.com/mrchriswanderson/pioneer/issues/176). The time until arrival and the marker of the AI copilot for plans come later |
| **Status** | `AWAITING REVIEW` |
| **Touches** | `src/ShipAICmd.h`, `src/ShipAICmd.cpp`, `src/lua/LuaShip.cpp`, `data/pigui/modules/system-view-ui.lua`, `data/pigui/modules/flight-ui/indicators.lua` |
| **Files of ours** | `data/pigui/modules/destination.lua`, `data/pigui/modules/flight-ui/destination-line.lua`, `CustomCodeBuildScripts/tests/destination.sh`, and small additions to `data/modules/AIBridge/AIBridge.lua` |

## 1. Why (Chris, 2026-12-30)

"I'm not sure where the Copilot or Autopilot is heading." The yellow frame on the map was the navigation target. It had no name, looked the same when nobody was flying, and moved when the player picked another target in the middle of a flight.

## 2. What the player sees

| Place | While the autopilot or the AI copilot flies | When nobody flies |
| --- | --- | --- |
| **Flight screen** | A line below the circle, "Autopilot to Thebe, 13,450 km", and a frame at the place | The frame of the target |
| **System map and system overview** | A frame at the place, with the same line below it | "Your target: Thebe, 13,450 km" |

- **The colors are those of the time buttons** (cs56): yellow for the autopilot, light blue for the AI copilot, near white for the player.
- **The frame of the navigation target was orange,** almost the orange that means "the game itself" on the time buttons. Now it has the color of who flies there, or else of who chose it.
  Its two speed markers, its name beside the circle and its color on the radar are as before.
- **A target picked during a flight** gets a frame of its own, and the destination keeps its frame.
- **Without a target there is nothing.** In a fight and during a jump there is no destination either.

## 3. How

- `AICommand::GetDestination` gives the body, and `Ship:GetAIDestination` gives it to the scripts. A flight to a port keeps only a point above it, so the port is looked up from that point.
- For the AI copilot the program counts, not the autopilot, because mining is made of many short commands.
- `destination.lua` is the one place for who and where.
- **After loading a game** the color of an AI flight is yellow, because the program of the AI is not saved.

## 4. Tests

`CustomCodeBuildScripts/tests/destination.sh`. **Not run yet** (2026-12-30): the code compiles, and nothing was seen in a game.

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version (Chris). |
