---
name: cs55-ai-button
description: Change set cs55 -- the button with a brain that hides and shows the window of the AI copilot, and the mark on it. Read it before you change that window or the rows of buttons at the bottom of the screen.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs55: a button for the AI copilot

| | |
| --- | --- |
| **Change set** | cs55 |
| **Work item** | B-245, [issue 160](https://github.com/mrchriswanderson/pioneer/issues/160) |
| **Status** | `LIVE-VERIFIED` in hidden games (2026-12-30), for r4. Chris likes the look and the dots: "Yes looks great" (2026-12-30) |
| **Touches** | `data/pigui/modules/autopilot-window.lua`, `data/pigui/modules/system-view-ui.lua`, `data/pigui/views/map-sector-view.lua`. Ours: `data/pigui/modules/ai-button.lua`, `data/icons/ai-brain.svg`, `data/modules/AIBridge/AIBridge.lua` |
| **Related** | [cs03](cs03-ai-bridge.md), the window itself, and [cs35](cs35-copilot-text-size.md), its text size |

## 1. What it does

Chris asked for it on 2026-12-30: a brain as a simple icon, with a tooltip, right of the radar.

- **A click hides the window of the AI copilot, and the next one shows it again,** at the same place and size, folded or open as it was. The window's own control to fold it stays as it is.
- **On the flight screen** it is the first button right of the radar. The others there come and go, and the speed limiter grows, so only the first place never moves.
- **On both maps** it is the last button in the row at the bottom. **On the station's and the ship's own screens** it is alone, at the same place as on the flight screen.
- **The button is dark while the window is hidden,** as the speed limiter beside it when it is off.
- **The choice is kept** in `config.ini`, as `AICopilotPanelHidden`. So it holds on all screens, in every saved game, and after a restart.
- **There is no button** when the game has no copilot window, for instance with `EnableAIBridge=0`.

**The mark.** Claude suggested it, and Chris said yes on 2026-12-30. Questions of the AI can be answered only in the window. When it is hidden or folded, the button has a dot, and the tooltip says why:

| Dot | Why |
| --- | --- |
| Red | A pirate wants cargo. The time runs, and the button to drop it is in the window |
| Orange | The AI has a question |
| Green | The AI has written since the window was last open |

The window never opens by itself, and there is no key for it. Both would be small additions.

## 2. How

- `ai-button.lua` holds the choice and draws the button. `AIBridge.lua` tells it whether there is a window, and what waits in it. While the window is hidden, the game does not draw it, and all
  else goes on: the AI still flies, talks and gets its answers.
- The place and the folding are kept by the game's window library, not by us.
- The brain is a file of its own, so upstream's `icons.svg` does not change. It was drawn for this fork from nothing else, by Claude. License: CC BY-SA 3.0, as the game's other art.

## 3. Tests

`CustomCodeBuildScripts/tests/ai-button.sh` answers for the player that the button was clicked: at the station, on the ship's information, the system map, the atlas, the galaxy map and the flight
screen. It also checks a folded window, the green and the orange dot, and `config.ini`.

**It passes** (2026-12-30, 31 s).

Seen in pictures from a hidden game of 1280 x 720: the button on all six screens, with the window shown, hidden and folded, and the three dots. Nothing was cut off. For the pictures a script switched the dots on.

**Not tried:** a real mouse click, the tooltip on the screen, a real pirate behind the red dot, an open speed limiter beside the button, a restart with the window hidden, and screens smaller than 1280 x 720.

## History

| When | What |
| --- | --- |
| 2027-01-01 | Brought up to date with r4. It needs no new local name at the top of `AIBridge.lua`, which is almost full (B-333). |
| 2026-12-30 | First version (Chris). |
