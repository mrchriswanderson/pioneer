---
name: cs49-price-book
description: Change set cs49 -- the first officer's price book, which keeps the prices of every station visited, to find the best buyer. Read it before you change PriceBook.lua or what the first officer knows about markets.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs49: the price book

| | |
| --- | --- |
| **Change set** | cs49 |
| **Work item** | B-151 |
| **Release** | r4 |
| **Status** | `COMMITTED` on its branch. The tests pass, also in a hidden game. Nobody has played with it yet |
| **Touches** | New: `data/modules/AIBridge/PriceBook.lua`. Ours: `data/modules/AIBridge/AIBridge.lua`, `copilot/src/server.ts`. Nothing of upstream |
| **Related** | [cs32](cs32-ai-mining.md), whose ore has to be sold somewhere, and [cs47](cs47-gone-ships.md) for why only plain values are saved |

## 1. Why

The first officer (the player's AI) saw prices only where the ship was docked, and forgot them. So it could not say where a load of ore is worth most (Claude's idea, Chris agreed on 2026-12-29).

## 2. The design

- **The game writes, so nothing is forgotten,** also while no first officer is connected: at each docking, at each launch, and whenever it reads the prices. A new visit replaces the old page.
- **A page holds** the station, its star system, the date, and for each good what the station pays, what it asks, and its stock. The market's 2% fee is already in the prices. A good that is illegal there is left out.
- **It only knows where the ship was.** The book never looks at a market that nobody visited.
- **`price_book` in `pioneer_station`** works in flight too. With a name: the eight best buyers and the three cheapest sellers, with how many days old each price is, and how far the station is. Without: the best buyers for the
  cargo in the hold. In `prices`, a good on board has `pays_more` when a better buyer is known.
- **It does not choose for the first officer.** A price can be old, the way can be long, and a big sale lowers the price. The answer says so.

**In the saved game** are only numbers and names, never a station or a path. **40 stations** are kept, and the one seen longest ago goes first. An old saved game starts with an empty book.
A practice game writes nothing.

## 3. Tests

| Test | Checks | Result |
| --- | --- | --- |
| `price-book` | The script with stand-ins: the order, the fee, the age, illegal goods, plain values only, saving and loading, the limit | 27 of 27 |
| `price-book-game` | A hidden game: the first officer's orders at a real station, saving and loading | Passed: the same price in the market, in the book, and after loading |

**Not tried:** a real first officer that sells a load with it.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version. |
