---
name: cs43-ai-programs
description: Change set cs43 -- the AI writes a program for the ship computer, the game checks it, and it can take over in the middle of a practice fight. The tool pioneer_computer, the manual for the AI, and what is left of step 2. Read it before you change how programs get into the ship.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs43: the AI writes programs for the ship computer

| | |
| --- | --- |
| **Change set** | cs43 |
| **Work item** | B-181 |
| **Status** | `LIVE-VERIFIED` in hidden games. Not yet tried with a real AI |
| **Touches** | Nothing of upstream's |
| **Files of ours** | `src/shipcomputer/LuaShipComputer.cpp`, `src/test/TestProgramRoom.cpp`, `data/modules/ShipComputer/ShipComputer.lua`, `data/modules/AIBridge/AIBridge.lua`, `data/modules/AIBridge/Practice.lua`, `copilot/src/server.ts`, `business-brain/computer/`, `CustomCodeBuildScripts/tests/ai-program.sh` |
| **Design** | [The ship computer and its sensors](../2026-12-29-ship-computer-and-sensors.md), the first part of step 2 in sec. 9 |

## 1. What it is for

**The AI is too slow to fly, so it writes the program that flies** (Chris, 2026-12-29). With [cs28](cs28-ship-computer.md) a program could fly a practice fight. Now the AI can write that program, try it, load it, see how the
fight went, and make it better.

## 2. How to try it

1. Connect the AI copilot. Main menu, **Combat practice**.
2. Press **Let the computer fly** in the window **Ship computer**.
3. Tell the AI: "Write a program for the ship computer that beats the strong pirate, and test it."
4. The window shows **A new program is loading**, and then the name of the program with "(by the AI)".

**Take controls** works as before. When the computer is off, **Back to Careful fighter** puts the first program back.

## 3. The tool `pioneer_computer`

| Action | What it does |
| --- | --- |
| `show` | The parts of the computer, the program in it, and its text if the AI asks for it |
| `check` | Tries a program in a room of its own, in nine situations one after the other, and lists the orders, the steps, the memory and the reaction time. Or the mistake, with its line |
| `load` | The same check. Then the program goes into the computer, one second for each KB. **The old one flies until then**, and the change comes between two looks |
| `log` | The last fights, up to ten: result, programs, and each decision with its reason, its delay, what the program had seen and what was true |
| `careful_fighter` | Back to the program that comes with the ship |

- **With a mistake, nothing changes.** Also when the mistake shows only in one of the nine situations, such as a ship whose shields are unknown.
- **Only the player starts the computer.** The AI can load a program at any time, but it flies only after **Let the computer fly**.
- **No question in a practice fight,** because nothing is at stake. Outside practice the computer does not work yet, so the limits that the player agrees to are not needed yet either.
- **While the computer flies, the AI cannot give orders of its own.** Two pilots would undo each other's work.

## 4. The manual

Three pages in `business-brain/computer/`, which the tool `pioneer_handbook` gives to every AI: `start`, `words` and `examples`. **It cannot go out of date without a red test:** a test runs every program in it, and another one compares its
words with the room.

## 5. Different from the design

- **A new program begins with an empty `memory`,** also when it is a new version of the same one.
- **No settings and no switching** between programs yet. The first computer has room for one program anyway.
- **Eight pages became three,** which is less to read for the AI.

## 6. What is left of step 2

- The **library** (B-145): programs last until the game is closed. The AI can send its text again.
- Saving a program in a saved game, the computer outside practice with agreed limits, and mining by program (B-150).
- The fixes for Lua, before programs from other people are run.

## 7. Tests

**2026-12-29:**

- `ai-program`: a real practice fight in a hidden window. Four programs with mistakes were refused, and a good one took over in the middle of the fight. The log had the decisions of both.
- `TestProgramRoom.cpp`: the programs and the words of the manual.
- The copilot's server offers the tool and the three pages.
- Pictures of the window while a program loads and after it took over.

**Not tested:** a real AI that writes a program, and how long it needs for that. The design asks for both.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version. |
