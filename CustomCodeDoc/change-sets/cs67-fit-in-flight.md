---
name: cs67-fit-in-flight
description: Change set cs67 -- the player or the crew fits a spare part without a yard, in flight or on the ground. The rules are built, the work over time is not. Read it before you change what people on board can fit, or how long it takes.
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
| **Status** | **The rules only, on a branch on top of [cs64](cs64-keep-parts.md).** Nobody can use them in the game yet |
| **Files of ours** | `data/libs/FieldFit.lua`, `data/lang/module-spareparts/en.json`, `CustomCodeBuildScripts/tests/ship-parts.lua` |
| **Related** | [The design](../2026-12-30-spare-parts.md), sec. 3 and 6 |

## 1. What is built

- `FieldFit.plan`: may this person fit this part here, how many hours it takes, and the risk. The rules are those of the design, sec. 3, all proposed. It changes nothing.
- `FieldFit.finish`: the deed when the hours are over. The ship can have changed in the meantime, so it plans anew. If it does not work any more, all stays as it was.
- **A damaged part** works, and is worth half, until parts can have damage (r7).

## 2. What is missing

- **The work over time.** The repair of the hull by the crew needs the same time line and the same question to a person. Both will use one common script.
- **The question:** the captain, or a member of the crew, has to say yes. An order of the AI never finishes a job.
- **The page** with the parts, the person and the time.
- (Open, Chris) A class 1 or 2 hyperdrive in space in an emergency: the design, sec. 3. It is not built.

## 3. Tests

`tests/ship-parts.sh`: weight and place, the skill, the risk, and a ship that changes while they work.

## 4. History

| When | What |
| --- | --- |
| 2026-12-30 | First version, the rules. |
