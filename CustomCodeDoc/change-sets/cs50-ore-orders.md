---
name: cs50-ore-orders
description: Change set cs50 -- orders for ore on the Bulletin Board, where a station asks for an amount by a date at a fixed price. Read it before you change OreOrders.lua, or add another kind of mission.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs50: orders for ore

| | |
| --- | --- |
| **Change set** | cs50 |
| **Work item** | B-152 |
| **Release** | r4 |
| **Status** | `COMMITTED` on its branch. The tests pass, also in a hidden game. Nobody has played with it yet |
| **Touches** | New: `data/modules/OreOrders/OreOrders.lua`, `data/lang/module-oreorders/en.json`. Ours: one line in `data/modules/AIBridge/AIBridge.lua`. Nothing of upstream |
| **Related** | [cs32](cs32-ai-mining.md), which digs the ore, [cs49](cs49-price-book.md), which knows what others pay, and [how missions work](../how-missions-work.md) |

## 1. Why

A load of ore was worth whatever the next station happened to pay. With an order, the captain knows before the flight what it brings (Claude's idea, Chris agreed on 2026-12-29).

## 2. The design

| | |
| --- | --- |
| **Goods** | Metal ore, or carbon ore one time in three. The precious metals are left out: they are most of what mining earns already |
| **Amount** | Half a hold to three holds of the captain's ship, from 5 to 150 t |
| **Price** | 1.5 to 2.2 times the price of that market, or of the usual price if that is higher. It stays fixed |
| **Date** | 5 days, and 4 more for each hold, at most 45, give or take a little |
| **Where** | Only in a star system with an asteroid to mine, and only when the station's own market has less than a quarter of the amount. Otherwise the ore could be bought next door and sold again |
| **How often** | About one board in three, at most one order for a station |

- **In parts.** Each time the ship docks there, the client takes the ore from the hold, up to what is missing, and pays for it at once. It asks no more: that was agreed. What is on board when the order is accepted goes too.
- **Bought ore counts.** That is trade, and the game cannot tell it from mined ore.
- **The end.** Complete: reputation +1. When the date passes, the order ends by itself, and the reputation falls by the missing part of 1. Paid money stays.
- **The first officer** sees it like every mission: the advert with the answers to its three questions, `pioneer_deal` to accept it, and the mission list with what is still to deliver.
- **A lost ship** ends no order, because nothing of the client is on board.

All numbers are at the top of the script. They are Claude's first guess, and nobody has played with them.

**What an order brings:** 30 t of metal ore, about $2,400 instead of $1,300. One ton of precious metals is still worth nearly as much.

## 3. Tests

| Test | Checks | Result |
| --- | --- | --- |
| `ore-orders` | The script with stand-ins and its real texts: the offer, the answers, parts, the date, saving and loading, no open gap in a text | 46 of 46 |
| `ore-orders-game` | A hidden game: an order at a real station is read by the first officer, accepted, saved, loaded and completed | Passed: 20 t at $92, 3 t at once and 17 t in four landings after loading. The station's docking fee of $6 comes off each landing |

**Not tried:** a whole order in play, from the board to the asteroid and back. The mission screen was not looked at.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version. |
