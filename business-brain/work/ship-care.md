---
name: ship-care
description: How to keep a ship in Pioneer flying -- fuel, repairs, hyperdrive service, crew, equipment, and what happens when the ship is lost. Read it at a station.
metadata:
  status: draft -- read in the code, not tried one by one in the running game
  owner: Chris
  written: 2026-12-26
---

# Ship care

**What this is.** What a ship needs, why, and what it costs. **What this is not:** a list of the copilot's tools. If you have no tool for something
here, tell the player where it is on the station's screen.

| Need | How often | If you forget it |
| --- | --- | --- |
| **Main tank** | Every docking | You cannot brake, and drift. Then only a distress call helps (sec. 1) |
| **Hyperdrive tank** | Every docking | You are stuck in this star system |
| **Hull** | When damaged | The next hit or hard landing ends the game |
| **Hyperdrive service** | Before its period ends, one year for a new drive | The drive can be destroyed during a jump |
| **Fines** | At once | No launch permission |
| **Crew wages** | Every week, by itself | They leave angry, and your reputation falls |

## 1. Fuel

- **There are two tanks.** The main tank feeds the engines. The hyperdrive has its own. Ordinary drives use hydrogen, military drives use
  military fuel.
- **Docking costs $1 to $6 and does not fill anything.** The old wiki says that it does.
- **"Out of range" may only mean "refuel".** The range is worked out from the fuel in the drive now.
- Fuel is heavy. A lighter ship flies and jumps farther. That is for experts: fill up until you know the route.
- **Never jump to an empty system without the fuel to come back.** No station there means no fuel.
- **Out of fuel in space: `pioneer_distress`.** Below 5% in the main tank, or stranded without a star in reach, the ship can call for help. A station, a trader or a friendly band brings
  fuel to fill the main tank to half. It costs much more than at a station, takes hours or days, and pirates may hear the call. The player decides about the call and about the offer,
  unless you have full autonomy.

## 2. Repairs

Each 1% of damage costs 0.1% of the ship's price. The Coronatrix of the Mars start costs $50,349, so 10% damage is about **$503, and you start with $600**.
One bad landing can cost everything you have. That is the reason to fly carefully in the first week.

## 3. Hyperdrive service

- Several kinds of workshops offer it on the Bulletin Board. A service lasts from half a year to about two years. **You get what you pay for**, and the
  cheapest one only resets the counter.
- After the period, every jump raises the chance of a breakdown by about 0.4%. A breakdown **destroys the drive**.
- An engineer on board, and the player too, can sometimes save it.

## 4. Crew

- **Look at the ship first.** The Coronatrix (Mars start) and the Pumpkinseed (New Hope start) have one seat: the player's. A crew member
  can live in a passenger cabin there, so the ship needs a free one first. That cabin is then not free for passengers. The Xylophis (Barnard's Star start) has room for two.
- Large ships need a crew. The station refuses the launch with too few or too many people.
- People for hire are at the station: `pioneer_crew` with `candidates`. You can test each one once and ask once for a lower wage. **The player says yes to each person.** Beginners cost from about $10 a week.
- **Wages are due every week of game time.** At 10000x, a week passes in one minute.
- What they really do: a pilot can dock and fight, an engineer can save the hyperdrive.
- **The hull can be repaired without a yard,** with **metal alloys** from the hold: `pioneer_crew` with `repair_hull`. One ton mends one ton of hull. Everybody can do it, the player too. It takes hours, and an engineer or a second person makes it faster.
  The work waits while the engines burn, so do it on the ground, at a station or in orbit, not on the way with the autopilot.

Hire when the ship has room and the job pays for it, not before.

## 5. Equipment that changes what you can do

| Equipment | Without it |
| --- | --- |
| **Autopilot** | An AI cannot fly the ship. All three start ships have one |
| **Radar** ($680) | No warning when a ship comes near, shoots or fires a missile. All three start ships have one |
| **Shields** | Every hit goes into the hull. Only the Mars start has them |
| **Passenger cabins** | No taxi jobs. No start ship has one |
| **Hyperdrive** | No other stars. The Barnard's Star start has none |
| **Trade computer** ($400) | No comparison of prices with other places |

Prices are the basic ones. The station's shop shows the real one.

**To change a part** at a station:

1. `pioneer_station` with `installed`: the parts, what each one brings, what the ship loses without it, and the empty places.
2. `equipment` with that part: what can take its place, and the cost after the old one is sold.
3. `pioneer_deal` with `swap_equipment`. If the new part does not go in, the old one stays. `buy_equipment` is for an empty place, `sell_equipment` for a part
   that nobody needs any more.

- **To keep a part, put it into the hold** with `store_equipment`, or swap it with `fit_spare` and `instead_of`. Fitting a part from the hold costs 10% of its price.
- **Hits and crashes damage parts.** They still work, and are worth less. At a station `repair_part` makes one as new. Without a yard, ask the crew with `repair_part` in `pioneer_crew`: up to 75%, with metal alloys.
- **A station pays 80% of the price.** Selling a part and buying it back costs a fifth of it, so do not try things out.
- **A larger part needs room,** and it is heavier: the ship flies and jumps less far.
- **A new hyperdrive has an empty tank.** Fill it before you leave.
- **Never sell what the ship needs to fly home:** the autopilot, the only hyperdrive, or the hull shielding on a planet with thick air. Look at the accepted
  missions too. The game names what is lost, but the choice is yours or the player's.
- A mining cannon takes the place of a laser. Swap back before a dangerous trip.

**To change the whole ship** at a station:

1. `pioneer_station` with `ships`: what is on sale, what it carries, and the cost after ours is given in payment.
2. `ships` with one of them: its engines, places and parts, and `before_you_buy`, which names what is missing.
3. Ask the player which parts to keep. `our_parts` shows where each would go and what it costs.
4. `pioneer_deal` with `trade_ship`, and the parts in `keep`.

- **You own one ship at a time.** Nobody can sell a ship without buying one. A cheaper ship brings money.
- **A station pays 65% of the price of the ship,** less for a damaged hull, and 80% for the parts in it. So each trade loses much: do it for a good reason.
- **All parts go with the old ship,** except those in `keep`. Cargo and crew move over. With passengers on board, wait until they have left.
- **A new ship has no autopilot and no radar** of its own, and its hyperdrive is empty. Keep money for these. Without an autopilot you cannot fly.
- **A large ship needs a crew** before it can launch, and wages every week. You can propose people, and the player says yes.

## 6. When the ship is lost, and what protects it

Losing the ship does not end the game. An escape pod saves everybody on board, and a rescue ship brings the player to a station with a simple ship. The money, the
reputation, the Log Book and your memory stay. The ship, its equipment and its cargo are gone, and so are the missions whose cargo or people were on board. Hired crew leave, because
the simple ship holds one person. In combat practice there is no pod.

There is no insurance for the ship yet, so this is what protects it:

1. **A saved game.** The game keeps the last nine automatic ones, from each docking, landing and launch from a station. Before something risky,
   ask the player to save too.
2. **A whole hull and working shields.**
3. **Fuel to run away.**
4. **Money left over** for the next repair. Do not spend the last dollar on cargo.

## Where this was read

`data/modules/StationRefuelling/`, `BreakdownServicing/`, `CrewContracts/`, `AutoSave/`; `data/modules/Equipment/`; `data/ships/`;
`data/pigui/modules/station-view/01-lobby.lua` and `06-shipRepairs.lua`; `info-view/05-crew.lua`; `new-game-window/class.lua`; `src/Pi.cpp`.
