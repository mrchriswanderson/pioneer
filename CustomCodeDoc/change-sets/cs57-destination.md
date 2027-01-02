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
| **Work item** | B-256, [issue 176](https://github.com/mrchriswanderson/pioneer/issues/176). The time until arrival is [cs97](cs97-calm-map.md). The marker of the AI copilot for plans comes later |
| **Status** | `LIVE-VERIFIED` in hidden games (2026-12-30). For r3.2 |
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

`CustomCodeBuildScripts/tests/destination.sh` flies nine cases in a hidden game and looks at each on the flight screen, the system map and the system overview: no target, a target of the player, the autopilot to a moon, into an orbit, to a port and to a station, another target picked in flight, the AI copilot, and the flight stopped. **All 27 checks passed on 2026-12-30**, in a copy of the test with a larger window and longer looks, for pictures.

The first runs found two bugs, both repaired:

- **Two moons share one icon** on a map of the whole star system, and only one of the two lines was drawn. Now both are, one below the other.
- **The same line was drawn several times,** a little shifted. The highest and lowest point of an orbit have icons of their own, and these counted as the body too. The test now fails when one picture has a line twice.

**Not tested:** a target in a fight, a jump, mining, and the color after loading a game.

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version (Chris). |
