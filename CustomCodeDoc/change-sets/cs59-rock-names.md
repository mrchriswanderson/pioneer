---
name: cs59-rock-names
description: Change set cs59 -- on the flight screen only the target, the nearest few rocks and the valuable ones show their names, the others are dots. Read it before you change the names on the flight screen.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs59: names only for the rocks that matter

| | |
| --- | --- |
| **Change set** | cs59 |
| **Work item** | B-281, [issue 213](https://github.com/mrchriswanderson/pioneer/issues/213) |
| **Status** | `LIVE-VERIFIED` in a hidden game. For r3.2 (Proposed), after [cs52](cs52-real-rocks.md) |
| **Touches, upstream's** | `data/pigui/views/game.lua` |
| **Files of ours** | `data/libs/Rocks.lua` (cs52), `CustomCodeBuildScripts/tests/rock-names.sh` |

## 1. Why

In a picture from Chris (2026-12-30), more than a hundred loose rocks lay around the ship after mining. Each one had its kind, size and tons beside it, and together they covered the view and the instruments.

## 2. What the player sees

These show their names (the numbers are proposed):

- the target, and everything that is not a mined rock, as before
- the 5 nearest rocks
- the 5 nearest valuable rocks: $1,000 a ton or more at the usual price. Of what can be mined, those are only precious metals

**Every other rock is a dot.** Its name shows while the mouse is over it. A click works as before. When a valuable rock shares a dot with others, the dot has the name of the valuable one.

Not in here: names that lie on each other or on the instruments (B-282).

## 3. How

`Rocks.names` in `data/libs/Rocks.lua` chooses, once for each picture, and has the three numbers. `displayOnScreenObjects` draws. Kinds come from `Rocks.kindOf`, so a rock that the ship cannot tell apart is never valuable.

## 4. Tests

`CustomCodeBuildScripts/tests/rock-names.sh` lets a cloud grow and counts the names that the flight screen writes. It passes (2026-12-30): with 24 dots of rocks on the screen, 9 had names, 4 of them precious metals. The farthest rock had none until it was the target, and moons kept theirs. It also passes together with all other changes of test copy 4: 28 dots, 8 names, 2 of them precious metals.

**With cs72** the place that the ship flies to keeps its name too (`target_color`). Without cs72 that value is always empty, so nothing changes.

**Not tested:** the name under the mouse, and how it looks in a picture.
