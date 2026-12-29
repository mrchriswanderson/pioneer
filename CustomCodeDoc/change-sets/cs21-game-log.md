---
name: cs21-game-log
description: Change set cs21 -- the log of the game before is kept, and other ships no longer fill the log. Read it before you change where the game opens its log.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-28
---

# cs21: a log that helps to find a problem

| | |
| --- | --- |
| **Change set** | cs21 |
| **Work item** | B-108, B-109, B-110 |
| **Release** | r3 |
| **Status** | `IN PROGRESS` |
| **Touches** | `src/Pi.cpp`, `src/Body.cpp`, `src/lua/LuaGame.cpp`, `data/libs/SpaceStation.lua`; new: `src/core/PreviousLog.h`, `src/core/PreviousLog.cpp`, `src/test/TestLuaGame.cpp` |
| **Related** | [The test suite](../testing.md): `game` checks that the log is kept |

## 1. Why (2026-12-28)

Chris asked whether the log of a running game showed errors. Two things made that harder than it should be:

- **The log of the game before was gone.** The game empties `output.txt` at every start. After a crash, the usual next step is to start the game
  again, and that deleted the only record of the crash.
- **Over 95% of the lines were notes about other ships:** one each time a ship enters or leaves the region of space around a planet or a station.
  With time running fast that was thousands of lines a minute.

## 2. The design

| Part | Does |
| --- | --- |
| `src/core/PreviousLog.cpp` | Renames `output.txt` to `output-previous.txt`, in place of the one kept before |
| `src/Pi.cpp` | Calls it right before the game opens its log |
| `src/Body.cpp` | Writes the two notes about regions only for the player's ship. They show where a flight went |

- **One older log is kept, not more.** After two new starts the log of a crash is gone.
- **Several open copies** (B-096) share the folder. A second copy renames the log of the first, which goes on writing into the renamed file. Before,
  both wrote into the same file. With a third copy, the log of the first is lost.
- **When the rename fails,** the game starts as before, with an emptied log. On Windows that happens while another copy has the log open.
- Warnings, errors and all other notes are written as before.

## 3. A crash without a flight (B-109)

`Game.InHyperspace()` read the open flight without checking that there is one, so a script that called it in the main menu crashed the game. It
answers false there now. This is a fault of the original Pioneer.

**Some neighbours in `src/lua/LuaGame.cpp` have the same fault** and are not changed here: `GetTimeAcceleration`, `GetRequestedTimeAcceleration`,
`SetTimeAcceleration`, `GetDateTime`, `SetWorldCamType` and `GetHyperspaceTravelledPercentage`.

## 4. An error when the game closes during a jump (B-110)

During a jump no star system is loaded, so `Game.system` is nil. At the end of a flight `destroySystem` in `data/libs/SpaceStation.lua` handed it on to
`Economy.ReleaseCachedSystem`, and that stopped with "attempt to index local 'system' (a nil value)". It skips that step now. Nothing is left behind: the
same function has already run when the ship left the system. This too is a fault of the original Pioneer.

## 5. Tests

