---
name: cs38-find-my-ship
description: Change set cs38 -- the button and the key H that center the maps on the player's ship. Read it before you change the buttons, the view or the atlas of the system map.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs38: find my ship on the maps

| | |
| --- | --- |
| **Change set** | cs38 |
| **Work item** | B-171 |
| **Status** | `COMMITTED`, for r3.1. Measured in a hidden game (2026-12-29). Nobody has looked at the button, the rings or the key yet |
| **Touches** | `src/SystemView.cpp`, `src/SystemView.h`, `src/lua/LuaSystemView.cpp`, `data/pigui/modules/system-view-ui.lua`, `data/pigui/views/map-sector-view.lua`, `data/lang/input-core/en.json`. Ours: `data/pigui/modules/find-my-ship.lua` |

## 1. Why

Chris lost sight of the ship on the map (2026-12-29). The map could center on it only with a right click on the ship, so one had to find it first. The galaxy map had
such a button for the current system, but it moved the map only while the map followed the selection.

## 2. What it does

The button is next to the one that changes the system, with the same picture as on the galaxy map. The key is **H**. It can be changed under the controls of the map, and works on the maps only.

| | |
| --- | --- |
| **The map shows another star** | It goes back to the system where the ship is |
| **The system map** | It selects the ship, centers on it, and zooms so that the planet, moon or star nearby is in view too. Near two stars, that is the nearer one |
| **The flat atlas** | The atlas has no ships. It selects and centers the station where the ship is docked, otherwise the planet, moon or star nearby. A port on the ground is shown on its planet |
| **The galaxy map** | It selects and centers the system where the ship is. The button took the place of **Center on Current System**. No rings here: the map already marks the current system |
| **Rings** | They close in on the ship, or on that body, for four seconds. The time of the player counts, so also when the game is paused |
| **The clock of the map** | It goes back to now, or the ship would be shown where it will be later |
| **During a jump** | The ship is in no system. The button on the system map is gray and does nothing |

The direction from which the player looks stays the same. All of these details are Claude's choices.

## 3. How

- `SystemView::FindPlayerShip` only notes the wish. `SystemView::Update` carries it out after it has set the system, because a change of system resets the view and the selection.
- `FindBodyNearPlayer` takes the frame of the ship. It goes up from a station to what the station orbits, and down from the empty point between two stars to the nearer star.
- `ZoomToDistance` looks from five times the distance to the center of that body. Half the height of the screen is then 2.3 times that distance, so the whole body fits.
- `CenterAtlasOn` sets the zoom at once, because a gliding zoom pulls the atlas towards the mouse.
- `en.json` cannot hold a marker. Other languages show the English text.

## 4. Tests

- All ten tests passed on a Mac (2026-12-29).
- `CustomCodeBuildScripts/tests/find-my-ship.sh` runs a hidden game. The ship, or its body in the atlas, was exactly in the middle of the screen when docked on the ground, in orbit, in the atlas and
  after the map showed another star. The galaxy map selected the current system again.
- **Not covered by that test:** a click on the button, the key, how the rings look, a ship docked at a station in orbit, two stars, and a jump.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version (Chris). |
