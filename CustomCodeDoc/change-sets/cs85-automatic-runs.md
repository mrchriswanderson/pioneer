---
name: cs85-automatic-runs
description: Change set cs85 -- a game that a script starts runs at once, and the AI copilot may fly without a click if the player allowed that in the settings. Read it before you add an option for the start, or a box to "AI Copilot control".
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-31
---

# cs85: automatic runs

| | |
| --- | --- |
| **Change set** | cs85 |
| **Work item** | B-375, [issue 380](https://github.com/mrchriswanderson/pioneer/issues/380) |
| **Status** | `LIVE-VERIFIED` in hidden games on 2026-12-31 (sec. 5) |
| **Touches** | `src/GameConfig.cpp`, `data/lang/ui-core/en.json` |
| **Our own files** | New: `CustomCodeBuildScripts/tests/automatic-run.sh`. Changed: `data/libs/AiLimits.lua`, `data/pigui/modules/start-options.lua`, `data/modules/AIBridge/AIBridge.lua` |
| **Related** | [cs84](cs84-start-options.md), the options that load a saved game. [cs81](cs81-ai-pictures.md), the first check box |

## 1. Why

Chris, 2026-12-31: "Can we code an auto load and options for automated running the game?"

## 2. What you get

| What | How |
| --- | --- |
| **The game runs at once** | `RunAfterLoad=1` beside `LoadSave` or `ContinueGame`. Without it, the loaded game waits for you, as always |
| **The AI may fly at once** | Options, Game options, AI Copilot control: **"After an automatic start, the AI may fly at once"**. It starts off |

```sh
build/pioneer -g "LoadSave=my trip" RunAfterLoad=1
```

## 3. Who gives the permission

**Only the player, in the settings.** A program that starts the game must not be able to give the controls to an AI.

- **An option of the start cannot switch a box on.** The game ignores every option whose name begins with `AiMay`, and says so in its log. The boxes are read from `config.ini` only.
- **No AI may tick the box or edit it in `config.ini`.** The game cannot stop a program that writes into your files, so this is a rule for every agent, and no tool of the copilot does it.
- **It counts for one game,** the one that the option opened. After any other loading you press the button again.
- **Take controls** stops the AI as always. The chat says why the AI may fly.

## 4. How

`start-options.lua` tells `AiLimits.lua` that the start is an automatic one, just before it loads the game. `AIBridge.lua` asks once, when that game starts. The answer is yes only if the box is on too.

## 5. Tests

| What | Result |
| --- | --- |
| `automatic-run`, hidden games: the box off, with an option that tries to switch it on; the box on; a second game loaded by hand | **Passed**, 2026-12-31, in 19 seconds |
| `lua-names` | Passed, 2026-12-31 |

## 6. Not in this change

What else a watched test run could use. Nothing of it is decided:

- An end of the run by itself: after a time, or when the hull falls below a number.
- A short report at the end: the hull, the money, the time, and the errors in the game's log.
- The AI session that starts together with the game.

## History

| When | What |
| --- | --- |
| 2026-12-31 | First version (Chris). |
