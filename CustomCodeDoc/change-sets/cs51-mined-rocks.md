---
name: cs51-mined-rocks
description: Change set cs51 -- pieces that a mining cannon shoots loose look like rocks, one stone for each kind, and rubbish has a dim dot on the radar. Read it before you change the rocks, or how a mined piece is made.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs51: mined pieces look like rocks

| | |
| --- | --- |
| **Change set** | cs51 |
| **Work item** | B-216 |
| **Release** | r3.2 (Chris, 2026-12-30) |
| **Status** | `LIVE-VERIFIED` in hidden games. Chris has a test app |
| **Touches** | New: `src/MinedPiece.h`, `src/MinedPiece.cpp`, the folder `data/models/misc/mined_rocks/`, `CustomCodeBuildScripts/mined-rocks/`, `CustomCodeBuildScripts/tests/mined-rocks.sh`. Upstream's: `src/Projectile.cpp`, `src/Beam.cpp`, `data/pigui/modules/radar.lua`, `data/pigui/themes/default.lua` |
| **Related** | [cs32](cs32-ai-mining.md), the mining by the AI |

## 1. Why

Chris, 2026-12-30: "I am thinking we want it to look more like what a real rock would look like." Until then a mined piece was the same orange and blue cargo box that ships drop.

## 2. The design

- **Five shapes and five stones.** `rocks.mjs` makes both by program, from a seed, so there is no art of others in it. A shape is a ball that is cut by planes, bitten by round breaks and roughened. Each stone is painted on all
  directions from the middle, so every stone fits every shape without a seam.
- **The game picks a shape at random,** turns it at random and lets it tumble slowly: `MinedPiece::Make` in `src/MinedPiece.cpp`.
- **A kind without rocks comes in the box of before,** for example a new kind of a mod. Cargo that ships drop stays in boxes too.
- **The size** was that of the box, about 2.5 m. Since [cs52](cs52-real-rocks.md) it follows the weight.
- **Catching works as before.** The game takes a piece when it touches the ship. Its shape does not matter for that: like the box, a rock is a simple block for the collisions.
- **On the radar rubbish is dim gray,** so that the good pieces stand out (Chris).

| Kind | The stone |
| --- | --- |
| Metal ore | Rusty red and orange, with dark iron showing through |
| Carbon ore | Black as coal, in thin layers, with glossy broken faces |
| Precious metals | Dark stone with white quartz, and shiny gold in it |
| Metal alloys | Bare silver metal with a dark crust, as in iron meteorites |
| Rubbish | Plain gray stone and dust |

![The five kinds, drawn by the program](../mined-rocks/kinds.png)

## 3. Change the rocks

1. Change `CustomCodeBuildScripts/mined-rocks/rocks.mjs`.
2. `node CustomCodeBuildScripts/mined-rocks/pictures.mjs FOLDER` draws them, with the same light as the game. The lettering needs a Mac.
3. `node CustomCodeBuildScripts/mined-rocks/export.mjs` writes the 55 files in `data/models/misc/mined_rocks/`, 15 MB. Commit them.

## 4. Tests

In hidden games, 2026-12-30:

| Tried | Result |
| --- | --- |
| All 25 rocks, seen in the game in orbit around Mars | They look as in the pictures |
| One shot for each kind at Adrastea, and one for a kind without rocks | Five rocks and a box |
| Ore thrown out of the hold | A box |
| Saved with these pieces in space, and loaded | All pieces are there, each with its look. This and the two rows above are the test `mined-rocks` |
| Two copies of Chris's saved games from r3.1, with 69 and 83 loose boxes | Load, and the boxes stay boxes |
| The AI mines a ton: the test `mining` | Passes |
| Rubbish on the radar | Dim gray |

**Not tested:** a saved game with rocks in an older release, which does not have the models; whether the game stops for a moment when a rock is seen for the first time.

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version. |
