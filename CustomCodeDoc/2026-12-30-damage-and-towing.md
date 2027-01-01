---
name: 2026-12-30-damage-and-towing
description: A draft design for engines that get weak or fail (B-290) and for a tow when the ship cannot move (B-291) -- what damage does today, which ships still fly with an engine lost, with numbers, repair, the autopilot, the ship computer, and how it stays fun. Read it before any work on damage, engine failures, repairs or the distress call.
metadata:
  status: draft, partly decided -- Chris chose what breaks parts, the order of the tows, r7, and other ships as a second step (2026-12-30); the rest is Claude's proposal, and nothing is built
  owner: Chris
  written: 2026-12-30
---

# Failing engines, and a tow home

**What this is.** Two designs: engines that get weak or fail (sec. 1 to 6 and 8, B-290, [issue 244](https://github.com/mrchriswanderson/pioneer/issues/244)), and a tow for a ship that cannot move (sec. 7, B-291, [issue 245](https://github.com/mrchriswanderson/pioneer/issues/245)).
**What this is not:** code, or a promise. Everything is **(Proposed)** unless it names Chris. Both come in r7 (Chris). Every number is a first guess, except where a calculation is named.

> **What Chris said (2026-12-30):**
> - "What happens if the ship is damaged and can not move. We should talk about the game and parts failing like an engine. As we have a bunch of engines, we might lose one and so flying will be limited based on the thust and how it works. Maybe a r7 version."
> - "Do we have the option, if we run out of fuel, to call a tow truck of some sort or contact somebody? That would be a cool part of the game."
> - **Decided:** all of these can break parts. **Hits and crashes come first,** because the player can see why it happened. **Age and missed service** come after that.
> - **Decided (form Mac-1230-637e):** first the tow to a station, then you as the tow truck, then the emergency club, all in r7. Other ships lose engines too, as a second step after the player's ship.
> - "We need to talk about other technology areas that we do not have the ability to call." Sec. 7.1 is a first proposal for that.
> - **Decided:** "We always have an escape pod option." Sec. 7.2 has the button for it, B-304.

| Question | Answer (Proposed) |
| --- | --- |
| **What does damage do today?** | It lowers the hull number. Engines keep full power until the ship is lost (sec. 1) |
| **Can a ship fly with an engine lost?** | Most can. The other side throttles down, and the ship flies straight with less thrust. Ships with one or two main engines fly backwards on their brake engines (sec. 2) |
| **Does it come without warning?** | No. An engine is first weak, then out. A shot never skips a step (sec. 3) |
| **How is it repaired?** | The crew patches it to "weak" with metal alloys. A station makes it whole (sec. 4) |
| **What does the autopilot do?** | It plans with what is left, and says why when it refuses (sec. 5) |
| **What if nothing works?** | A tow to a station, through the distress call (sec. 7) |
| **Can I switch it off?** | Yes: off, hits and crashes, or everything (sec. 8) |

## 1. What damage does today

Read in the code at `2607481ef`. **Nothing was run in the game for this document.**

| Today | Where | So |
| --- | --- | --- |
| **Damage lowers the shields, then the hull.** Nothing else | `Ship::OnDamage`, `Ship::DoDamage`, `src/Ship.cpp` | A ship at 1% hull flies as well as a new one |
| **Below zero the ship is lost.** The player has the escape pod | `SavedByEscapePod`, [cs29](change-sets/cs29-escape-pod.md) | "Damaged, but cannot move" does not exist |
| **A shot knows where it hit.** A crash and a missile do not: they pass on an empty contact | `Projectile.cpp:273`, `Beam.cpp:283`; `DynamicBody.cpp:345`, `Missile.cpp:340` | Shots can break the engine that they hit. Crashes and missiles need a small change in C++ first |
| **Heat and air pressure** damage the hull, at no special place | `Ship::StaticUpdate` | The same |
| **Only the hyperdrive can break,** and only when its service is overdue. The chance grows by 1/255 with each jump. It is then gone, and rubbish lies in the hold | `data/modules/BreakdownServicing` | A pattern to follow: a service period, a growing chance, and an engineer who may save it |
| **The crew can repair the hull in flight** with metal alloys. A failed try costs a little hull | `info-view/05-crew.lua` | The same button can patch an engine |
| **A station repairs the hull** for 0.1% of the ship's price per 1% | `station-view/06-shipRepairs.lua` | An engine gets a line of its own there |
| **What you see:** a gauge for the hull, sounds, and a warning sound below 25% | `flight-ui/gauges.lua`, `src/Player.cpp` | There is no place for a broken part yet |
| **What the AI sees:** `hull_percent`, and an event at the first hit of each attacker and after each 15% of hull lost | `AIBridge.lua` | It needs the engines too |

## 2. What happens when an engine fails

### 2.1 What the game knows about engines

Since [cs23](change-sets/cs23-thruster-placement.md), `GetNozzles` reads the place, direction and size of every nozzle from the ship's model, and `UseNozzles` works out how hard the ship can turn.

- **For turning, the nozzles count.** Lose one, and the turning can be worked out again at once.
- **For thrust, they do not count yet.** Forward, brake and side thrust are six fixed numbers in the ship file, and they act on the middle of the ship.
- **The two do not agree.** By the size of its nozzles, an `ac33` would brake with 0.3 MN, but its file says 35 MN. So we keep the numbers of the file and take the nozzles only as **shares**: an engine with 30% of the area that pushes forward has 30% of the forward thrust.

### 2.2 Staying straight

An engine beside the middle also turns the ship. With one side gone, the ship would spin. There are two ways to hold it:

| Way | What it costs |
| --- | --- |
| **The other engines throttle down** until both sides push equally | Thrust |
| **The small side thrusters push against it** | Very much fuel. They are simple rockets (10 km/s of exhaust, against 7,900 km/s and more). A Coronatrix would burn 5.7 kg/s for it, 40 times what its main engines use, and its full tank would be empty after 1.1 hours |

**So the ship throttles down by itself.** The side thrusters help only in a fight or an emergency, when the pilot asks for "all it has".

### 2.3 Ships with numbers

Calculated outside the game, from the models and ship files, for full ships. As a check, the same script worked out the turning times of cs23 sec. 5 for 10 ships: most are within about a second, `ac33` is 2 s off.
**An assumption:** the weight is in line with the main engines, because the ship flies straight today.

| Ship | Main engines | Lost | Thrust left, engines only | With side thrusters | Turn around, pitch and yaw |
| --- | --- | --- | --- | --- | --- |
| **Coronatrix**, the start ship on Mars, 60 t | 2 big, 4 small. 30.0 m/s2 | 1 big | **60%**, 18.0 m/s2 | 70%, 20.9 m/s2 | 5.9 s and 5.8 s, as before |
| | | All on one side | 0 | 32%, 9.6 m/s2 | Yaw 7.1 s |
| **Malabar**, a heavy transport, 3,127 t | 4 equal ones. 17.7 m/s2 | 1 | **50%, but still 17.7 m/s2** | 53% | 14.5 s and 9.2 s, as before |
| | | Both on one side | 0 | 3%, 1.1 m/s2 | Yaw 22.5 s in place of 9.2 s |
| **Lunar Shuttle**, the ship after the escape pod, 47 t | 2 big, 4 tiny. 18.5 m/s2 | 1 big | **4%**, 1.1 m/s2 | 20%, 5.0 m/s2, for 0.7 hours | Yaw 6.9 s in place of 5.7 s |
| **Deneb**, a freighter, 477 t | **1**. 22.6 m/s2 | It | **0** | 0 | Almost as before |

- **The Malabar loses nothing that you feel.** It has more thrust than the ship file lets it use (`forward_acceleration_cap`). Only the reserve is gone.
- **Other ships that lose their biggest engine keep, with engines only:** Lodos 83%, Skipjack 75%, Bowfin 66%, Pumpkinseed 62%, Bluenose 57%, Wave 55%, Molamola 51%, Xylophis 50%, Dsminer 46%, Storeria 36%, Nerodia 35%, Sinonatrix 31%, Molaramsayi 23%, Natrix 8%, Kanara 6%. AC-33, Venturestar and Varada keep nothing. With several of the same size, this is the worst one to lose.
- **Many small engines are safer than two big ones.** That is a new reason to choose a ship, and the shop can say it.

### 2.4 Flying backwards: no ship is stuck because of one engine

Every ship also has brake engines at the bow, and by the ship files they are strong: 89% of the main engines on a Deneb, 83% on a Lunar Shuttle, 54% on a Malabar. The weakest are those of the Dsminer, with 28%.

**So a ship without main engines turns around and flies backwards.** With both kinds at full power, though, a lost engine would hardly matter. So brake engines give only **half their power** when they have to push for long, because they are not built for it:

| Ship | Before | Backwards, half power | From the Earth to the Sun, without stops |
| --- | --- | --- | --- |
| **Lunar Shuttle** | 18.5 m/s2 | 10.6 m/s2 | 2.7 days in place of 2.1 |
| **Deneb** | 22.6 m/s2 | 10.5 m/s2 | 2.8 days in place of 1.9 |
| **Coronatrix**, 1 big engine lost | 30.0 m/s2 | Not needed: 18.0 forward | 2.1 days in place of 1.6 |

The ship takes the better of the two by itself. **Only a ship that lost both its main and its brake engines drifts.** Then it needs a tow (sec. 7).

### 2.5 Other nozzles

| Lost | What happens |
| --- | --- |
| **The brake engines** | The ship turns around to brake, as the autopilot already does on long trips. Close flying near a station gets slow |
| **One small thruster** | Little on most ships: a Coronatrix turns in 6.3 s in place of 5.9 s. The AC-33 needs 71 s in place of 50 s |
| **A thruster without a partner** | **The Deneb has only one on each side of the bow.** When one is lost, it cannot yaw without sliding away. It must roll first and then pitch |
| **The ones that lift** | Landing on a heavy world is no longer possible. The autopilot checks that already (sec. 5) |

### 2.6 Fuel

A weaker ship uses its fuel as well as before, but it speeds up less. A trip in one go with 60% of the thrust takes 1.29 times as long and needs 0.78 times the fuel. So a lost engine costs time, not fuel, unless the side thrusters have to hold the ship.

### 2.7 Traps in the code

| Trap | Where |
| --- | --- |
| **A ship that cannot turn around one axis gets healthy turning back.** `UseNozzles` then sets everything to zero, and zero means "use the old way, without nozzles". Damage must be able to say "none" | `ShipTurning.cpp`, `Propulsion::GetTurnThrust` |
| **Zero thrust divides zero by zero** in one of the two versions of `ClampLinThrusterState`. The other one has a guard | `src/ship/Propulsion.cpp` |
| **Changing any part repairs the engines.** The thrust is set again from the ship file whenever the equipment changes | `Ship::UpdateEquipStats`, `SetThrustPowerMult` |
| **Weaker main engines make all other thrust cheaper.** The fuel for every direction is worked out from the forward thrust | `Propulsion::GetFuelUseRate` |
| **Saved games** know no engine states. An old one must load with healthy engines | `Propulsion::LoadFromJson` |

## 3. What breaks an engine

**An engine has three states:** **fine**, **weak** (half its thrust), and **out**. Engines that sit close together count as one, so that nobody has to follow 88 nozzles.

| Cause | Order (Chris) | How it works |
| --- | --- | --- |
| **Hits** | First | A shot that goes through the shields and lands within 3 m of an engine damages it, as well as the hull. **One shot never takes it from fine to out** |
| **Crashes** | First | A crash that costs more than 10% of the hull also hits the engine nearest to it. This is the one case that can break an engine at once |
| **Missiles** | First | As a crash, on the side where it went off |
| **Missed service** | Then | The service that the hyperdrive has today covers the engines too. When it is overdue, the chance grows with the hours that the engines burn. First weak, much later out |
| **Age** | Then | An old ship needs its service more often. The game does not know the age of a ship today, so it must be stored first |
| **Heat** | Later | Too much heat in an atmosphere damages the engines that point forward |

**Other ships too:** a pirate with a lost engine runs away more slowly, and you can stop a ship without destroying it. That changes fights, so it is a step of its own, with new measurements ([measure-fights.sh](../CustomCodeBuildScripts/measure-fights.sh)).

## 4. How it is shown, and repaired

**On the screen:**

- A small outline of the ship beside the hull gauge, with a dot for each engine: green, yellow or red. It appears only when something is not fine.
- One sentence when it happens: "Engine 2, left: weak. Thrust 80%." The Ship information page has the list.
- **Warnings for service:** "Engine service due in 30 days", then "overdue", each time you dock. An engine that is about to get weak runs rough for some hours first, which you hear and read.

**For the AI:** `status` gets `engines`, with what is not fine and the thrust that is left. A change of state ends its wait. It can tell the player, slow down, or suggest a repair.

| Repair | Where | Cost | Result |
| --- | --- | --- | --- |
| **A patch by the crew** | In flight, engines off | Metal alloys: 1 t for a small ship, up to 10 t for the largest. **Everyone on board can do it, the player too, and it takes time** (Chris): 6 hours for the captain of a small ship, 2.7 for two average engineers, 42 and 19 on the largest | From out to weak. Only somebody with too little skill can fail, and that costs the alloys, not the engine |
| **Spare parts** | In flight | An engine kit from the shop, which fills hold space | From out to fine, once |
| **At a station** | Docked | 3% of the ship's price, times the engine's share: $453 for a big engine of a Coronatrix, $390 for a Lunar Shuttle, $19,200 for a Malabar. Half for a weak one | Fine |

**Decided by Chris (2026-12-30):** everyone on board can repair, a repair has a time line, and two engineers do one part twice as fast or work on two parts at once. The hours, the skill that is needed, and what a fight or a jump interrupts are in the [crew design](2026-12-30-crew.md) sec. 3.1, which replaces the fixed "2 hours" that stood here.

**For comparison:** 10% of hull damage on a Coronatrix costs $503 today. The hull repair equipment that exists does not heal engines.

## 5. The autopilot with a damaged ship

**Much works by itself.** The autopilot asks `Propulsion` for thrust and turning time in every step (`src/ShipAICmd.cpp`). When these numbers fall, its plan changes with them: it speeds up less, and turns around earlier. [PR 145](https://github.com/mrchriswanderson/pioneer/pull/145) uses the same numbers to slow time down before an arrival.

**What does not work by itself:**

1. **An engine lost while braking.** The autopilot flies 0.9 times as fast as it could, which keeps only 19% of the braking in reserve. **With less than 81% of the thrust left, the ship can no longer stop in time.** With 60% it flies past by about a third of the way that was left, with half by about 60% (calculated, without gravity). So it must aim beside the planet or station at once, fly past, and come back. Today it brakes straight on.
2. **More reserve.** With a weak engine it flies at 0.7 in place of 0.9 of the possible speed, so half of the braking is in reserve. Then the next failure is no crash.
3. **Flying backwards** (sec. 2.4) is new: speeding up with the bow away from the goal, and braking with the bow towards it.
4. **Turning with a missing axis:** roll first, then pitch (sec. 2.5).

**When it refuses,** and it says so in one sentence with the reason and what to do:

| Case | What it says |
| --- | --- |
| The lift is too weak for the gravity at the station. This check exists (`AICmdDock`) | "Too heavy a world for the engines that work. Choose a station in orbit" |
| Nothing pushes forward or backward | "The ship cannot move. Call for a tow" |
| The ship cannot turn at all | The same |
| A trip would take more than three times as long as usual | It does not refuse. It says how long, and asks |

## 6. The ship computer

Sec. 5.9 of the [ship computer design](2026-12-29-ship-computer-and-sensors.md) gives each device a data sheet with `working`. Engines join it:

```lua
devices.engines.thrust        -- 0.6: how much of the forward thrust is left
devices.engines.turning       -- 1.0
devices.engines[2].working    -- false
devices.engines[2].state      -- "out", "weak" or "fine"
devices.engines[2].place      -- "left"
```

- **An engine is one of many.** That section shows only the better one of two of a kind. For engines a list is needed.
- **`autopilot.brake_reserve`** from there falls below 0 when an engine fails at the wrong time. So a program can notice sec. 5, item 1.
- **The states cost little to read:** they come with our own ship, as `working` does.
- **Best to do in r4 already:** keep the word `engines` free, so that programs do not break in r7.

## 7. When the ship cannot move: a tow

**Today** the [distress call](change-sets/cs33-distress-call.md) brings fuel only. And there is a gap: **when the hyperdrive breaks in a system without a station, the ship is stranded, but it cannot call** as long as its main tank is not empty. The script asks for a drive that lacks fuel, and a drive that is gone does not count (`stranded` in `DistressCall.lua`). Read in the code, not tried. It is a bug of its own, B-292, [issue 252](https://github.com/mrchriswanderson/pioneer/issues/252), with a small way out before r7: the helper brings a simple used hyperdrive.

**Three kinds, all in r7. Decided by Chris on 2026-12-30: first A, then C, then B.** The details are proposed:

| | A. A tow to a station | B. An emergency club | C. You are the tow truck |
| --- | --- | --- | --- |
| **What** | The distress call offers "tow" when engines or the hyperdrive are out | A monthly fee. Tows are free or cheap, and come faster | Jobs on the Bulletin Board: find a ship that drifts, and bring it in |
| **Price** | $150 and 1% of the ship's price: about $650 for a Coronatrix. **Who has less pays what they have,** as with fuel | About $50 a month for a small ship | You earn what a tow costs |
| **Fits** | cs33: the same window, answers, prices for friends, and pirates who listen | The insurance B-122, which comes in r5 | Tractor beams B-220, or a cable |
| **Work** | Small to medium, mostly scripts | Small, comes last | Large: two ships that fly as one need C++ |

**How a tow goes (A):**

1. You call, and choose an answer with a price and a time. The time is the flight to you, and a slow flight back at 0.5 g. Over the distance from the Earth to the Sun that is about 2.3 and 4 days.
2. The tow ship comes alongside. The screen shows it, then time passes, and you are docked. The escape pod works in the same way, so no cable has to be calculated.
3. Ship, cargo and missions stay, but deadlines go on. That is the difference to the escape pod.
4. **Without a station in the system,** the tow jumps to the nearest one, with a day for each light year, as the rescue of the pod does.

**The order fits the work:** C needs the towing of A. Until r7, B-292 has to close the gap for a broken hyperdrive.

### 7.1 When nobody hears the call (Proposed)

Chris: "We need to talk about other technology areas that we do not have the ability to call." **This section reads it as places and situations where a call reaches nobody. Chris has not confirmed that.**

**Today somebody always answers.** In a system without a station, the script lets a trader answer after 1 to 12 hours. That is kind, but far from home it is hard to believe.

**Who can hear a call:**

| Where you are | Who hears it | How fast |
| --- | --- | --- |
| **A system with a station** | The station, ships, and pirates | At the speed of light: about 17 minutes there and back over the distance from the Earth to the Sun |
| **An empty system near inhabited ones** | A ship that passes through, as today | Hours for the answer, days for the help |
| **An empty system far out,** more than about 50 light years from the next station | **Nobody,** except by chance | There is no radio between the stars. Even light would need years |
| **Anywhere, with a broken radio** | Nobody. A radio that can break is a part like an engine, and comes after them | Until it is repaired |

**The game says it before you go:** "Nobody will hear you there", on the star map and in the check before a jump. So being alone is a choice, not a trap.

**What you can do when nobody hears:**

| Way out | What it needs | Exists |
| --- | --- | --- |
| **Repair it yourself** | Crew, metal alloys or spare parts (sec. 4). A broken hyperdrive can be patched for one last short jump | The hull only |
| **Make fuel** | A fuel scoop and a gas giant | Yes |
| **Send a message drone** | A small drone with a hyperdrive for one trip, bought before you leave. It carries the call to the nearest station, and the tow comes days later | No. It fits the drones (B-157) and the mail ships (B-158) |
| **Sleep and wait** | A hibernation chamber (B-131). The AI keeps calling and wakes you when a ship comes | No |
| **Give up the ship** | The escape pod, always an option (Chris). The button for it is new, B-304 (sec. 7.2). Today the pod starts only when the hull is lost | Partly |

**Never a trap:** giving up the ship must always work, so nobody needs an old saved game. The button (B-304) has to be there before the first place where nobody answers.

**What technology opens later:**

1. **Relays and satellites** (B-147, B-158) carry a call farther inside a system, and around a planet.
2. **Mail ships and data pods** (B-158) take a call along when they pass. The news is as old as their trip.
3. **The whisper jump and the relic link** ([messages between the stars](2026-12-29-messages-between-stars.md)) send a few words between the stars at once. The first is researched, the second is found.

### 7.2 Abandon ship: the escape pod by choice

Chris (2026-12-30): "We always have an escape pod option." **Decided:** the pod is always an option. **Today** it starts only when the hull is lost, so the button is new work: B-304, [issue 254](https://github.com/mrchriswanderson/pioneer/issues/254). r4 is a proposal.

The details are (Proposed):

| Question | Answer |
| --- | --- |
| **Where is the button?** | "Abandon ship" in the ship's own screen, and in the distress call when the ship is stranded. No key, so that nobody presses it by accident |
| **What does it ask first?** | It names the ship, the cargo and the missions that would end, says what is kept, and says that there is no way back. "Stay on board" is already selected. The game saves itself just before the pod leaves |
| **What happens to the ship and the cargo?** | You lose both, as today. But the ship does not explode: it stays behind, empty and dark, and is gone when you leave the system. Once ships can tow (sec. 7 C), you could come back for it |
| **What is kept?** | As today: money, reputation, the Log Book, and the AI with its memory. A simple ship waits at the station |
| **May the AI do it?** | It may only suggest it, and open the question. Only the player presses the button, also while the AI flies |
| **When is it not offered?** | At a station, during a jump, and in combat practice |

**How:** the pod's script can start the same way as after a lost hull (`onPlayerShipLost`). Leaving without an explosion, and the ship that stays behind, need a small change in C++ (`Player::LaunchEscapePod`).

**To watch:** a player with an empty simple ship gets a full one for free, and a rescue inside a system takes no game time. By crashing the ship, that is possible today too. A rescue that takes time would make it fairer.

Life support is a design of its own, B-303, and builds on this.

## 8. How it stays fun

1. **A setting with three steps:** *Off*, *Hits and crashes*, and *Everything*, which adds service and age. *Hits and crashes* is the start (Chris, 2026-12-30). It can be changed at any time, and *Off* makes all engines fine. It gets a line on the page for the rules of a game (B-310, [draft](2026-12-30-game-rules.md)).
2. **A warning before each failure.** Weak comes before out, service is announced a month ahead, and only a hard crash is sudden.
3. **You see why.** Each message names the cause: "hit by the pirate", "service 40 days overdue".
4. **No hopeless ship.** At least one of these always works: throttling down, flying backwards, a patch, or a tow. **The first simple ship after the escape pod gets a free service,** because the player has little money then.
5. **Not too often.** With good service, nothing breaks by itself. Without it, a first weak engine after about 20 flights is the aim.
6. **It gives stories, not chores:** limping home on one engine, a pirate who aims for the engines, an engineer who is worth the wage.

## 9. Steps

| Step | What | Release | Size |
| --- | --- | --- | --- |
| **1** | A tow through the distress call, for a broken hyperdrive too (sec. 7 A) | r7 (Chris) | Small to medium |
| **2** | Engine states in C++ with thrust, turning and saving, switched only by a test script. Then measure all ships in the game | r7 | Medium |
| **3** | Hits, crashes and missiles. The screen, the AI, repairs, the setting | r7 | Medium |
| **4** | The autopilot: flying past, flying backwards, refusing | r7 | **The largest part,** and the one with the most risk |
| **5** | Service and age | r7, after step 3 was played | Small |
| **6** | Other ships lose engines too, with new measurements of fights | After step 3 (Chris) | Medium |
| **7** | You are the tow truck (sec. 7 C) | r7 (Chris) | Large |
| **8** | The emergency club (sec. 7 B) | r7 (Chris) | Small |
| **Before r7** | A way out for a broken hyperdrive, B-292 | r3.2 or r4 is a proposal | Small |
| **Before r7** | Abandon ship by choice, B-304 (sec. 7.2) | r4 is a proposal | Small |

**Step 2 is done when** a Coronatrix without one big engine flies straight with 60% of its thrust in a hidden game, and docks.

## 10. What Chris decided

On 2026-12-30, form Mac-1230-637e:

| # | Question | Decision |
| --- | --- | --- |
| 1 | **Which kind of tow first?** | **A, C, B:** a tow to a station, then you as the tow truck, then the emergency club |
| 2 | **When does the tow come?** | **r7,** with the engines. Claude had recommended r5 |
| 3 | **Do other ships lose engines too?** | **Yes,** as a second step after the player's ship |

**Also decided, in the project chat:** the escape pod is always an option (sec. 7.2).

**Still open:** sec. 7.1, the details of sec. 7.2, and the releases for B-292 and B-304.

**Not checked:** nothing here flew in the game. Not looked at: how the models of mods mark their engines, the sound of a rough engine, and whether the weight of the ships really is in line with their engines.

## History

| When | What |
| --- | --- |
| 2026-12-30 | Sec. 4: everyone can repair, with a time line, and two engineers are twice as fast (Chris). The hours are in the crew design. |
| 2026-12-30 | Sec. 8: the setting gets a place on the rules page of a new game, B-310. |
| 2026-12-30 | New: sec. 7.2, abandon ship by choice, B-304. The escape pod is always an option (Chris). |
| 2026-12-30 | Chris's answers: the order of the tows, r7, and other ships as a second step. New: sec. 7.1, when nobody hears the call. Corrected: the escape pod cannot be taken by choice today. |
| 2026-12-30 | First version. Chris decided what breaks parts: hits and crashes first, then age and missed service. |
