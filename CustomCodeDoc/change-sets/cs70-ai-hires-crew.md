---
name: cs70-ai-hires-crew
description: Change set cs70 -- the AI copilot sees the crew and the people for hire, tests them, haggles, hires and dismisses, with the player's yes to each person. Read it before you change the crew adverts, the crew page, wages or what the copilot asks.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs70: the AI hires crew

| | |
| --- | --- |
| **Change set** | cs70 |
| **Work item** | B-059, [issue 269](https://github.com/mrchriswanderson/pioneer/issues/269), for r4 |
| **Status** | `AWAITING REVIEW`. Tested without the game. **Nothing has run in the game yet** |
| **Touches** | Upstream: `data/modules/CrewContracts/CrewContracts.lua`, `data/pigui/modules/info-view/05-crew.lua`. Ours: `data/modules/AIBridge/Crew.lua` (new), `data/modules/AIBridge/AIBridge.lua`, `copilot/src/server.ts`, `business-brain/work/ship-care.md`, `CustomCodeBuildScripts/tests/crew.sh` and `crew.lua` (new) |
| **Related** | [The design](../2026-12-30-crew.md) sec. 2; [cs36](cs36-full-autonomy.md), what the AI asks about |

## 1. Why

Chris (2026-12-30): "AI Copilot should be able to hire", and then: in r4, with a yes to each person.

## 2. What the AI can do

One new tool, `pioneer_crew`:

| Action | Where | What |
| --- | --- | --- |
| `list` | Anywhere | Who is on board, with skills, wage, debt, next pay day, and the free places |
| `candidates` | At a station | Name, title, age, experience in words, and the wage they ask |
| `test` | At a station | The same test as in the window. Once for each candidate and visit |
| `haggle` | At a station | $5 or $10 less. One try for each candidate and visit |
| `hire` | At a station | **The game asks the player.** After Yes the person can still refuse. Then only a higher wage is a new offer |
| `dismiss` | At a station | **The game asks the player,** and names a debt, a crime, and a ship that cannot launch then |

- **The AI knows no more than the player.** A candidate's skills come only from a test.
- **Hiring is asked whatever "AI spends" allows,** because a wage goes on for ever. The question says when the money lasts for fewer than eight weeks of wages.
- **Full autonomy** asks nothing, as everywhere (cs36). A dismissal is then refused once, and the AI has to repeat it with `sure: true`.
- **`pioneer_check`** warns before a launch when the money does not reach the next pay day.

**Not in it:** the hull repair along a time line, which the design has in the same step.

## 3. In the code

The steps of hiring lay inside the advert's window, and those of dismissing on the crew page. They are functions of `CrewContracts.lua` now, and the window, the crew page and the AI all use them. **The player's own buttons are meant to work as before.**
The crew page also reads its list anew when somebody joins or leaves while it is open.

The limits for the AI (one test, one try) are kept until the ship leaves, and are not saved.

**Two bugs of the original, fixed in the same functions:**

- **B-324:** the advert was closed when nobody but a former crew member was for hire. Now it is open for them too.
- **B-325:** somebody hired again within a week got one wage too many, because the old pay day still counted. Now each pay day belongs to its contract.

## 4. Tests

`CustomCodeBuildScripts/tests/crew.sh` runs the real scripts of the copilot, the adverts, the people and the ship's crew with the game's own Lua: 91 checks, 7 of them for the two bugs. Four of those fail with the old code. The dice, the money, the station and the window are stand-ins. Of twelve mistakes put in on purpose it found ten.
The other two each took away one of two checks that guard the same thing: a place that is taken between the question and the Yes, and a ship that has left.

**Not tested:** anything in a running game, saving and loading, the look of the screen, and a real AI.

## History

| When | What |
| --- | --- |
| 2026-12-30 | B-324 and B-325 are fixed. |
| 2026-12-30 | First version (Chris: B-059 in r4). |
