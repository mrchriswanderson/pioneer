---
name: cs97-calm-map
description: Change set cs97 -- the system map says when its clock is not on "now" and stays calm while engines run, shows the path of the clicked ship only, and says in how much time the autopilot arrives. Read it before you change SystemView.cpp, the ship display mode, the line at the destination, or GetSecondsLeft of an AI command.
metadata:
  status: draft -- the path of the clicked ship, and that the time until arrival comes, are decided by Chris; the rest is a proposal
  owner: Chris
  written: 2027-01-01
---

# cs97: a calm system map, and the time until arrival

| | |
| --- | --- |
| **Change set** | cs97 |
| **Work item** | B-407, [issue 439](https://github.com/mrchriswanderson/pioneer/issues/439). B-392, [issue 411](https://github.com/mrchriswanderson/pioneer/issues/411). B-256, [issue 176](https://github.com/mrchriswanderson/pioneer/issues/176). B-437, [issue 496](https://github.com/mrchriswanderson/pioneer/issues/496). For r4 |
| **Status** | `COMMITTED` |
| **Needs** | [cs38](cs38-find-my-ship.md), [cs53](cs53-autopilot-arrival.md), [cs54](cs54-gone-cloud.md), [cs57](cs57-destination.md), [cs74](cs74-flight-recorder.md), [cs96](cs96-data-panel.md) |
| **Touches** | `src/SystemView.cpp`, `src/SystemView.h`, `src/lua/LuaSystemView.cpp`, `src/lua/LuaShip.cpp`, `src/Ship.cpp`, `src/Ship.h`, `src/ShipAICmd.cpp`, `src/ShipAICmd.h`, `data/pigui/modules/system-view-ui.lua` |
| **Files of ours** | `src/AutopilotArrival.h`, `data/libs/ShipData.lua`, `data/pigui/modules/destination.lua`, `CustomCodeBuildScripts/tests/calm-map.sh`, `CustomCodeBuildScripts/tests/arrival-time.sh` |

## 1. The map's clock (B-407)

One click on a time button of the map stops its clock. Then the map shows the past, and nothing said so. It worked out where the ship was from its orbit of now, and each push of the engines gives another orbit and another past. With the ship in the middle, everything else jumped.

- **While the clock is not on "now", the map says so** at the top: "This map shows the past, 12 min ago", with the button "Back to now".
- **A ship whose engines run is drawn where it is now,** beside the same planet, at any time of the map's clock. For our ship a second line says so. Its path stays.
- The autopilot counts as running engines all the time. By hand the engines push in short bursts, so the player's count for 5 more seconds.
- **With the engines off** the past and the future are as before, so planning a maneuver works as before.

## 2. The path of a ship (B-392)

"Ship Display Mode" has a third choice, "Ships, Path of the Clicked One": only the ship that is selected has its path, in orange. "Ships with Orbits" stays (Chris). The new one is the choice from the start, also for a player who had another one: the setting has a new name, `ShipDisplayChoice`, and keeps the number of the choice plus 1, so that 0 means "never chosen".

## 3. The time until arrival (B-256)

The line at the destination ends with the time: "Autopilot to Deimos, 13,450 km, 5 km/s, there in 32 min". It is game time.

- **The autopilot works it out** from the numbers it flies with: `AutopilotArrival::SecondsToArrive` knows how it speeds up, turns, brakes, and stops speeding up to save fuel.
- **No number when nobody can say it well:** in the first moments, on the way around a planet, at the docking, in a fight, while mining, and to a ship whose engines run. For a station it is the time until the docking begins, 15 km away.
- **`ShipData.timeLeft` is the one source,** for the screen and for the AI copilot: `time_left` in its status and in `pioneer_telemetry`, in seconds. Before, the AI got a rough number, distance by speed.

## 4. What is selected gives its group the icon (B-437)

Things closer than 18 pixels share one icon on the map, and the first one gave the icon, the name and the menu. Planets come first, so a selected ship or cloud in front of a planet had none of them. The test `gone-cloud` puts its cloud at a random place, and failed now and then. Now the selected one comes first. Not in the system overview.

## 5. What an upstream merge could break

- `CalculateShipPositionAtTime` and `GroupProjectables` in `SystemView.cpp`.
- `calc_ivel` in `Propulsion.cpp`: the autopilot flies at 0.9 of the speed from which it could stop. `BRAKE_PART` in `AutopilotArrival.h` follows from it.

## 6. Tests

`calm-map` and `arrival-time`, in hidden games, and the time formula in `src/test/TestAutopilotArrival.cpp`.

## History

| When | What |
| --- | --- |
| 2027-01-01 | First version. |
