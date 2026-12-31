---
name: cs72-clear-target
description: Change set cs72 -- a clear color for the whole target on the flight screen, and a line in the comms log that says what was targeted. Read it before you change the colors of the pilots or the icons of the flight screen.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs72: a target that is easy to see

| | |
| --- | --- |
| **Change set** | cs72 |
| **Work item** | B-319, [issue 285](https://github.com/mrchriswanderson/pioneer/issues/285). For r3.2 |
| **Status** | `LIVE-VERIFIED` in hidden games (2026-12-30). For r3.2 |
| **Needs** | [cs57](cs57-destination.md) and [cs63](cs63-closing-speed.md). The colors are those of cs56 |
| **Touches** | Pioneer's own: `data/pigui/views/game.lua`, `data/pigui/themes/default.lua`, `data/pigui/modules/comms.lua` and `data/pigui/modules/flight-ui/indicators.lua` |

## 1. What the player sees

Chris, 2026-12-30: "can you change the color of the AI Copilot targeted object to green or the color for selected object that make sense?" and "Also a message of target in the left side of the window as to what was targeted."

- **The whole target has one color:** icon, name, corners and the line below the circle. Blue for the AI copilot, yellow for the autopilot, near white for the player.
- **It is drawn above the other names, with a black edge.**
- **A line in the comms log** when a target is chosen: "AI copilot targets Amalthea, moon, 108.00 Mm", in the color of that pilot.

## 2. The colors

- **They stand in the theme:** `pilotAI` and `pilotAutopilot` in `default.lua`. The time buttons and both maps use the same.
- **The blue is brighter than before:** `40CFFF` in place of `56B4E9`. Against black space its contrast is 11 to 1, before it was 9 to 1. Against a gray moon it is only 3 to 1, and against a bright planet 1.2 to 1, and no other light color does better there. That is why there is a black edge.
- **Green was not taken** because the nav target on the radar, the horizon for landing, the brake sign and the orbits on the system map are green.

## 3. The line in the comms log

`data/pigui/modules/flight-ui/target-log.lua` looks at where the ship flies and at the navigation target.

- **A target counts after one second,** so clicking through several gives one line.
- **Nothing is told twice.** When a flight ends, its target stays the navigation target, and that is no news.
- **Loose pieces, as in mining, are one series:** a line for the first, and one at the end, "AI copilot has targeted 12 loose pieces". A series ends with another kind of target, or after a minute without a new piece.
- **After loading a game,** what was already chosen is not told.

## 4. With other change sets

`Rocks.names` of cs59 gives names only to some rocks. Where both are in, a group with a `target_color` must always have its name.

## 5. Tests

- `destination` also checks the name of the target on the flight screen: its color, and that no other name is drawn above it. At the end it checks the lines of the comms log. When the target is out of sight, the test puts its icon at a fixed place. **Passed** on 2026-12-30 in a hidden game, on the joined branch for r3.2 test 4. Not tried: many rocks around the target, a bright planet behind it, and a series of loose pieces in the game.
- The rules for the lines ran outside the game, with 12 rocks and with a target clicked away.

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version (Chris). |
