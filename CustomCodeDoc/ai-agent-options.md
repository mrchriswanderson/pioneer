---
name: ai-agent-options
description: Every option and choice a player has in Pioneer that an AI agent needs -- what it must read, what it must do, which code gives it, who decides, and whether the copilot has it today. Read it when you choose or build the next tool of the copilot.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-26
---

# What an AI agent needs access to in Pioneer

**What this is.** The game's options and selections, area by area, read in the wiki and in the code. Where the two differ, the code wins
(sec. 7). **What this is not:** the plan, which is [2026-12-25-ai-ships-and-copilot.md](2026-12-25-ai-ships-and-copilot.md), or the
comparison with KSP, which is [ksp-ai-bridge-features.md](ksp-ai-bridge-features.md). This list starts from the game instead of from KSP.

| | |
| --- | --- |
| **Game read** | Our fork at `bb862c9a8` |
| **Copilot read** | Version 0.2.0, not committed, as it was on 2026-12-26 at 7:45 AM Pacific. It is being extended, so "Today" ages quickly |
| **How** | Reading only. No game was started for this list |

## 1. In short

| Area | What the AI gets from it | Copilot today | Order (Proposed) |
| --- | --- | --- | --- |
| **Flight in one star system** (sec. 3.1) | Go somewhere, orbit, dock | **Most of it** | Done, small gaps |
| **Time, chat, waiting** (sec. 3.2) | Work with the player | **Yes** | Done, small gaps |
| **Own ship in detail** (sec. 3.3) | Know what the ship can do | Partly | 1 |
| **Station services** (sec. 4.1) | Fuel, repair, launch, fines | No | 1 |
| **Trade** (sec. 4.2) | Earn money with goods | No | 1 |
| **Bulletin board and missions** (sec. 4.3, 4.4) | Earn money with jobs | No | 1 |
| **Jumps and routes** (sec. 3.4) | Reach other stars | No | 2 |
| **Facts about places** (sec. 3.5) | Choose where to go | Names, kinds and distances only | 2 |
| **Law and standing** (sec. 5.1) | Stay out of trouble, know which jobs are open | Money only | 2 |
| **Equipment and ships** (sec. 4.5) | Improve the ship | No | 3 |
| **Combat and defense** (sec. 5.2) | Survive an attack | Alerts only | 3 |
| **Crew** (sec. 5.3) | Fly larger ships | No | 4 |
| **Special work** (sec. 5.4): scanning, scooping, mining, rescue | Some missions, free fuel | No | 4 |
| **Log and messages** (sec. 5.5) | Remember, and hear the stations | Events only | 2 |

**The largest finding.** Flying is nearly solved, because the game's scripts offer it as functions. Nearly everything done **at a station**
is written inside the screens, as functions that no other script can call. The copilot must repeat that logic, or we move it to a shared
place first (sec. 6.1).

## 2. How to read the tables

| Column | Means |
| --- | --- |
| **Read / Do** | What the AI must be able to see, and what it must be able to choose |
| **Code** | Where the game has it |
| **Who decides** (Proposed) | **AI**: freely, once the player let it fly. **Limit**: freely up to the spending limit, else it asks. **Ask**: always the player's yes. **Player**: the AI never does it |
| **Today** | In the copilot now: yes, partly or no |

## 3. In space

### 3.1 Flight in one star system

| Read / Do | Option | Code | Who decides | Today |
| --- | --- | --- | --- | --- |
| Do | Fly to a place, a station or a ship | `AIFlyTo`, `src/lua/LuaShip.cpp:1477` | AI | Yes, not to ships |
| Do | Enter a low, medium or high orbit | `AIEnterLowOrbit` and the other two, `src/lua/LuaShip.cpp:1479` | AI | Yes |
| Do | Dock, undock, blast off | `AIDockWith`, `Undock`, `BlastOff` | AI | Yes |
| Do | Stop the autopilot | `CancelAI` | AI | Yes |
| Do | Choose a navigation target | `SetNavTarget`, `src/lua/LuaPlayer.cpp` | AI | Yes |
| Do | Ask for docking clearance, and hear why it was refused | `RequestDockingClearance`, `src/lua/LuaSpaceStation.cpp:207`; events in `data/modules/StationTrafficControl/` | AI | The autopilot asks. The reason does not reach the AI |
| Do | Landing gear up or down | `ToggleWheelState`, `src/lua/LuaShip.cpp:1504` | AI | No. Needed before a jump |
| Do | Hold a direction, set a speed, stop rotating | `src/ship/ShipController.h:16` | Left out: the AI does not steer | No |
| Read | Hull, fuel, altitude, orbit, speed to the target | `status`, in the copilot | -- | Yes |
| Read | Delta-v left, distance needed to brake | `src/lua/LuaPlayer.cpp` | -- | No |
| Read | Latitude, longitude, vertical speed | `Ship:GetGPS`, `data/libs/Ship.lua:443` | -- | No. Rescue jobs need it |
| Read | Warnings: falling, about to collide | `data/pigui/modules/master-alarm.lua` | -- | No |
| Read | Ships near | -- | -- | Yes, within 100 km |

