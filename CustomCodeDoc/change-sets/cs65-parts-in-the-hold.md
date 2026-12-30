---
name: cs65-parts-in-the-hold
description: Change set cs65 -- ship parts can lie in the hold as spares. The player and the first officer buy one into the hold, take an installed one out into it, and sell one from there. Read it before you change the hold, the equipment shop or the parts orders of the AI.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs65: spare parts in the hold

| | |
| --- | --- |
| **Change set** | cs65 |
| **Work item** | B-312, step 1, [issue 266](https://github.com/mrchriswanderson/pioneer/issues/266) |
| **Status** | On its branch. **Not tried in the game yet:** only the scripts were tested, without a screen and without a real saved game |
| **Touches** | `data/libs/CargoManager.lua`, `data/pigui/libs/equipment-outfitter.lua`, `data/pigui/libs/ship-equipment.lua`, `data/pigui/modules/info-view/03-econ-trade.lua`, `data/pigui/modules/sidebar/cargo.lua` |
| **Files of ours** | `data/libs/SpareParts.lua`, `data/lang/module-spareparts/en.json`, and additions to `data/modules/AIBridge/Parts.lua`, `data/modules/AIBridge/AIBridge.lua`, `data/modules/EscapePod/EscapePod.lua`, `copilot/src/server.ts`, `CustomCodeBuildScripts/tests/ship-parts.lua` |
| **Related** | [The design, with all four steps](../2026-12-30-spare-parts.md), [cs40](cs40-ship-parts.md), [cs64](cs64-keep-parts.md) |

## 1. Why (Chris, 2026-12-30)

"we should be able to put a part into a cargo bay, and carry around extras." And on the order of work: "Let us first start with equipoing, storing, and replacing, repairing, etc."

> **A spare cannot be installed from the hold yet.** That is step 2, and it must be in the same release, or a part that is taken out can only be sold.

## 2. What the player sees

On the equipment page of a station, under the places of the ship, stands **"Spare parts in the hold"**.

| To | Do |
| --- | --- |
| **Buy a spare** | "Buy a spare part" lists all that the shop sells, also what does not fit this ship. "Buy ... into the hold" |
| **Take a part out** | Select it in its place. "Take ... out into the hold" |
| **Sell a spare** | Select it under "Spare parts in the hold". "Sell ...", for 80% as always |

- A button that does not work says why: no room in the hold, or the ship cannot be without the part.
- The two cargo lists in flight show the spares too, without a button to throw them out.
- **Not as spares:** thrusters, cabins, cargo racks and missile mounts.

## 3. How it works

- `CargoManager` keeps the spares in `self.parts`, **beside the goods and not among them,** because other scripts read the goods as names with numbers.
- **Space:** for each part the larger of volume and mass. The sum of all spares is rounded up once. `usedCargo` grows by it, so everything that asks for free space knows it. The mass of the ship grows by the true mass.
- Each spare is the same object as before, so a hyperdrive keeps its fuel.
- `SpareParts.lua` has the deals. The screen and the AI use the same ones.
- An old saved game has no `parts`, and that counts as none.
- The spares move to a new ship like cargo. The escape pod loses them with the ship.

**The first officer** has three new orders in `pioneer_deal`: `buy_spare`, `store_equipment` and `sell_spare`. `installed` lists the spares. The player is asked before a part is taken out or sold, as for all parts, and
in full autonomy the order is refused once when the ship loses something by it.

## 4. Tests

`tests/ship-parts.sh` runs the real scripts of the hold, the shop page and the AI's orders with stand-ins for the station and the money: space, mass, money, stock, a trade of the ship, and what is refused.

**Not tested yet:** how the page looks, a real saved game, and a flight with spares.

## 5. History

| When | What |
| --- | --- |
| 2026-12-30 | First version. |
