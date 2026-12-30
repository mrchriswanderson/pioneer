---
name: cs64-keep-parts
description: Change set cs64, a design -- when you trade in your ship, you choose which parts the yard moves to the new one, for a fee. Read it before you change the ship market, the copilot's trade_ship, or what a trade-in pays.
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
| **Release** | r4 is a proposal. The code waits until r3.2 is published |
| **Status** | Design only. Nothing is built, and nothing ran in the game |
| **Will touch** | Upstream's `data/pigui/modules/station-view/04-shipMarket.lua`. Ours: `data/modules/AIBridge/Ships.lua`, `copilot/src/server.ts`, and a new file for the rules |
| **Related** | [Spare parts in the hold](../2026-12-30-spare-parts.md), B-310; [cs45](cs45-trade-ships.md), the AI trades the ship; [cs40](cs40-ship-parts.md), the parts of the ship |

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

(Proposed) A step between "Buy Ship" and the sale:

- **A list of the old ship's parts,** each with a choice: **move** or **sell with the ship**. A part that cannot move says why: "size 2, the place is size 1", "no such place", "the place is taken by ...",
  or "no room: needs 4 m3, 2 m3 are free".
- **"Move all that fits"** in one click. When two parts want one place, the dearer one gets it, and the player can change that.
- **The sum,** always in view: the new ship, the trade-in, the yard's fee, and what is left to pay.
- **A warning** when the new ship would have no autopilot, radar or hyperdrive, or cannot do an accepted mission.

Nothing is moved unless it is chosen. Whoever chooses nothing gets today's trade, at today's price.

## 4. The price

| | |
| --- | --- |
| **Trade-in** | Lower by 80% of the price of each moved part, which is what the station would have paid for it |
| **Yard's fee** | (Proposed) 10% of the part's price, shown before the sale. The missiles in a bay or rack that moves pay the same way |
| **A factory part that makes room** | Sold to the station at 80%, as in a swap today |

**The fee must stay below 20%.** To sell a part and buy the same one again loses 20% of its price. With a higher fee it would be cheaper not to move anything, except when the part is not on sale here.
So "more for large parts" works as a percentage, and an extra rate for them has room only up to 20%.

Example, the 5 MW mining cannon for $3,700, to a ship that can carry it: moving it costs $2,960 of the trade-in and a fee of $370, so $3,330. A new one costs $3,700.

## 5. What the code says

- **A part cannot be stored in the hold.** The hold takes only trade goods (`CargoManager:AddCommodity`), and a part is something else. Storing one needs a new kind of cargo with a weight, a place in the
  saved game, and rules for jettison, pirates and scans. Chris wants it (2026-12-30), so it is
  a design of its own: [spare parts](../2026-12-30-spare-parts.md), B-310. (Proposed) It comes right after this one.
- **The parts are removed when the ship's type changes** (`EquipSet:OnShipTypeChanged`), but each one is an object that can be installed again. (Proposed) Take the chosen ones out first, the missiles before their
  bay, and install them after the factory parts.
- **Not everything may be moved:** thrusters belong to the hull, because their size and number differ. A part that is fixed in the ship stays. A trade with passengers on board is refused for the AI already.
- **A moved hyperdrive keeps its fuel.** The fuel is stored in the drive.
- **The cargo scoop is made for its ship.** Its size, weight and price depend on the hull and the hold (`CargoScoopType:SpecializeForShip`). It must be fitted anew from the basic part, because fitting it twice
  adds the numbers twice. If it is worth more on the new ship, the player pays the difference. Otherwise moving a scoop to a large freighter and selling it there would make money from nothing.
- **Free room counts too:** each hull has a volume for parts, and the factory parts use some of it.
- **Moved cargo racks add space.** Today a trade is refused when the cargo is more than the bare hull holds. (Proposed) Count the racks that move.
- **The rules exist twice today,** in the ship market and in `Ships.lua`. (Proposed) One file of ours plans the trade (what moves, why not, the price) without changing anything, and then does it. The screen and the
  AI both use it, so they can never differ.

## 6. The AI

- `pioneer_station`, `ships` with a `ship`: a list `would_move` with the fee for each part, and `cannot_move` with the reasons.
- `pioneer_deal`, `trade_ship`: a new field `keep`, a list of part handles from `installed`, or `all_that_fits`. Without it the trade is the same as now.
- The question to the player names what moves, the fee, and what is still missing.
- If a part on the list was sold in the meantime, or no longer fits, nothing is done.

## 7. Tests to write

- Without a choice, the price and the ship are the same as today, for all types of ship on sale.
- Each part moves once: none is lost, and none is there twice. Mass, volume and money add up.
- Move parts back and forth between two ships: the money never grows. The cargo scoop above all.
- A missile bay with missiles, a hyperdrive with fuel, cargo racks with cargo.
- Too little money, or a part that does not fit: nothing has changed.
- A save and a load after the trade. The player's click and the AI's order leave the same ship.

## 8. Open questions for Chris

1. **The fee:** 10% of the part's price for all parts? It has to stay below 20% (sec. 4).
2. **The Mola Mola:** should it be able to mine? Its weapon places could become size 2, but it is a change of upstream's ship, and it would also carry stronger guns.

## History

| When | What |
| --- | --- |
| 2026-12-30 | Parts in the hold are a design of their own, B-310 (Chris). |
| 2026-12-30 | First version, a design. The fee is Chris's decision, its size is open. |
