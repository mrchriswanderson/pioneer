---
name: cs66-fit-from-the-hold
description: Change set cs66 -- a yard fits a spare part from the hold into the ship, and the part that was there can go into the hold. The tech level that a yard needs, the fee, and what is refused. Read it before you change how a part gets from the hold into the ship.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs66: fit a part from the hold

| | |
| --- | --- |
| **Change set** | cs66 |
| **Work item** | B-312, step 2, [issue 266](https://github.com/mrchriswanderson/pioneer/issues/266) |
| **Status** | On its branch, on top of [cs65](cs65-parts-in-the-hold.md). **Not tried in the game yet:** only the scripts were tested, without a screen |
| **Touches** | `data/libs/CargoManager.lua`, `data/pigui/libs/equipment-outfitter.lua`, `data/pigui/libs/ship-equipment.lua` |
| **Files of ours** | `data/libs/SpareParts.lua`, `data/lang/module-spareparts/en.json`, `data/modules/AIBridge/Parts.lua`, `data/modules/AIBridge/AIBridge.lua`, `copilot/src/server.ts`, `CustomCodeBuildScripts/tests/ship-parts.lua` |
| **Related** | [The design, with all four steps](../2026-12-30-spare-parts.md). The trade-in of the ship, [cs64](cs64-keep-parts.md), is still to do |

## 1. What the player sees

Select a place of the ship on the equipment page. **The parts in the hold that belong there come first in the list,** marked "In the hold". The button "Fit ..." puts one in. If the place is taken, the part
in it goes into the hold, and nothing is sold.

A button that does not work says why in its tooltip.

## 2. The rules

| | |
| --- | --- |
| **Fee** | (Proposed) 10% of the part's price |
| **Tech level** | (Proposed) The yard needs the level of the part less 3, at least 1. What a station sells it can always fit |
| **Room in the hold** | The part that leaves the hold makes room for the one that comes in |
| **Cargo scoop** | Made anew for this ship from the basic part. If it is worth more here, the player pays the difference. So moving it between ships never makes money |
| **Sets,** such as twin guns | Fit only a place for a set of the same number |
| **What stays** | Thrusters, cabins, racks and missile mounts cannot go into the hold, so they cannot be swapped this way |

**If the part does not go in, everything is as before,** and nothing is paid.

A new part from the shop is fitted for free, as always.

## 3. How it works

- `SpareParts.plan` changes nothing. It returns what will happen, the cost, or the reason why not. `SpareParts.fit` does it. The screen and the AI use both.
- **The AI has no hands** (Chris): the yard does the work, and the texts and the AI say so. In flight none of these orders work.
- **The first officer** has the order `fit_spare` in `pioneer_deal`, with `instead_of` for the part that goes into the hold. The player is asked first when a part leaves its place. `installed` says for each spare whether this ship has a place
  for it, and which level a yard needs.

## 4. Tests

`tests/ship-parts.sh`: a swap and back, a drive that keeps its fuel, a full hold, a yard without the level, too little money, a part that breaks half way, a scoop on two ships, and the clicks on the screen.

**Not tested yet:** how the page looks, and a flight with a part from the hold.

## 5. History

| When | What |
| --- | --- |
| 2026-12-30 | First version. |
