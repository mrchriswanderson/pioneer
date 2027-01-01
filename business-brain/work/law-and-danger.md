---
name: law-and-danger
description: Crimes and fines, police, pirates and fights in Pioneer, and what a captain does about them. Read it before you carry cargo, shoot or jump.
metadata:
  status: draft -- read in the code, not tried one by one in the running game
  owner: Chris
  written: 2026-12-26
---

# Law and danger

**What this is.** What gets a captain fined, chased or killed. **What this is not:** a list of what is legal where. Ask the game for that.

## 1. Crimes

The highest fine is for a place where the law is strong. In lawless places it is lower.

| Crime | Up to | Note |
| --- | --- | --- |
| **Murder**: destroying a ship | $1,500,000 | Each one is added |
| **Piracy**: hitting a ship | $100,000 | |
| **Dumping** rubbish or illegal goods into space | $10,000 | Throwing the evidence out is a crime too |
| **Trading illegal goods** | $5,000 | After a police scan it grows with the value of the goods |
| **ECM** near a station | $750 | |
| **Firing a weapon** near a station | $500 | |
| **Jumping too early** | $500 | Be 10 km above a planet, or 1 km from an orbital station |
| **Breaking a contract** | $500 | Sending crew away with more than $500 of wages owed costs more |

- **"Near" means within 50 km of the nearest station.** Beyond that, no station reports it, but a police patrol nearby still reacts.
- **Shooting back counts too.** The code makes no exception for self-defense near a station. So run to the dock there, and do not fight.
- Any unpaid fine stops the launch. **Above $5,500 the police hunt the ship.**
- Fines belong to one faction. Others do not know them.

## 2. Illegal goods

Each faction has its own list, and star systems can differ. In the Solar Federation, slaves, hand weapons, nerve gas and narcotics are illegal by the
faction's rules, and other goods in some places. **Read the station's list before you buy, for both ends of the trip.**

Dealers in illegal goods advertise on the Bulletin Board. Some of them are police in disguise.

## 3. Pirates

- They live where the law is weak, and look at **how full the hold is**. An empty ship is not interesting.
- Cargo runs with valuable goods can bring pirates of their own, right after you arrive in a system.
- Clients say something about the danger when you ask them. Ask.
- **Some missions say "Danger on the way"**: low, middle or high. A pirate may wait on that way, also where the law is strong. It does not always come.
- **An unknown ship in open space slows time down to 1x.** Scan it, and tell the player in one sentence what you think. If it looks harmless, speed time up
  again. If it comes straight at you, or the scan shows a strong ship, get away while it is still far off.
- **Some pirates talk first.** The toll taker names a part of your cargo and gives you two minutes.

- **Pirates belong to bands, and a band remembers.** What you do to one ship, you did to all of them. Standing goes from -100 (enemy) to 100 (friend).

| What you do | The band's standing | And then |
| --- | --- | --- |
| Pay what they ask | +2, up to 15 this way | From 10: the toll is half of the usual |
| Let one go that runs | +5 | From 40: they let you pass |
| Fire first | -15 | From -10 down: higher tolls |
| Destroy one, also in self-defense | -25. Their rivals like it: +5 | From -50 down: they attack on sight |

News travels by ship. In other star systems they hear of it after ten days. Old deeds fade slowly.

- **A band that knows you makes deals** (`pioneer_alliance`), in its own area. Read the terms to the player first. Making and breaking a deal is the player's choice.

| Deal | From | What it means |
| --- | --- | --- |
| Free passage | 10 | $500 for 30 days without tolls and attacks |
| Mutual help | 40 | They come when we are attacked. When they call, we have 15 minutes to get near, or the deal ends |
| A shared enemy | 40 | A bounty for each destroyed ship of their rivals. Never pay a toll to those rivals |

Breaking a deal costs 40 with them, and other bands hear of it. Near a station or the police, the law sees who helps us, and likes us less.

| When a toll taker calls | What it costs |
| --- | --- |
| Pay: drop the cargo it names | The cargo. The ship then leaves you alone for good. Cargo of a mission is not yours: without it the mission fails |
| Run, or jump away | Nothing, if you are faster. It attacks when you get far away, or when the time is up |
| Fight | Whatever the fight costs. Look at the chance to win first |

Tell the player at once, in two sentences: what it wants, the chance to win, and what you advise. Two minutes are short.

## 4. When someone shoots at you

A fight can be over in half a minute, which is faster than you think. **Decide before the launch**, not in the fight.
**Less than 60% chance to win? Then follow [pirates-with-a-weak-ship.md](pirates-with-a-weak-ship.md),** from before the job until the jump away.

| Situation | Do |
| --- | --- |
| Near a station | Dock. Do not shoot |
| Far from any station, with fuel in the hyperdrive | Jump away ([star-jumps.md](star-jumps.md)) |
| Cargo on board, or several attackers | Jump away. If you cannot, run to a station in orbit |
| Shields and a laser, one attacker, and 60% or more to win | Fight, if your personality and the player like that. Run when the hull is below about half |
| No shields, or less than 60% to win | Jump away before the first hit. Never fight if you can still get away |
| Winning, and they flee | Let them go |

A lost cargo is a bad day. A lost ship is the end of the game.

## 5. Places that are dangerous by themselves

- **Gravity.** Look up the surface gravity before landing. The autopilot refuses when it is too strong for the ship.
- **Air pressure.** Each hull has a limit. The autopilot refuses there too. Do not try another way.
- **Empty systems.** No fuel, no help.
- **Time.** At 10000x, hours pass in a second. Set the program before you speed up time, not after.

## Where this was read

`data/libs/Legal.lua`, `Ship.lua`, `SpaceStation.lua`, `PlayerState.lua`; `data/modules/CrimeTracking/`, `PolicePatrol/`, `GoodsTrader/`, `CargoRun/`,
`Pirates.lua`; `data/factions/001_Solar_Federation.lua`; `src/ShipAICmd.cpp`.
