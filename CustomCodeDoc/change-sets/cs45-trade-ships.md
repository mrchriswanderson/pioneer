---
name: cs45-trade-ships
description: Change set cs45 -- the AI copilot sees the ships on sale at a station, and trades the player's ship for one of them. Read it before you change the ship market, the copilot's deals or what it asks.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs45: the AI trades the ship for another one

| | |
| --- | --- |
| **Change set** | cs45 |
| **Work item** | B-182 |
| **Status** | `LIVE-VERIFIED` in hidden games on 2026-12-29. Not yet tried with a real AI |
| **Touches** | No file of upstream. Ours: `data/modules/AIBridge/Ships.lua` (new), `data/modules/AIBridge/AIBridge.lua`, `data/modules/AIBridge/Parts.lua`, `copilot/src/server.ts`, `business-brain/` |
| **Related** | [cs40](cs40-ship-parts.md), the parts of the ship; [cs36](cs36-full-autonomy.md), what the AI asks about |

## 1. Why

Chris wanted the AI to buy and sell ships (2026-12-29). Before, only the player could, on the station's screen.

**To sell a ship means to trade it in.** In this game the player has one ship at a time, and is always in it. The ship market takes the old ship as a part of the price. A cheaper ship brings money back.
A sale without a purchase does not exist in the game, so the AI has no such order.

## 2. What the AI can do

| Order | What it does |
| --- | --- |
| `pioneer_station`, `ships` | The ships on sale: price, cost after the trade, hold, crew, passengers, acceleration, hyperdrive, and why one cannot be bought. Our ship is beside them, for comparison |
| `pioneer_station`, `ships` with a `ship` | One of them in full: its places and parts, and `before_you_buy` with all that is missing |
| `pioneer_deal`, `trade_ship` | Gives our ship in payment and buys the other one |

- **Prices are those of the ship market:** the station pays 65% of the price of our ship, less for a damaged hull, and 80% for the parts in it.
- **All parts go with the old ship.** Cargo and crew move over. The new ship has only its factory parts and a full main tank.
- **What the market refuses, this refuses too:** too little room for the cargo or the crew, or too little money.
- **One thing more is refused: a trade with passengers on board.** The market allows it, and the passengers and their mission are lost.

## 3. What it asks

- **The player is always asked,** whatever **AI spends** allows. Only full autonomy asks nothing.
- **The question names what is missing:** a crew, the autopilot, the hyperdrive, what our ship has and the new one has not, what an accepted mission needs, and two dangers at this station: air
  that would crush the new ship, and engines too weak to rise.
- **In full autonomy the same list stops the order once.** The AI has to repeat it with `sure: true`, and tells the player. No ship on sale has an autopilot, so this happens at every trade.
- **A Yes counts only for the ship that was asked about.** If the player has bought another ship in the meantime, nothing is done.

That a trade always asks, the refusal with passengers, and the list are Claude's choice.

## 4. In the code

`Ships.lua` holds all of it. It repeats `buyShip` and `tradeInValue` of `data/pigui/modules/station-view/04-shipMarket.lua`, because those are part of the screen. One step is left out: upstream
adds a hyperdrive when a ship has none by default. Every ship on sale with a drive has one by default now, and the test fails if that changes.

After a trade the ship market on the player's screen is read anew. Otherwise it would sell the same ship twice.

## 5. Tests

`CustomCodeBuildScripts/tests/ship-parts.sh`, with stand-ins for the station and the money. With eight mistakes put into `Ships.lua` on purpose, it failed each time.

**In the game,** on 2026-12-29: the packed app in a hidden window at Cydonia, with the orders sent through the copilot's own server.

- All 22 types of ship on sale: the price is that of the real market, and the AI's trade leaves the same ship, parts, mass and money as the player's own click on "Buy Ship".
- A No changed nothing. A cheaper ship brought money.
- The cargo came along. Too small a crew space and a passenger on board stopped the trade.
- With the ship market open, the player could buy the old ship back right after it. A trade with the cockpit on the screen worked too.
- In full autonomy the AI bought a Mola Mola, an autopilot and fuel for the hyperdrive, and launched. A save and a load kept the ship.

**Not tested:** a real AI, the look of the screen, and most of the checks for missions in a real game.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version (Chris). |