### 3.2 Time, chat and settings

| Read / Do | Option | Code | Who decides | Today |
| --- | --- | --- | --- | --- |
| Do | Pause, 1x to 10000x | `Game.SetTimeAcceleration` | AI | Yes |
| Do | Force a higher speed near a planet | `data/pigui/modules/time-window.lua` | Player. The wiki calls it dangerous too | No |
| Do | Talk, listen, wait for an event | `pioneer_say`, `pioneer_wait` | AI | Yes |
| Do | Wait for a value, such as "fuel below 30" | To be written | AI | No, step 1 of the plan |
| Do | Save the game | `Game.SaveGame`, `src/lua/LuaGame.cpp:692` | AI, before something risky | Once, before its first flight |
| Do | Load a game, end a game | `src/lua/LuaGame.cpp:690` | Player | No |
| -- | Graphics, sound, language, keys | `data/pigui/modules/settings-window.lua` | Player. **No setting there is a choice the AI needs** | No |

### 3.3 The ship itself

| Read / Do | Option | Code | Who decides | Today |
| --- | --- | --- | --- | --- |
| Read | Shields, hull and weapon temperature | `src/lua/LuaShip.cpp:1512` to `1515` | -- | No |
| Read | Equipment installed, free slots and space | `data/libs/EquipSet.lua` | -- | Autopilot and hyperdrive only |
| Read | Cargo and free space | `CargoManager` | -- | Yes |
| Read | Passengers and free berths | `data/libs/Passengers.lua` | -- | No |
| Read | Jump range now, and with full tanks | `Ship.GetHyperspaceRange`, `data/libs/Ship.lua:236` | -- | No |
| Do | Refill the tank from hydrogen in the hold | `data/pigui/modules/info-view/03-econ-trade.lua` | AI | No |
| Do | Move fuel between hold and hyperdrive | `data/pigui/modules/info-view/03-econ-trade.lua:187` | AI | No |
| Do | Throw cargo out | `data/pigui/modules/info-view/03-econ-trade.lua:27` | Ask. Near a station it can be a crime | No |

**Some abilities depend on equipment.** A tool should say "you need X", not just fail:

| Equipment | Without it |
| --- | --- |
| Autopilot | No flying for the AI. The copilot already checks and says so |
| Radar | **No alert at all when a ship comes near, fires or launches a missile** (`src/Ship.cpp:1172`). Combat jobs refuse the player |
| Target scanner | No details about another ship |
| Hypercloud analyzer | No reading or following of another ship's jump |
| Trade computer | No comparison of prices with another place |
| Cabins, cargo life support | No passengers; live cargo dies |
| Fuel scoop, cargo scoop, planet scanners | No scooping, no mapping jobs |

### 3.4 Jumps and routes

| Read / Do | Option | Code | Who decides | Today |
| --- | --- | --- | --- | --- |
| Read | Find a star by name, or the stars in reach | `src/lua/LuaSectorMap.cpp:109`, `GetNearbySystems` in `src/lua/LuaStarSystem.cpp:609` | -- | No |
| Read | Can I jump there? Distance, fuel, duration, reason why not | `Ship.GetHyperspaceDetails`, `data/libs/Ship.lua:207` | -- | No |
| Read | Is a jump legal from here? | `Ship.IsHyperjumpAllowed`, `data/libs/Ship.lua:117` | -- | No |
| Do | Plan a route of several jumps | `AutoRoute`, `AddToRoute`, `GetRoute`, `src/lua/LuaSectorView.cpp:27` to `87` | AI | No |
| Do | Jump, or cancel during the countdown | `Ship.HyperjumpTo`, `data/libs/Ship.lua:174`; `AbortHyperjump` | AI. Ask when it is illegal | No |

