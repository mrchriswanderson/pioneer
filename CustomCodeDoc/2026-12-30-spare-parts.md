---
name: 2026-12-30-spare-parts
description: A draft design for ship parts that you carry in the hold as spares and fit later, at a yard or by the crew (B-312) -- how much hold real parts take, the tech levels for fitting and repairing, what the crew can do, what the code allows, and the steps. Read it before any work on spares, on who can fit or repair a part, or on parts as cargo.
metadata:
  status: draft, partly decided -- Chris wants parts in the hold, fitting by skill or at a yard, space by the size of the part, and a tech level for install and repair (2026-12-30); the rest is Claude's proposal, and nothing is built
  owner: Chris
  written: 2026-12-30
---

# Spare parts in the hold

> **Since 2026-12-31 (Chris):** spare parts come in **r4.2**. The [backlog](backlog.md) is right where a release below differs.

**What this is.** A design for B-312, [issue 266](https://github.com/mrchriswanderson/pioneer/issues/266). It continues [cs64](change-sets/cs64-keep-parts.md), where parts move to a new ship.
**What this is not:** code, or a promise. Everything is **(Proposed)** unless it names Chris. Every number that is not from the game's files is a first guess.

> **What Chris said (2026-12-30):**
> - "we should be able to put a part into a cargo bay, and carry around extras. And then have ways to replace and equipe if we have the skill or a ship yard with the ability. We would work out the size of the part so the space is taken up in the cargo haul."
> - "Would be a tech level for install and repair."

| Question | Answer (Proposed) |
| --- | --- |
| **How much hold does a part take?** | The larger of its volume and its weight. A radar takes 1, a 5 MW mining cannon 6, a class 3 hyperdrive 15 (sec. 1) |
| **Can one tech level serve for everything?** | The number that parts have today is the base. Repairing needs one level less, fitting three less (sec. 2) |
| **Who can fit a part?** | Any yard with the level. The crew too, for light parts, when an engineer is good enough (sec. 3) |
| **Can I earn money with parts?** | No. A part costs the same at every station today, and sells for 80% (sec. 4) |
| **When?** | Carrying and yards in r4, the crew in r5, damaged parts in r7 (sec. 7) |

## 1. The space in the hold

The hold counts 1 t of goods as 1 cubic meter. Parts have a weight and a volume of their own, and some are heavier than their volume, so **the larger number counts**. All spares are added up, and
the sum is rounded up once: an autopilot and a trade computer share one unit. It must be a whole number, because the game's C++ side reads the used hold as one (`Ship.cpp`, `usedCargo`).

**For the flight the true weight counts,** not the space.

| Part | Weight | Volume | Hold | Of a Coronatrix (16) | Of a Mola Mola (72) |
| --- | --- | --- | --- | --- | --- |
| Autopilot, trade computer | 0.2 t each | 0.5 m3 each | 1 for both | 6% | 1% |
| Radar | 1 t | 1 m3 | 1 | 6% | 1% |
| Shield generator, size 1 | 1 t | 2 m3 | 2 | 13% | 3% |
| 1 MW pulse cannon | 2 t | 1.5 m3 | 2 | 13% | 3% |
| Hyperdrive, class 1 | 1.4 t | 2.5 m3 | 3 | 19% | 4% |
| Cargo scoop, small ship | 2 t | 4 m3 | 4 | 25% | 6% |
| 5 MW mining cannon, size 2 | 6 t | 6 m3 | 6 | 38% | 8% |
| Hyperdrive, class 2 | 4 t | 6 m3 | 6 | 38% | 8% |
| 17 MW mining cannon, size 4 | 10 t | 10 m3 | 10 | 63% | 14% |
| Hyperdrive, class 3 | 9.5 t | 15 m3 | 15 | 94% | 21% |
| Hyperdrive, class 4 | 25 t | 40 m3 | 40 | Does not fit | 56% |

**Not as spares, at first:** thrusters, which belong to the hull; cabins, cargo racks and missile bays, whose volume is 0 or stands for their place in the hull. A cargo rack of size 1 gives 8 units of hold, so it cannot sensibly
be carried in less than that. Missiles have a volume of 0 too, and count by weight: 20 small ones are 1 unit.

## 2. Tech levels for fitting and repairing

**Today** each part has one `tech_level`, 1 to 12, or military, which counts as 11. It decides only where the part is sold: a station never sells a part above its own level. Any station can take out any part, and fits what it sells.

**Can the same number serve?** As the base, yes. Unchanged, no:

- **It says how hard a part is to make, not to plug in.** A trade computer is level 9 and weighs 0.2 t. Only 24 of 100 stations could fit it.
- **At the station that sells a part it would change nothing,** because that station has the level already. It matters only for parts that you bring along.

**So three levels come from one number,** and a part can have its own value where the rule is wrong:

| | Level | Why |
| --- | --- | --- |
| **Sell** | As today | |
| **Repair** | One less, at least 1 | You have to know how it works inside |
| **Fit** | Three less, at least 1 | You connect a finished part |

| Part | Sell | Repair | Fit | Stations that can fit it |
| --- | --- | --- | --- | --- |
| Autopilot | 1 | 1 | 1 | All |
| Radar, 1 MW pulse cannon, class 1 hyperdrive | 3 | 2 | 1 | All |
| Class 2 and 3 hyperdrive | 4 | 3 | 1 | All |
| 5 MW mining cannon, shield of size 1, cargo scoop | 5 | 4 | 2 | 98% |
| Class 4 hyperdrive | 6 | 5 | 3 | 93% |
| 17 MW mining cannon | 8 | 7 | 5 | 76% |
| Trade computer | 9 | 8 | 6 | 64% |
| Military parts | 11 | 10 | 8 | 36% |

The shares are worked out from the dice in `SpaceStation.lua`. Homeworlds and large populations raise them.

- **Taking a part out** is possible at every yard, as today, so nobody is stuck with a part.
- **What a station sells, it can also fit,** because the fitting level is never higher.
- **The yard's fee** is the one of cs64: 10% of the part's price. A new part from the shop is still fitted for free.

## 3. What the crew can do

**What exists:** everybody has the skill `engineering`. A new captain has 15. Crew for hire roll 4 to 64, with 34 on average. It is used twice today: to repair the hull in flight, and to save a hyperdrive that breaks. The comment in
`Character.lua` already names "fit new equipment" as a use, but nothing does it.

**The skill becomes a level: divided by 7, rounded down.** So people and yards have the same scale, as Chris asked.

| Who | Engineering | Level | Of the crew for hire |
| --- | --- | --- | --- |
| A new captain | 15 | 2 | |
| An average engineer | 28 to 41 | 4 or 5 | 75% have at least 4, 48% at least 5 |
| A very good one | 42 and more | 6 | 21% |
| The best | 56 and more | 8 | 1% |

**The weight decides where:**

| Where | What fits | Examples |
| --- | --- | --- |
| **In flight,** engines off, nobody attacks | Inside the ship, up to 1 t | Autopilot, computers, radar, small shield |
| **On the ground or docked** | Also outside the hull, up to 2 t | 1 MW pulse cannon, cargo scoop |
| **Only at a yard** | All the rest | Mining cannons, large shields, hyperdrives |
| **Also in flight. Decided (Chris, 2026-12-30)** | A class 1 or 2 hyperdrive, with a good engineer. (Proposed) Good means level 4 | So that a spare drive helps where no yard is |

- **Time:** 2 hours, and 4 more for each ton. The part does not work until it is done. A yard needs no time, as today.
- **Level reached:** it always works. No dice, so a good engineer is worth the wage.
- **One level short:** it takes twice as long, and in 1 of 4 tries the new part is damaged. The game says so before. **The ship is never damaged.** Until damaged parts exist (r7), the part is worth half and works.
- **Two or more short:** the game refuses, and names the level that is needed.

**Repairing** uses the same people and yards with the repair level. It starts when parts can fail: [failing engines](2026-12-30-damage-and-towing.md), r7. There, "spare parts" for an engine are a kit in the hold. That kit becomes a
spare like the others here.

## 4. A part as cargo

| Case | What happens |
| --- | --- |
| **Its state** | Each spare is one object of its own, not a count: a used drive keeps its fuel, and later its damage. The game can save such objects already |
| **Price** | Bought at 100%, sold at 80%, at each station with a level for selling it. **Carrying parts to earn money does not work today:** the game can give each station its own prices for parts (`SetEquipmentPrice`), but nothing ever does. Prices that differ would be an idea of their own |
| **From the shop** | "Buy into the hold", when there is room. This also works for a part that does not fit the ship |
| **Trade-in of the ship** | Spares move along like cargo, for free. A part that cannot move to the new ship can go to the hold (cs64) |
| **Throwing it out** | At first only at a station. In space a part cannot be picked up again: the scoop takes trade goods only (`Ship:OnScoopCargo`) |
| **Pirates** | They look at how full the hold is, so spares attract them. Toll takers ask for goods only, at first |
| **Escape pod** | Spares are lost with the ship, and the list of losses has to name them |
| **Police** | They look at goods only, so no part is a problem at first |

**Later, with B-174 (r5):** parts as salvage from wrecks. They float, can be scooped, and pirates ask for them.

## 5. What the code says

- **Spares need a list of their own in `CargoManager`.** About ten scripts read the list of goods and expect a name and a number: traders, police, pirates, the cargo page. A part in that list would break them.
- **Space and weight are two numbers there already** (`usedCargoSpace`, `usedCargoMass`), always the same today. For spares they differ for the first time.
- **Old saved games** have no list of spares. An empty one is made when they load.
- **The cargo scoop** is made for its ship, so a spare one is fitted anew, with the difference in price (cs64, sec. 5).
- **`CargoManager.lua` is upstream's.** It needs a change set, as do the shop and the cargo page.

## 6. The AI

- `pioneer_station`, `installed`: a list `spares`, with the hold that each takes, and who can fit it: `yard`, `crew` or `nobody`, with the reason.
- `pioneer_deal`: buy into the hold, take out into the hold, and fit from the hold, with the same questions to the player as for other parts.
- **Before a jump to a system without a station** it says what would leave the ship stranded, once, with price and space: "We have no spare hyperdrive. Class 1 costs $1,700 and takes 3 of our 16 units."
- It does not suggest a spare that nobody on board can fit, unless a yard is on the way.

## 7. Steps

| Step | What | Release (Proposed) | Size |
| --- | --- | --- | --- |
| **1** | Spares in the hold; into it and out of it at a yard, with the fitting level. The screen and the AI | **r4, right after cs64,** which has the same rules for what fits | Medium. By reading, scripts only |
| **2** | The crew fits light parts | r5 | Medium |
| **3** | Parts that float, are scooped and stolen | r5, with B-174 | Medium, and probably C++ |
| **4** | Damaged parts, and repair with the repair level | r7, with B-290 | Large |

**The smallest first piece** is step 1 for one part: buy a second radar into the hold, fly, dock, and fit it. **It is done when** mass, space and money add up, a save and a load keep the radar, and an old saved game loads.

**A link to B-292:** a hyperdrive that breaks far from a station leaves the ship stranded. A spare drive helps there only with the emergency rule of sec. 3.

**Later, in r8 (Chris, 2026-12-30):** we look again at what can be replaced where and how. "Maybe we need to land to do some repairs." It depends on levels, with luck: a try can break the spare. Until then the table of sec. 3 holds. This is B-332 in the [backlog](backlog.md).

## 8. Questions for Chris

| # | Question | Claude recommends |
| --- | --- | --- |
| 1 | **Three tech levels from one number:** sell as today, repair one less, fit three less? | Yes |
| 2 | **May a good engineer fit a spare class 1 or 2 hyperdrive in space?** | **Decided: yes** (Chris, 2026-12-30) |
| 3 | **When does carrying spares and fitting them at a yard come?** | r4, after the trade-in. The crew in r5 |

**Not checked:** nothing ran in the game. How the shop and the cargo page would look was not worked out.

## History

| When | What |
| --- | --- |
| 2026-12-30 | Decided (Chris): a good engineer may fit a class 1 or 2 hyperdrive in space. What can be replaced where is looked at again in r8 (B-332). |
| 2026-12-30 | First version (Chris: parts in the hold, and a tech level for install and repair). |
