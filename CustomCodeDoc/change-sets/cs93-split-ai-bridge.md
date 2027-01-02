---
name: cs93-split-ai-bridge
description: Change set cs93 -- the AI copilot's main script is split into smaller files, because it was close to Lua's limit of 200 local names. Read it before you add to data/modules/AIBridge, or bring an older branch up to date.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2027-01-01
---

# cs93: the AI copilot's script in smaller files

| | |
| --- | --- |
| **Change set** | cs93 |
| **Work items** | B-333, [issue 299](https://github.com/mrchriswanderson/pioneer/issues/299). For r4 |
| **Status** | `LIVE-VERIFIED` in hidden games, 2027-01-01 |
| **Touches** | Only files of ours: `data/modules/AIBridge/AIBridge.lua`; new beside it: `data/modules/AIBridge/Bands.lua`, `data/modules/AIBridge/Connection.lua`, `data/modules/AIBridge/Deals.lua`, `data/modules/AIBridge/Distress.lua`, `data/modules/AIBridge/Fight.lua`, `data/modules/AIBridge/Json.lua`, `data/modules/AIBridge/Look.lua`, `data/modules/AIBridge/Permission.lua`, `data/modules/AIBridge/Program.lua`, `data/modules/AIBridge/Sleep.lua`, `data/modules/AIBridge/State.lua`, `data/modules/AIBridge/Station.lua`, `data/modules/AIBridge/Status.lua`, `data/modules/AIBridge/Trip.lua`, `data/modules/AIBridge/Watch.lua`, `data/modules/AIBridge/Window.lua`; `CustomCodeBuildScripts/tests/lua-names.c`, `CustomCodeBuildScripts/tests/lua-names.sh`, `CustomCodeBuildScripts/tests/ship-parts.lua`, `CustomCodeBuildScripts/verify-fork.sh` |
| **Related** | [cs03](cs03-ai-bridge.md) |

## 1. Why

Lua allows 200 local names at once in a function or at the top of a file. `AIBridge.lua` had 198, counted with the game's own Lua. With more it does not load, and the copilot does not work at all. Almost every change for r4 needs names there.

It is a cleanup: the same commands, answers, messages and saved games as before.

## 2. What is where

All in `data/modules/AIBridge/`. The names are those at the top of each file.

| File | What is in it | Names |
| --- | --- | --- |
| `AIBridge.lua` | The list of commands, the hooks into the game, what is saved, and the work of each frame | 97 |
| `Json.lua` | Writing answers as JSON | 5 |
| `State.lua` | The state of the flight, the chat and the events, and the line to the AI | 20 |
| `Connection.lua` | The calls of the AI, and what goes along with each answer | 30 |
| `Look.lua` | Places, ships and cargo: handles, distances, what the sensors see | 33 |
| `Status.lua` | The answer of `status` | 34 |
| `Permission.lua` | May the AI fly, what it may spend, and how the player is asked | 24 |
| `Station.lua` | Prices, the Bulletin Board, missions, loading cargo | 36 |
| `Deals.lua` | What costs money, and the offers | 46 |
| `Trip.lua` | The check before a launch | 19 |
| `Program.lua` | Undock, fly, jump, mine, slow moves | 44 |
| `Watch.lua` | The watch for ships, and the speed of time | 31 |
| `Fight.lua` | Attack, escape, cargo and mask in a fight, scans, the fight log | 72 |
| `Distress.lua`, `Bands.lua` | The distress call, and deals with pirate bands | 12, 9 |
| `Sleep.lua` | The memory, and the goodbye | 19 |
| `Window.lua` | The chat window and its buttons | 52 |

## 3. Rules for these files

- **One state.** `State.S` is the same table for the whole run of the program, because every file keeps it. A new game empties it and fills it again. So never write `S = ...`, and ask `S.game` to know if a game runs, not `S`.
- **`State.Link`** has the AI that is connected, its last call and its open waits. It stays when a game ends.
- **All hooks into the game stay in `AIBridge.lua`.** The order in which scripts hear an event is the order in which they register. For the same reason the list of `require` at its top keeps its order.
- **`Program.lua` does not load `Fight.lua`,** or each would need the other first. `Fight.lua` sets the two functions that `Program.lua` needs from it.
- **What is saved keeps its name and fields:** `AIBridgeFightLog`.
- **A new command** gets a file of its own, or goes where it belongs, and one line in the list in `AIBridge.lua`.

## 4. The warning before a file is full

`verify-fork.sh` warns from 180 names at the top of any script of the game. It counts lines. The test `lua-names` counts exactly, in every function of our own scripts, and fails above 180.

## 5. Bringing an older branch up to date

An older branch changes lines of `AIBridge.lua` that are now somewhere else. Find the function in sec. 2 and make the change there. Then replace `client`, `waits` and `lastCall` with `Link.client` and so on, and a test of `S` with `S.game`. A function that another file needs goes into the table at the end of its file.

## 6. Tests

Without the game, 2027-01-01:

- **Every line moved, none retyped.** A script cut the old file by line numbers. A comparison of both versions shows only the changes of sec. 3 and the new lists of names.
- **Old and new side by side.** Both versions played the same random games with stand-ins for the game: all commands, the buttons of the window, hits, fights, trade, the end of a game and the next one. Every answer, event, call into the game and registration was compared. 60 games, about 640,000 lines of output, no difference. All but about 25 lines of the code were run.
- **One difference, which cannot be seen in the game:** the button with the brain can now be asked for news while no game runs. The old script stopped with an error there, but the button never asks then.
- `verify-fork.sh`: 0 FAIL.

In hidden games, 2027-01-01:

- **A saved game from before.** The old scripts saved a game with a plan, a note, a fight, a spending limit and a rule for missions. The new ones load it, and all of it is there.
- **The order of the hooks.** All 340 functions that hear an event of the game are in the same order as before, from both versions in the real game.
- **All 46 tests, one after the other:** 45 passed. `flight-recorder` failed once, and then passed 11 times with the new scripts and 9 times with the old ones. The likely cause is the test itself on a busy Mac ([issue 482](https://github.com/mrchriswanderson/pioneer/issues/482)): with an added delay it fails in the same way with both versions.

## History

| When | What |
| --- | --- |
| 2027-01-01 | First version. |
