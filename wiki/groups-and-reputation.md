---
name: groups-and-reputation
description: "What each band of pirates and each faction thinks of the player, what changes it, and what it does. New in r3 of this fork."
metadata:
  status: current
  title: "Groups and reputation"
  source: "https://github.com/mrchriswanderson/pioneer"
  written: 2026-12-29
  license: CC-BY-SA-3.0
---

# Groups and reputation

> **This page is about our fork, from release r3 on,** not about the original Pioneer. It is not a copy from the official wiki. Please do not report problems with
> these parts to the Pioneer team.

Each band of pirates and each faction has its own opinion of you, from -100 to 100. It starts at 0.

**Where to see it:** open **What they think of you** in the AI copilot window. It shows the number and the last three reasons. You need no AI for this.

The reputation of the original game is still there, and its missions still use it. The opinions are a second, separate thing.

## What changes it

| What you do | Their opinion |
| --- | --- |
| Pay a toll to a pirate | +2, but never more than 15 in all from tolls |
| Let a pirate go that runs: no shot at it for two minutes | +5 |
| Finish an errand for a band | +5 |
| Fail an errand for a band | -5 |
| Fire first at one of them | -15 |
| Destroy one of them, also when it attacked you | -25 |
| Break a deal | -40 |

- **Rivals like it.** Destroy a pirate, and its band's rivals think 5 better of you. The faction of the place thinks 2 better of you.
- **Missions count for the faction.** A finished mission gives +3 to +8 with the faction of the place, and a failed one -3. Errands for pirates do not count here.
- **The police belong to the faction.** Firing first at a police ship costs 15, and destroying one 25.
- **News travels by ship.** In the same star system they know at once. Elsewhere they hear of it after ten days.
- **Old deeds fade** by one point in 30 days.

## What pirates do because of it

| Opinion | You are | They |
| --- | --- | --- |
| -100 to -50 | Enemy | Attack on sight, even when your hold is empty |
| -49 to -10 | Unwelcome | Ask for a higher toll: three quarters of your best goods, at most 30 t |
| -9 to 9 | Stranger | Ask for half, at most 20 t, or attack |
| 10 to 39 | Known | Ask for a quarter, at most 10 t, or attack. You can buy [free passage](deals-with-pirates.md) |
| 40 to 100 | Friend | Let you pass and say hello. You can become allies |

Known is not safe: only friends and those with a deal are left alone. A pirate that a dangerous mission sends also comes to a friend, and then asks for a quarter.

## What factions do because of it

**Nothing yet.** The game counts what a faction thinks of you, but it has no effect in r3. Prices, police and missions do not change because of it.

## The bands

| Band | Where | Rivals |
| --- | --- | --- |
| Druello's Marauders | Where the Druello Pirates rule | The Grey Lanterns |
| The Grey Lanterns | Around Sol, and in other areas | Druello's Marauders |
| The Ash Runners | Areas of about 16 light years | The Ninth Toll |
| The Ninth Toll | Areas of about 16 light years | The Ash Runners |
| The Kestrel Company | Areas of about 16 light years | The Cold Tide |
| The Cold Tide | Areas of about 16 light years | The Kestrel Company |

The band remembers you, the single pilot does not. Independent worlds have no opinion together.
