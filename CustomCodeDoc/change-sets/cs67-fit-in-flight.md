---
name: cs67-fit-in-flight
description: Change set cs67 -- the player or the crew fits a spare part without a yard, in flight or on the ground. Read it before you change what people on board can fit, or how long it takes.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs67: fit a part without a yard

| | |
| --- | --- |
| **Change set** | cs67 |
| **Work item** | B-312, step 3, [issue 266](https://github.com/mrchriswanderson/pioneer/issues/266) |
| **Status** | On a branch, on top of [cs64](cs64-keep-parts.md) and [cs73](cs73-hull-repair-takes-time.md). **Not tried in the game yet:** only the scripts were tested, without a screen |
| **Touches** | `data/pigui/modules/info-view/05-crew.lua` |
| **Files of ours** | `data/modules/CrewWork/PartFit.lua`, `data/lang/module-spareparts/en.json`, `data/modules/AIBridge/Crew.lua`, `data/modules/AIBridge/Parts.lua`, `copilot/src/server.ts`, `CustomCodeBuildScripts/tests/ship-parts.lua` |
| **Related** | [The design](../2026-12-30-spare-parts.md), sec. 3 and 6 |

## 1. What the player sees

On the crew page, under the hull repair, there is a line for each part in the hold: a button with the hours and the names of those who do it, or the reason why not. The work then has a bar, and can wait or stop.

## 2. The rules

All are proposed. The weight, the place and the skill are those of the design, sec. 3.

- **Nothing changes before the work is done.** A job that waits or is stopped leaves the ship as it was.
- **It waits** while the engines burn, during a jump and in a fight, like all work outside.
- **When it is done, everything is checked again.** If the part or the place is gone, nothing changes, and the page says why the work waits.
- **It goes wrong** only when the best of them is one level short, in 1 of 4 tries. The part then works, and is worth half, until parts can have damage (r7).

## 3. How it works

- `PartFit.lua` is a kind of job for `CrewWork.lua`, which has the time, the people and the skill.
- **A job knows its parts by a label on them** (`labelOf`), because a part can be another object after loading. Chris wants a lasting id for every object later: this is the place for it.
- **The first officer** asks with `fit_part` in `pioneer_crew`. The captain is always asked, also in full autonomy. A hired engineer says yes at once. An order never finishes the work.

(Open, Chris) A class 1 or 2 hyperdrive in space in an emergency: the design, sec. 3. It is not built.

## 4. Tests

`tests/ship-parts.sh`: the time, waiting, weight and place, the skill, bad luck, a ship that changes while they work, a saved game, and the orders of the AI.

**Not tested yet:** how the lines look on the crew page.

## 5. History

| When | What |
| --- | --- |
| 2026-12-30 | On the shared time line, with the crew page and the AI. |
| 2026-12-30 | First version, the rules. |
