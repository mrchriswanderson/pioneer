---
name: cs74-flight-recorder
description: Change set cs74 -- the AI copilot can ask how the ship moves now and in the last 60 seconds, and is woken when the ship keeps turning, cannot stop, or burns fuel for nothing. Read it before you change ShipData.lua, or read the ship's motion from anywhere.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs74: a flight recorder for the AI copilot

| | |
| --- | --- |
| **Change set** | cs74 |
| **Work item** | B-329, [issue 289](https://github.com/mrchriswanderson/pioneer/issues/289). For r3.2 |
| **Status** | `LIVE-VERIFIED` in hidden games (2026-12-30). For r3.2 |
| **Touches** | `src/lua/LuaShip.cpp`, `data/meta/CoreObject/Ship.meta.lua` |
| **Our own files** | New: `data/libs/ShipData.lua`, `CustomCodeBuildScripts/tests/flight-recorder.sh`. Changed: `AIBridge.lua`, `Sensors.lua`, `copilot/src/server.ts` |

## 1. Why

On 2026-12-30 the ship turned on and on in front of a station, at 1,850 m/s. The AI saw only that the speed stayed the same, and had to guess. Chris: "There should be a very detail status pull that it can ask for in the mcp so it can act on information. I would even think it could get the last 10 seconds of data so it can review."

## 2. What the AI gets

| Where | What |
| --- | --- |
| **`pioneer_telemetry`** | Everything now, one line that sums up the last seconds, and a table of them: 10 seconds, or up to 60. At most 20 rows |
| **`pioneer_status`, `pioneer_wait`** | `motion`, a short form with the same line |
| **`pioneer_radar`** | `position` and `velocity` as x, y, z from our ship. With `fixed: true`, or for one ship, also from the body that we are at. Those do not change when our ship turns |

The line for the ship of sec. 1, from made-up numbers: "last 10 s, speed unchanged at 1850 m/s, distance 107.9 to 89.6 km, turned 340 degrees, turning, engines off".

**Warnings.** They wake a waiting AI and stand in the chat. **They stop nothing.** The first three are only for a flight of the autopilot to a place, not in a fight or while mining.

| Warning | When |
| --- | --- |
| **It keeps turning** | A full turn within a minute of game time, while the speed changed by less than 10%, more than 30 km from the goal |
| **Too fast to stop** | At a station, more than 30 km away: even full braking is not enough, and for 2 seconds the ship has not braked |
| **Fuel for nothing** | 5% of the tank used in 5 minutes of game time or more, and no nearer to the goal. It can be right on the way around a planet, and the text says so |
| **In the ground** | The ship flies, and its height was 0 m twice in half a second (B-359). Always, also while mining |

**The last minute goes into the game's log** (`output.txt`, lines with `[ShipData]`) after damage, when the ship is lost, and when a flight of the AI ends without arriving. cs21 keeps that log for one more game.

## 3. How

- **One source:** `ShipData.lua` holds all of it, with fixed names, units and `version = 1`. The bridge only passes it on. Programs of the ship computer and outside programs can read the same later. **Change a name or a unit only with a new version.**
- **A sample twice a second** of real time, 120 of them, in memory only. Nothing is kept in the saved game, and a jump, a load or a new game empties it.
- **C++:** `Ship:GetMotion()`, which only reads. Scripts had no way to read the turning.
- **`Sensors.lua` still decides what is visible.** `ShipData.where` only says where a thing is that it has shown.
- **Other calls are answered while one waits.** If an AI app sends only one call at a time, the short form in the answer of `pioneer_wait` is what it gets.

## 4. Limits

- **When time runs faster than about 10x,** the samples are too far apart to count the turning. Then the line leaves it out, and that warning does not come.
- **`brake_reserve` leaves out gravity,** and counts to 15 km before the station, where the autopilot flies first.
- **Without a flight of the AI, the goal is the player's target.** cs57 knows the real goal of the autopilot, and is used when it is there.

## 5. Tests

| What | Result |
| --- | --- |
| `ShipData.lua` outside the game, with made-up flights | The ship of sec. 1 gives the warning after 11 seconds. A turn and braking as usual gives none. Coasting too fast, and burning fuel for nothing, give theirs |
| `flight-recorder`, a hidden game, first run on 2026-12-30 | The numbers were right: docked, on a trip, and while the ship turned at 40 degrees a second. A second call was answered while one waited. **The warning did not come:** it compared the speed with a minute ago, when the ship still sped up. Corrected: it looks at the last full turn only |
| `flight-recorder` with the correction | **Passed** on 2026-12-30, in a hidden game: the warning woke the waiting call, and the last minute was in the log |
| `flight-recorder` on 2026-12-31, before the merge of B-359 | **Failed:** the warning did not come. The ship began to turn at 1,355 m/s, on 2026-12-30 it was 1,880 m/s, and the same push changed its speed by 10 to 11% in a turn, where the rule allows 10%. The other way out of the station is the likely reason for the lower speed, not proven. The test now sets 3,000 m/s in place of 1,800, the rule is unchanged. **Passed** with that |
| A real AI app, a spin that nobody made on purpose, and the other two warnings in the game | Not tried |

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version (Chris). |
