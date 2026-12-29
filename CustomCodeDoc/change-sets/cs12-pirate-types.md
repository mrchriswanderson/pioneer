---
name: cs12-pirate-types
description: Change set cs12 -- the scavenger, who follows and strikes the weak, and the raiders, who come from several sides for the whole cargo. Read it before you change PirateTypes.lua or its hooks in Pirates.lua.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-28
---

# cs12: the scavenger and the raiders

| | |
| --- | --- |
| **Change set** | cs12 |
| **Work item** | B-078 |
| **Status** | `COMMITTED` on its branch, not in master before r2 is published |
| **Files touched** | Sec. 5 |
| **Related** | [Design](../2026-12-26-pirates-alliances-and-deception.md) sec. 2, [cs11](cs11-danger-on-the-way.md), [cs08](cs08-scan-and-pilots.md) |

## 1. Why

Pirates should differ in more than their ships: in what they want, whom they dare to attack, and what makes them give up. After the toll taker (cs11), these are the next two.

## 2. The two types

| | Scavenger | Raiders |
| --- | --- | --- |
| **Who** | Alone, in a small ship, a beginner | Two to four, regular pilots |
| **Comes when** | There is any cargo | There are 4 t or more |
| **Acts** | Follows at 15 to 40 km. Never calls. Watches for 45 s at least | The first one comes near, then the others join from different sides. All attack, and call for the whole cargo |
| **Decides by** | Its chance to win: from 60% it attacks, below 10% it leaves at once, between it waits up to 6 minutes for a weak moment | The same chance, for a group: the smallest group that wins with 60% comes. None comes when four have less than 25% (changed by [cs14](cs14-mask.md)) |
| **Gives up** | At the first hit while it follows. In a fight when its shields are gone, or without shields below 85% hull | When the hold is empty, or when half of them are destroyed |
| **Also** | Both give up when you dock or get 200 km away | |

- **What they see of the player comes only from `Scan.report`** (cs08), the scavenger with a target scanner, raiders with an advanced one. So a mask ([cs14](cs14-mask.md)) deceives them.
- **They are data:** the table `M.types` in `PirateTypes.lua` holds every number above. The numbers are ours and wait for real flights.
- **Nobody is told the type.** The copilot hears what a captain could see: "follows the ship, 28 km away, and does not answer calls", or "3 ships come nearer from different sides".
- Rubbish and illegal goods do not count as cargo, as for the toll taker.
- Raiders whose cargo is paid stay peaceful until somebody shoots at them. Ships that ran away stay away until the player leaves the system.

## 3. Where they come from

`Pirates.lua` asks `PirateTypes.meets` when a waiting pirate is about to attack. About one in four is a scavenger, if the ship's hull is 40 t or less, and one in
five a raider. Each type comes at most once per arrival in a star system. While one of these parties is busy with the player, the other pirates wait. The rest
stay as they were: a toll taker, or a pirate who shoots at once. **The Solar System still has no pirates of its own.** Pirates of missions do not use the types yet.

## 4. What the copilot gets

- `pirate_demands` in `status` shows the raiders too: how many ships, how many tons, and what ends the attack.
- `fight` with `drop_cargo` drops everything. It asks the player first, unless the AI bought all of it by itself. The window has a **Drop everything** button.
- Two practice fights: `scavenger`, in which your hull is at 50% so that you look weak, and `raiders`. A new result, `driven off`: they gave up or ran.

## 5. The files

| File | Holds |
| --- | --- |
| `data/modules/Pirates.lua` | Upstream's. Two hooks: a waiting pirate, and a pirate that is hit |
| `data/modules/PirateTypes/PirateTypes.lua`, `data/lang/module-piratetypes/en.json` | The types and their words |
| `data/modules/TollTakers/TollTakers.lua` | Of cs11. `busy()`, so that two parties never demand at once. |
| `data/modules/AIBridge/AIBridge.lua`, `data/modules/AIBridge/Practice.lua`, `copilot/src/server.ts` | Of cs03. Sec. 4 |

## 6. Tests

In hidden test copies, 2026-12-28:

| Tried | Result |
| --- | --- |
| Practice, scavenger, hull at 50%, order to fight | It followed, saw a chance of 63%, attacked after 45 s, and ran when its shields were gone |
| The same with a full hull | Chance 51%. It did not attack, and left when its patience was over (shortened to 10 s for the test). With the limit for "too strong" raised to 70% it left at once |
| A scavenger that is hit while it follows | It ran, and was 364 km away about a minute later, part of it at 10x time |
| Practice, raiders, cargo dropped | All three left, result `paid`. Each was more than 150 km away soon after |
| Practice, raiders, order to fight | One lost: they fought on. Two of three lost: the last one ran, result `driven off` |
| One raider sent from 170 km | Another one joined it, and both attacked an unarmed ship. A stronger chance for the pirate means fewer ships |
| Save and load in the middle of a raid | The raid and the demand went on |
| Dock during a raid | Both gave up |
| A lawless system (Gliese 667), cargo on board | A scavenger set out by itself. In another run a raider came, three more joined, and all four attacked |

**Helped by hand:** the arrival in the lawless system was played by a test command, and the share of the type was set to 100%. The hit on the follower and the docking were
test commands too. The planet's orbit makes the flight there long, so the scavenger's arrival was not waited for.

**Not tested:** a real jump with a hold full of cargo, a real AI captain in one of these fights, raiders who chase a ship that runs 200 km, and
a Yes to the question before a raid's cargo is dropped.

## History

| When | What |
| --- | --- |
| 2026-12-28 | Raiders choose their number by the chance of the group, and pirates without a gun are left out (cs14). |
| 2026-12-28 | First version. |
