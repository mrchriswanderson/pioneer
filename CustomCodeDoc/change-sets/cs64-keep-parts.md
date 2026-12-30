---
name: cs64-keep-parts
description: Change set cs64 -- when you trade in your ship, you choose which parts the yard moves to the new one, for a fee. Read it before you change the ship market, the copilot's trade_ship, or what a trade-in pays.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs64: keep your parts when you trade in your ship

| | |
| --- | --- |
| **Change set** | cs64 |
| **Work item** | B-309, [issue 260](https://github.com/mrchriswanderson/pioneer/issues/260) |
| **Release** | (Proposed) r4, with [cs65](cs65-parts-in-the-hold.md) and [cs66](cs66-fit-from-the-hold.md). The code waits until r3.2 is published |
| **Status** | Built on a branch, on top of cs66. **Not tried in the game yet:** only the scripts were tested, without a screen |
| **Touches** | `data/pigui/modules/station-view/04-shipMarket.lua`, `data/libs/CargoManager.lua` |
| **Files of ours** | `data/libs/ShipTrade.lua` (the rules), `data/pigui/libs/keep-parts.lua` (the list on the screen), `data/libs/SpareParts.lua`, `data/lang/module-spareparts/en.json`, `data/modules/AIBridge/Ships.lua`, `data/modules/AIBridge/Parts.lua`, `data/modules/AIBridge/AIBridge.lua`, `copilot/src/server.ts`, `CustomCodeBuildScripts/tests/ship-parts.lua` |
| **Related** | [Spare parts in the hold](../2026-12-30-spare-parts.md), B-312; [cs45](cs45-trade-ships.md), the AI trades the ship; [cs40](cs40-ship-parts.md), the parts of the ship |

## 1. Why

Today all parts go with the old ship, at 80% of their price, and the new ship has only its factory parts. Chris (2026-12-30): "this seems odd, as we should be able to pull parts off at sale time,
and ask for them to be transfered."

**Decided (Chris, 2026-12-30):** parts can be moved, and the yard's work costs money: "The seller might not do it for free, aas it is work." Everything else here is a proposal.

## 2. What it can do for a Coronatrix and a Mola Mola

This is the trade that started it. Read from the ship files and the parts, not tried in the game.

| Part of the Coronatrix | On the Mola Mola |
| --- | --- |
| **5 MW mining cannon,** size 2 | **Does not fit.** Both weapon places are size 1 only |
| 1 MW pulse cannon or 1 MW beam laser, size 1 | Fits |
| Autopilot | Fits, in the only computer place. A trade computer then has no place |
| Radar, one shield generator of size 1, fuel scoop of size 1 | Fit |
| Cargo scoop, Cargo Bay Life Support | Fit. They need no place, only room |
| Auxiliary Cargo Racks | Do not fit: no cabin places. The hold is 72 t without them |
| Missile bays and their missiles | Do not fit |
| Hyperdrive of class 1 | Does not fit: the place needs size 2, and the ship comes with a class 2 drive |

**So the Mola Mola cannot mine, also after this change.** There are two mining cannons, of size 2 and size 4, and no ship with only size 1 weapon places can carry one. The smallest larger freighters
that take the 5 MW cannon are the Skipjack (78 t, a crew of 1, $175,779 without parts) and the Natrix (124 t, a crew of 2, $245,883 without parts).

## 3. What the player sees

In the ship market, above the picture of the ship: **"Keep parts of your ship".** It opens a list of the old ship's parts, with a box for each.

- **Each line says where the part goes and what it costs:** into the new ship, or into the hold. A part that stays with the old ship says why.
- **"Keep all that fits"** ticks all that go into the new ship.
- **The price after the trade-in** is the sum with the chosen parts.
- **A warning** is always there when the new ship would have no autopilot, radar or hyperdrive.

Nothing is moved unless it is chosen. Whoever chooses nothing gets today's trade, at today's price. While the list is open, the picture of the ship makes room for it.

**Where a part goes:**

| | |
| --- | --- |
| **Into the new ship** | There is an empty place of its size, there is room, and the yard has the level for it (cs66). The dearest part goes first |
| **In the place of a factory part** | Only when that one is cheaper. The station buys the factory part at 80% |
| **Into the hold** | It does not go into the ship, and the new hold has room beside the cargo. No fee, because nothing is fitted |
| **Sold with the old ship** | Thrusters, cabins, cargo racks and missile mounts, and what has no room anywhere |

## 4. The price

| | |
| --- | --- |
| **Trade-in** | Lower by 80% of the price of each moved part, which is what the station would have paid for it |
| **Yard's fee** | (Proposed) 10% of the part's price, shown before the sale. The missiles in a bay or rack that moves pay the same way |
| **A factory part that makes room** | Sold to the station at 80%, as in a swap today |

**The fee must stay below 20%.** To sell a part and buy the same one again loses 20% of its price. With a higher fee it would be cheaper not to move anything, except when the part is not on sale here.
So "more for large parts" works as a percentage, and an extra rate for them has room only up to 20%.

Example, the 5 MW mining cannon for $3,700, to a ship that can carry it: moving it costs $2,960 of the trade-in and a fee of $370, so $3,330. A new one costs $3,700.

## 5. How it works

- **`ShipTrade.plan` changes nothing.** It returns where each part goes and what it costs. `ShipTrade.takeOut` takes the parts out of the old ship, and `ShipTrade.putIn` puts them into the new one. The screen and the AI use all three.
- **If a part cannot be taken out,** there is no trade, and nothing is paid. If it does not go into the new ship, it goes into the hold and its fee comes back. If the hold is full too, it is sold.
- **A moved hyperdrive keeps its fuel.** The fuel is stored in the drive.
- **The cargo scoop is made anew for its ship** from the basic part. If it is worth more on the new ship, the player pays the difference. Otherwise moving a scoop to a large freighter and selling it there would
  make money from nothing.
- **Sets,** such as twin guns, need a place for a set of the same number.

## 6. The AI

- `pioneer_station`, `ships` with a `ship`: `our_parts` says for each part where it would go, what it costs, and why not into the ship. `all_that_fits_costs` is the sum for those that fit.
- `pioneer_deal`, `trade_ship`: the field `keep` takes handles from `our_parts`, or `all_that_fits`. Without it the trade is the same as before.
- **The question to the player** names what the yard moves, and what is still missing. The AI has no hands: the yard does the work.
- If a part is gone after the player's Yes, or goes to another place than the question said, nothing is done.

## 7. Tests

`tests/ship-parts.sh`: the AI's order and the real script of the ship market, with clicks; a trade for each type of ship; money is never made; each part is there once; a yard without the level; a part that breaks on the way.

**Not tested yet:** how the list looks, and a save and a load after the trade.

## 8. Open questions for Chris

1. **The fee:** 10% of the part's price for all parts? It has to stay below 20% (sec. 4).
2. **The Mola Mola:** should it be able to mine? Its weapon places could become size 2, but it is a change of upstream's ship, and it would also carry stronger guns.

## History

| When | What |
| --- | --- |
| 2026-12-30 | Built. New against the design: a part that does not fit can go into the hold. |
| 2026-12-30 | Parts in the hold are a design of their own, B-312 (Chris). |
| 2026-12-30 | First version, a design. The fee is Chris's decision, its size is open. |
