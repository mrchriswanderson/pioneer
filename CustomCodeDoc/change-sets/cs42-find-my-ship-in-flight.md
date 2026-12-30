---
name: cs42-find-my-ship-in-flight
description: Change set cs42 -- the button on the bar at the top of the screen that opens the system map with the player's ship in the middle. Read it before you change that bar.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs42: find my ship, while flying

| | |
| --- | --- |
| **Change set** | cs42 |
| **Work item** | B-171 |
| **Status** | `LIVE-VERIFIED` in hidden games (2026-12-29), for r3.1. Chris has not judged the look yet |
| **Touches** | `data/pigui/modules/fx-window.lua`. Ours: `data/pigui/modules/find-my-ship.lua`, from [cs38](cs38-find-my-ship.md) |

## 1. What it does

Chris wanted the button of cs38 also on the bar that one sees while flying (2026-12-29). It is the last one on the bar at the top, with the same picture as on the maps.

- **One click** opens the system map with the ship in the middle and the rings around it, also when the map showed the flat atlas or another star before.
- **On the maps** the bar shows it too, so the other buttons do not move. There it also goes from the galaxy map or the atlas to the system map. The maps' own button stays on the map that is open.
- **During a jump** it is gray and does nothing, because the ship is in no system.
- **F2** opens the system map the next time, as after a click on the system map's own button.
- **The key H** still works on the maps only, so the text of this button does not name it.

Where it is on the bar and what it does on the maps are Claude's choices.

## 2. How

`FindMyShip.openMap` changes the view and then finds the ship as cs38 does. The event about the new view comes after that, so it no longer takes the rings away when the new view is the system map.

## 3. Tests

- `CustomCodeBuildScripts/tests/find-my-ship.sh` answers for the player that the button was clicked: docked, and in flight after the atlas of another star. The system map opens, the ship is in the
  middle, and the rings are there.
- Seen in pictures from a hidden game of 1280 x 720: the bar when docked and in flight, and the map after the click. Nothing was cut off.
- **Not tried:** a real mouse click, and the gray button during a jump.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version (Chris). |
