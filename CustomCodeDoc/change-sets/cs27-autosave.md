---
name: cs27-autosave
description: Change set cs27 -- autosave is on from the start, and the game also saves every five minutes during a flight. Read it before you change when or under which name the game saves.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs27: the game saves by itself

| | |
| --- | --- |
| **Change set** | cs27 |
| **Work item** | B-118, B-119 |
| **Status** | `LIVE-VERIFIED` in test copies |
| **Touches** | `src/GameConfig.cpp`, `data/pigui/views/mainmenu.lua` |
| **Files of ours** | `data/modules/AutoSave/TimedSave.lua`, `data/modules/LogBook/Saves.lua` ([cs19](cs19-log-book.md)), `CustomCodeBuildScripts/tests/autosave.sh` |
| **Related** | [The memory of the AI captain, which is saved with the game](cs19-log-book.md) |

## 1. Why (Chris, 2026-12-29)

"Does the game save every once in a while? I think I lost my running game." The ship was destroyed after about 11 hours, and the newest save was from the evening before.
The game can save by itself, but that was off, and nothing said so. "Can you change the default start up to autosave?"

## 2. On from the start (B-118)

`EnableAutosave=1` is now a default setting. The game writes it into `config.ini` with the other settings.

| `config.ini` | Autosave |
| --- | --- |
| New, or without the line because nobody ever touched the switch | On |
| `EnableAutosave=0`, which only the switch or the player writes | Stays off |

The switch is **Enable Autosave** in the settings. Upstream's own saves are as before: at docking, landing and take-off in `_autosave1` to `_autosave9`, and at the end in `_exit`.

## 3. Every 5 minutes during a flight (B-119)

- **Real minutes**, not those of the game: at 10000x, five game minutes are over at once.
- **Names of their own**, `_timed1` to `_timed6`, which take turns. So they never push out the saves from docking. Six reach back half an hour, because in the newest one the
  ship may already be lost, for instance on its way into a planet.
- **Not** while the ship is docked or landed, the game is paused, in combat practice, or with autosave off. During a fight or a jump to another star, it waits for the end of it.
- **Continue** in the main menu also takes these saves, when one is the newest.
- **With an AI on board** the game also makes the saves of cs19. They do not depend on the switch. Two sets do no harm.

To see all these saves in the list, press **Show autosaves**, a button with a picture, in the window that loads a game. Names that start with `_` are hidden at first.

## 4. Tests (2026-12-29, hidden test copies)

`autosave.sh` starts the game with a `config.ini` that says nothing about autosave, and again with `EnableAutosave=0`. It saves every second in place of every 5 minutes.

| Checked | Result |
| --- | --- |
| Nobody chose: a save at docking and at the end, and the line is in `config.ini` afterwards | Yes |
| In flight, all six `_timed` saves, and still only one `_autosave`. None while docked | Yes |
| `Continue` would take the newest `_timed` | Yes |
| The memory of the AI captain is in `_exit` | Yes |
| Switched off: no save at all, and it stays off | Yes |

One save held the game up for about 0.06 seconds or a little more. `quit-in-jump` passes with autosave on: the game cannot save during a jump, notes that in the log, and closes.

**Not tested:** that a save waits for the end of a fight or of a jump, and that none is made in a pause or in combat practice.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version. |
