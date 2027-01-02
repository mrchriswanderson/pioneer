---
name: cs94-message-list
description: Change set cs94 -- the list of messages shows the date, the time and the place of each message, and its button how many are not read. Read it before you change the list of messages or the buttons at the left of the flight screen.
metadata:
  status: draft -- for Chris to review; the look is a proposal
  owner: Chris
  written: 2027-01-01
---

# cs94: when and where a message came, and how many are not read

| | |
| --- | --- |
| **Change set** | cs94 |
| **Work items** | B-383, [issue 396](https://github.com/mrchriswanderson/pioneer/issues/396), and B-268, [issue 197](https://github.com/mrchriswanderson/pioneer/issues/197). For r4 |
| **Status** | `LIVE-VERIFIED` in hidden games, 2027-01-01 |
| **Needs** | [cs87](cs87-autopilot-says.md) |
| **Touches** | `data/pigui/modules/comms.lua`, `data/pigui/libs/sidebar.lua` |
| **Files of ours** | `data/pigui/modules/message-list.lua`, `data/modules/AIBridge/Radio.lua`, `CustomCodeBuildScripts/tests/message-list.sh` |

Chris, 2026-12-31: "As part of the meta data, I think we need location and date and time."

## 1. What the player sees (Proposed)

- **In the full list,** a small gray line with the date and the place stands above the messages, such as "Sol, docked at Kaliurip" after the date. It comes again only when the day or the place is another one. Each message begins with its time, in gray.
- **In the short list on the flight screen,** each message begins with its time.
- **On the button of the messages,** a yellow circle with the number of messages that are not read. It goes away when the full list is opened.

**What counts as not read:** what somebody else says to the player. Not what the ship reports, and not what the autopilot or the AI copilot says. A message that was only seen in the short list still counts, because it goes away there after two minutes.

## 2. How

- **The place and the mark are kept in the message itself,** so they are saved with the game. `message-list.lua` writes them when a message comes. Before, `Radio.lua` wrote the place, which is now the same code in the new file.
- **Older saved games:** messages from before r3.2 have no place, and only the date stands above them. None of the old messages counts as not read.
- **The same message several times in a row** is still one line, with the time and the place of the newest.
- **Any button of the two sidebars** can have a mark now: a module gives `drawBadge`.

## 3. Tests

`message-list`, in a hidden game. `ai-radio` checks that the AI copilot gets the same date, time and place as before.

## History

| When | What |
| --- | --- |
| 2027-01-01 | First version. |
