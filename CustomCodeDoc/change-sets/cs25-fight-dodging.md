---
name: cs25-fight-dodging
description: Change set cs25 -- the fight autopilot keeps its choices, dodges in bursts, stops its drift between them, and holds a distance where guns hit. Read it before you change how AI pilots fly in a fight, or merge upstream's autopilot.
metadata:
  status: current
  owner: Chris
  written: 2026-12-28
---

# cs25: pilots that really dodge

| | |
| --- | --- |
| **Change set** | cs25 |
| **Work item** | B-117 |
| **Status** | `COMMITTED` |
| **Touches** | `src/ShipAICmd.h`, `src/ShipAICmd.cpp`, `src/FightDistance.h`, `src/test/TestFightDistance.cpp` |
| **Builds on** | [cs08](cs08-scan-and-pilots.md), the skill of pilots; [cs16](cs16-ship-turning.md) and [cs23](cs23-thruster-placement.md), turning; [cs22](cs22-fight-tuning.md), how fights are measured |

## 1. Why

Chris, 2026-12-28: "More important the physics need to be part of the fighter and fighting design." Chris chose r3 for this fix.

A pilot decided every few seconds to dodge, or to come nearer, but the ship thrusted for one step only. `AICmdKill` read its last choice back from the thrusters, and there it was lost,
in three ways:

- **Cleared:** upstream's commit 15158c611 (May 2026) clears the thrusters in every step at normal speed.
- **Scaled down again and again:** what is read back is already cut to what the crew can stand, and is cut again in every step. An empty `coronatrix` keeps 29% each time, so almost nothing is
  left after three steps, at any time speed. Found by reading the code.
- **Refused:** while a ship has more than 8 degrees to turn, the same commit allows no thrust at all.

## 2. What a pilot does now

All of it is in `AICmdKill::TimeStepUpdate`.

