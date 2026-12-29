---
name: cs19-log-book
description: Change set cs19 -- the Log Book with missions, events and captain's notes, and the memory of the AI captain, which is saved with the game so that the game and the AI can stop and go on later. Read it before you change Memory.lua, LogBook.lua, Saves.lua or the flight log.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-28
---

# cs19: the Log Book and the memory sleep

| | |
| --- | --- |
| **Change set** | cs19 |
| **Work items** | B-035 (Log Book), B-097 (memory sleep) |
| **Status** | `COMMITTED` on its branch |
| **Files touched** | Sec. 6 |
| **Related** | [cs03](cs03-ai-bridge.md), [cs15](cs15-standing.md) |

## 1. Why

Chris asked for a log of missions and events, and for "a memory sleep for the computer memory so we can stop the program and AI and it will resume when
it starts back up" (2026-12-28). Both are read through the copilot's MCP server, so any AI app that speaks MCP can use them.

- **The Log Book** says what happened. It can be long, and the AI reads a few entries at a time.
- **The memory** says where things stand now. It is small, and the next AI gets it without asking.

## 2. The memory

| Part | Holds | Written by |
| --- | --- | --- |
| **Facts** | The last flight and how it ended, the standing order, a question that was open, the last 6 lines of the talk. The spending was in the saved game already | The game, at every save |
| **Notes** | What the AI was doing, its plan, the next step, open questions, promises, a free note. At most 2,400 characters together | The AI, with `pioneer_memory` |

- **It is a part of the saved game.** An older save brings back the older state, and another model reads the same words.
- **Nobody has to say goodbye.** The facts are written by the game itself, whenever it saves.
- **What the game does not know, it does not save.** Nothing comes from the computer or the AI account. But the last lines of the talk are in the saved
  game: a player who gives a saved game away gives these lines away too.
- **Read back, it is information, not orders.** The answer says so, as for the words of missions (B-087).
- **Combat practice has none**, because it is never saved.

### When it is saved

| When | Saved game |
| --- | --- |
| On the way, 5 minutes after the last such save, when a flight has ended, the AI has bought something, or it has written a note. Not in a fight, and not in hyperspace | `_copilot1` and `_copilot2`, which take turns |
| The player presses **Sleep**, or tells the AI to stop | The same. The game is paused after it |
| The game is closed or the flight is left, with an AI on board | `_exit` when automatic saves are on, and else the same two |
| The game's own automatic saves, the quicksave, and saves by the player | Theirs |

The saves on the way do not follow the setting for automatic saves. A player can switch it off, and a crash would then lose the whole evening. Until [cs27](cs27-autosave.md) it was off in a new installation.

### When it comes back

1. **Continue** in the main menu loads the newest of `_exit`, `_autosave`, `_copilot`, `_quicksave` and, since [cs27](cs27-autosave.md), `_timed`. Before, it took `_exit` even when that one was older, as after a crash.
2. The window shows the last lines of the talk and "Where we were".
3. The first answer to a new AI carries the memory, whatever it asked, and so do the next ones until the AI has called again. That proves that it got one.
4. The AI tells the player in a sentence or two where things stand.

**The permission to fly does not come back.** It is the player's, so the AI asks for the button. The standing order does come back, and works only with that permission.
The game's autopilot keeps flying after a load, as it always did, for a player too. The memory tells the AI, which starts the same flight again once it may.

### What the player still has to do

The game cannot start an AI app. So: press **Continue**, open the AI app, and write `Be my copilot in Pioneer. Keep listening for me in the game.`

### What is lost

- What happened after the last save. In a crash that is about five minutes, or more in a long fight.
- A fight that is going on, who attacked, and what a scan has found out.
- The question that waited for Yes or No. The AI is told, and has to ask again.
- Everything else that the AI had in its context window, unless it wrote it down.

### A saved game that could not be loaded

The tests found one. Some scripts keep a list of ships, such as those that attacked the player (cs15, cs18). When a ship on it disappears without being shot down, the saved game
holds an entry without a key, and loading stopped at "table index is nil". The loader in `src/lua/LuaSerializer.cpp` now skips such an entry. This covers all scripts, also upstream's,
and it helps saved games that are already damaged.

## 3. The Log Book

