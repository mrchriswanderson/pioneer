---
name: cs61-loose-ore
description: Change set cs61 -- ore that a miner leaves floating waits at the asteroid while the ship is away, and the mining program collects it first, in turns with the best goods. Read it before you change the mining program or loose rocks.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs61: the ore that you leave waits for you

| | |
| --- | --- |
| **Change set** | cs61 |
| **Work item** | B-280, [issue 212](https://github.com/mrchriswanderson/pioneer/issues/212), and the bugs B-283, [issue 218](https://github.com/mrchriswanderson/pioneer/issues/218), and B-284, [issue 219](https://github.com/mrchriswanderson/pioneer/issues/219) |
| **Status** | `COMMITTED`, seen to work in a hidden game, but not yet through the AI's connection. For r3.2, in the test copy after test 3 (Chris) |
| **Touches, upstream's** | `src/lua/LuaSpace.cpp` |
| **Files of ours** | `data/modules/AIBridge/Sites.lua`, and additions to `Mining.lua` and `AIBridge.lua` there, `src/MinedPiece.h`, `src/MinedPiece.cpp`, `copilot/src/server.ts`, `business-brain/work/mining.md`, the test `loose-ore` |

## 1. Why (Chris, 2026-12-30)

A miner that keeps only the best goods left 407 rocks at Amalthea. "When it gets back to the mining area, it should get the ore that is floating around first." Then Chris chose turns: **one hold of ore, then one hold of the best goods.**

Loose rocks stay for 24 hours, but they drift. Two hours after that flight, half of them were more than 21 km from their middle. A rock of 4 t of ore is worth about $170, so nobody could collect them.

## 2. What happens

1. **The ship leaves:** it is more than 15 km above the ground, or somewhere else. The game takes the rocks at the asteroid away and remembers their tons, for each kind. Rubbish and boxes stay as they are.
2. **The ship comes back to mine:** up to 8 rocks at once float around it again, the best kinds first. The program catches them, and places more when they are gone. It shoots only when nothing is left.
3. **With `keep`, visits take turns.** A visit ends when the ship docks with something that it mined there. Without `keep` everything that floats there is collected first.
4. When the ore is gone before the hold is full, the program goes on with what the miner keeps.

**The AI knows it:** `floating_ore_t` in `pioneer_nearby`, and `turn` and `floating` (tons, goods and worth at usual prices) in `mined`. `floating: false` skips the ore.

**Limits (Proposed):** 1,000 t for each asteroid, and more is lost. It is forgotten when the ship leaves the star system, like all loose cargo. The remembered ore belongs to the whole asteroid and not to one spot on it. It is in the
saved game. An older save opens as before. Only the mining program brings the rocks back, so a player who mines by hand does not see them.

**Also corrected here,** after the first flight of a real AI with the cleaning (2026-12-30):

- `rubbish_left` counts only rubbish, and `other_goods_left` the goods that the miner does not keep. `cleaning_shots` counts the shots at rubbish, and `shots` only those at the ground (B-283).
- Rubbish more than 2 km away is cleaned when it comes nearer (B-283).
- The AI can write `precious_metals` or "precious metals" at the market and for `keep` (B-284).

## 3. What it earns

Calculated, not flown, with the flights, for a hold of 32 t: about $41,000 an hour in turns. Keeping only the best goods without turns would bring about $58,000, and all the ore first, about 30 trips, about $9,000.

## 4. How

- `Sites.lua` has the tons, the turns and the numbers. It looks every 10 seconds of game time for rocks that are left behind.
- New for scripts: `Space.SpawnRock` and `Space.TakeRock`. A new rock is found by the game one step later, so the program waits a second.
- The ship stops below 1,500 m before it collects, because the autopilot fires while it still comes down. While it stops or waits for rocks, no autopilot is on, and `holding` tells `AIBridge.lua` that nobody switched it off.
- Lua allows 200 local names at the top of a file. Together with cs53, cs57 and cs74, `AIBridge.lua` had 201, and the game could not have loaded it. Two `do` blocks, around `concern` and around the window's `draw`, now keep their helpers to themselves. Merge this change set before the last of those.
- `Mining.lua`: `goOn` asks for remembered rocks before a new shot, and `wanted` follows the turn.

## 5. Tests

`CustomCodeBuildScripts/tests/loose-ore.sh`: three visits with a saved game between them. It passes (2026-12-30):

| Visit | What happened |
| --- | --- |
| First, best goods | 40 t of ore stayed, and 40 t were remembered, also in the saved game |
| Second, the ore | 16 t caught without a shot at the ground, and the hold was full. 24 t stayed remembered |
| Third, best goods | Precious metals only |

`ai-rocks` got a last part, where the mining of the AI collects remembered ore. **That part has not run yet.** Not covered: a real AI, docking at a real station, and the names of goods at the market.
