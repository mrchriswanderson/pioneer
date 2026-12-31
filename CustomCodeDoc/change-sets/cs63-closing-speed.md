---
name: cs63-closing-speed
description: Change set cs63 -- how fast the ship gets closer to its destination or target, beside the distance. Read it before you change the line that cs57 draws there.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs63: how fast the ship gets closer

| | |
| --- | --- |
| **Change set** | cs63 |
| **Work item** | B-295, [issue 246](https://github.com/mrchriswanderson/pioneer/issues/246). For r3.2 |
| **Status** | `LIVE-VERIFIED` in hidden games (2026-12-30). For r3.2 |
| **Needs** | [cs57](cs57-destination.md) |
| **Touches** | Only files of cs57: `data/pigui/modules/destination.lua` and `CustomCodeBuildScripts/tests/destination.sh` |

## 1. What the player sees

"AI copilot to Thebe Gas Refinery, 410 m, 2 m/s" (Chris, 2026-12-30: "can we also get the speed to close the distance, so 2 m/s").

- **It is how fast the distance shrinks,** seen from the target, not the speed of the ship.
- **When the distance grows, a word says so:** "410 m, moving away at 2 m/s".
- **It is in every line of cs57:** the autopilot, the AI copilot and the player's own target, on the flight screen and both maps. A docked or landed ship shows no speed.

## 2. How

`Destination.closingSpeed` takes the part of the speed that points at the body, as the numbers beside the circle do (`makeTargetData` in `reticule.lua`).

## 3. Tests

`destination` measures how the distance really changes in each case and compares it with the line. Two new cases fly towards the target and away from it. **Passed** on 2026-12-30, in a hidden game on a local build that also had cs62: the speed fitted in every case with a line, on the flight screen and both maps. Not tried: a docked or landed ship, and the last meters before a station.

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version (Chris). |
