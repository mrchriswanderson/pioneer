---
name: cs75-repair-parts
description: Change set cs75 -- hits and crashes damage ship parts, and a yard or people on board repair them. Read it before you change what damages a part, what a damaged part is worth, or how it is repaired.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs75: damaged parts, and their repair

| | |
| --- | --- |
| **Change set** | cs75 |
| **Work item** | B-312, step 4, [issue 266](https://github.com/mrchriswanderson/pioneer/issues/266) |
| **Status** | On a branch, on top of [cs67](cs67-fit-in-flight.md). Seen in a hidden game: the yard, the pages, and damage when the hull gets weaker. Real shots, and a repair by the crew, were not tried in the game yet |
| **Touches** | `data/modules/Equipment/Stats.lua`, `data/pigui/modules/station-view/06-shipRepairs.lua`, `data/pigui/modules/info-view/05-crew.lua` |
| **Files of ours** | `data/libs/PartHealth.lua`, `data/modules/CrewWork/PartDamage.lua`, `data/modules/CrewWork/PartMend.lua`, `data/modules/CrewWork/Rules.lua`, `data/modules/AIBridge/Parts.lua`, `data/modules/AIBridge/Crew.lua`, `data/lang/module-spareparts/en.json`, `copilot/src/server.ts` |
| **Related** | [The design](../2026-12-30-spare-parts.md), sec. 7 |

## 1. What the player sees

- After a hit or a crash the game says: "Radar is damaged: 72% left."
- The equipment pages show the condition. The place for it was there, and always said 100%.
- At a station, the repair page has a button for each damaged part, with the price.
- On the crew page there is a button for each damaged part, with the hours, the metal alloys and the names, or the reason why not.

## 2. The rules

All are proposed, and stand in `Rules.lua`.

| What | Rule |
| --- | --- |
| **Damage** | For each 5% of hull that are lost, one part loses 10 to 30% of its condition, down to 10% at the lowest. It counts all damage to the hull, also heat |
| **What stays whole** | Thrusters and hyperdrives until r7 (B-290), cabins and cargo racks |
| **What it does** | **The part works as before.** It is worth its price times its condition: when it is sold, and at a trade-in |
| **A yard** | Makes it as new, for the price times what is missing. It needs one tech level less than the one that sells the part |
| **People on board** | Bring it to 75%, with at least 1 t of metal alloys, more for heavy parts, on the time line of [cs73](cs73-hull-repair-takes-time.md). A part on the hull only on the ground |
| **One level short** | In 1 of 4 tries only the alloys are gone. The part gets no worse |

**So a yard never pays more than you lose:** a repair costs all that is missing, and a sale brings 80%.

**Only the ship of the player** has damaged parts.

## 3. How it works

- `PartHealth.set` keeps `condition`, and `full_price` for later, in the part. It also sets the part's `price`, which all shops, the trade-in and the AI read. So none of them had to change.
- `PartDamage.lua` compares the hull with its last look, after each hit and crash and every 30 seconds. A repaired hull or another ship starts anew.
- **The first officer** reads `condition_percent` in `installed`. It orders the yard with `repair_part` in `pioneer_deal`, and asks people on board with `repair_part` in `pioneer_crew`. `take_care` does not repair parts.
- A part that was spoiled while it was fitted (cs67) has half its condition now, so it can be repaired.

## 4. Tests

`tests/ship-parts.sh`: hits, the limits, the worth, the yard, the crew, bad luck, and the orders of the AI. `tests/parts-in-game.sh`, in the real game: a save and a load keep the condition, and a yard repairs a part. In space, a good engineer fits a hyperdrive, and parts are damaged when a script lowers the hull by 30%. The test sets that job to 97%, so the full hours are not flown.

## 5. History

| When | What |
| --- | --- |
| 2026-12-30 | First version. |