- **Keeps the choice** in the command itself. It is not saved: after loading a game, the pilot decides anew.
- **Dodges** for 1.5 to 3.5 seconds (`DODGE_MIN`, `DODGE_MAX`), then pauses. **The numbers to change** when ships should dodge more or less. A good pilot makes shorter pauses.
- **Stops the drift** to the side between two dodges (`STOP_DRIFT`). Without it, both ships drift about and nobody can aim.
- **Holds a distance** of 0 to 750 m, looks at it in every step, and thrusts for it only when the target is within 45 degrees of the bow (`IN_VIEW`).
- **Never thrusts away from a target that is too far off** (B-434, [issue 492](https://github.com/mrchriswanderson/pioneer/issues/492)). Upstream adds the target's acceleration to the ship's own braking. When a target flew past and then
  braked toward the ship, harder than the ship's reverse engine can, the sum was negative, and the ship thrust backward, out of the distance where it hits. Now it always counts on a quarter of its own braking
  (`LEAST_BRAKING` in `src/FightDistance.h`, with a unit test). The test `fight-follow` flies it.
- **Thrusts while it turns,** and pitches and yaws at the same time. Only in the fight itself: the flight to a target further than 16 km, docking and travel are as upstream made them.

## 3. Tests (2026-12-28, hidden test copies on a Mac, normal game speed, sped up from outside)

The same 72 pairs of ships, guns, loads and pilots in each row. What happens in the fight is still partly chance.

| Pilots | Open after 5 minutes | Half of the fights end within | Seconds with a hit | Mean distance |
| --- | --- | --- | --- | --- |
| Before, two runs | 6 of 70, 2 of 72 | 85 s | 41%, 50% | 2.0 km, 2.6 km |
| Keep the whole choice, dodge 0.5 to 1.5 s | 41 of 72 | 300 s | 11% | 1.4 km |
| The same, and stop the drift | 5 of 72 | 34 s | 37% | 0.9 km |
| The same, and thrust only with the target in view | 2 of 72 | 29 s | 38% | 1.0 km |
| The same, dodge 1 to 2.5 s | 4 of 72 | 39 s | 36% | 1.0 km |
| **The same, dodge 1.5 to 3.5 s: in the game**, two runs | 7 of 72, 4 of 72 | 43 s, 39 s | 31%, 33% | 0.9 km |

- **Goal:** at most 1 in 4 fights open after 5 minutes. Reached.
- **Nobody wins by ramming.** Of 68 fights that ended, two ended nearer than 250 m, and in both the loser was nearly destroyed before.

**All kinds of fights,** 10 each, with `CustomCodeBuildScripts/measure-fights.sh`, for the player's ship flown by the autopilot. Only 8 of 280 were open after 5 minutes. The table in
[cs22](cs22-fight-tuning.md) sec. 4 is from before cs23 and cs25. The numbers of the pirates are not tuned to this yet.

| Fight | Won | Lost | Open | Seconds to win |
| --- | --- | --- | --- | --- |
| starter, pirate of danger low, threat 10-18 | 100% | 0% | 0% | 36 |
| starter, pirate of danger middle, threat 15-23 | 100% | 0% | 0% | 67 |
| starter, pirate of danger high, threat 24-40 | 60% | 20% | 20% | 86 |
| starter, pirate where there is no law, threat 45-75 | 40% | 40% | 20% | 210 |
| starter, pirate where there is no law, threat 75-110 | 30% | 50% | 20% | 208 |
| starter, scavenger | 100% | 0% | 0% | 30 |
| starter, 2 raiders | 80% | 20% | 0% | 57 |
| starter, 3 raiders | 40% | 60% | 0% | 115 |
| starter, 4 raiders | 40% | 50% | 10% | 95 |
| better, pirate of danger low, threat 10-18 | 100% | 0% | 0% | 27 |
| better, pirate of danger middle, threat 15-23 | 100% | 0% | 0% | 30 |
| better, pirate of danger high, threat 24-40 | 100% | 0% | 0% | 44 |
| better, pirate where there is no law, threat 45-75 | 80% | 20% | 0% | 91 |
| better, pirate where there is no law, threat 75-110 | 90% | 10% | 0% | 103 |
| better, scavenger | 100% | 0% | 0% | 23 |
| better, 2 raiders | 70% | 30% | 0% | 42 |
| better, 3 raiders | 80% | 20% | 0% | 86 |
| better, 4 raiders | 70% | 30% | 0% | 87 |
| starter, 3 raiders, and 1 ally | 40% | 50% | 10% | 111 |
| starter, 3 raiders, and 2 allies | 80% | 20% | 0% | 94 |
| starter, 3 raiders, and 3 allies | 100% | 0% | 0% | 91 |
| practice: One weak pirate | 100% | 0% | 0% | 53 |
| practice: One strong pirate | 30% | 70% | 0% | 36 |
| practice: Three weak pirates | 100% | 0% | 0% | 105 |
| practice: A pirate with missiles | 100% | 0% | 0% | 29 |
| practice: A scavenger | 100% | 0% | 0% | 24 |
| practice: Three raiders | 100% | 0% | 0% | 87 |
| practice: A ship that may bluff | 30% | 70% | 0% | 34 |

**All kinds of fights before and after B-434,** 2027-01-01, 20 each, 540 before and 540 after:

| | Won | Lost | Open | Seconds to win, mean of the 27 kinds |
| --- | --- | --- | --- | --- |
| Before | 376 (70%) | 148 (27%) | 16 (3%) | 79 |
| After | 393 (73%) | 136 (25%) | 11 (2%) | 73 |

So fights stay about as even, and end a little sooner. With 20 fights of a kind, one kind can differ by 20 points by chance alone.

**Not tested:** a gunfight flown by a person, and a fight with time running faster.

## History

| When | What |
| --- | --- |
| 2027-01-01 | The ship follows a target that flies off and brakes (B-434). |
| 2026-12-28 | First version. |
