---
name: cs62-show-in-system-map
description: Change set cs62 -- the entry "Show in System Map" in the right-click menu of the system overview. Read it before you change that menu, or how the system map zooms to a body.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs62: from the system overview to the system map

| | |
| --- | --- |
| **Change set** | cs62 |
| **Work item** | B-285, [issue 220](https://github.com/mrchriswanderson/pioneer/issues/220). For r3.2 |
| **Status** | `AWAITING REVIEW` |
| **Touches** | `data/pigui/modules/system-view-ui.lua`, `src/lua/LuaSystemView.cpp`, `data/lang/ui-core/en.json` |
| **Files of ours** | `CustomCodeBuildScripts/tests/show-in-system-map.sh` |

## 1. What the player sees

A right click on a star, planet, moon or station in the system overview shows a second entry, "Show in System Map". It opens the system map with that body selected and in the middle.

- **The map zooms in** until what the body orbits is still in view. Without that, a moon such as Europa would stay hidden in the icon of its planet. For the star, the whole system is in view.
- **The navigation target and the flight stay as they are.**

## 2. How

- `showInSystemMap` does what "Center" does on the system map, after it has switched the map.
- `SystemView:ZoomToDistance` opens the function of [cs38](cs38-find-my-ship.md) to the scripts. The distance is the farthest point of the body's orbit, or twice the radius of its planet for a port on the ground.
- Other languages show the English text.

## 3. Tests

`CustomCodeBuildScripts/tests/show-in-system-map.sh` opens the menu for a moon, a planet, a station and the star. **Not passed yet** (2026-12-30): in its first run Europa was right, and the test stopped at Earth. In its second run it stopped at Europa. The cause was in the test: it measured the icon at one end of the body's orbit, which has the same name. In the picture of the first run, Europa stands exactly in the middle. Earth, the station and the star are not tried yet.

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version (Chris). |
