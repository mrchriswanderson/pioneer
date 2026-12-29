---
name: cs22-fight-tuning
description: Change set cs22 -- a script that measures fights, and the strength of pirates, allies and the mask after ships turn in a new way. Read it before you change anything that decides fights.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-28
---

# cs22: fights are measured, and tuned

| | |
| --- | --- |
| **Change set** | cs22 |
| **Work item** | B-114 |
| **Status** | `COMMITTED` |
| **Touches** | `src/Ship.h`, `src/Ship.cpp`, `src/lua/LuaShip.cpp`, `data/meta/CoreObject/Ship.meta.lua` |

> **Newer numbers:** [cs26](cs26-fight-tuning-2.md) changed the strengths again, after pilots learned to dodge. The script of sec. 2 is current.

## 1. Why

Pirates, allies and masks ([cs11](cs11-danger-on-the-way.md) to [cs18](cs18-alliances.md)) had numbers that nobody had measured, and [cs16](cs16-ship-turning.md) changed how every ship
turns. The goal: a starter ship beats weak pirates, strong ones are worth fleeing or paying, and allies really help. The numbers are a first version for Chris to judge.

## 2. Measuring

```bash
CustomCodeBuildScripts/measure-fights.sh --rounds 10
```

It flies every kind of fight in a hidden copy of the game, many at once, and prints tables like those in sec. 4. The player's ship is flown by the fight autopilot. **Run it again after a
change of turning, weapons, pilots or pirates.** `--only decisions` shows in 15 seconds what pirates decide when they see you, and `--only "3 raiders"` flies only these fights.

- The strengths come from the game's own tables, so the script measures what is really played.
- "Open" means: no winner after 300 seconds.
- With 10 rounds, a number may be off by 20 points or more. Only big differences mean something.

## 3. What changed

| What | Before | Now |
| --- | --- | --- |
| Pirates of dangerous missions, middle | Threat 18 to 28 | 15 to 23 |
| The same, high | 28 to 45 | 24 to 40 |
| The same, low | Any pilot, also an ace | No better than a regular pilot |
| Allies who come | Threat 15 to 40, regular pilots, from 15 to 25 km | Threat 25 to 45, veterans, from 5 to 8 km |
| A raider that an ally hits | Went on shooting at you | Fights that ally first, once |
| Raiders stay away | When four have less than 25% | When four have less than 50% |
| Practice fights | Pilots for threat 45 | For threat 30 |
| Ships that come to fight | Some without a gun, all with empty shields | At least the smallest gun, and full shields |
| Mining cannons | A scan did not count them as guns | They count. They do hit ships |
| A suspected mask | False and true values counted the same | The false ones count 70% |
| The mask "lion" and a simple scanner | It saw nothing of the mask | It sees something big, but is not sure |

- "Ships that come to fight" are raiders that join, allies, both ships of an ally's call, and the pirates of missions. `CombatPilots.ready` does it. A new ship needs four minutes to
  charge its shields, and until now most fights were over before that. The new call `ship:SetShieldsPercent(percent)` is the C++ part of this change set.
- **Why allies come from so near:** the fight autopilot flies very slowly up to an enemy that is far away (B-117). From 15 km, the fight was over before they came.

## 4. Before and after

Won / lost / open. Before: 8 rounds. Now: 10 rounds. Both with cs16, without cs23.

| A starter ship against | Before | Now |
| --- | --- | --- |
| Pirate of danger low | 100% / 0% / 0% | 100% / 0% / 0% |
| Pirate of danger middle | 38% / 38% / 25% | 90% / 10% / 0% |
| Pirate of danger high | 13% / 63% / 25% | 30% / 30% / 40% |
| Pirate where there is no law, threat 45-75 | 13% / 25% / 63% | 0% / 50% / 50% |
| Pirate where there is no law, threat 75-110 | 13% / 63% / 25% | 0% / 50% / 50% |
| Scavenger | 100% / 0% / 0% | 100% / 0% / 0% |
| 2 raiders | 63% / 25% / 13% | 70% / 30% / 0% |
| 3 raiders | 0% / 75% / 25% | 0% / 20% / 80% |
| 4 raiders | 13% / 25% / 63% | 0% / 50% / 50% |
| 3 raiders, and 1 ally | 0% / 50% / 50% | 10% / 30% / 60% |
| 3 raiders, and 2 allies | 0% / 0% / 100% | 70% / 20% / 10% |
| 3 raiders, and 3 allies | 50% / 13% / 38% | 80% / 0% / 20% |