### 3.5 Facts about places

| Read / Do | Option | Code | Today |
| --- | --- | --- | --- |
| Read | Star system: government, faction, population, lawlessness, explored or not, stations | `src/lua/LuaStarSystem.cpp` | Name only |
| Read | Which goods are illegal, cheap or expensive there | `src/lua/LuaStarSystem.cpp:606`, `607` | No |
| Read | Planet or moon: gravity, air pressure, temperature, life, can fuel be scooped | `src/lua/LuaSystemBody.cpp` | No |
| Do | Bookmark a place | `PlayerState.AddBookmark`, `data/libs/PlayerState.lua:96` | No |

Gravity and pressure matter most: they are two of the reasons why the autopilot refuses a landing.

## 4. At a station

### 4.1 Services

| Read / Do | Option | Code (all under `data/pigui/modules/station-view/`) | Who decides | Today |
| --- | --- | --- | --- | --- |
| Do | Fill the tank | `01-lobby.lua:98` | Limit | No |
| Do | Fuel the hyperdrive | `01-lobby.lua:137` | Limit | No |
| Do | Repair the hull, all or in part | `06-shipRepairs.lua:64`, `75` | Limit | No |
| Do | Pay a fine | `07-police.lua:57` | Limit | No |
| Do | Ask for launch | `01-lobby.lua:64` | AI | The copilot leaves, but skips two checks (sec. 6.3) |
| Do | Paint the ship, rename it | `06-shipRepairs.lua:167`; `data/pigui/libs/ship-equipment.lua:207` | Player | No |
| Read | Prices of all this, tech level, free docks | The same screens | -- | No |

### 4.2 Trade

| Read / Do | Option | Code | Who decides | Today |
| --- | --- | --- | --- | --- |
| Read | Price and stock of every good here | `data/libs/SpaceStation.lua:245`, `299` | -- | No |
| Read | Is a good legal here? | `IsCommodityLegal`, `src/lua/LuaStarSystem.cpp:607` | -- | No |
| Read | Compare with another station or system | `data/pigui/modules/system-econ-view.lua`, needs a trade computer | -- | No |
| Do | Buy, sell | `data/pigui/libs/commodity-market.lua:305`, `352` | Limit for buying. Ask for illegal goods | No |

Three things the AI must be told: buying and selling each cost a 2 percent fee (`data/libs/Economy.lua:88`), some goods have a negative
price, so getting rid of them costs money, and prices change with time.

### 4.3 Bulletin board

An ad opens a **conversation**: a text and numbered answers. Choosing "OK, agreed" accepts the job at once.

| Read / Do | Option | Code | Who decides | Today |
| --- | --- | --- | --- | --- |
| Read | The ads: title, text, reward, deadline, place, open to me or not | `SpaceStation.adverts` | -- | No |
| Do | Open an ad, choose an answer | `onChat` of the ad, see `data/pigui/modules/station-view/02-bulletinBoard.lua:172` | AI for questions | No |
| Do | Accept a job | The same | AI for harmless jobs within the player's goal. Ask for assassination and combat | No |
| Do | Haggle over the size of a cargo job | `data/modules/CargoRun/CargoRun.lua` | AI | No |

| Kind of ad | What it offers |
| --- | --- |
| **9 kinds of job** | Delivery, cargo run, taxi, search and rescue, mapping (scout), scooping, find a person, combat, assassination |
| **Services** | Hyperdrive service, crew for hire, fuel club, used equipment, donations |
| **Goods** | Dealers in illegal goods, some of them police in disguise |
| **Information** | News about prices elsewhere, advice |

**Jobs open up with reputation.** Risky, urgent or well paid jobs ask for more of it. Combat and assassination also look at the
number of kills. Taxi and find a person need free berths; cargo needs free space.

### 4.4 Accepted missions

| Read / Do | Option | Code | Who decides | Today |
| --- | --- | --- | --- | --- |
| Read | The list: type, client, reward, deadline, place, status | `Character.persistent.player.missions`, `data/libs/Mission.lua` | -- | No |
| Read | The details page of a mission | `Mission:GetClick`, `data/libs/Mission.lua:230` | -- | No |
| Do | Make its place the target, or plan the way back | `data/pigui/modules/info-view/04-missions.lua` | AI | No |
| Do | Load the cargo at the pickup station | `customActions`, `data/modules/CargoRun/CargoRun.lua:858` | AI | No |
| -- | Give a mission up | I found no general function for it | -- | -- |

