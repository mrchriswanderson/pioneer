---
name: cs40-ship-parts
description: Change set cs40 -- the AI copilot sees the parts of the ship, and sells, buys and swaps them at a station. Read it before you change the shop, the copilot's deals or what it asks.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs40: the AI sells, buys and swaps parts of the ship

| | |
| --- | --- |
| **Change set** | cs40 |
| **Work item** | B-180 |
| **Status** | `LIVE-VERIFIED` in a hidden game on 2026-12-29. Not yet tried with a real AI |
| **Touches** | No file of upstream. Ours: `data/modules/AIBridge/Parts.lua` (new), `data/modules/AIBridge/AIBridge.lua`, `copilot/src/server.ts`, `business-brain/` |
| **Related** | [cs36](cs36-full-autonomy.md), what the AI asks about |

## 1. Why

The AI could buy a part only for a free place. It could not see what was installed, and could not take a part out. So no part could be replaced by a better one, such as a
laser by a mining cannon. Chris wanted that in r3 (2026-12-29). The player's own shop was not affected.

## 2. What the AI can do

| Order | What it does |
| --- | --- |
| `pioneer_station`, `installed` | The parts, their places, what the station pays, why one cannot be sold, what the ship loses without it, and the empty places. In flight without prices |
| `pioneer_station`, `equipment` with a `part` | What can take the place of that part, and the cost after the old one is sold |
| `pioneer_deal`, `sell_equipment` | Takes a part out and sells it |
| `pioneer_deal`, `swap_equipment` | Sells the old part and installs the new one in the same place, in one step |
| `pioneer_deal`, `buy_equipment` | As before, for a free place |

- **Prices are those of the shop:** a station pays 80% of the price.
- **What the shop refuses, this refuses too:** the thrusters can only be swapped, a cabin with a passenger, a full cargo hold and a rack with missiles stay.
- **A swap is checked before the old part leaves the ship:** money, stock, place and room. If the new part still does not go in, the old one is put back, and no money is spent.
- **A handle such as `part:3` belongs to the part, not to its place.** So an old handle or an old question can never sell another part.

## 3. What it asks

- **Before a part leaves the ship, the player is asked,** whatever **AI spends** allows, as with cargo that the player brought. Only full autonomy asks nothing.
- **The question names what is lost:** the autopilot, the hyperdrive, the radar, the last weapon or shield, hull shielding where the air would crush the ship, and what an accepted mission needs.
- **In full autonomy the same loss stops the order once,** with the reason. The AI has to repeat it with `sure: true`, and tells the player.

That a sale always asks, and the list of losses, are Claude's choice.

**Missions that are checked:** another star system, a fight or an assassination without a weapon, a fight without a radar, collecting cargo without the scoop, mapping without the right scanner, a rescue or a person without a free
cabin, a cargo that is still to be loaded, and a place with thick air. Any other need of a mission is not known.

## 4. In the code

`Parts.lua` holds all of it, also the purchase that was in `AIBridge.lua` before. It repeats the rules of upstream's `data/pigui/libs/equipment-outfitter.lua` and `ship-equipment.lua`, because those are part of the screen.
**After a deal the shop on the player's screen is read anew.** It keeps a list of its own, and would otherwise offer a part that is gone.

## 5. Tests

`CustomCodeBuildScripts/tests/ship-parts.sh`, on 2026-12-29: the real scripts of the copilot, the parts and the ship's places, with stand-ins for the station, the money and the player's clicks. It
sells and swaps after a Yes, and changes nothing after a No. It also covers a ship that the player changed before the Yes, full autonomy, all refusals above but the cargo hold and the rack, and a new part that does not go in, in two ways.
With six mistakes put into the code on purpose, it failed each time.

**In the game,** on 2026-12-29: the packed app in a hidden window at Cydonia, with the orders sent through the copilot's own server.

- The prices of all parts, installed and on sale, are those of the real shop.
- A laser was swapped for a mining cannon after a Yes, with the right money and stock. A No changed nothing.
- The open shop had the new part in its list, and the player's own sale and purchase there still worked.
- When the new part did not go in, the old one was back and no money was spent.
- Full autonomy, the limit of **AI spends**, a rack with a missile, a full cargo rack, and a save and a load.
- Parts were swapped on the Coronatrix, Xylophis, Pumpkinseed, Natrix, Varada and DSMiner.

**Not tested:** a real AI, the look of the screen, and most of the checks for missions.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version (Chris). |
| 2026-12-29 | Tried in the game. |
