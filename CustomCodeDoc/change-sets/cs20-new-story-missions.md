---
name: cs20-new-story-missions
description: Change set cs20 -- story missions to another star, with cargo, with the client as a passenger, or for a band of pirates, and more kinds of pirates on the way. Read it before you change StoryMissions.lua or Check.lua, or add a mission file that uses these fields.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-28
---

# cs20: new kinds of story missions

| | |
| --- | --- |
| **Change set** | cs20 |
| **Work item** | B-098 |
| **Status** | `COMMITTED`, for r3 |
| **Files touched** | Sec. 5. None of upstream's |
| **Related** | [The design](../2026-12-28-new-story-missions.md), [cs07](cs07-story-missions.md), [cs11](cs11-danger-on-the-way.md), [cs15](cs15-standing.md), [cs18](cs18-alliances.md) |

## 1. New fields of an errand

They are optional, can be combined, and are the same for a file and for the AI. Old files and saved games go on working.

| Field | Meaning | Rules |
| --- | --- | --- |
| A stop with `"place": "star:near"` | A station of one of the five nearest inhabited stars, at most 15 light years away. `{star}` is its name | Only one. After it comes nothing, or `station:start`. The request must contain `{star}`. The ship needs a hyperdrive |
| `cargo` | `small`, `medium`, `large`: 2, 8 or 20 t of sealed crates | Refused when the hold is too full. Crates missing at the last stop: no pay |
| `passenger` | The client comes along to the last stop | Needs a free cabin. Without them on board at a stop: no pay |
| `on_the_way` | What the passenger says once, in open space. At most 400 characters | Only with `passenger` |
| `pirates` | The client works for the band of the place. `{band}` and `{rival}` are the names | Only on a board when the band's standing is 10 or more |

## 2. Pay and time

| | Pay | Time |
| --- | --- | --- |
| A way to another star | As a parcel in `DeliverPackage.lua`, by the light years | As there |
| Cargo | 1.1, 1.3 or 1.7 times, and $10 for each ton | |
| A passenger | 1.5 times, and $75 | |
| For pirates | 1.25 times | |

The numbers are a first version, for Chris to judge.

## 3. Danger

| Danger | Toll taker | Scavenger | Raiders | Only shoots |
| --- | --- | --- | --- | --- |
| Low | 50% | 30% | | 20% |
| Middle | 35% | 10% | 20% | 35% |
| High | 20% | | 40% | 40% |

- **How often** a pirate waits, its strength and the extra pay are as in cs11.
- **Scavengers and raiders look at the ship first.** When it is, or seems, too strong, they stay away. So a mask can help, or a bigger gun.
- **After a jump** the pirate comes 2 to 15 minutes after the arrival, never within 100 km of a station.
- On an errand for a band, it belongs to the band's rivals. A deal of free passage with them holds.

## 4. Standing, and the copilot

- An errand for a band changes only what they think of you: +5, or -5 when it fails. The game's own reputation does not change, so no law hears of it.
- The copilot always asks the player before it accepts one: "it is for pirates".
- The storyteller gets `possible_here`: other stars, free cabins, free space in the hold, and whether the pirates here would hire the pilot.

## 5. The files

| File | Holds |
| --- | --- |
| `data/modules/StoryMissions/StoryMissions.lua`, `data/modules/StoryMissions/Check.lua`, `data/modules/StoryMissions/Bridge.lua`, `data/lang/module-storymissions/en.json` | Of cs07 |
| `data/missions/errands/letter-by-hand.json`, `data/missions/errands/two-halves-of-a-map.json`, `data/missions/errands/snow-for-the-school.json`, `data/missions/errands/grandmother-goes-to-sea.json`, `data/missions/errands/witness-without-a-name.json`, `data/missions/errands/a-cake-for-the-captain.json`, `data/missions/errands/medicine-for-the-wrong-side.json`, `data/missions/errands/engine-for-a-stranded-ship.json` | Eight new errands |
| `data/modules/Standing/Standing.lua`, `data/lang/module-standing/en.json` | Of cs15. Two new reasons |
| `data/modules/AIBridge/AIBridge.lua`, `copilot/src/missions.ts` | Of cs03 and cs07 |
| `src/test/TestStoryMissions.cpp` | Of cs07. The new rules |

## 6. Tests

**Unit tests:** every mission file, nine new kinds of bad missions, and one good mission that uses everything.

**In hidden test copies, 2026-12-28:**

| Tried | Result |
| --- | --- |
| A passenger to a station on the ground | The cabin was taken, the last message came, paid, the cabin was free again |
| 8 t of cargo | On board, then gone at the stop. Paid |
| 20 t for a ship with 16 t of space | Refused with the reason |
| For pirates, as a stranger and at 15 | Not offered. Then offered, the player was asked, done: 15 to 20, reputation unchanged |
| To Barnard's star and back, saved and loaded there | Both messages, paid after the return |
| A passenger, danger, another star | They spoke once. After the jump a scavenger came and followed |
| The passenger is not on board at the stop | No pay, reputation -0.5 |
| Raiders on the way for a band | One came, judged the armed ship as too strong, and left. Delivered |
| Missions of the AI, checked by the game: good and bad | Pay and time, or the reason |

**A mistake found this way:** a ship with an empty hyperdrive tank was not offered another star. Now the engine counts, not the tank.

**Helped by hand:** the test put the ship at each station, started the jumps, chose the danger and the kind of pirate, and set the standing.
**Not tested:** a real AI as the storyteller or the captain, a raider or toll taker who attacks on such a mission, the mission screen.

## History

| When | What |
| --- | --- |
| 2026-12-28 | First version. |