### 4.5 Equipment and ships

| Read / Do | Option | Code | Who decides | Today |
| --- | --- | --- | --- | --- |
| Read | What is on sale, price, does it fit | `data/pigui/libs/equipment-outfitter.lua:224` | -- | No |
| Do | Buy and install | `data/pigui/libs/ship-equipment.lua:57` | Limit | No |
| Do | Remove and sell | `data/pigui/libs/ship-equipment.lua:78` | Ask | No |
| Read | Ships on sale, value of the own ship | `data/libs/SpaceStation.lua:371`, `data/pigui/modules/station-view/04-shipMarket.lua:150` | -- | No |
| Do | Buy another ship. The old one is traded in | `data/pigui/modules/station-view/04-shipMarket.lua:163` | Ask | No |

## 5. Risk, people and records

### 5.1 Law and standing

| Read / Do | Option | Code | Today |
| --- | --- | --- | --- |
| Read | Money | `PlayerState.GetMoney`, `data/libs/PlayerState.lua:166` | Yes |
| Read | Fines, crimes, legal status | `data/libs/PlayerState.lua:297` | No |
| Read | Reputation, combat rating, kills | `data/libs/Character.lua:765`, `850` | No |
| Read | What counts as a crime, and the base fine | `data/libs/Legal.lua` | No |

The crimes: murder, piracy, dumping, trading illegal goods, breach of contract, jumping too close, firing a weapon or using ECM near a
station. The AI should know them **before** it acts, so that it can ask.

### 5.2 Combat and defense

| Read / Do | Option | Code | Who decides | Today |
| --- | --- | --- | --- | --- |
| Read | Alert: ship near, firing, missile | `GetAlertState` | -- | Yes, with a radar |
| Read | The other ship: type, hull, shield, cargo | `data/pigui/modules/flight-ui/target-scanner.lua:84` | -- | Type and distance |
| Do | Flee: fly away, dock or jump | sec. 3.1, 3.4 | AI | Partly |
| Do | Use ECM against missiles | `UseECM`, `src/lua/LuaShip.cpp:1464` | AI when attacked. It is a crime near a station | No |
| Do | Choose a combat target | `SetCombatTarget`, `src/lua/LuaPlayer.cpp:132` | AI | No |
| Do | Let the autopilot fight | `AIKill`, `src/lua/LuaShip.cpp:1475` | Ask. Self-defense could get a standing yes | No |
| Do | Fire a missile | `FireMissileAt`, `data/libs/Ship.lua:266` | Ask | No |

`AIKill` flies and fires the lasers. It does not fire missiles or use ECM, so the copilot must do both itself.

### 5.3 Crew

| Read / Do | Option | Code | Who decides | Today |
| --- | --- | --- | --- | --- |
| Read | Members, skills, wages, what is owed | `data/libs/Ship.lua`, `data/pigui/modules/info-view/05-crew.lua` | -- | No |
| Do | Hire: test a candidate, offer a wage | The crew ad (sec. 4.3) | Ask: wages come every week | No |
| Do | Order a hull repair, docking or an attack | `05-crew.lua:57`, `116`, `92` | AI, AI, Ask | No |
| Do | Dismiss | `05-crew.lua:142` | Ask. With wages owed it can be a crime | No |

### 5.4 Special work

| Work | What the AI needs | Code | Today |
| --- | --- | --- | --- |
| **Mapping** | Choose the scan and the sensor, read the height range and the progress, fly an orbit at that height | `data/modules/Scout/ScanManager.lua:388`, `401`, `440` | No |
| **Fuel scooping** | Fly fast through a gas giant's upper air. The three orbits are not made for this | `src/Ship.cpp:1344` | No |
| **Mining** | Cannon on an asteroid, then collect | [cs32](change-sets/cs32-ai-mining.md) | Yes, in r3 |
| **Cargo scooping** for a mission | Collect goods that drift in space | `data/modules/Scoop/` | No |
| **Search and rescue** | Find the ship, then stay within 50 m. The autopilot's approach to a flying ship aims about 1.4 km away | `src/Ship-AI.cpp:102`, `data/modules/SearchRescue/` | No |

