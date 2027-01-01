---
name: cs81-ai-pictures
description: Change set cs81 -- the AI copilot takes a picture of the game and looks at it, the player takes one with F12, and a check box in the settings allows it. Read it before you change how a picture of the game is made, or add a check box to "AI Copilot control".
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-31
---

# cs81: pictures of the game

| | |
| --- | --- |
| **Change set** | cs81 |
| **Work item** | B-246, the first part, [issue 162](https://github.com/mrchriswanderson/pioneer/issues/162) |
| **Status** | `LIVE-VERIFIED` in a hidden game on 2026-12-31 (sec. 6) |
| **Touches** | `src/Pi.cpp`, `src/GameConfig.cpp`, `src/graphics/Renderer.h`, `src/graphics/opengl/RendererGL.h`, `src/graphics/opengl/RendererGL.cpp`, `src/lua/LuaSystemView.cpp`, `data/pigui/modules/settings-window.lua`, `data/lang/ui-core/en.json` |
| **Our own files** | New: `src/Pictures.h`, `src/Pictures.cpp`, `src/test/TestPictures.cpp`, `data/libs/AiLimits.lua`, `data/modules/AIBridge/Pictures.lua`, `data/pigui/modules/pictures.lua`, `CustomCodeBuildScripts/tests/ai-pictures.sh`. Changed: `src/aibridge/LuaAiBridge.cpp`, `AIBridge.lua`, `copilot/src/game.ts`, `copilot/src/server.ts` |
| **Related** | [The design](../2026-12-30-ai-pictures-and-screen.md) |

## 1. Why

Chris, 2026-12-31: "Let us move the screenshot option up, so we can make it easier to debug." On that day the AI's ship was inside a moon, and the numbers did not show it. A picture does.

## 2. What you get

| Who | How | The file |
| --- | --- | --- |
| **The AI** | `pioneer_screenshot`, at most once in 10 seconds. The chat says "The AI took a picture of the game" | `ai-<date>-<time>.jpg`, at most 1,456 pixels wide, or 1,920 with `size: full`. The newest 40 stay |
| **You** | **F12**, on every screen. Ctrl and Print Screen works as before. A message names the file and the folder | `screenshot-<date>-<time>.png`, in full size. The game never deletes one |

Both are in the folder `screenshots` of the game's user folder. **On a MacBook, F12 may need the fn key.**

## 3. The check box

**Options, Game options, AI Copilot control: "The AI may take pictures".** Chris, 2026-12-31: "Also make this a setting in the game for AI to take screenshots." It starts on.

- **The game refuses, not the copilot,** so it holds for every AI app. The AI hears why.
- **It is in `config.ini`** as `AiMayTakePictures`, not in the saved game. No command of the AI changes it.
- **`data/libs/AiLimits.lua` is a list of boxes.** The three boxes of B-289 join it in r4: a line in the list, a start in `src/GameConfig.cpp`, two texts, and `AiLimits.check` where the command is carried out.

## 4. When the AI gets none

| Case | Why |
| --- | --- |
| The box is off | You said so |
| Less than 10 seconds after the one before | Each picture stays in the AI's context |
| The system map while ships are shown on it | It shows ships that our sensors do not know. With the ships switched off it works (Chris, 2026-12-30) |
| The settings or the saved games are open | Names of files are not part of the flight |
| No flight, or the ship is lost | The game answers no commands then |

**A picture is not how the AI gets its facts** (Chris, 2026-12-31): the rule is in [cs03](cs03-ai-bridge.md) sec. 2.

## 5. How

- **From the game's own drawing, before it goes to the window** (`RendererOGL::ReadFrame`, called in `Pi::App::PostUpdate`). So nothing outside the game can be in it, and macOS needs no permission. The old way read the
  window, and OpenGL does not say what is in there when another window covers it. F12 and Ctrl and Print Screen use the new way too.
- **The rule for the map holds for the picture that was really drawn.** The screen must be the same for two frames before one is taken.
- **The file is packed on a thread of its own,** because that takes longer than a frame.
- **The bridge sends only the name of the file.** The copilot reads the file and gives it to the AI app as an image. It reads only names of the form `ai-<date>-<time>.jpg` in that one folder.

**A limit:** when the path of the user folder goes through a symbolic link, the game's `RemoveFile` refuses, and the old pictures stay. Saved games have the same limit.

## 6. Tests

| What | Result |
| --- | --- |
| `src/test/TestPictures.cpp`: the right way up, and smaller | Passed, 2026-12-31, with all other unit tests |
| `copilot/test/game.test.ts`: reads a picture, and no other file | Passed, 2026-12-31 |
| `ai-pictures`, a hidden game | **Passed** on 2026-12-31, in 38 seconds. The three pictures were looked at: sharp, the right way up, and the small text is readable. They took 0.5 MB, 0.9 MB and 1.1 MB |
| A real AI app that reads the small text on the screen | Not tried |

## 7. Not in this part

Showing something on the screen, the lock for the screen, and pictures in the Log Book. A button that opens the folder is missing: the game cannot open folders on a Mac.

## History

| When | What |
| --- | --- |
| 2026-12-31 | First version (Chris). |