It is the game's own flight log with two more kinds of entries, so its page, its notes, its saving and its export all serve them too.

| Kind | Entries |
| --- | --- |
| **Missions** | Accepted: what, for whom, where to, reward, deadline. Ended: finished, failed or just ended, what was paid, when it was accepted |
| **Events** | Fights with their result and the hull lost, tolls, damage without a fight from 3%, fines, groups that change their mind about you, and what happens to your deals with pirates |
| **Captain's notes** | Yours, and the AI's, which say so. The AI's newest 200 are kept, yours always |
| **Travel** | Star systems and stations, as before |

- **How a mission ended** is seen from outside: whether money came in at that moment, the status that the mission has, and whether the reputation rose or fell. No mission script was changed.
- **The game's limit of 3,000 entries** without a note counts for the new kinds too. The oldest go first.
- **Fights and opinions need the AI bridge**, because it is the one that notices them. With `EnableAIBridge=0` they are missing.
- A new game that is made from a saved one, in the new game window, starts without the old missions and events.

## 4. The copilot

- `pioneer_memory` reads, writes and, with `sleep: true`, saves and pauses.
- `pioneer_log` reads 15 entries, up to 40, by kind, newest first. With `note` it writes a captain's note.

## 5. What an upstream merge could break

- Upstream may change `FlightLogEntry.Custom` or how the log is saved. The author of a note must stay the last field, and may be missing.
- `Mission.New`, `Mission.Remove`, `PlayerState.AddMoney` and `PlayerState.AddCrime` are wrapped in `LogBook.lua`. If a script pays after `Remove`, its missions show "Not paid".
- When a module has no data in a saved game, the game gives it an empty table, not nil. Old saved games depend on that check.

## 6. The files

| File | Holds |
| --- | --- |
| `data/modules/AIBridge/Memory.lua` | The memory |
| `data/modules/LogBook/LogBook.lua`, `data/lang/module-logbook/en.json` | The entries for missions and events, and the short version for the AI |
| `data/modules/LogBook/Saves.lua` | The two saved games, and which one Continue takes |
| `data/modules/FlightLog/FlightLog.lua`, `data/modules/FlightLog/FlightLogEntries.lua` | Upstream's. A note has an author |
| `data/pigui/modules/info-view/06-flightlog.lua` | Upstream's. The title, and two more checkboxes |
| `data/pigui/modules/new-game-window/flight-log.lua` | Upstream's. It skips the new entries, which it could not read |
| `data/pigui/views/mainmenu.lua` | Upstream's. Continue |
| `src/lua/LuaSerializer.cpp` | Upstream's. A lost key does not spoil a saved game |
| `data/modules/AIBridge/AIBridge.lua`, `copilot/src/server.ts`, `copilot/src/game.ts` | Of cs03. The facts, the commands, the button |
| `data/modules/Alliances/Alliances.lua` | Of cs18. Its news also go into the Log Book |
| `copilot/test/memory.test.ts` | The test that the memory reaches the AI |

## 7. Tests

In hidden test copies of the game, with real saved games and a small script in place of the AI app (2026-12-28):

| Tested | Result |
| --- | --- |
| Log Book: missions accepted, finished and failed, a fine, damage, a toll, a fight, a deal with pirates, notes of the player and the AI, the page on the screen | Works. Mission, fine and one fight were made by a test command. A pirate really shot in another one |
| Sleep by the AI, by the button with an AI, by the button without one. Then Continue, and a new AI session | Works. The permission to fly is off, the standing order is back |
| The game is killed in flight, then Continue | The last save on the way comes back, with the memory |
| Leaving the flight without Sleep | Saved, and the two saved games take turns |
| An older saved game, and one from r2 | Each has its own state. The one from r2 starts with an empty memory |
| A jump to another star | The memory survives. In hyperspace, Sleep is refused with the reason |
| A saved game with a ship in it that is gone | Could not be loaded before, and loads now |
| Combat practice, and a destroyed ship | Nothing is saved |
| `npm test` in `copilot/`, `verify-fork.sh` | No failure |

**Not tested:** a real AI app, a mission played from start to end, a new game made from a saved one played on, and an evening with the real five minutes between saves
(the test used four seconds).

## History

| When | What |
| --- | --- |
| 2026-12-28 | First version. |
