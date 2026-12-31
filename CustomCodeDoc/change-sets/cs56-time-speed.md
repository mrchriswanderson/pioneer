---
name: cs56-time-speed
description: Change set cs56 -- how fast time runs stands beside the date, the button of the current speed is light and pulses, and its color and a line say who set the speed and why. Read it before you change the time buttons.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs56: how fast time runs

| | |
| --- | --- |
| **Change set** | cs56 |
| **Work item** | B-249, [issue 168](https://github.com/mrchriswanderson/pioneer/issues/168) |
| **Status** | `LIVE-VERIFIED` in hidden games. Goes into r3.2 (Proposed). Seen to work in hidden games (2026-12-30), except what sec. 4 names |
| **Touches** | `data/pigui/modules/time-window.lua`, `data/pigui/modules/settings-window.lua`, `data/lang/ui-core/en.json` |
| **Files of ours** | `data/pigui/modules/time-info.lua`, `CustomCodeBuildScripts/tests/time-speed.sh`, and small additions to `data/modules/AIBridge/AIBridge.lua` |
| **Related** | [B-232 and cs53](https://github.com/mrchriswanderson/pioneer/pull/145): why the autopilot slows time down |

## 1. Why (Chris, 2026-12-30)

"Right now I can not tell how fast we are going. The button has not changed color." The button did change, but only from RGB 70, 71, 121 to 87, 89, 141. Then: "Can you make the time acceleration button
much lighter, and flash a bit when out side of normal time?" And: "Maybe we make it a different color when AI Copilot controls, or the computer controls, our the autopilot when needing to slow down? And/or a message line right
above about what caused or is going on for info."

## 2. What the player sees

The window at the bottom left is the same on the flight screen, at the station and on the maps.

- **The speed stands beside the date:** "10x", or "PAUSED".
- **The button of the current speed** is much lighter than the others, with a dark icon. That is a difference in brightness, so it does not depend on seeing colors well.
- **It pulses softly** while time does not run at 1x, once in two seconds, down to three quarters of its light. At its darkest it is still much lighter than the other buttons.
- **While the game is paused it does not pulse.** Nothing runs then, and the text says so (Proposed).
- **When time runs slower than what was asked for,** both are shown: "10x (asked for 100x)". The button that was asked for is dark, as before, and has a light frame. It says "asked for" and not "you
  asked for", because the AI can ask too.
- **"Pulse the time button"** in the game options switches the pulse off (Proposed). It is kept in `config.ini` as `SteadyTimeButton=1`.

**Its color says who set the speed, and a line above the date says who and why.** The line is only about how fast time runs (Chris). The colors and the words are decided (Chris, 2026-12-30: "Like the colors. And messages.").

| Who | Color | The line |
| --- | --- | --- |
| The player | Near white | None |
| The AI copilot | Light blue | "AI copilot set 100x" |
| The autopilot | Yellow | "Autopilot: 10x, Thebe is 4 minutes away". **Only when cs53 is in the game too** |
| The game | Orange | "Game: 10x at most this close to Mars". Also: with a ship this close, after shots, while the ship turns, at the station, before the jump, and when the watch of the copilot (B-092) finds an unknown ship |
| The ship computer | Not chosen | It comes in r4, and gets an entry in `TimeInfo.who` |

- No color is red, because nothing here is a danger. The line carries the meaning, so nobody has to tell the colors apart.
- At 1x and paused the line goes away after 15 seconds.
- When the AI's flight ends, time goes back to 1x without a line: the chat window tells it already.

## 3. How

- **`time-info.lua` is the one place for who and why.** A script that sets the speed for somebody calls `TimeInfo.set` after it. When the speed that was asked for changes without that, it was the player.
- **The game's own limits** are only in C++, without a reason. `time-info.lua` repeats the numbers of `Game::UpdateTimeAccel` to find the body. `verify-fork.sh` watches those numbers.

- `ui.timeWindowSize` stays as wide as the buttons, because the target scanner uses that width. Only the window itself grows with the text.
- The tooltip of the light button is set after the button. Otherwise it would get the dark color of the icon.
- **The autopilot's reason** comes from `Game.GetSlowedFor()` of cs53. Without cs53 that function does not exist, and the game's own limits are shown.

## 4. Tests

`CustomCodeBuildScripts/tests/time-speed.sh` looks at what the window draws: at all speeds while docked, paused, on the system map, and in flight close to the station, where the game itself slows time
down. It checks the texts, which button is light, how light, its color, the line, whether it pulses, the frame, and the setting. The AI sets its speed through the real API. For the autopilot a stand-in
gives the reason, because cs53 is not merged.

**It passes** (2026-12-30, about 45 s). The scripts were tried with the program of another build, because only scripts changed. That build has no cs54.

Seen in pictures of 1280 x 720: all four colors, the line, the frame, paused, and the system map. Nothing was cut off or covered.

**Not tried:** the autopilot's real reason, together with cs53. A real mouse click, the tooltip, and the box in the game options on the screen. The lines for a ship close by, shots, turning, the station, a jump and an
unknown ship. Screens smaller than 1280 x 720. People who do not see colors well have not looked at the colors.

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version (Chris). |