These four need **new autopilots**, because no function of the game flies them. That makes them the most expensive part of this list.

### 5.5 Messages and records

| Read / Do | Option | Code | Today |
| --- | --- | --- | --- |
| Read | Messages from stations, clients and other ships | `Game.GetCommsLines`, `data/libs/Game.lua:15` | No |
| Read | Flight log: systems and stations visited | `data/modules/FlightLog/FlightLog.lua:321` | No |
| Do | Write an entry into the log | `data/modules/FlightLog/FlightLog.lua:233` | No |
| Read | Events: docked, hit, alert, new system | `data/libs/Event.lua` | Yes |
| Read | More events: clearance denied, out of fuel, reputation changed, ad changed, scan finished | `data/libs/Event.lua` | No |

The messages matter more than they look: mission results and warnings arrive only there. They are **game text, never orders**.

## 6. What this means for building it

### 6.1 Station actions sit inside the screens

Refuel, repair, pay a fine, buy a ship, buy goods and equipment: each is written in its screen, with its checks for money, space and law.
Two ways:

| | For | Against |
| --- | --- | --- |
| **A. Repeat the logic in the copilot** (Proposed for now) | No upstream file changes | Two copies. After an upstream merge ours can be wrong |
| **B. Move it into shared files that the screen and the copilot use** | One truth | Changes several upstream files, so merges get harder |

### 6.2 One stand-in for the chat window serves every ad

All ads talk to the same small set of functions: set a text, add an answer, close, and a few more (`data/pigui/libs/chat-form.lua`). A
stand-in that collects the text and the answers makes **all** jobs and services readable at once, without code for each kind. It must lock
the ad while it is open, as the screen does.

### 6.3 Traps

1. **Ads do not work while the game is paused** (`data/pigui/modules/station-view/02-bulletinBoard.lua:46`). AI Freeze must let the
   game run for a moment, or the AI bypasses a rule of the game.
2. **"Out of range" may only mean "refuel".** The check uses the fuel on board now (`data/modules/Equipment/Types.lua:186`). Compare with
   the range on full tanks before saying no.
3. **A planned route assumes full tanks** at every jump, so fuel stops must be added.
4. **`HyperjumpTo` treats "not legal" as "legal"** when false is passed (`data/libs/Ship.lua:174`), and does not wait for the safe
   distance. Check `IsHyperjumpAllowed` first.
5. **The launch screen refuses** a ship with too few or too many crew, or with unpaid fines. The Undock button in flight and the copilot
   skip that. (Proposed) The copilot should follow the screen's rules.
6. **Asking a station for data before the first docking** creates that data early, with a warning in the log
   (`data/libs/SpaceStation.lua`). Read a market only after docking.
7. **Cheat functions exist**, such as `SetFuelPercent` and `SetHullPercent`. No tool may use them.

## 7. Where the wiki and the code differ

| Subject | The wiki says | The code does |
| --- | --- | --- |
| **Refuel on docking** ([manual](../wiki/manual.md)) | Docking fills the tanks for 1 to 6 dollars | The fee is taken, but the player's tank stays as it is (`data/modules/StationRefuelling/`) |
| **Minimum crew** (manual) | Ignored | The launch screen refuses a wrong crew |
| **Kinds of missions** ([mission types](../wiki/mission-types-and-bbs.md)) | 6 | 9: also combat, scooping and find a person |
| **Hyperdrives** ([equipment](../wiki/ship-equipment.md)) | Classes 1 to 9, military 1 to 4 | Classes 1 to 7, military 1 to 5 (the fifth is not on sale) |

An AI that reads the wiki would run out of fuel on the first point. The wiki is good for explaining, not for deciding.

## 8. How this list was made

- Read on 2026-12-26: the scripts of the station, information and flight screens, the functions that C++ gives to the scripts, and all 9
  mission modules. From the wiki: the manual, missions, equipment, hyperspace, hydrogen scoop, flight UI, keys, settings, reputation,
  combat rating, crew, fuel and stations.
- **Nothing was tried in a running game.** "Who decides" and the order in sec. 1 are my (Claude's) proposals.
- **When something changes:** update "Today" when the copilot gets a tool.

## History

| When | What |
| --- | --- |
| 2026-12-26 | First version (Chris: "Based on the Wiki and code what are the option and selections that the AI Agents needs access to do things?"). |
