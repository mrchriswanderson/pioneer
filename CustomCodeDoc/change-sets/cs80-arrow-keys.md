---
name: cs80-arrow-keys
description: Change set cs80 -- the arrow keys turn the camera in the outside views, on the system map and on the sector map. Read it before you change the keys of the camera or of the maps.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-31
---

# cs80: the arrow keys turn the camera

| | |
| --- | --- |
| **Change set** | cs80 |
| **Work item** | B-356, [issue 348](https://github.com/mrchriswanderson/pioneer/issues/348), and the bug B-358, [issue 352](https://github.com/mrchriswanderson/pioneer/issues/352). For r3.2 |
| **Status** | `LIVE-VERIFIED` in a hidden game (2026-12-31) |
| **Touches** | `src/Input.h`, `src/ship/ShipViewController.cpp`, `src/ship/ShipViewController.h`, `src/SectorMap.cpp`, `src/SectorMap.h`, `src/SystemView.cpp`, `src/SystemView.h`, `data/lang/input-core/en.json` |
| **Files of ours** | `CustomCodeBuildScripts/tests/arrow-keys.sh` |

## 1. What the player sees

The arrow keys do what the held middle mouse button does (Chris): they turn the outside views, the system map and the sector map, and move the flat system overview.

- **Shift or Ctrl with up or down zooms** in and out. The view does not turn meanwhile, and left and right do nothing.
- **The directions are those of the mouse.** On both maps, the number pad of the original turns the other way, and stays so.
- **The number pad keeps working,** and so do all keys that the player has set. On the system map, the number pad did nothing before: now it works too.
- **The arrow keys can be changed** under Settings, Controls: "Camera Yaw (second keys)", "Camera Pitch (second keys)", "Map Yaw (second keys)" and "Map Pitch (second keys)".
- **The cockpit view stays as it is.** While you type in a text field, the arrow keys stay in the text.
- **Right Shift has a job in flight:** it lowers the set speed when the ship holds a speed. In the outside view, left Shift or Ctrl is the better choice.
- **Ctrl on a Mac:** macOS takes Ctrl with an arrow key for Mission Control and for changing spaces, unless that is switched off in System Settings. Then only Shift reaches the game.
- A player who has already given an arrow key another job gets both. Then one of the two has to be changed.

## 2. How

An axis of the original holds one key per direction. A second key in the axis itself would change how keys are saved in `config.ini`, so there are four new axes instead: `BindCameraYawSecond`, `BindCameraPitchSecond`, `BindMapViewYawSecond` and `BindMapViewPitchSecond`. Each view adds the two axes. Both keys together turn no faster than one. `Input::IsZoomModifierHeld` decides between turning and zooming, so the zoom follows the keys that the player sets.

**The system map never listened to its keys in the original.** It names them, but does not sign up for them, so not even the number pad did anything there. The first run of the test found that. `SystemMapViewport::SetKeysActive` signs up while the map is open. With it, `+` and `-` of the number pad zoom the system map too.

Other languages show the English names.

## 3. Tests

**Passed** on 2026-12-31. `CustomCodeBuildScripts/tests/arrow-keys.sh` presses the keys in a hidden game and measures the picture: each arrow key against the number pad, the flat overview, the zoom with left Shift, right Shift and left Ctrl, and `+` and `-` of the number pad on the system map. Nothing may turn in the cockpit and while typing. The keys go in through SDL, so it does not show what macOS keeps for itself. That the directions are those of the mouse was read in the code.

## History

| When | What |
| --- | --- |
| 2026-12-31 | Zoom with Shift or Ctrl, and the directions of the mouse (Chris). |
| 2026-12-31 | First version (Chris: "I would like to make the Keys move around the ship when I'm in the views, and the same thing would happen in the system map"). |
