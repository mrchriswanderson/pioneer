---
name: cs73-hull-repair-takes-time
description: Change set cs73 -- the hull repair takes hours that you can see, everybody on board can do it, two are twice as fast, and the AI can ask for it. With CrewWork.lua, the common script for all work of the crew that takes time. Read it before you change the hull repair, or add a job for the crew such as fitting a part.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs73: the hull repair takes time

| | |
| --- | --- |
| **Change set** | cs73, on top of [cs71](cs71-crew-in-cabins.md) |
| **Work item** | B-059, [issue 269](https://github.com/mrchriswanderson/pioneer/issues/269), for r4 |
| **Status** | `AWAITING REVIEW`. Tested without the game. **Nothing has run in the game yet** |
| **Touches** | Upstream: `data/pigui/modules/info-view/05-crew.lua`. Ours: `data/modules/CrewWork/CrewWork.lua`, `data/modules/CrewWork/HullRepair.lua` and `data/lang/module-crewwork/en.json` (new), `data/modules/AIBridge/Crew.lua`, `data/modules/AIBridge/AIBridge.lua`, `copilot/src/server.ts`, `business-brain/work/ship-care.md`, the tests `crew-work` (new) and `crew` |
| **Related** | [The design](../2026-12-30-crew.md) sec. 3.1; cs67, fitting parts in flight, which can use the same script |

## 1. Why

Chris (2026-12-30): everybody can repair, a repair has a time line, and two engineers do one part twice as fast or work on two parts at once. Before, the hull repair was one throw of the dice at once, and a new captain succeeded in 1.5% of the tries.

## 2. What changes for the player

- **The crew page** has a button with the tons, the hours and the people. Each job has a bar, the hours left, and buttons to pause and to stop it.
- **It always works.** One ton of alloys mends one ton of hull. Before, a try could fail and damage the hull a little.
- **A ton is used when its part of the work is done.** Stopping halfway leaves half mended, and nothing is lost.
- **It takes game time:** two tons take the captain alone about eight hours with an AI connected, which knows the manual, and nine without.
- **The work waits** during a fight, a jump and docking, and **while the engines burn**. The autopilot burns them for most of a trip. So the hull is mended on the ground, at a station, in orbit, or while you drift.
- The old button "Attempt to repair hull" is gone.

**The AI** has `repair_hull` and `stop_work` in `pioneer_crew`, and `list` shows the work. **It has no hands, so it asks.** The captain is always asked, also in full autonomy. There a hired engineer starts without a question, and works alone.

## 3. For scripts: CrewWork.lua

`local CrewWork = require 'modules.CrewWork.CrewWork'`

| Call | What it does |
| --- | --- |
| `register(name, kind)` | A new kind of job, while the scripts load. The functions of `kind` are explained at the top of the file |
| `plan(name, data, who)` | Changes nothing. Returns people, `hours` and `may_fail`, or nil and the reason. `who`: a list of people, nil for the best ones, `'crew'` for the best ones without the player |
| `start(plan)` | Starts it. Returns the job, or nil and the reason |
| `jobs()`, `jobOf(person)` | What runs, and what somebody works on. One person has one job |
| `hoursLeft(job)`, `waits(job)`, `label(job)`, `job.done` | For the screen. `waits` is the reason as text, or nil |
| `pause(job, on)`, `stop(job)` | |
| `level(person, guided)` | The engineering level, with the help of the AI if `guided` |

- **Asking comes before `start`,** and is up to the caller.
- **Jobs are saved** with the game, and end when the ship is changed or lost.
- **The script looks once in a minute of game time,** or once a step when time runs faster than that. What the engines do at that moment counts for the whole step.

## 4. Tests

`crew-work` runs the real scripts of the time line and the hull repair: 64 checks. `crew` has 34 more, 148 in all, for the AI's orders and the buttons of the crew page. The clock, the ship and the screen are stand-ins.
Of sixteen mistakes put in on purpose they found fifteen. The last is a margin for rounding.

**Not tested:** anything in a running game. Most of all: saving and loading during a repair, whether the engines count as off when they should, and the look of the page.

## History

| When | What |
| --- | --- |
| 2026-12-30 | The repair order works in flight. The test of the parts work found that it gave an error there. |
| 2026-12-30 | First version. |
