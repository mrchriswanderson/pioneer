---
name: 2026-12-30-life-support
description: A first draft design for life support on board (B-303) -- what the game has today, what a person needs per day by NASA's numbers, one number for the player ("days of life support left"), what can fail, the ways out up to the escape pod, and what the AI first officer does. Read it before any work on air, water, food, crews, passengers or hibernation.
metadata:
  status: draft, partly decided -- Chris chose r5 for the number, the escape pod at 0 days, and Full at the start (2026-12-30); the rest is Claude's proposal, and nothing is built
  owner: Chris
  written: 2026-12-30
---

# Life support: air, water and food on board

> **Since 2026-12-31 (Chris):** life support is in **r6**, with the stray clouds. Abandoning the ship by choice (B-304) is in r4. Ice (B-185) is in **r6.1**. The [backlog](backlog.md) is right where a release below differs.

**What this is.** A first design to talk about: B-303, [issue 261](https://github.com/mrchriswanderson/pioneer/issues/261).
**What this is not:** code, or a promise. Everything is **(Proposed)** unless it names Chris.

> **What Chris said (2026-12-30):** "We always have an escape pod option. We have not talked about life support systems for the game yet."
> **Decided (form Mac-1230-be8a):** the number comes in r5, and parts that break in r7. At 0 days the pod leaves by itself with everybody. A game starts with *Full*, "but maybe we make this a config option in the game setup?" That page is B-310, [draft](2026-12-30-game-rules.md).

| Question | Answer (Proposed) |
| --- | --- |
| **What is there today?** | Nothing for people. Only live animals and slaves in the hold need life support (sec. 1) |
| **What does the player see?** | One number: **days of life support left**, and what runs out first (sec. 3) |
| **Does it matter on a normal trip?** | No, and it should not. A full ship has 60 days, and most trips take 1 to 20. It matters far from home, when stranded, and when something breaks |
| **What can break?** | The recycler and the hull. Power later (sec. 4) |
| **Can somebody die of it?** | No. The escape pod is always there (Chris), and at the end it leaves by itself (sec. 5) |
| **Can I switch it off?** | Yes: off, simple or full, chosen when a game starts (sec. 8) |

**The marks,** as in the [technology tree](2026-12-29-technology-tree.md): **REAL** has a source. **PLAUSIBLE** is allowed by known physics. **INVENTED** is made up for the game. In addition, **CALCULATED** is worked out here from real numbers and a stated assumption.

## 1. What there is today

Read in the code at `220649f0e`. **Nothing was run in the game for this document.**

| Today | Where | So |
| --- | --- | --- |
| **Cargo:** live animals and slaves die in the hold, one ton every 5 seconds, unless the ship has the part "cargo life support" ($700). It does nothing while docked | `data/modules/LifeSupport.lua`, `data/libs/Commodities.lua:61` | This stays as it is. It is a yes or no, without days |
| **Crew:** they have a wage, skills and an age. They need no air, water or food | `data/modules/CrewContracts` | A stranded ship can wait for ever |
| **Cabins:** a berth holds a passenger. Nothing is used up. The ship knows how many berths it has and how many are taken | `data/libs/Passengers.lua` | We can count the people on board without new code in the engine |
| **Goods:** water, liquid oxygen, grain, fruit and vegetables, meat and air processors are traded | `data/economy/` | No new goods are needed |
| **Power:** the ship has none that can run out. Shields and lasers have numbers of their own | `src/Ship.cpp` | "Power fails" would be a new system (sec. 4) |
| **The hull** is a number. There are no holes and no air | [damage design](2026-12-30-damage-and-towing.md) sec. 1 | A leak is new too |

**The escape pod** ([cs29](change-sets/cs29-escape-pod.md)):

- **It has no time limit.** Help answers after 8 seconds and has the pod at most 75 seconds later. Nothing can damage it.
- **The way home takes no game time inside the system.** Without a usable station there, it takes a day for each light year, 2 to 60 days, and nobody on board needs anything.
- **It starts only when the hull is lost.** The player cannot choose it. "Abandon ship by choice" is a feature of its own, B-304, [issue 254](https://github.com/mrchriswanderson/pioneer/issues/254), and this design uses it.
- **Its ship file says 8 people, but everybody gets out,** also from a ship with 106 berths. Nothing checks it, and we leave that alone.

## 2. What a person needs

### 2.1 For one day

For an astronaut of 82 kg who also exercises:

| | Kilograms a day | Mark | Source |
| --- | --- | --- | --- |
| **Oxygen** | 0.9 | REAL | NASA [1], table 3-31: 0.895 |
| **Water to drink and for food** | 3.2 | REAL | NASA [1], table 3-31: 3.217 |
| **Water to wash and flush** | 0.7 | REAL | NASA [1], table 4-20, for a ship under way |
| **Food, with its packages** | 2.4 | REAL | NASA [1], p. 59 of the text: 2.39, the average planned for the space station |
| **All of it, without recycling** | **7.2** | CALCULATED | The sum |
| **Breathed out: carbon dioxide** | 1.1 | REAL | NASA [1], table 3-31: 1.085 |

### 2.2 What recycling gives back

| | Today, on the space station | Mark |
| --- | --- | --- |
| **Water** | **98%**, reached in 2023. Before that, 93 to 94% | REAL [2] |
| **Oxygen from carbon dioxide** | **About 47%.** This method cannot get past 50%. The goal for long trips is 75% and more | REAL [3] |
| **Food** | Nothing worth counting | REAL as far as Claude knows, without a source looked up |

**With this, 7.2 kg a day become about 3.0 kg** (CALCULATED): 2.4 food, 0.5 oxygen and 0.1 water. **So a ship that recycles does not run out of air or water first. It runs out of food.**

**Our ships recycle as well as the space station does today,** although the game plays more than a thousand years later. That is a choice: the numbers are real, and better recyclers are something to buy.

### 2.3 What kills first when it all stops

One person in a closed cabin of 50 m3 (an assumption), with nothing working. CALCULATED:

| After | What happens |
| --- | --- |
| **8 hours** | Carbon dioxide reaches 3 mmHg, NASA's limit for the average of an hour [4]. Headaches begin about there |
| **3.4 days** | It reaches 4%, which is "immediately dangerous to life or health" [5] |
| **4.4 days** | Only now is there too little oxygen |

**Bad air comes before too little air.** This is a good surprise for a story, and the AI can explain it.

## 3. How it plays

### 3.1 One number

> **Life support: 60 days (food)**

- **It is the smallest of three stores,** and the word in brackets says which one. The player never has to read three gauges. The Ship information page has the details for those who like them.
- **It is hidden while all is well.** Below 20 days it appears on the flight screen, yellow. Below 5 days it is red.
- **It counts people:** the player, the crew and the passengers.

### 3.2 The stores

Each place on board, a crew seat or a berth, brings its own store (INVENTED, from the real numbers):

| Store | For each place | With the recycler | Without it |
| --- | --- | --- | --- |
| **Food** | 143 kg | **60 days** | 60 days |
| **Oxygen** | 31 kg | 60 days | 35 days |
| **Water** | 55 kg | About 700 days | **14 days** |

- **So a full ship has 60 days, and 14 when the recycler breaks.** That is all the player has to know.
- **More people use more.** A Coronatrix has 3 places: alone you have 180 days, with two passengers 60.
- **The weight is not counted.** It is about 230 kg for each place, 0.7 t on a Coronatrix of 60 t. Counting it would change how every ship flies.

### 3.3 Does it matter?

| Trip | Days | Of the 60 |
| --- | --- | --- |
| The Earth to the Sun's distance, Coronatrix, nonstop | 1.6 | 3% |
| As far as Saturn, 9.5 times that | 5 | 8% |
| As far as Neptune, 30 times that | 9 | 15% |
| Four jumps over 38 light years, seen in a test ([cs10](change-sets/cs10-star-jumps.md)) | 20 | 33% |
| Waiting for a tow and being towed ([damage design](2026-12-30-damage-and-towing.md) sec. 7) | 6 | 10% |
| A [stray cloud](2026-12-30-stray-clouds.md), which stays open for up to 20 days | up to 20 | 33% |
| **The same with a broken recycler** | 20 of 14 | **Too long** |
| **Stranded where nobody hears the call** | No end | **Too long** |

The first three are CALCULATED with full thrust all the way.

**So it is not a chore.** Nobody has to think of food between two stations. It becomes a story in four cases: far from home, stranded, broken, or crowded.

**A clock to keep in mind:** at 10,000x a day passes in less than 9 seconds, and 60 days in less than 9 minutes. So **each warning must slow time down to 1x,** or it is no warning.

### 3.4 Filling up

| Where | How |
| --- | --- |
| **At a station** | By itself at each docking. In *Full* it costs $1 for each person and day that is missing: a 10-day trip alone costs $10. **Who has no money still gets 10 days,** so nobody is stuck at a station |
| **From the hold** | One button: "Use 1 t of water" or "Use 1 t of grain". 1 t of food feeds one person for about 420 days, and 1 t of water lasts 260 days even without a recycler |
| **From ice** | Ice from asteroids is planned already (B-185). It gives water, and oxygen from the water: 1 t of ice has oxygen for about 990 days. **Ice gives no food** |

**An honest limit:** with 1 t of grain one pilot can live on board for more than a year. This is realistic, and it makes life support easy for a small crew that plans ahead. **It is a real cost for passenger ships:** 60 people eat a ton of food in a week.

### 3.5 Parts to buy

| Part | What it does | Mark |
| --- | --- | --- |
| **Standard recycler** | In every ship from the start, also in old saved games | REAL |
| **Better recycler** | 75% of the oxygen, later more. **The gain is small as long as food runs out first,** so its real use is that it breaks less often | PLAUSIBLE |
| **Spare recycler** | Takes over when the first one breaks | REAL |
| **Garden** | Grows a part of the food and cleans some air. It takes a cabin. It is the only way for a full ship to last more than 60 days without supplies | PLAUSIBLE |

## 4. What can fail

**It follows the engines of the [damage design](2026-12-30-damage-and-towing.md):** fine, then weak, then out. A shot never skips a step. It comes with them in r7, and only in the setting *Full*.

| What | What happens | Repair |
| --- | --- | --- |
| **The recycler is weak** | It gives back half. On a full ship, water then lasts about 28 days | The crew, with metal alloys, as with an engine |
| **The recycler is out** | 14 days on a full ship, and water runs out first | From out to weak in flight. Fine at a station |
| **A leak in the hull** | Air is lost. Only a small leak is played: 1 mm2 leaves about **a day** (CALCULATED). In the game a leak costs oxygen from the store until somebody seals it, so the number falls faster | A patch, 1 hour |
| **A large hole** | 1 cm2 would leave **14 minutes** (CALCULATED). In the game the doors close by themselves, and it counts as a small leak | The same |
| **Power** | The recycler and the fans stop. A battery and filters keep the air good for 3 days (INVENTED) | **Later,** when ships have power that can fail. Not in the first version |

- **Causes, in the order that Chris chose for engines:** hits and crashes first, then age and missed service.
- **Not two at once:** one hit breaks an engine or the recycler, never both.
- **Leak times** are for a cabin of 50 m3, until the oxygen is down to what NASA allows for one hour (15.2 kPa).

## 5. Ways out

**From the easiest to the last one:**

| # | Way out | What it does | Release |
| --- | --- | --- | --- |
| 1 | **Go to the nearest station** | The AI knows whether the days are enough for the way | With the number |
| 2 | **Use goods from the hold, or ice** | Sec. 3.4 | With the number, ice with B-185 |
| 3 | **Ration** | Half the food: it lasts twice as long. Water without washing, 2.5 kg a day, NASA's smallest amount [6]: 14 days become 22. **The crew likes you less each week** | r6 |
| 4 | **Repair** | Sec. 4 | r7 |
| 5 | **Call for help** | The distress call today brings fuel. It can bring supplies too, with a tow in r7 | r7 |
| 6 | **Hibernate** (B-131) | Who sleeps uses a fifth (INVENTED). 60 days become 300 | r6 |
| 7 | **The escape pod** | **Always (Chris)** | By choice: B-304, [issue 254](https://github.com/mrchriswanderson/pioneer/issues/254) |

**The rule for the pod (Proposed), so that "always" is true:**

1. **It has a store of its own,** which nothing on board can use up or break. The people in it sleep, so it has no number and no time limit, as today.
2. **It takes everybody:** crew and passengers.
3. **At 0 days it leaves by itself (Chris),** after warnings at 20, 10, 5, 3 and 1 days. The ship and its cargo are lost, the people are not. During a jump it waits until the ship arrives. Then everything goes on as in cs29: a rescue, a station, a simple ship.
4. **It must be possible to choose it before life support can reach 0.** So B-304 has to be there in r5 at the latest.

**So life support can cost you the ship, but never a person and never the game.**

## 6. The AI first officer

**The AI needs no air.** It is an implant in the captain (Chris, B-204), with a link to the ship computer. While people sleep, it can fly, call, repair what a machine can repair, and wake somebody. This makes hibernation safe, and gives the AI a part that no person could play.

**What it watches and says:**

| When | What it says or does |
| --- | --- |
| **Before a jump or a long flight** | "The trip takes 34 days there and back. We have 60." It joins the check before launch (B-062) and the supply list before a far jump ([stray clouds](2026-12-30-stray-clouds.md) sec. 8.4) |
| **The way home gets too long** | It warns when the days left are less than twice the way to the nearest station. **This matters more than any fixed number of days** |
| **New passengers** | "With two more people we have 60 days, not 180" |
| **Something breaks** | What, how long it lasts now, and the two best ways out. Time goes to 1x |
| **People sleep** | It keeps watch, and wakes the captain for reasons that were agreed on before (B-131) |
| **The last days** | It suggests the pod. **It never launches it without the captain's yes,** except at 0 days, when the ship does it by itself |

**For the AI:** `status` gets `life_support`, with the days, what runs out first, the people and what is broken. A warning ends its wait.

**For programs in the ship computer** ([design](2026-12-29-ship-computer-and-sensors.md) sec. 5.9):

```lua
devices.life_support.days_left       -- 41
devices.life_support.runs_out_first  -- "food", "water" or "oxygen"
devices.life_support.people.awake    -- 3
devices.life_support.people.asleep   -- 0
devices.life_support.recycler        -- "fine", "weak" or "out"
devices.life_support.leak            -- false
```

**Best to do in r4 already:** keep the word `life_support` free, as with `engines`.

## 7. Other species, later

The [species file](2026-12-29-species-file.md) already has `needs`, `liquid_inside`, `energy_from` and the trait `dies_in_oxygen`. Life support can read them:

- **A guest with other needs takes a cabin of its own,** with its own air. The slow stone's people die in oxygen, and need no food as we know it.
- **Its ship has other stores.** So a wreck of theirs may have nothing that you can breathe or drink.
- **The player still sees one number.** The word in brackets changes.
- **Not before r7,** when species join the factions (B-201). Until then: do not write "oxygen" into the code where "what this person breathes" is meant.

## 8. How it stays fun

| Setting | What it does |
| --- | --- |
| **Off** | No number, no costs, as today |
| **Simple** | The number and the warnings. It fills up free at each docking. Nothing breaks |
| **Full** (at the start, Chris) | Filling up costs money, from r5. Rations from r6. Leaks and a recycler that can break from r7, unless "Parts that fail" is off |

1. **No sudden end.** Even the worst failure leaves days, and each step has a warning.
2. **No bookkeeping.** One number, filled by itself. If a player has to look at a table, it failed.
3. **The setting is chosen in the New Game window** and can change at any time ([game rules](2026-12-30-game-rules.md)). *Off* and *Simple* repair everything at once.
4. **Old saved games** load with life support *off* and a message. Who switches it on starts with full stores and a recycler that works, also in the middle of nowhere.
5. **Only the player's ship.** Other ships need no life support, so traders and pirates stay as they are. A stranded ship that you rescue can have a number in its story.
6. **Combat practice** ignores it.
7. **It gives stories:** the long way home on half rations, a captain who lets everybody sleep and trusts the AI, a passenger ship with a broken recycler and nine days to go.

## 9. Steps

| Step | What | Release (Proposed) | Size |
| --- | --- | --- | --- |
| **1** | The number, the stores, warnings that slow time down, filling up at stations for money, the setting (B-310), and the AI's words | **r5 (Chris),** with the stray clouds, the first trips where it matters | Small to medium, scripts only (not tried) |
| **2** | Food and water from the hold, then ice | r5, ice with B-185 | Small |
| **3** | Rations, and people who sleep | r6, with hibernation (B-131) | Small |
| **4** | The recycler, leaks and repairs, in *Full* | r7 (Chris), with the engines (B-290) | Medium |
| **5** | Better recyclers and the garden | r7 or r8, with the technology that changes (B-132) | Small |
| **6** | Other species | After B-201 | Medium |

**Step 1 is done when** a hidden game with three people on board shows 60 days, 50 after ten days of flight and after a jump, and 60 again after docking, and when an old saved game loads with life support off.

**What needs care in step 1:** a jump takes days in one step, and at 10,000x a check every 5 seconds of game time would run far too often. So the script stores when it last counted, and works out the rest from the time that passed.

## 10. What Chris decided

On 2026-12-30, form Mac-1230-be8a:

| # | Question | Decision |
| --- | --- | --- |
| 1 | **When does the number come?** | **r5,** with the stray clouds. What breaks comes in r7 |
| 2 | **What happens at 0 days?** | **The pod leaves by itself** with everybody. The ship is lost, and nobody dies |
| 3 | **Which setting at the start?** | ***Full,*** and an option in the game setup (B-310). Claude had recommended *Simple* |

**Not checked:** nothing ran in the game. The sizes of the stores, the prices and the fifth for sleepers are first guesses. The cabin of 50 m3 is an assumption. The water that food brings along is left out, which makes the numbers a little too strict.

## Sources

1. NASA, [Life Support Baseline Values and Assumptions Document](https://ntrs.nasa.gov/citations/20210024855), NASA/TP-2015-218570 Rev 2, February 2022. The tables were read in the document itself.
2. NASA, [water recovery milestone on the space station](https://www.nasa.gov/missions/station/iss-research/nasa-achieves-water-recovery-milestone-on-international-space-station), 2023.
3. NASA, [Spacecraft Oxygen Recovery](https://www.nasa.gov/spacecraft-oxygen-recovery-scor), for the 47%, and [Exploration Lessons from ISS](https://ntrs.nasa.gov/api/citations/20230015330/downloads/Exploration%20Lessons%20from%20ISS.pdf), for the 50% and 75%.
4. NASA, [technical brief on carbon dioxide](https://www.nasa.gov/wp-content/uploads/2023/12/ochmo-tb-004-carbon-dioxide.pdf), OCHMO-TB-004.
5. NIOSH, [carbon dioxide, IDLH](https://www.cdc.gov/niosh/idlh/124389.html): 40,000 ppm.
6. NASA, [technical brief on life support](https://www.nasa.gov/wp-content/uploads/2023/12/ochmo-tb-002-eclss.pdf), OCHMO-TB-002: at least 2.5 liters a day.

Sources 2 to 6 were read as search results, not from start to end.

## History

| When | What |
| --- | --- |
| 2026-12-30 | Chris's answers: r5, the pod at 0 days, and *Full* at the start with an option in the game setup. Old saved games now load with life support off. |
| 2026-12-30 | First version, for discussion. |
