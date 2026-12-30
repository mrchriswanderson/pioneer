---
name: cs71-crew-in-cabins
description: Change set cs71 -- a crew member lives in a passenger cabin when all seats of the ship are taken, so that a Coronatrix can have a crew. Read it before you change the crew of a ship, passenger cabins, the escape pod or the change to another ship.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs71: crew in passenger cabins

| | |
| --- | --- |
| **Change set** | cs71, on top of [cs70](cs70-ai-hires-crew.md) |
| **Work item** | B-322, [issue 272](https://github.com/mrchriswanderson/pioneer/issues/272), for r4 |
| **Status** | `AWAITING REVIEW`. Tested without the game. **Nothing has run in the game yet** |
| **Touches** | Upstream: `data/libs/Ship.lua`, `data/modules/CrewContracts/CrewContracts.lua`. Ours: `data/lang/module-crewcabins/en.json` (new), `data/modules/EscapePod/EscapePod.lua`, `data/modules/AIBridge/Crew.lua`, `data/modules/AIBridge/Ships.lua`, `copilot/src/server.ts`, the tests `crew` and `ship-parts` |
| **Related** | [The design](../2026-12-30-crew.md) sec. 5; [cs29](cs29-escape-pod.md), the escape pod |

## 1. Why

Chris (2026-12-30): crew may live in passenger cabins, in r4. Two of the three starting ships have one seat, the player's, so hiring did nothing for them.

## 2. How it works

- **Seats first, then cabins.** Whoever joins last lives in a cabin. When a seat gets free, somebody moves from a cabin to the seat.
- **Such a cabin is like one with a passenger:** it is not free for passengers and cannot be sold.
- **You are told before:** the candidate says so in the window, and the AI's question says so.
- **The least crew that a ship needs** does not change. The other way round, a cabin counts for the most that it can hold.
- **After the escape pod** those who find a seat or a cabin in the new ship stay. The others leave, as before. The new ship comes without cabins of its own unless its design has them.
- **Only the player's ship** does this.

## 3. In the code

`Ship.lua` has three new functions: `GetFreeCrewPlaces`, `GetCrewInCabins` and `HouseCrew`. A crew member is put into the cabin as a passenger is, so all scripts that count free cabins are right without a change, and the saved game keeps it.

**Left as it is:**

- Another ship can be bought only when its seats are enough for the whole crew.
- For a cabin with a crew member in it, the AI's list of parts says "a passenger is in it".
- The ship page shows a crew member's cabin as occupied, and the seats alone as crew cabins.

## 4. Tests

The test `crew` has 30 checks for this, 114 in all. Of eleven mistakes put in on purpose it found nine. The other two change nothing that can be seen there: the parts of the old ship empty their cabins too, and the player always has a seat.

**Not tested:** anything in a running game. Most of all: saving and loading with somebody in a cabin, the escape pod, and a mission with passengers.

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version (Chris: B-322 in r4). |
