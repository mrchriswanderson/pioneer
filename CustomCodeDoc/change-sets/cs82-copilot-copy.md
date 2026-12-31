---
name: cs82-copilot-copy
description: Change set cs82 -- select and copy text in the AI copilot window, and the player's words in green. Read it before you change how the messages are drawn, and after an upgrade of Dear ImGui.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-31
---

# cs82: select and copy text in the AI copilot window

| | |
| --- | --- |
| **Change set** | cs82 |
| **Work item** | B-362, [issue 360](https://github.com/mrchriswanderson/pioneer/issues/360) |
| **Status** | `LIVE-VERIFIED` in a hidden test copy |
| **Touches** | Upstream's `src/lua/LuaPiGui.cpp` and `data/pigui/libs/forwarded.lua`. Ours: `src/pigui/SelectableText.cpp`, `src/pigui/SelectableText.h`, `src/test/TestSelectableText.cpp`, `data/modules/AIBridge/AIBridge.lua`, `data/modules/AIBridge/ChatText.lua`, `CustomCodeBuildScripts/tests/copilot-copy.sh`, and a stand-in for the colors in `CustomCodeBuildScripts/tests/ship-parts.lua` |

## 1. What it does

- **The mouse selects text in the messages,** also across several of them, and Cmd+C (Ctrl+C on other computers) copies it. A double click takes a word, Cmd+A takes everything.
- **"Copy all"** beside "Send" copies every message in the window. The window keeps the last 60.
- **What the player writes is green,** in the messages and in the input line (Chris). "You:" stays in front, so the color is not the only sign.
- **The input line takes 8,191 bytes,** about 8,000 letters, in place of 1,023. Line breaks in a pasted text become blanks, as before. The same limit now holds for the other input fields of the game's scripts.
- **While text is selected, the game's keys do nothing,** as while typing. A click elsewhere ends that. Escape ends it too, but it also opens the game's menu, as in the input line. A click that selects nothing does not take the keys.
- While text is selected, the window does not scroll down for a new message. When a message beyond the 60 pushes out the oldest, the selection moves by that much.

## 2. How it works

Dear ImGui cannot select plain text, only text in an input field, and a field has one color. `PiGui::Draw::SelectableText` draws the colored text itself and puts a read-only field with
invisible letters exactly over it. The field does the selection and the keys. Both break lines with the same function of Dear ImGui, `ImFontCalcWordWrapPositionEx`, which is internal, so an
upgrade may change it.

## 3. Tests

- `src/test/TestSelectableText.cpp`, part of `unit`: selects and copies with a mouse and keys that exist only inside Dear ImGui, at four widths. In a list that scrolls, new messages and the selection leave the scroll position alone. The clipboard is a stand-in.
- `copilot-copy`, in a hidden game: the colors, an order of 4,000 letters that reaches the AI whole, "Copy all", and that the panel shows the newest message, but does not scroll while text is selected.
- **Seen in a hidden game on 2026-12-31**, with pictures at 80, 100 and 200% text size: the mouse, the wheel, Cmd+V and Cmd+C were sent as events of the system, with a stand-in for the clipboard. That
  look found that the panel no longer went down to the newest message, which is corrected.

**Not tested:** the real clipboard, and a real mouse and keyboard.

## History

| When | What |
| --- | --- |
| 2026-12-31 | First version (Chris). |
