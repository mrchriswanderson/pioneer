---
name: cs54-gone-cloud
description: Change set cs54 -- the system map no longer keeps a hyperspace cloud selected that is empty or gone, which could close the game. Read it before you change what can be selected on that map.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs54: a cloud that is empty or gone is not selected

| | |
| --- | --- |
| **Change set** | cs54 |
| **Work item** | B-243, [issue 154](https://github.com/mrchriswanderson/pioneer/issues/154) |
| **Status** | `AWAITING REVIEW`, for r3.2. The main case was seen to work in a hidden game (2026-12-30). The menu and a deleted cloud are **not tested yet** |
| **Touches** | `src/SystemView.cpp`, `src/SystemView.h`, `data/pigui/modules/system-view-ui.lua` |
| **Related** | [cs38](cs38-find-my-ship.md), which changes the same files |

## 1. Why

Found by reading the code on 2026-12-30, not seen in use. An error in a script closes the game, and there were two ways to one on the system map:

- **The info panel:** a hyperspace cloud stays selected when its ship comes out. The panel then reads the type of a ship that is not there.
- **The menu of the right mouse button:** it stays open when its ship or cloud goes away, and then asks an object that no longer exists.

The original game has the same code, at `5aa96504b`.

## 2. The design

- **The selection ends** in `SystemView::Update` when a cloud is empty or no longer exists. That holds also while the map does not show clouds.
- **The view stays** where the cloud was when its ship comes out. It goes back to the whole system only when the cloud itself is gone, as it does for a ship.
- **A cloud of a ship that left** keeps its ship until it is gone, two days later. So it stays selected, with its details, all that time.
- **The panel** looks whether there is a ship before it reads its type.
- **The menu** closes when its object is gone.

The map keeps only a pointer to the object, and that can be invalid. So `IsBodyGone` compares it with the objects that exist, and never reads from it.

## 3. Tests

`CustomCodeBuildScripts/tests/gone-cloud.sh` selects the cloud of a ship that arrives, until the ship comes out, and the cloud of a ship that left, for its two days. At the end the menu is open too.

| Step, in a hidden game with the fix (2026-12-30) | Result |
| --- | --- |
| The ship comes out of the selected cloud | The selection ends, and the game goes on |
| The cloud of a ship that left, 1.2 days later | Still selected, with its details |
| The menu of a cloud, open until the cloud is gone | **Not tested.** The test did not find the cloud, because a new player's map hides clouds. Version 1.0.1 of the test shows them. It has not run |
| A selected cloud that is deleted after two days | **Not tested**, for the same reason |

**Not run:** the same test without the fix. So the error itself was never seen.

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version (Chris: yes to the fix in r3.2). |
