---
name: cs11-danger-on-the-way
description: Change set cs11 -- the toll taker, a pirate who asks for cargo before shooting, and missions that a pirate may disturb. Read it before you change TollTakers.lua, the hook in Pirates.lua, or dangerous errands.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-26
---

# cs11: danger on the way

| | |
| --- | --- |
| **Change set** | cs11 |
| **Work items** | B-089, B-090 |
| **Release** | r2 (Chris, 2026-12-26) |
| **Status** | `LIVE-VERIFIED` |
| **Touches** | Upstream's `data/modules/Pirates.lua`, two lines. New: see sec. 5 |
| **Related** | [The design](../2026-12-26-pirates-alliances-and-deception.md) sec. 8.1 and 8.2, [cs03](cs03-ai-bridge.md), [cs07](cs07-story-missions.md) |

## 1. Why

Every pirate of the game shoots at once, and only where the law is weak. Chris wants fights with choices, and danger inside one star system.

## 2. The toll taker

It flies to the player and calls from 30 km away: "20 t of your computers, and we never met. You have two minutes."

| The player | The pirate |
| --- | --- |
| Drops the cargo | Leaves for good, as long as nobody shoots at it |
| Waits two minutes, gets 150 km away, or shoots at it | Attacks |
| Docks | Gives up, also in the middle of an attack |

- **It asks for half** of the goods that are worth the most, at most 20 t. Never rubbish or illegal goods: dropping those is a crime. An empty hold makes it leave.
- **It counts what is on board**, so the game's own cargo list pays it as well as our button does.
- **Who is one:** about one in three of the game's waiting pirates (`TollTakers.meets`, asked by `Pirates.lua`), at most one per arrival in a star system.
- **How it leaves:** it flies to the planet, moon or star that lies best on the other side from the player (`TollTakers.leave`). The game's own "enter orbit" ends at
  once for a ship that is in orbit already.
- It is saved with the game, also in the middle of the two minutes.

## 3. Dangerous errands

A mission file or an AI may say `"dangerous": true`. **It only writes the words. The game sets the rest,** when the advert is made:

| Danger | How many | A pirate comes | Its strength | Pay | Sealed crates on board |
| --- | --- | --- | --- | --- | --- |
| Low | 40% | 35% | 10 to 18 | 1.5 times, and $100 | 1 t |
| Middle | 35% | 60% | 20 to 32 | 2 times, and $250 | 2 t |
| High | 25% | 85% | 35 to 55 | 3 times, and $500 | 4 t |

The strength is the game's own number for a ship. The numbers are ours, and were measured and changed with [cs22](cs22-fight-tuning.md) and [cs26](cs26-fight-tuning-2.md).

- The advert, the client's words, the answer about danger and the mission screen all name the danger. Accepting is refused when the hold is too full.
- **The pirate** waits on the longest way, 3,000 to 20,000 km after the station and never within 100 km of one. Half of them are toll takers. The others start
  4 to 7 km away, because a ship under full thrust leaves one behind that starts at 20 km.
- **Crates missing at the last stop:** the mission fails, without pay, and the reputation falls.
- One stop must be farther away than a million kilometers. Otherwise there is no open space for a pirate, and the errand goes to another board.

## 4. What the copilot gets

- `status` and `wait` show `pirate_demands`: ship, goods, tons, seconds left, and the choices. The demand ends a wait.
- `fight` with `drop_cargo` pays. It asks the player first, unless the AI bought that cargo by itself. The window shows the demand with a **Drop it** button.
- Adverts carry `danger`, and a dangerous mission always needs the player's Yes.
- The practice fight `toll`: the strong pirate, 6 t of computers on board, and the new result `paid`.

## 5. The files

| File | Holds |
| --- | --- |
| `data/modules/Pirates.lua` | Upstream's. The hook |
| `data/modules/TollTakers/TollTakers.lua`, `data/lang/module-tolltakers/en.json` | The toll taker and its words |
| `data/missions/errands/fever-medicine.json`, `data/missions/errands/the-other-violin.json`, `data/missions/errands/bees-for-the-dome.json`, `data/missions/errands/captains-table.json` | Four dangerous errands |
| `data/modules/StoryMissions/StoryMissions.lua`, `data/modules/StoryMissions/Check.lua`, `data/lang/module-storymissions/en.json`, `copilot/src/missions.ts` | Of cs07. Dangerous errands |
| `data/modules/AIBridge/AIBridge.lua`, `data/modules/AIBridge/Practice.lua`, `copilot/src/server.ts` | Of cs03. Sec. 4 |

## 6. Tests

In hidden test copies, 2026-12-26:

| Tried | Result |
| --- | --- |
| Practice: pay | The pirate left, result `paid` |
| Practice: run to a station; wait two minutes | It attacked when the time was up. The ship that ran reached the station with 100% hull |
| Practice: attack it | It fought back at once |
| A mission with a toll taker, paid after the player's Yes | 1 t dropped. At the stop the client missed the crates: failed, no pay |
| Save and load while it waited | The demand and its time went on |
| Dock while a mission pirate attacks | It turned away and left |
| A mission pirate who shoots at once | It fired, fell behind, and came back several times. The ship was not hit |
| Jump to a lawless system with 11 t of computers, and stay near the planet | A toll taker came by itself, asked for 6 t, and left after **Drop it** |
| A separate Claude Code as captain Wren, told to look at one of the jobs and to take it if it is worth it | It named the danger, took the job after a Yes, told the player to pay, run or fight with the chance to win, ran twice, delivered in London with 100% hull, and was paid $220 |
| Pay in orbit around Mars, outside practice (B-091, 2026-12-28) | Before the fix: no order, 2 km away. After it: 111 km away after 90 s |
| Dock at a ground station with a pirate behind the ship (2026-12-28) | It turned away from 34 km, and was 302 km away after 5 minutes |

**In these tests the mission's pirate was placed by hand**, because it does not always come. **Not tested:** a cargo larger than 40 t, and
an AI that writes a dangerous mission.

## History

| When | What |
| --- | --- |
| 2026-12-28 | B-091: a paid pirate really leaves. |
| 2026-12-26 | First version. |