| A better ship against | Before | Now |
| --- | --- | --- |
| Pirate of danger low | 100% / 0% / 0% | 100% / 0% / 0% |
| Pirate of danger middle | 75% / 25% / 0% | 100% / 0% / 0% |
| Pirate of danger high | 75% / 25% / 0% | 80% / 20% / 0% |
| Pirate where there is no law, threat 45-75 | 75% / 25% / 0% | 90% / 10% / 0% |
| Pirate where there is no law, threat 75-110 | 38% / 63% / 0% | 50% / 50% / 0% |
| Scavenger | 100% / 0% / 0% | 100% / 0% / 0% |
| 2 raiders | 63% / 25% / 13% | 100% / 0% / 0% |
| 3 raiders | 0% / 38% / 63% | 20% / 0% / 80% |
| 4 raiders | 13% / 13% / 75% | 40% / 10% / 50% |

| Practice against | Before | Now |
| --- | --- | --- |
| One weak pirate | 100% / 0% / 0% | 100% / 0% / 0% |
| One strong pirate | 13% / 88% / 0% | 20% / 80% / 0% |
| Three weak pirates | 38% / 0% / 63% | 40% / 10% / 50% |
| A pirate with missiles | 100% / 0% / 0% | 100% / 0% / 0% |
| A scavenger | 100% / 0% / 0% | 100% / 0% / 0% |
| Three raiders | 100% / 0% / 0% | 90% / 10% / 0% |
| A ship that may bluff | 75% / 25% / 0% | 30% / 70% / 0% |

- **Weak pirates can be beaten, strong ones are worth fleeing or paying.** That is the goal of sec. 1.
- **Two or three allies decide a fight. One does not:** against three raiders, a single ally changed little (10 rounds). An earlier run of 16 rounds gave 13% alone, 25% with one, 63% with
  two and 75% with three.
- **Four raiders are often a draw.** They come near slowly (B-117), so there is time to flee.
- "Practice: a ship that may bluff" is one of three ships by chance, so its number says little.

## 5. What pirates decide when they see a mask

The player's ship is whole. Scavengers: how many of 100 attack at once. The others wait for a weak moment. Raiders: how many ships come, on average.

| | No mask | Lion | Lamb |
| --- | --- | --- | --- |
| Scavengers, before: starter ship | 20 | 42 | 68 |
| Scavengers, now: starter ship | 28 | 28 | 100 |
| Scavengers, now: starter ship with 50% hull | 57 | 28 | 100 |
| Scavengers, now: better ship | 28 | 7 | 100 |
| Raiders, before: starter ship | 2.3 | 2.2 | 2.0 |
| Raiders, now: starter ship | 2.2 | 2.5 | 2.0 |
| Raiders, now: better ship | 2.5 | 2.8 | 2.0 |

- Before, a lion attracted scavengers, which is the wrong way round. Now it helps a damaged ship and a better ship. It changes nothing for a whole starter ship.
- **Against raiders, a lion still does not help:** they come with more ships. In this test they never stayed away, also with the new limit of 50%. Whether that is good play is for Chris to
  judge.

## 6. Tests

With cs23, in hidden test copies: raiders attacked, allies arrived 5 to 8 km away with full shields, a raider that an ally hit turned on that ally once, and a game saved in the middle of
it went on after loading. `test-mac.sh` and the copilot's tests pass.

**Not tested:**

- A person at the controls. All fights were flown by the autopilot, which flies the same way at every level of the player.
- **The numbers with [cs23](cs23-thruster-placement.md)**, which came into master after this measurement. The dodging fix (cs25, B-117) will change all fights, so the next measuring and
  tuning comes after it.

## 7. The files

| File | Holds |
| --- | --- |
| `CustomCodeBuildScripts/measure-fights.sh`, `CustomCodeBuildScripts/measure/MeasureFights.lua` | The measuring. The second file is only copied into the test game |
| `src/Ship.h`, `src/Ship.cpp`, `src/lua/LuaShip.cpp`, `data/meta/CoreObject/Ship.meta.lua` | Upstream's. Setting the shields |
| `data/modules/CombatPilots/CombatPilots.lua` | `ready` and `atMost` |
| `data/modules/PirateTypes/PirateTypes.lua`, `data/modules/Alliances/Alliances.lua`, `data/modules/StoryMissions/StoryMissions.lua` | Strengths, and raiders who turn on an ally |
| `data/modules/AIBridge/Scan.lua`, `data/modules/AIBridge/Practice.lua` | The mask, the mining cannons, the practice pilots |

## History

| When | What |
| --- | --- |
| 2026-12-28 | First version. |
