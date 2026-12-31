---
name: cs86-shift-views
description: Change set cs86 -- Shift with the right or left arrow key goes to the next or the previous view. Read it before you change the row of view buttons at the top of the screen, or add a view.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-31
---

# cs86: Shift with right or left goes through the views

| | |
| --- | --- |
| **Change set** | cs86 |
| **Work item** | B-378, [issue 387](https://github.com/mrchriswanderson/pioneer/issues/387). For r3.2 |
| **Status** | `LIVE-VERIFIED` in a hidden game, 2026-12-31 |
| **Touches** | `data/pigui/modules/fx-window.lua`, `data/lang/input-core/en.json` |
| **Files of ours** | `data/pigui/modules/view-keys.lua`, `CustomCodeBuildScripts/tests/arrow-keys.sh` |

## 1. What the player sees

**Shift + Right** goes to the next view and **Shift + Left** to the previous one: cockpit, outside view, the outside view that keeps its direction, ship info, the station (only while docked), sector map, system map, system overview, and round again. That is the order of the buttons at the top of the screen. The first button stands for the three views of the ship.

- The camera and the maps do not turn meanwhile ([cs80](cs80-arrow-keys.md)), and a text field keeps the keys while you type.
- Both can be changed under Settings, Controls, General Controls: "Next View" and "Previous View".
- **F2** goes back to the map that was open last, also when these keys opened it.
- **Right Shift also lowers the set speed** in flight, as before. The speed goes down as soon as the key is held, and the game cannot know then that an arrow key will follow. Left Shift does not do that.

## 2. How

Two actions with a key chord each, for the left and the right Shift. While such a chord is pressed, the input system does not give the arrow key to the camera. The view changes when the screen is drawn, as with a click on the button.

## 3. Tests

The last part of `arrow-keys.sh` goes forward and back through all views while docked, and past the missing station in flight, with both Shift keys, and presses the keys while typing. `ONLY_VIEWS=1` runs only that part.

2026-12-31: that part passed, 23 of 23 steps, in 28 s. The rest of `arrow-keys.sh` was not run again after this change.

## History

| When | What |
| --- | --- |
| 2026-12-31 | First version (Chris: "It would be nice if we could use the right and left shift arrows to be a selection through the different views"). |
