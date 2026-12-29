---
name: cs35-copilot-text-size
description: Change set cs35 -- the buttons that make the text of the AI copilot window bigger or smaller. Read it before you add something to that window.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs35: the text size of the AI copilot window

| | |
| --- | --- |
| **Change set** | cs35 |
| **Work item** | B-164 |
| **Status** | `LIVE-VERIFIED` in a hidden test copy |
| **Touches** | None of upstream's files. Ours: `data/modules/AIBridge/AIBridge.lua`, `data/modules/StoryMissions/Bridge.lua` |

## 1. What it does

- **-** and **+** are in the top right corner of the window (Chris, 2026-12-29). The steps are 80, 90, 100, 115, 130, 150, 175 and 200%. Hovering over a button shows the size.
- **The whole window follows:** its text, buttons, boxes and its own size. It stays on the screen, and never gets lower than at the start.
- **It is a setting of the player,** `AICopilotTextSize` in `config.ini`, and not part of a saved game. It is written at each press.
- The boxes go up to the edge of the window, so that long choices are not cut off.

**When you add something to the window:** give no size in pixels, and look at it at 80% and at 200%.

## 2. Tests

In a hidden copy with a screen of 1280 x 720, on 2026-12-29: pressed up to 200% and down to 80%, with screenshots at 100, 150, 200 and 80%. Nothing was cut off, it stopped at both ends, and after a new
start of the game the size was the same.

**Not tested:** other screen sizes, and the demands of pirates at 200%.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version (Chris). |
