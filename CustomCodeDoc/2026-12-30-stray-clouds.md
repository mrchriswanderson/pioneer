---
name: 2026-12-30-stray-clouds
description: A draft design for stray clouds, hyperspace clouds that appear at random in every star system and lead anywhere (B-277), and a chapter that stands alone about fuel, parts and technology far from home (B-278). Read it before any work on clouds that a ship can enter, on parts that do not fit, or on supplies for a long trip.
metadata:
  status: draft, partly decided -- Chris chose the open time and where clouds lead (2026-12-30), the other details are Claude's proposal; nothing is built or run
  owner: Chris
  written: 2026-12-30
---

# Stray clouds, and living far from home

**What this is.** Two designs: a hyperspace cloud that takes you to a random place (sec. 1 to 7, B-277), and what you live from when you are far away (sec. 8, B-278). Sec. 8 also stands without the clouds. Issues: [206](https://github.com/mrchriswanderson/pioneer/issues/206) and [207](https://github.com/mrchriswanderson/pioneer/issues/207).
**What this is not:** code, or a promise. Everything is **(Proposed)** unless it names Chris. Every number is a first guess, except where a calculation is named.

> **What Chris said (2026-12-30):**
> - "'hyperspace cloud' as random events in every system [...] to have it lead to a random place anywhere. Another way to jump to a random place, but that it last on 2 days or so to go back and forth."
> - "If we jump too far, we'll be in a system with different technology that isn't compatible. I would include that we have engines and fuel that might not be compatible, but we do allow for scoops and
>   other ways to process our own fuel."
> - On how long it stays open: "Maybe we have a way to list how long it will stay open so the crew knows. And maybe it can be random time from a 2 day to 20 days."
> - On where it leads, with the mix of sec. 3: "That sound good for now. We can create more back stories later and have them jump into events and system we want as part of a storyline."

| Question | Answer (Proposed) |
| --- | --- |
| **How often?** | Every system can have one. You find one open at about 1 arrival in 13 (sec. 2) |
| **Where does it lead?** | Anywhere, with a mix of near and far (Chris). Half lead less than 100 light years away, and one in five into space where nobody lives (sec. 3) |
| **How long?** | A random time from 2 to 20 days (Chris), in both directions. The crew sees how much is left (sec. 4) |
| **What if it closes behind you?** | You fly home on your own hydrogen, or wait for another cloud. Nobody gets stuck (sec. 4.4) |
| **What does it cost?** | No fuel. The price is the risk, and the time (sec. 5) |
| **Does far technology fit your ship?** | Hydrogen always does. Other fuels and parts belong to a family, and the shop says before you buy whether they fit (sec. 8) |
| **What does it cost to build?** | The first version is medium: mostly scripts, and a small piece of C++ (sec. 7) |

## 1. What the game does today

Read in the code at `2942c2a3e`. **Nothing was run for this document.**

| Today | Where | So |
| --- | --- | --- |
| **No ship can enter a cloud.** It is a picture and a target | `src/HyperspaceCloud.cpp` | A script must watch the distance and start the jump |
| **The jump order asks for no drive, no fuel and no range** | `InitiateHyperjumpTo`, `src/Ship.cpp:855` | Going through is a few lines in a script. It takes the place and the days of travel, both freely chosen |
| **A script can't make an empty cloud,** only one around a ship | `Space.SpawnShip`, `src/lua/LuaSpace.cpp` | A small new function in C++ |
| **Every cloud lasts 2 days** | `HYPERCLOUD_DURATION`, `src/HyperspaceCloud.cpp` | A time of its own for ours. The same change helps the escape pod (B-276) |
| **All clouds are forgotten when you leave the system** | `SwitchToHyperspace`, `src/Game.cpp` | To go back and forth, the script keeps both ends in the saved game and puts each back |
| **Where you arrive, the game leaves a cloud at that spot,** for 2 days | `SwitchToNormalSpace`, `src/Game.cpp` | The way back is there by itself |
| **You always come out near the star,** at a random point of a ring around it, at about 100 km/s. For a star like the Sun it is 0.09 AU away | `GetHyperspaceExitParams`, `src/Space.cpp:525` | You come home near the star too, and not at the cloud through which you left |
| **The radar shows clouds** within 1 million km. The system map shows those with a ship inside, at any distance | `radar.lua`, `SystemView.cpp:163` | Finding one far away needs something new |
| **People live only in explored systems:** nearly all within about 520 light years of Sol, fewer up to 720, and beyond that only at the homes of powers | `SectorGenerator.cpp`, `StarSystemGenerator.cpp:1471` | "Anywhere" in the whole galaxy would nearly always mean nobody |

## 2. Finding one

### 2.1 How often

- **The calendar of each system is cut into parts of 72 days.** In half of them a cloud opens, for 2 to 20 days (Chris), and it closes before the part ends. So a cloud is open 7.6% of the time: **about 1 arrival in 13.**
- **The system's own number and the date decide it,** not a throw of dice when you arrive. So loading a saved game does not change it, nothing is stored until you go through, and somebody can tell you about a cloud in another system that is really there.
- **Never two at once in one system,** and none in the first days of a new game.

### 2.2 Where it hangs

Within 0.1 AU of the ring where ships come out, or near a planet, with which it then travels, and never closer than 1 million km to a station. **It must be in reach:** at 1 g, 0.1 AU takes 22 hours from rest to rest, and at 3 g 12 hours.

### 2.3 How you notice

| Way | You learn | Comes |
| --- | --- | --- |
| **Your ship, when you arrive** | "Something is open here, 0.06 AU away." Reaches 0.1 AU | First version |
| **Radar** | The cloud itself, within 1 million km | First version |
| **System map** | A mark, once your ship has noticed it | First version |
| **People** | "Two days ago something opened near the third planet." Pilots in port, the Bulletin Board, a friend | Second step |
| **Better sensors and arrays** (B-041, B-162) | From the whole system | Later |

### 2.4 How it looks

A ship's cloud is a flickering disc: red where it left, blue where it arrives. **A stray cloud is a pale gold ring with a dark middle, and it breathes slowly.** The shape differs too, so that nobody depends on the color.
On the radar and the system map it has a sign of its own. **The ring shows the time that is left:** wide and calm at first, thin and trembling in the last 2 days.

### 2.5 The name

**"Stray cloud" is a working name.** The final name is to follow.
**The rule for texts:** a *cloud* or *ship's cloud* belongs to a ship, a *stray cloud* to nobody.

## 3. Where it leads

**Chris agreed to this mix for now (2026-12-30).** Story clouds come later (sec. 3.1).

| Share | Distance | What to expect |
| --- | --- | --- |
| **Half** | 20 to 100 light years | Often people within a few jumps. A shortcut, or a new neighborhood |
| **3 in 10** | 100 to 500 | Settled, but unknown to you. Other powers, other technology (sec. 8) |
| **1 in 5** | 500 to 5,000 | Nobody. Stars that no one has seen, and you may be the first (B-172) |

- **Any star can be the other end,** also a lonely one. If every place in the galaxy were equally likely, you would nearly always come out where nobody lives, so the mix above keeps both kinds alive.
- **The cloud keeps its other end.** It does not change between two trips.
- **Black holes and relics** can later get a larger share: a cloud that leads to one is a natural start for the [relic stories](2026-12-29-relic-stories.md). It never leads into another galaxy. That stays with the black hole of B-191.

**What you know before you go in:**

| | Without the analyzer | With the Hypercloud Analyzer (level 10, $1,500) |
| --- | --- | --- |
| **That it is a stray cloud** | Yes | Yes |
| **How long it stays open** | In steps (sec. 4.2) | To the minute |
| **Where it leads** | No | Direction, distance and kind of star. The name only if the star is on your map |
| **Whether people live there** | No | Only if your map says so. Otherwise "unknown" |
| **Whether you could fly home by yourself** | No | Yes, from distance, drive and fuel |

So the analyzer turns a blind jump into a choice, which fits B-244. A reading puts the star on your map as a rumor.

### 3.1 Later: story clouds

**A story may open a cloud that leads where the story wants** (Chris: "jump into events and system we want as part of a storyline"). (Proposed) So the first version gets one place in the script that opens a cloud, and the calendar of sec. 2.1 is only its first user.

- **A story chooses** the system and the place, the other end, how long it stays open, and what waits there. A mission, or later the storybook agent (B-070), may ask for one.
- **The game keeps the rules:** never two at once in a system, always in reach, the crew sees the time that is left, and the ways out of sec. 4.4 hold.
- **A story cloud looks like any other.** Only people, a letter, a mission or a reading tell you that this one is special.
- **The first story: the player's grandfather** (Chris, 2026-12-30). A cloud carries the signature of his ship, a rare and lucky sight. You go in, find the next one in the next system, and so on,
  through a few systems with interesting things on their planets. (Proposed) The analyzer gets one more line for every stray cloud, "Signature", which nearly always says "none". And the trail needs an exception to the rule above:
  the way back and the next cloud are open in one system. At the end the grandfather sits in a broken escape pod that cannot go into a cloud (Chris). [Map design](2026-12-29-map-discovery.md) sec. 5.2.

## 4. Time

**A cloud stays open for a random time from 2 to 20 days** (Chris). (Proposed) The time runs from the moment it opens, whether or not somebody goes through. So there is one closing time, the same on both sides, and everybody can agree on it.

- **It works in both directions,** as often as you like, until it closes.
- **You usually find one that has been open for a while.** By calculation, with every length equally likely, about 7 days are left on average:

| Left when you arrive | How often | What it is good for |
| --- | --- | --- |
| **Less than 2 days** | 18% | **A way out, and hardly a way back.** For those who want to go, or a sprint |
| **2 to 4 days** | 17% | A quick look: one near planet or station |
| **4 to 10 days** | 40% | A real trip: a planet as far out as the Earth, a job, a landing |
| **10 to 20 days** | 25% | An expedition: several planets, or some loads of trade there and back |

- **So the cloud asks a question each time:** go now with what is on board, or fly to a station first for fuel and parts, and lose days of it?
- **The passage takes one hour,** whatever the distance. An ordinary jump of 17 light years takes a small ship about 8 days, by calculation.

**Ship's clouds stay as they are:** 2 days, always, and gone at once when you leave the system.

### 4.1 What you can do in that time

By calculation, for a Coronatrix with a full tank, there and back, with a fifth of the fuel kept. You also arrive at about 100 km/s, and stopping and returning to the cloud alone takes about 7 hours at 1 g, or 2 hours at 3 g.

| Time left | At 1 g you get as far as | At 3 g |
| --- | --- | --- |
| **2 days** | 0.12 AU | 0.4 AU |
| **4 days** | 0.5 AU | 1.3 AU (fuel is the limit) |
| **10 days** | 2.9 AU (fuel) | 4 AU (fuel) |
| **20 days** | 7.5 AU (fuel) | 8.6 AU (fuel) |

**From about 4 days on, a fast ship is held back by its tank and not by the clock.** Filling up on the far side, by scoop or at a station, then takes you farther.

### 4.2 How the crew knows

| | Without the analyzer | With the Hypercloud Analyzer |
| --- | --- | --- |
| **Time left** | One of six steps: *more than 10 days, 4 to 10, 2 to 4, less than 2 days, less than 12 hours, less than 2 hours* | The exact time, and the date when it closes |
| **When to turn back** | Counted from the lowest number of the step, so the advice is always safe | Exact |

- **The time is always on the screen** once you are through, with a second line: "Turn back in 9 hours." That is the time left, minus the flight back to the cloud. It also stands at the cloud on the system map.
- **When a step changes,** the crew says so, and the AI knows the exact time from then on.
- **The game slows time down** when you should turn back, and again when 2 hours are left, and 30 minutes.

### 4.3 In the last 2 days

You may still go in. **The question then says so plainly:** "This cloud closes in less than 2 days. You may not get back through it. Our own way home takes about 4 months. Go in?"

### 4.4 When it closes behind you

**Nobody gets stuck. Each step works without the one before:**

1. **Fly home on your own fuel.** Hydrogen is everywhere (sec. 8.3), and the main tank can fill the hyperdrive in flight. By calculation a Coronatrix with its first drive uses 1 t for a jump of up to 17 light years, and its tank holds 23 t.
   So 300 light years are possible without a station, if the engines use little. They take about 5 months. Farther out you must scoop on the way, or take step 3.
2. **The distress call** (cs33). A helper brings hydrogen, also where nobody lives, after 1 to 5 days. **One gap in the code:** a ship with a full hyperdrive may not call, even if no station is in reach. Fuel would not help it either, so it needs step 3.
3. **Another stray cloud opens for you.** If the first one closed behind you and no station is in reach, the game opens a new one within 10 days, for at least 10 days. It leads to less than 20 light years from a settled system.
4. **Leave the ship.** You may give it up at any time and take the escape pod. It is always rescued: today's rescue goes to a station within 50 light years, or else to Sol, in at most 60 days. Today the pod starts only when the ship is destroyed, so this needs a new order.

**The escape pod and the clouds (B-276):** the pod may use its own ship's cloud, and also a stray one (Chris). (Proposed) It takes a stray cloud only if its own is gone and the stray one is nearer than any rescue. The pod has no analyzer, so the player says yes first.

## 5. Cost, danger and reward

| | First version | Later |
| --- | --- | --- |
| **Cost** | No fuel. Your time, and jobs whose deadlines go on. With a long-lived cloud a trip can take weeks | -- |
| **Danger** | The clock. Arriving with little fuel. No station | A rough passage near the end: some hull damage, never more than 20%, and always announced |
| **Exploring** | New systems on your map, your name beside a find, data to sell (B-172) | Wrecks and creatures of the far side (B-174, B-159) |
| **Story** | A line in the Log Book for each passage | A person who came out of one and wants to go home. An explorer who did not make it back in time (B-193) |
| **Trade** | You may sell what you carry. No bonus, or it would replace ordinary trade | Letters and news that arrive years early (B-158) |
| **Pirates** | None waiting at a cloud | A few wait beside one where the law is weak. One who flees may go through, and you can follow (B-102, B-103) |
| **Other captains** | None | They race you for a find, or ask you to wait for them (B-143) |

**You never go in by accident.** The passage opens within 5 km, and only after you, or the AI with your yes, said so.

## 6. The AI copilot

**The rule stays: no sensor data, no decision.** It sees what the ship has noticed, and it reads the other end only with the analyzer on board. Without one it says: "I don't know where this leads."

| It may | It must ask first |
| --- | --- |
| Tell you about a cloud, fly near it, read it, watch the clock | **Every passage.** Also in full autonomy, when a way home is not certain |
| Work out the moment to turn back, and warn you | Staying when that moment has passed. Going into a cloud in its last 2 days |
| Fly back through the cloud in time, once you agreed to the trip | Using a cloud to flee from a fight, unless you agreed to that before |

**The question names what it knows and what it doesn't:** "Stray cloud, open for another 6 days. It leads 240 light years toward Orion, to an orange star. I know no station there. We have hydrogen for about 20 jumps, so we could get home in 4 months. Go in?"
The game has such a question already, for a jump "where there is no fuel and no way back" (`AIBridge.lua:1681`).

## 7. What it costs to build

| # | Part | Size | Where |
| --- | --- | --- | --- |
| 1 | **A cloud without a ship,** at a chosen place, with a time of its own and its own look | Small | C++: `HyperspaceCloud.cpp`, `LuaSpace.cpp`. In upstream's files, so a [change set](change-sets/README.md) |
| 2 | **The calendar:** which system has one, where it leads, when it closes. One place that opens clouds, also for stories later (sec. 3.1) | Small | New script |
| 3 | **Going through, both ends, the saved game** | Medium | The same script. Shares work with B-276 |
| 4 | **The window:** time left in steps, turning back, the question | Small to medium | The same script |
| 5 | **The four ways out** (sec. 4.4). The new cloud and leaving the ship are new | Small | The same script, and `EscapePod.lua` |
| 6 | **The analyzer reads it** | Small | `target-scanner.lua`, `system-view-ui.lua`. With B-244 |
| 7 | **The copilot** | Small to medium | `Sensors.lua`, `AIBridge.lua`. The autopilot's flight to a cloud was not tried |
| 8 | **Rumors in port** | Small | With B-172 |
| 9 | **Pirates, captains, story clouds** | Medium each | Later |

**The first version** is 1 to 5 and 7, without the analyzer: **medium in total**, probably two change sets. You notice a gold ring, go in blind, look around, and come back in time or fly home.

**To test before the design is final,** in one hidden game: the passage to a star 5,000 light years away, how long the game needs to load it, the autopilot's flight to a cloud, a game saved on the far side, and whether a cloud near a planet stays beside it for 20 days.

**The release: r5 (Proposed, a working assumption until Chris chooses).** It shares parts 1, 3 and 5 with the escape pod's way home, which is in r5 (Chris). r5 is crowded. If something has to make room, Claude would move three of its own ideas that nothing depends on: ghost ships (B-099), lurers (B-103) and
stories with bands (B-104). If nothing moves, the clouds come after the pod, and may slip to r6.

## 8. Far from home: fuel, parts and technology (B-278)

**This chapter stands alone.** It holds for every long trip, with ordinary jumps too.

### 8.1 Today everything fits everywhere

| Today | Where |
| --- | --- |
| **The main engines burn hydrogen,** $5 a ton | `mining.json`, `Ship.lua:323` |
| **Civilian hyperdrives (class 1 to 7) burn hydrogen** too. In flight you can pump it from the main tank | `Hyperdrive.lua`, `03-econ-trade.lua` |
| **Military hyperdrives burn military fuel,** $49 a ton, made from hydrogen in factories. They leave radioactive waste. It comes from the hold, and no scoop gives it | The same, `industrial.json` |
| **A fuel scoop collects hydrogen into the hold,** from gas giants and from planets whose air is mostly hydrogen. The smallest costs $3,500, needs a slot, and free room in the hold | `src/Ship.cpp:1376`, `SystemBody.cpp:306` |
| **So a ship can live without stations today:** scoop, hold, tank, hyperdrive | Follows from the lines above. Not run |
| **The AI can't do it.** No autopilot scoops fuel, and pumping is a button for the player | B-060 |
| **Any part fits any ship if slot and size match,** wherever it was made | `EquipSet.lua` |

### 8.2 Families of technology

**Who lives there decides, not the distance.** Far away it is different because others live there. Three families are enough to begin with:

| Family | Whose | What it is like | Sign |
| --- | --- | --- | --- |
| **Common** | Everybody within about 150 light years of Sol. All parts of today | As you know it | Circle |
| **Old Colony** | Human worlds farther out. Their ancestors left before the hyperdrive and were alone for up to 300 years ([history](../business-brain/world/history.md) sec. 3) | The same ideas, other sizes and plugs. The old worlds near Sol have traded for centuries, so they count as Common | Square |
| **One for each species** | The slow stone's people first (B-209, B-214) | Other ideas altogether | A shape of its own |

**What fits:**

| Thing | Old Colony | Another species |
| --- | --- | --- |
| **Hydrogen, water, ore, metal** | Fits | Fits. An atom is the same everywhere (REAL) |
| **Refined fuel, such as military fuel** | Does not fit | Does not fit |
| **Engines, hyperdrives, weapons, sensors** | With an adapter | Only after research, or as a hybrid part (B-212) |
| **Missiles** | Does not fit | Does not fit |
| **Hull repair at a station** | Fits, costs half as much again | From raw metal only |
| **Docking** | Always works | Always works. Being refused at a door is no fun |
| **Maps and logs on a PMU** (B-206) | Your AI reads them after a while | Research |
| **Programs on a PMU** | Do not run | Do not run |

**Never a surprise after buying:**

- **Each part, fuel and shop shows the sign and one of three words:** *Fits*, *Needs an adapter*, *Does not fit*. It stands beside the price.
- **The shop does not fit a part that does not work.** You can buy it as cargo: to sell, to study, or to give away.
- **Before you replace a hydrogen drive,** the game asks: "This drive burns a fuel that is sold only here. Your way home depends on it."
- **Your own parts never stop working** because you crossed a border.

**This changes one sentence of an older proposal:** the draft for the [ships of each species](2026-12-29-species-ships.md) sec. 4 says that a bought part of another species "can be used in its slot". Chris's new wish is stricter. The rule there that two species' parts mix only with a shared history or research (Chris) stays as it is.

### 8.3 How you get along

**Hydrogen is the way home.** It is the most common element there is, and your first drive burns it.

| Way | What you need | State |
| --- | --- | --- |
| **Scoop a gas giant** | A fuel scoop, and a steady hand | In the game. The AI can't yet (B-060) |
| **Ice into hydrogen** | Laser, refinery: 3 t of ice give 1 t | Planned, r5 (B-185) |
| **Buy water, split it** | The refinery | Planned, r5 (B-153, B-185) |
| **Buy hydrogen** | Any station of any people | In the game |
| **Repair with what you find** | A workshop: 1 t of metal for 1 t of hull | Planned, r5 (B-186) |
| **An adapter** | One slot of its own. The foreign part then works at about 70% | New |
| **Trade** | Your common parts are rare there. One is worth more far away, once in each region | New, small |
| **Study a foreign part** | Findings and trust, as in the [technology tree](2026-12-29-technology-tree.md) sec. 10 | With B-137. Opens the family for you |
| **Hybrid parts** | Research into both | B-212 |
| **Bring a foreign part home** | A home world that wants to learn from it | [Technology tree](2026-12-29-technology-tree.md) sec. 5.4, r8 |
| **Give up the ship** | -- | Sec. 4.4, step 4 |

**Why fly with a foreign engine at all?** It does one thing better, for example a longer jump, and its fuel ties you to the place where it is sold. So it is a choice, and never simply better.

### 8.4 What the AI does

**Before a jump or a passage that leads beyond the known stations,** it checks a short list and says what is missing. It warns, and you decide:

1. **Way home:** how many jumps on the hydrogen on board, and how long they take.
2. **Refilling:** is there a scoop or a refinery, and room in the hold? Is a gas giant or ice known there? If not known, it says so.
3. **Drive:** does it burn hydrogen? With a military drive it warns clearly.
4. **Repair:** metal in the hold, a workshop on board.
5. **Fit:** which family is sold there, as far as the map says.

**In a far port** it reads the signs, and never buys a part that does not fit without asking. **Later** it scoops by itself (B-060), which needs a new autopilot in C++.

### 8.5 What it costs to build

| # | Part | Size | Release (Proposed) |
| --- | --- | --- | --- |
| 1 | **The AI's list before a far jump,** with today's fuels only | Small | r5, with the clouds |
| 2 | **Pumping by the AI:** hold to tank, tank to hyperdrive | Small | r5 |
| 3 | **An autopilot that scoops** (B-060) | Medium to large, C++ | r6, unless it is wanted sooner |
| 4 | **Families and signs,** and the shop's three words. Every part gets a family in one list of ours, so upstream's files stay | Medium | r7, when factions differ and other species fly (B-201, B-214) |
| 5 | **Old Colony parts,** a first handful, and the adapter | Medium | r7 |
| 6 | **A fuel that only one people makes.** A new good can change every market (B-230), so it needs a test first | Medium | r7 or r8 |
| 7 | **Study, hybrids, bringing it home** | Large | r8, with B-212 and B-132 |

**Until r7 everything still fits everywhere.** That is all right for the first stray clouds: beyond 720 light years there is hardly anybody who could sell you anything.

**The danger of this chapter is bookkeeping.** If players have to compare tables, it failed. So there are three families and three words, and hydrogen always works.

## 9. Decided and still open

| # | Question | Answer |
| --- | --- | --- |
| 1 | **How long does it stay open?** | A random time from 2 to 20 days, and the crew can see it (Chris, 2026-12-30). That the time runs from the opening is Claude's reading |
| 2 | **Where may it lead?** | Anywhere up to 5,000 light years, with the mix of sec. 3, for now. Story clouds later (Chris, 2026-12-30) |
| 3 | **What is it called?** | "Stray cloud" is a working name. The final name is to follow |
| 4 | **Which release?** | **Open.** Working assumption: the clouds and the AI's supply list in r5, families of technology in r7 |

## 10. Others who did this

| Game | What it does | What we take |
| --- | --- | --- |
| **EVE Online** | [Wormholes](https://wiki.eveuniversity.org/Wormholes) open at random, last from some hours to about a day, and close sooner the more mass goes through. Players run a [rescue service](https://www.pcgamer.com/eve-signal-cartel-interview) for the stranded | A clock and the fear of being left behind. We leave out the limit by mass |
| **Oolite**, open source | Another ship's [hole](https://bb.oolite.space/viewtopic.php?p=125398) can be entered without fuel | Following somebody, as a later step |
| **X series** | A drive with a small chance to end at [a random gate](https://egosoft.com:8444/confluence/x/ewiRAg) | Nothing. Ours is a place that you find, not a part that you buy |

**We take thoughts, never content.** This rests on search results, and nobody played them for this.

## 11. How sure is this?

| | |
| --- | --- |
| **Read** | Sec. 1 and 8.1, with the files named |
| **Calculated** | Flight times, without the pull of the star, and with the ship's full weight all the way. How often a cloud is open and how much time is left. The range and the days of a Coronatrix, with 49 t in all and its class 1 drive |
| **Inferred** | That one small function in C++ is enough, and that living without stations works today |
| **Guessed** | How often, the shares, all prices, sizes of work and releases |
| **Not tried** | Everything in sec. 7 under "to test" |

## History

| When | What |
| --- | --- |
| 2026-12-30 | Sec. 3.1: the grandfather's story is a trail of several clouds, and needs two in one system (Chris wants the trail, the exception is a proposal). |
| 2026-12-30 | Sec. 3.1: the first story for these clouds is the grandfather's ship (Chris). |
| 2026-12-30 | Open for a random 2 to 20 days, and the crew sees it (Chris): sec. 4 is new. The mix is agreed for now, and story clouds get a place (Chris): sec. 3.1. Sec. 4.1 now counts the fuel; before, 3 g in 4 days gave 1.5 AU, which a Coronatrix can't pay for. |
| 2026-12-30 | First version (Chris: clouds as random events in every system, and fuel and parts that may not fit far away). |
