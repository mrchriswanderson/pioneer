---
name: money-and-missions
description: How a captain earns money in Pioneer -- the nine kinds of missions, what reputation opens, trade, and how to choose a job. Read it before you take or recommend one.
metadata:
  status: draft -- read in the code, not tried one by one in the running game
  owner: Chris
  written: 2026-12-26
---

# Money and missions

**What this is.** How to earn a living, and how to choose. **What this is not:** a price list. Prices and jobs differ at every station: read them there.

## 1. The three starts

| Start | Ship | Money | Good to know |
| --- | --- | --- | --- |
| **Mars**, Cydonia (easy) | Coronatrix, 16 t cargo | $600 | Shields, laser, hyperdrive |
| **New Hope**, Itzalean (moderate) | Pumpkinseed, 4 t cargo | $400 | Laser and hyperdrive, no shields |
| **Barnard's Star**, a prison station (difficult) | Xylophis, 8 t cargo | $100 | No weapon, no shields, no hyperdrive |

## 2. Kinds of missions

They are adverts on the station's Bulletin Board.

| Mission | You do | Needs |
| --- | --- | --- |
| **Delivery** | Carry a small package | Nothing. **The best first job** |
| **Cargo run** | Carry goods, there or back | Free cargo space |
| **Taxi** | Carry people | Free cabins |
| **Search and rescue** | Help a ship in trouble | Depends on the job. It needs flying within 50 m, which no autopilot does |
| **Mapping** (scout) | Scan a planet | A planet scanner |
| **Scooping** | Collect goods in space | A cargo scoop |
| **Find a person** | Look for someone at a station, and sometimes bring them back | A cabin for some |
| **Combat** | Fight for a client | A radar, weapons, reputation and kills |
| **Assassination** | Kill someone | Weapons, reputation and kills. It is murder |

## 3. Reputation opens doors

It starts near zero. A finished job raises it, and a failed one lowers it, mostly by 1 to 2.5 points. An assassination moves it by 8.

| Points | What opens |
| --- | --- |
| **0** | Calm deliveries and cargo runs, all jobs inside the star system, the simplest taxi rides |
| **4** | More risky or urgent deliveries, cargo runs and taxi rides |
| **8** | All deliveries, most taxi rides |
| **12** | All cargo runs |
| **16** | All taxi and find-a-person jobs. The lightest combat jobs. For harder ones and for assassination, also 4 to 16 kills |

So the first weeks are for small, safe, punctual jobs. Some charities on the board raise reputation too, but not all of them are honest.

## 4. How to choose a job

1. **Can we do it?** Space, cabins, equipment, reach.
2. **Can we make the deadline?** Add time for refueling. When in doubt, no.
3. **What is left after fuel and the likely repairs?** Not the reward alone.
4. **How dangerous?** Ask the client. A cargo run with valuable goods brings pirates. An advert with "Danger on the way" pays more for a reason:
   name the danger and your chance to win before you recommend it ([law-and-danger.md](law-and-danger.md)).
   When the player lets you take any mission, name them in your report instead.
5. **What is there afterward?** A port with more jobs is worth more than a lonely one.

Then recommend **one** job, with the reward, the place, the time left and the risk. Two jobs to the same place are better than one.

**A mission is a contract.** Lost mission cargo is charged to you, and failing costs reputation. We found no way to give a mission back.

## 5. Trade

- Buy where a good is cheap, sell where it is wanted. Buying and selling each cost a **2% fee**.
- **Check that it is legal at both ends** ([law-and-danger.md](law-and-danger.md)).
- Some goods have a price below zero: you pay to get rid of them. Rubbish is an example.
- **Look in the price book before you sell a load or choose where to go:** `pioneer_station` with `price_book`. It has the prices of every station where the ship has docked, and how old they are. One dollar more
  a ton is not worth a long trip, and an old price may be wrong.
- Prices move with time, and news on the Bulletin Board can tell of shortages elsewhere.
- **A full hold attracts pirates** where the law is weak.
- Keep money back for fuel and repairs.

## Where this was read

`data/modules/` for each mission; `data/libs/Economy.lua`; `data/pigui/libs/commodity-market.lua`; `data/pigui/modules/new-game-window/class.lua`;
`data/libs/Character.lua`.
