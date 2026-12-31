---
name: cs84-start-options
description: Change set cs84 -- start the game with an option that loads a saved game by name, or continues the newest one. Read it before you change what the main menu does at the start, or add an option for the start.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-31
---

# cs84: start with a saved game

| | |
| --- | --- |
| **Change set** | cs84 |
| **Work item** | B-372, [issue 375](https://github.com/mrchriswanderson/pioneer/issues/375) |
| **Status** | `LIVE-VERIFIED` in hidden games on 2026-12-31 (sec. 5) |
| **Touches** | `data/lang/ui-core/en.json` (one text) |
| **Our own files** | New: `data/pigui/modules/start-options.lua`, `CustomCodeBuildScripts/tests/start-options.sh`. Changed: `tests/lua-names.sh` |

## 1. Why

Chris, 2026-12-31: "Can we add options to open and Load a game file, or continue a Game?" Test builds are started again and again, also by an agent, and each time somebody had to click through the main menu.

## 2. What you get

| Option | What it does |
| --- | --- |
| `LoadSave=<name>` | Loads that saved game. The name is the one in the list of saved games. Put quotes around one with a space |
| `ContinueGame=1` | Does what the button "Continue" does: it loads the newest game that was saved without a name of yours, such as `_exit` |

With both, `LoadSave` counts. `-g` must come first:

```sh
build/pioneer -g "LoadSave=my trip"
build/pioneer -g ContinueGame=1
```

A packed Mac app takes them after `--args`:

```sh
open -n Pioneer.app --args -g ContinueGame=1
```

**When it does not work, the main menu stays and a message says why.** The message stays until you close it, and the same text is in the game's log. That holds for a name that does not exist, a broken or empty file, a saved
game of another version, and no saved game at all. An option without a value, such as `LoadSave=`, ends the program with "malformed option", like any other option.

## 3. No option for "Let the AI fly"

On purpose. The game promises that the AI cannot give itself that permission. An agent that starts the game could do so with an option. So this stays a click of the player in the game.

## 4. How

- **A module of the main menu** (`ui.registerModule('mainMenu', ...)`), so no file with code from upstream changes. It runs once, when the menu is drawn for the first time.
- **It loads with the same call as the window for saved games,** and changes nothing about loading.
- **Only names from `Game.ListSaves` are loaded.** `Game.LoadGame` closes the game when the name leads out of the folder, such as `..`.
- **The option is cleared at once.** The game keeps options from the command line together with the settings, and saving the settings writes all of them into `config.ini`. Then every later start would load that game.

## 5. Tests

| What | Result |
| --- | --- |
| `start-options`, hidden games: both options, once each, and five cases where there is nothing to load | **Passed**, 2026-12-31, in 25 seconds |
| `lua-names`, `ship-parts` | Passed, 2026-12-31 |

## History

| When | What |
| --- | --- |
| 2026-12-31 | First version (Chris). |
