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
| **Status** | `COMMITTED`. The test in a running game is still to come |
| **Touches** | `src/ship/ShipViewController.cpp`, `src/ship/ShipViewController.h`, `src/SectorMap.cpp`, `src/SectorMap.h`, `src/SystemView.cpp`, `src/SystemView.h`, `data/lang/input-core/en.json` |
| **Files of ours** | `CustomCodeBuildScripts/tests/arrow-keys.sh` |

## 1. What the player sees

The arrow keys turn the camera in the outside views, on the system map and on the sector map, in the same directions as the number pad (4, 6, 8 and 2).

- **The number pad keeps working,** and so do all keys that the player has set. On the system map, the number pad did nothing before: now it works too.
- **The arrow keys can be changed** under Settings, Controls: "Camera Yaw (second keys)", "Camera Pitch (second keys)", "Map Yaw (second keys)" and "Map Pitch (second keys)".
- **The cockpit view stays as it is.** While you type in a text field, the arrow keys stay in the text.
- A player who has already given an arrow key another job gets both. Then one of the two has to be changed.

## 2. How

An axis of the original holds one key per direction. A second key in the axis itself would change how keys are saved in `config.ini`, so there are four new axes instead: `BindCameraYawSecond`, `BindCameraPitchSecond`, `BindMapViewYawSecond` and `BindMapViewPitchSecond`. Each view adds the two axes. Both keys together turn no faster than one.

**The system map never listened to its keys in the original.** It names them, but does not sign up for them, so not even the number pad did anything there. The first run of the test found that. `SystemMapViewport::SetKeysActive` signs up while the map is open. With it, `+` and `-` of the number pad zoom the system map too. The flat overview does not turn.

Other languages show the English names.

## 3. Tests

`CustomCodeBuildScripts/tests/arrow-keys.sh` presses each arrow key and its key of the number pad in the three views and compares how far the picture turned. It also checks that nothing turns in the cockpit and while typing. And `+` and `-` of the number pad must zoom the system map.

## History

| When | What |
| --- | --- |
| 2026-12-31 | First version (Chris: "I would like to make the Keys move around the ship when I'm in the views, and the same thing would happen in the system map"). |
