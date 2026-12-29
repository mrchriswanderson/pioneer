---
name: cs26-fight-tuning-2
description: Change set cs26 -- the strength of pirates and allies, tuned again after pilots learned to dodge. Read it before you change how strong pirates or allies are.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-28
---

# cs26: pirates and allies, tuned for pilots who dodge

| | |
| --- | --- |
| **Change set** | cs26 |
| **Work item** | B-114 |
| **Status** | `COMMITTED` |
| **Touches** | None of upstream's files |
| **Builds on** | [cs22](cs22-fight-tuning.md), whose script measures the fights, and [cs25](cs25-fight-dodging.md), which changed them |

## 1. Why

With cs25, pilots dodge, fight at about 1 km, and half of the fights end within 40 seconds. Pirates became easier to beat, and one ally changed nothing. The goal is still that of cs22:
weak pirates can be beaten in a starter ship, strong ones are worth fleeing or paying, and allies really help.

## 2. What changed

| What | With cs22 | Now |
| --- | --- | --- |
| Pirates of dangerous missions, middle | Threat 15 to 23 | 20 to 32 |
| The same, high | 24 to 40 | 35 to 55 |
| Raiders that join | Threat 10 to 35 | 15 to 40 |
| Allies who come | One to three, threat 25 to 45, from 5 to 8 km | Two or three, threat 30 to 50, from 2 to 4 km |
| When allies arrive | Raiders go on shooting at you until an ally hits them | One raider for each ally turns on it at once. At least one stays with you |
| Practice fights | Pilots for threat 30 | For threat 20 |

**Why never a single ally:** in 24 fights each against three raiders, a starter ship won 33% alone and 42% with one ally. That may be chance. With two it won 71%.

## 3. Before and after

Won / lost / open after 5 minutes. The player's ship is flown by the autopilot. Before: cs25 with the numbers of cs22, 10 fights each. With 10 fights a number may be off by 30 points.

| Fight | Before | Now | Fights now |
| --- | --- | --- | --- |
| starter, pirate of danger low | 100% / 0% / 0% | 100% / 0% / 0% | 16 |
| starter, pirate of danger middle | 100% / 0% / 0% | 50% / 44% / 6% | 16 |
| starter, pirate of danger high | 60% / 20% / 20% | 38% / 50% / 13% | 16 |
| starter, pirate where there is no law, threat 45-75 | 40% / 40% / 20% | 10% / 70% / 20% | 10 |
| starter, pirate where there is no law, threat 75-110 | 30% / 50% / 20% | 40% / 40% / 20% | 10 |
| starter, scavenger | 100% / 0% / 0% | 100% / 0% / 0% | 10 |
| starter, 2 raiders | 80% / 20% / 0% | 70% / 30% / 0% | 10 |
| starter, 3 raiders | 40% / 60% / 0% | 33% / 67% / 0% | 24 |
| starter, 4 raiders | 40% / 50% / 10% | 20% / 80% / 0% | 10 |
| better, pirate of danger low | 100% / 0% / 0% | 100% / 0% / 0% | 16 |
| better, pirate of danger middle | 100% / 0% / 0% | 100% / 0% / 0% | 16 |
| better, pirate of danger high | 100% / 0% / 0% | 75% / 25% / 0% | 16 |
| better, pirate where there is no law, threat 45-75 | 80% / 20% / 0% | 90% / 10% / 0% | 10 |
| better, pirate where there is no law, threat 75-110 | 90% / 10% / 0% | 60% / 40% / 0% | 10 |
| better, scavenger | 100% / 0% / 0% | 100% / 0% / 0% | 10 |
| better, 2 raiders | 70% / 30% / 0% | 100% / 0% / 0% | 10 |
| better, 3 raiders | 80% / 20% / 0% | 60% / 40% / 0% | 10 |
| better, 4 raiders | 70% / 30% / 0% | 50% / 50% / 0% | 10 |
| starter, 3 raiders, and 1 ally | 40% / 50% / 10% | 42% / 54% / 4% | 24 |
| starter, 3 raiders, and 2 allies | 80% / 20% / 0% | 71% / 25% / 4% | 24 |
| starter, 3 raiders, and 3 allies | 100% / 0% / 0% | 79% / 21% / 0% | 24 |
| practice: One weak pirate | 100% / 0% / 0% | 100% / 0% / 0% | 10 |
| practice: One strong pirate | 30% / 70% / 0% | 30% / 70% / 0% | 10 |
| practice: Three weak pirates | 100% / 0% / 0% | 100% / 0% / 0% | 10 |
| practice: A pirate with missiles | 100% / 0% / 0% | 100% / 0% / 0% | 10 |
| practice: A scavenger | 100% / 0% / 0% | 100% / 0% / 0% | 10 |
| practice: Three raiders | 100% / 0% / 0% | 100% / 0% / 0% | 10 |
| practice: A ship that may bluff | 30% / 70% / 0% | 60% / 40% / 0% | 10 |

- The row with one ally is only for comparison. The game sends two or three.
- Most rows without "danger" and without allies were flown before the last change of allies and missions, which does not touch them.
- **A mask that looks strong** now keeps scavengers away from a starter ship too: 8 of 100 attack instead of 20. Raiders still come with more ships (2.6 instead of 2.3 on average).

## 4. Tests

`test-mac.sh` passes. In a hidden test copy, two raiders attacked, two allies arrived 2.6 and 3.7 km away with full shields, and the nearer raider turned on them at once, while the other
one stayed with the player.

In the test fights all raiders start 8 km away. In the game the others join from about 100 km, so a real raid leaves more time to flee, pay, or fight them one after the other.

**Not tested:** a fight flown by a person.

## 5. The files

| File | Holds |
| --- | --- |
| `data/modules/Alliances/Alliances.lua` | How many allies come, how strong, how near |
| `data/modules/PirateTypes/PirateTypes.lua` | The raiders, and `helpCame`: who turns on the allies |
| `data/modules/StoryMissions/StoryMissions.lua` | The pirates of missions |
| `data/modules/AIBridge/Practice.lua` | The pilots of practice fights |
| `CustomCodeBuildScripts/measure/MeasureFights.lua` | The same rules in the test fights |

## History

| When | What |
| --- | --- |
| 2026-12-28 | First version. |
