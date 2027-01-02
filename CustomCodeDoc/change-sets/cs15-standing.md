---
name: cs15-standing
description: Change set cs15 -- what each band of pirates and each faction thinks of the player, as a number with reasons, and how pirates act on it. Read it before you change Standing.lua or its hooks in Pirates.lua, TollTakers.lua or PirateTypes.lua.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-28
---

# cs15: the standing with each group

| | |
| --- | --- |
| **Change set** | cs15 |
| **Work item** | B-079, its first part. Alliances come afterwards |
| **Status** | `COMMITTED`, for r3 |
| **Files touched** | Sec. 6 |
| **Related** | [Design](../2026-12-26-pirates-alliances-and-deception.md) sec. 3.1, [cs11](cs11-danger-on-the-way.md), [cs12](cs12-pirate-types.md) |

## 1. Why

What you do to a pirate should matter the next time. The game's single reputation stays as it is, because its missions use it. Beside it, each group now has its own opinion.

## 2. The number

From -100 to 100, saved with the game, with the last three reasons.

| What you do | Standing with them | Also |
| --- | --- | --- |
| Pay what they ask | +2, up to 15 in all this way | |
| Let one go that runs from a fight: no shot at it for two minutes | +5 | Once for each party |
| Fire first on one of them | -15 | Once for each ship. Not when it has begun to attack, also before its first shot |
| Destroy one of them, also in self-defense | -25 | Their rivals +5, the faction of the place +2 |
| Finish a mission | +3 to +8 with the faction of the place, by how much the game's reputation rose | |
| Fail a mission | -3 with the faction of the place | |
| Destroy a police ship, or fire first on one | -25, or -15, with the faction | |

- **News travels by ship.** A deed is known at once in the same star system, and everywhere after 10 days.
- **Old deeds fade** by one point in 30 days, toward 0.
- **The band remembers, the single pilot does not**, and nothing the player does changes a band. Do not change this without asking Chris (design, sec. 2.3).

## 3. The bands

Every ship made from the game's plain pirate template belongs to the band of its place, also the pirates of errands. **The names are ours, and only a first proposal.**

| Band | Where | Rival |
| --- | --- | --- |
| Druello's Marauders | Where the game's Druello Pirates rule | The Grey Lanterns |
| The Grey Lanterns | Around Sol, and other areas | Druello's Marauders |
| The Ash Runners, the Ninth Toll | Areas of about 16 light years | Each other |
| The Kestrel Company, the Cold Tide | Areas of about 16 light years | Each other |

The area follows from the position of the star, so it is the same in every game. Independent worlds have no common opinion.

## 4. What pirates do because of it

| Standing | Name | They |
| --- | --- | --- |
| -100 to -50 | Enemy | Attack on sight, also with an empty hold. No toll, and no scavenger or raiders |
| -49 to -10 | Unwelcome | Ask for three quarters of the goods, up to 30 t |
| -9 to 9 | Stranger | As before: half, up to 20 t |
| 10 to 39 | Known | Ask for a quarter, up to 10 t |
| 40 to 100 | Friend | Let you pass, and say hello once for each arrival |

A pirate that a mission sends still comes to a friend, because the mission said so. It then asks for a quarter. With a deal ([cs18](cs18-alliances.md)) it lets you pass.
**A faction's opinion has no effect yet.** Prices, hunters, warnings and goods for friends are later steps of the design.

## 5. The copilot and the screen

- `standing_here` in `status` gives the band and the faction of the place. With `all`, `standing` lists every group with its reasons.
- Each change is told in one line. When the name of the standing changes, or a friend calls, the AI's wait ends.
- The window has a list, "What they think of you". It takes the place of the chat while it is open. Combat practice does not show it.
- The handbook page `law-and-danger.md` has the rules for the captain.

## 6. The files

| File | Holds |
| --- | --- |
| `data/modules/Pirates.lua` | Upstream's. One hook: enemies attack on sight |
| `data/modules/Standing/Standing.lua`, `data/lang/module-standing/en.json` | The bands, the number, the reasons |
| `data/modules/TollTakers/TollTakers.lua` | Of cs11. The size of the toll |
| `data/modules/PirateTypes/PirateTypes.lua` | Of cs12. Friends pass, enemies are not talked to, a pirate that runs is reported |
| `data/modules/AIBridge/AIBridge.lua`, `copilot/src/server.ts` | Of cs03. Sec. 5 |

## 7. Tests

In hidden test copies, 2026-12-28:

| Tried | Result |
| --- | --- |
| Toll paid as a stranger, 8 t of computers on board | 4 t asked. Standing 0 to 2 |
| Then fire first on that ship, then destroy it | 2 to -13, "Unwelcome", then -38. The rivals +5, the Solar Federation +2 |
| The next toll taker, 12 t on board | 9 t asked |
| A pirate that runs, left alone for two minutes | -38 to -33 |
| The reputation of the game rises by 2 | +4 with the Solar Federation |
| Save and load | All values and reasons were kept |
| News, with the deeds moved to another star system | 0 here. After 11 days -33 here too |
| 95 days later | -38 had become -35 |
| Gliese 667 (law 0.98) as an enemy, 8 t on board | Four pirates set out to attack |
| Gliese 667 as a friend, 8 t on board | One said hello, and none attacked |
| The list in the window | Seen in a screenshot |

**Helped by hand:** the shots, the destroyed ship, the running pirate, the time that passed, the arrival and the levels in Gliese 667 were made by test commands.
**Not tested:** a real fight or mission that changes the number, a pirate that runs by itself, the police, a real AI captain.

`CustomCodeBuildScripts/tests/first-shot.sh` destroys three ships of a band with real shots (B-422, [issue 474](https://github.com/mrchriswanderson/pioneer/issues/474)): one that had begun
to attack, a peaceful one that is hit first and destroyed later, and a peaceful one that the very first hit destroys. With r3.2 the first counts a first shot too, and the second counts it twice. With the correction all three are right.

## History

| When | What |
| --- | --- |
| 2027-01-01 | B-422: whoever destroys a pirate that attacked no longer loses 15 points for a "first shot" as well. |
| 2026-12-28 | First version. |
