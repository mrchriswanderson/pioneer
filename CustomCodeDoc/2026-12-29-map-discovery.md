---
name: map-discovery
description: Draft design for a map that you discover (B-172) -- what is hidden and what is public, how planets are found, maps that people own, sell and fake, finds that help you travel, and what it costs in the engine and may break. Read it before you change what the galaxy map, the system map or the copilot shows about a star system.
metadata:
  status: draft -- decided by Chris (2026-12-29) are the seven answers in sec. 8, the finder's name on the map (sec. 4.2) and the wish for a living map with explorers and their logs (sec. 4.3 and 4.4), and (2026-12-30) the wish that the Hypercloud Analyzer is part of the story and of mapping (sec. 4.5), and the grandfather's trail, a row of stray clouds with the signature of his ship (sec. 5.2); the rest is a proposal, and nothing is built or tested
  owner: Chris
  written: 2026-12-29
---

# A map that you discover

**What this is.** A proposal for B-172 in the [backlog](backlog.md): the map shows what somebody has found, not everything that exists. It belongs to research, sec. 10 of the
[technology tree](2026-12-29-technology-tree.md). **What this is not:** code, or a promise. Everything is **(Proposed)** unless it names Chris or is marked as decided.

**What Chris said** (2026-12-29): "Do we want to build out a system about map views and discovery of planets and systems, and use our radar and other things to find them? [...] the map is very large, and it's interesting that we can
see everything compared to maybe a discovery of each of the planets throughout the space systems." And: "we could find maps and other items to help us trave[l] somewhere."

| | |
| --- | --- |
| **What changes?** | Everything beyond the settled worlds around Sol must be found (decided) |
| **What stays?** | The settled worlds around Sol are on every map, so beginners do not get lost (decided) |
| **Who names things?** | Whoever lives there. You name only what is on nobody's map (decided, sec. 4.1) |
| **Who gets the credit?** | The first pilot to find something. Their name stands beside it on the map (decided, sec. 4.2) |
| **How do you find things?** | Large planets by looking from far away, small ones by going near, hidden things with better sensors, and some with a map from somebody else |
| **Does the map change?** | Yes. People give you maps of their home, and travelers make the known part grow (wanted by Chris, sec. 4.3). The logs of lost explorers fill gaps (sec. 4.4) |
| **Can you follow others?** | Yes. The Hypercloud Analyzer reads where a ship jumped to, and that puts a place on your map (wanted by Chris, sec. 4.5) |
| **What is a map worth?** | You sell it, trade it, publish it, or keep it. It can be old, or a lie |
| **What does it cost to build?** | The first part is mostly scripts, with a small change in C++ (sec. 6) |
| **The biggest trap** | The game's own "unexplored" flag also removes the people. So we must not use it to hide places (sec. 1) |

## 1. What the game does today

Read in the code at `6f9bab6e1`. Nothing was run.

| Today | Where |
| --- | --- |
| **Each star system is explored or not.** There is nothing in between | `ExplorationState`, `src/galaxy/StarSystem.h:36` |
| **Nearly everything within about 520 light years of Sol is explored** at the start. From there to 720 it gets less, and beyond it only the homes of powers are | `src/galaxy/SectorGenerator.cpp:177` |
| **An unexplored system** is gray on the galaxy map, and its system map stays empty. The kind of star is shown | `SectorMap.cpp:1081`, `system-view-ui.lua` |
| **Arriving is enough to explore it.** After one second for each planet and moon, all of it is on the map | `data/modules/System/Explore.lua` |
| **An unexplored system has no people and no stations, also after you explored it** | `StarSystemGenerator.cpp:1471` |

**So Chris sees everything because everybody starts in the middle of the explored part.** The first unexplored star is hundreds of light years away.

**The trap.** If we marked more systems as unexplored, their people and stations would vanish. **So what you know needs a list of its own,** next to the flag, and the galaxy itself stays as it is. That is also good for saved
games: no world moves or changes.

## 2. Four levels of knowing

| Level | You know | You get it from |
| --- | --- | --- |
| **1. Rumor** | There is a star, and somebody says there is more | Talk, an old log, a story |
| **2. Seen from far** | The kind of star, and its large planets | Every telescope. This is the start for all lonely stars |
| **3. Scanned** | A planet or moon with its orbit, size and rough data | Finding it in the system (sec. 3), or a map |
| **4. Visited** | Exact map, metals, air, life | Being there, and scanning it |

- **Levels 1 and 2 belong to a star system. Levels 3 and 4 belong to each planet and moon.** So one system can be half known.
- **Level 2 is REAL.** Astronomers find planets of far stars by the [wobble and the dimming](https://en.wikipedia.org/wiki/Methods_of_detecting_exoplanets) that they cause. Large planets and near orbits show first, small and far ones stay hidden.
- **At the start (decided):** the settled worlds around Sol are on every map. As Claude reads it, that means level 3 for all their planets, moons and stations.
- **"Around Sol" means about 50 light years (decided).** The three ready starting places lie well inside it. Whoever chooses another place to start gets the map around that place (Proposed).
- **Some rumors reach farther (decided).** A few places beyond the 50 light years are on level 1 from the start: a name, a direction, and a story that may be wrong.
- **Everything farther out must be found (decided).** That includes settled worlds far away: you see the star, and learn that people live there from a map, from talk, or by going.
- **Lonely stars near Sol** are not settled worlds, so they start at level 2, and there is something to find one jump from home.
- **Each station gives you the public map of its neighbors,** the settled systems within a jump or two. So the known part grows as you travel, and there is always a next stop with fuel.
- **Except what somebody hides.** A pirate base or a secret laboratory in a public system can be missing on the map. That is for stories, and comes later.

## 3. Finding things in a system

**You arrive, and look around.** The larger a world, the farther away you notice it:

| A world like | Found from | So |
| --- | --- | --- |
| **Jupiter** | 47 times the distance from the Sun to the Earth (AU) | At once, almost everywhere |
| **The Earth** | 4 AU | Soon after you arrive, when it is not too far out |
| **The Moon** | 1.2 AU | When you fly through the inner system |
| **Ceres**, a large asteroid | 0.3 AU | When you go looking |
| **A rock of 20 km** | 1 million km | Only when you are nearly there |

- **The rule is one line:** 100,000 times its radius. It is a guess, to be tuned while flying.
- **A better eye sees farther.** The telescope and the gravity sensor from the [sensor concept](2026-12-26-sensors-and-ship-computer.md) sec. 4 multiply it, for example by 3 and by 10. An array of drones (B-162) looks from several places at once, and finds what hides behind a planet.
- **Radar and ping do not find planets.** Their [ranges](2026-12-29-sensor-parts.md) are hundreds or thousands of kilometers, and planets are millions apart. **They find the small things:** a wreck, a cache, a drifting box (sec. 5). The ping is made for that: "something could be out there".
- **You can see what is not on the map.** A planet in the window is there, whether you found it or not. It has no name and no mark. Pointing at it is a way to find it.
- **You are told what is missing, now and then.** "The third planet wobbles. Something pulls at it." That is the first step of research, notice (tree, sec. 10.1), and the AI can help to work out where to look.

## 4. Different people, different maps

- **Everybody has a map of their own.** The powers know their space. Pirates know where to hide. Scientists know the strange stars. Traders know the shortest way.
- **You can trade maps, buy, steal or share them.** The seller tells you the region and how old it is, not what is in it.
- **New maps are worth money**, once. More for far places, more for level 4, and most for something odd. They count for the science track (B-140), and as findings (tree, sec. 10.3): keep, publish, sell or give away.
- **A map can be old.** A station on it may be closed, because places change (B-141, B-142). Planets stay, so only what people build gets old.
- **A map can be false.** It shows a moon that is not there, or leaves out a base. You find out by flying there. A seller with a good name does not lie, and one who lied loses it.
- **Maps travel like all news:** by mail ship, data pod or your own ship (B-158). When you publish one, the next star knows it weeks later.

**How others know things without costing anything:** nothing is stored for them. A rule works it out when you ask: a power knows its own systems, a band knows what is near its home. Only what you traded is saved.

### 4.1 Who gives the names

**Decided** (Chris, 2026-12-29): "If we find civilizations, they have already named their planets. [...] When we meet a civilization and they give us a map, we will keep their names. When we find things that haven't been on maps or labeled by
others, then we can name them."

| The place | Its name |
| --- | --- |
| **Somebody lives there, or it is on a map of theirs** | Theirs, always. That counts for people and for any other civilization (B-159) |
| **It is on nobody's map** | The first finder may name it. Later the name shows up on other people's maps |

How that could work in detail **(Proposed)**:

- **A catalog number is not a name.** Until somebody names a planet, the map shows the star and a letter.
- **A name counts when you publish it.** It then travels like all news, by mail ship and data pod. If two captains name the same moon, the one who published first wins.
- **You named it, and then you meet those who had a name for it already:** theirs goes on the map. Yours stays in your Log Book, with the date.
- **The AI may suggest names,** and you decide.

### 4.2 Who found it first

**Decided** (Chris, 2026-12-29): "We will need a way to have the pilot name put next to the discovery when they fond it first." So the map shows the first finder's name beside the place. The details are **(Proposed)**:

> **Barnard's Star c** -- found by Ana Reyes, 14 May 3227

- **The date stands beside the name.**
- **It covers** star systems, planets, moons, and finds such as wrecks and relics.
- **Others can be first too:** other captains, and AI captains when they come (B-143). So you sometimes read somebody else's name, and that is what makes your own worth something.
- **Finding and naming are two things.** The finder's name stays, whatever the place is called later. You need not think of a name to get the credit.
- **Where people live, nobody "found" it.** The place has its own name (sec. 4.1), and no pilot stands beside it. The first pilot from outside to visit gets a line in the Log Book.
- **First means first to publish,** as with names. A find that you keep secret shows your name only on your own map, and somebody else can still be first.
- **Your AI tells you** when a place has no finder yet, and when you have just become one.

**In the game today** (read at `1fa31ac8e`, not run): when you are the first to explore a star system, the game keeps the date and shows it in the short text of the system. It keeps no name, and nothing for single planets. The pilot has a
name already, and the Log Book uses it. So the finder and the date go into the new list of what you know (sec. 6), one entry for each find. Small, a guess.

### 4.3 The living map

**From Chris** (2026-12-29): "We do want to have NPCs that can provide maps to where they come from. So a area can have people and travels that branch off with their ships and other things. So we would create a living map. Other
travelers..." So it is wanted. The release and everything below are **(Proposed)**, and there is room for more, because Chris is still thinking about it.

**The idea in one line:** every area grows like a tree. The settled worlds are the trunk, travelers are the branches, and each traveler can show you the branch that they came along.

#### People who bring a map

| Who | Where you meet them | Which map they have |
| --- | --- | --- |
| **A person in port** | "In port today" at the station | Their home system, and the settled worlds one jump around it |
| **A trader in flight** | You call the ship | The system that they came from |
| **A captain whom you know** (B-143) | In port, in space, in the news | Home, and every place on their travels. A friend tells you more than a stranger |
| **Other travelers** | A passenger, a pilgrim, a scientist, a family that moves | One place that matters to them, and why. That is a rumor (level 1), or a story |

- **You ask, and it is a talk.** Some give it for nothing, some want money, a favor, or a map of yours. Nobody gives away a place that they want to keep for themselves.
- **They know their home well, and the rest badly.** So a map is exact near home, and thin at its edge. The names on it are the names that they use at home (sec. 4.1).
- **The map says whose it is and how old it is.** "From Ines Varga, two years old."

#### Areas that grow

There are two kinds of growing, and only the second one needs new stations:

| | What happens | What you see | Needs C++ |
| --- | --- | --- | --- |
| **1. The known part grows** | Travelers from an area scan the next star along a road, and publish it | A new star on the maps of that area, with the finder's name (sec. 4.2) | No |
| **2. The settled part grows** | At the end of a road people stay. First a camp, which is a ship that is parked there, later a station | Lights where nobody lived before | The camp: no, by today's knowledge. The station: **yes** (B-142) |

- **A road** goes from a settled system to one star after another. An area has one to three of them, and each has a character by its track (B-140): traders look for the short way, scientists for the strange star,
  the military for a good place to watch from, and the faithful for a lonely one.
- **The pace is fixed,** about one new star in a month for each area. More travelers do not make it faster, for the reason in the [captains draft](2026-12-29-tracks-and-captains.md) sec. 3: otherwise everything is soon full.
- **You can push a road.** Publish your own map of the next star, bring what a camp needs, or escort the ship that goes first. Then that road goes on earlier, and people there know your name.
- **A road can stop.** Pirates, no fuel, or a ship that did not come back. The last one is a mission: go and look for them.
- **Two areas meet.** When their roads touch, their maps join, and trade between them begins. That is a day for the news.

#### The same captains do it

No new kind of person is needed. The captains of B-143 get one more job, **"go and look at the next star"**, and carry their maps with them:

1. **A captain sets out** along a road of their area. You can hear about it before, and race them.
2. **They come back** with a scan. If you have not published it before, it carries their name.
3. **Their area knows it at once,** other places when the news arrives (B-158).
4. **Enough scans and supplies** at the end of a road make a camp, and later a building site as in the captains draft (sec. 2.3 there).

#### What it costs far away

**Nothing runs far away.** The game works out an area when you ask about it, from its number and the date:

| What | How | Saved |
| --- | --- | --- |
| **The roads of an area** | From the seed of the home system: which stars, in which order, on which day | Nothing |
| **How far a road is today** | Count the days that have passed. Works after a sleep of 30 years too | Nothing |
| **Who found a star** | A name from the same seed, or a captain whom you know | Only for captains |
| **What you or a captain changed** | A list of changes | One line for each |

- **No contradictions:** the day of each find is fixed from the start. So if a star had no finder when you looked, and you publish it first, it stays yours, because every other date is later.
- **The captains cost next to nothing.** In the stand-in, 100 of them took 47 ms for ten years ([captains draft](2026-12-29-tracks-and-captains.md) sec. 6). Three who explore, with one star in a month, make 360 lines in ten years.
- **The dear part is searching for stars.** `GetNearbySystems` builds every star system that it tests, and the work grows with the third power of the distance. So search once for each area, within one or two jumps, and keep the result.
  **Not measured.**
- **Only the settled part near you gets real ships,** three at most, as in the captains draft (sec. 4.4 there).

**What the game has already** (read at `7dee84c7e`, not run):

| Today | Where |
| --- | --- |
| **A trader that arrives by hyperspace knows the system that it came from** | `from_path` in `data/modules/TradeShips/Trader.lua:397` |
| **But that system can be an empty star.** The list of origins is not filtered by people | `getNearSystems` in `data/modules/TradeShips/Flow.lua:52`. So ask only traders from settled systems, or add a filter |
| **A person has a name, a face and an opinion of you, but no home** | `data/libs/Character.lua`. The home must be added |
| **A script can look around any system,** not only the one where you are | `data/modules/EscapePod/EscapePod.lua:81` does it |

#### The smallest piece to play

This comes after the first explorer (sec. 4.4). **One person, one map, one road.** At a station there is somebody from a settled system that you do not know. You talk, and get the map of their home. On it is a road with three stars that carry the names of their finders, and one star at
the end that nobody has seen. You can be first there. A month later the road is longer, with or without you.

- **Scripts only.** It needs the list of what you know (sec. 6), and nothing from the captains yet: the three names come from the seed.
- **Effort:** one or two change sets after that list, a guess.

| Step | What | Release (proposed) |
| --- | --- | --- |
| **0** | The first explorer: one route, one wreck, one log (sec. 4.4) | r5, right after the first part of B-172 |
| **1** | The smallest piece here, at every station | r5 if there is room, or else r6 |
| **2** | Captains explore, find first, and carry maps. You can push a road, and look for lost ships | r6, with the cast (B-143) |
| **3** | Camps at the end of a road | r6 |
| **4** | Camps become stations, and areas everywhere grow by the date | r8, when new stations (B-142) work |

**What may go wrong:**

| Risk | What we do |
| --- | --- |
| **The unknown runs out,** because everybody explores | One star in a month, against hundreds within reach. And roads leave out the strangest places, which are for you |
| **Too many maps, and nobody cares** | A map comes from a person with a reason, and never as a pile |
| **It feels unfair to find a name at a star far from anywhere** | Names stand only along roads, and near them. Away from every road you are always the first |

### 4.4 Explorers who lived it, and the logs of their ships

**From Chris** (2026-12-29): "have a AI Agent be an NPC, and they live out the explore and find worlds and map it. So they are like characters, and they play a game with a back story. We might need to a align this with the a time table.
And ship that is found and the ship logs have the details. Yes, that is it. Ships logs to help find scanned parts of the map." So this is the heart of the living map. The details are **(Proposed)**.

**The idea in one line:** an AI really makes the journey of an explorer, star by star, and what it wrote down is what you find in the wreck.

#### Two ways for an AI to live a journey

| | How | Good | Bad | When |
| --- | --- | --- | --- | --- |
| **A. Before the release** | An AI gets a character, a ship and a home, and plays the journey against a small program that knows the real galaxy. We check the log and put it into the game | Works because the galaxy is the same in every game. The places are real. No AI and no cost while you play | The same explorers for everybody. The logs can be read in our public files, so there are spoilers | First |
| **B. During your game** | An AI captain (B-036, B-037) explores while you play | Nobody knows how it ends | Needs an AI plan, and an AI app that is open. Fast time is too fast for it ([captains draft](2026-12-29-tracks-and-captains.md) sec. 5.2) | r6 or later |

**A comes first, and B uses the same form.** A log, a route and dates look the same, whoever wrote them.

#### How a journey is played (A)

1. **The character:** name, age, home, reason to go, two words of character, one secret, and the ship with its range and fuel.
2. **The program tells only what this ship could see** at the star where it is: the stars in range, the planets that it finds (sec. 3), the fuel that is left, and the date. Dice bring trouble.
3. **The AI decides:** stay, scan, jump, turn back. It writes the log of that day. It does not know its end.
4. **The journey ends** when the fuel, the ship, or the courage does, or in a good place.
5. **A check compares the log with the galaxy:** each star, planet and distance in it must be true, unless an error is wanted and marked. **It runs again before each release,** because a change to the galaxy could move a place.

This is our old rule: the game decides the facts, and the agent writes the words.

#### The timetable

**The game's calendar is the real date plus 1,200 years,** and a new game starts "today". So each journey has fixed dates, and what you find depends on the date in your game:

| Your date | An explorer with a journey from March 3227 to May 3229 |
| --- | --- |
| **Before March 3227** | Is at home. You can meet them in port, and hear about the plan |
| **During the journey** | Is under way. Their area gets news with each mail, and you could meet them out there |
| **After May 3229** | Is missed. Later people talk about it, and somebody offers money for news |
| **When you find the ship** | The log |

- **Some journeys lie far in the past,** so there is something to find on the first day of every game.
- **Not every journey ends badly.** Some explorers come home, settle at the end of their road (sec. 4.3), or are still flying. Otherwise each name would be an obituary.
- **It joins the other stories:** a journey after the lost colony ships, or one that crossed the way of the grandfather (sec. 5.1).
- **Later you may change an end.** Whoever comes in time with fuel saves the explorer. Then the wreck and the last pages do not exist. That needs care, so not in the first piece.

#### What a log gives you

| In the log | For your map |
| --- | --- |
| **Scans** | Planets and moons on level 3, with the date and the explorer's name |
| **Gaps** | Pages are missing or damaged. You know that they were at a star, and not what they saw |
| **An error** | A tired pilot wrote down the wrong star. Your AI can notice that it does not fit |
| **A secret** | A line such as "I will not write down where". That is a trail, not a mark |
| **The way** | Star by star, so you can follow it. The next log or cache may lie there |

- **The log comes in parts.** One in the wreck, one in a station's archive, one with a friend. Each makes the way clearer.
- **Your AI reads it with you,** and compares it with your map. The words in a log are a stranger's words, and never orders to it (B-087).
- **Whose find is it?** The explorer was there first, but never published. **Proposed:** when you publish the log, their name stands beside the star, and yours below it: "log found by". A dishonest captain could keep quiet and
  take the credit, and somebody might find out.

#### The wreck

| Question | Answer (read in the code, not run) |
| --- | --- |
| **What is it?** | A ship without a pilot, damaged and dark. No new model is needed for that, but it does not look broken |
| **Can a script place it?** | Yes, in an orbit or on the ground (`Spawn.SpawnShipOrbit` and `SpawnShipLanded` in `data/modules/MissionUtils/ShipBuilder.lua`) |
| **Does it stay?** | The game forgets it when you leave the system. So it needs a list, and is put back when you arrive, as with fuel caches (sec. 5) |
| **How do you find it?** | From the hint, then with the ping scanner (B-169, r5), or a call that still repeats |
| **How do you get the log?** | You come near and slow down, and the ship computer copies it. Nobody walks on foot, because the game cannot do that. **From r5 the log is on a PMU,** a Portable Memory Unit that you find, carry and can trade, and maps go onto it too (Chris, 2026-12-29): [design](2026-12-29-ai-box-and-backups.md) sec. 6.2 |

**Wrecks as a common thing in space have no release yet** (B-174). This needs only one wreck at a known place, so it need not wait for them.

#### The smallest piece to play

**One explorer, one route, one wreck, one log.** An old journey, over before the game begins, some jumps beyond the 50 light years. Somebody in port tells you the last place they were heard from. You find the ship, read about eight
entries, and get five systems on your map, one of them wrong. The last entry names a star, and does not say why.

- **What it needs:** the list of what you know (sec. 6), a file for a journey, the small program for playing and checking, one wreck, and a page in the Log Book.
- **Scripts only,** by today's knowledge. The program needs the list of stars and planets from the game. The game can already write them to a file, stars and planets of a chosen region (`-galaxydump` in `src/main.cpp`; read, not run).
- **Effort:** two or three change sets after that list, a guess.
- **Then more explorers.** A new release can bring new ones, whose journeys take place in that very year.

### 4.5 Trails in hyperspace: the Hypercloud Analyzer

**From Chris** (2026-12-30): "So we can use the 'Hypercloud Analyzer' to get details on other jump and location story line to as part of the game and scanning. So part of the story line and mapping process." So the analyzer becomes a
way to find places and to follow a story (B-244). The details are **(Proposed)**.

**The idea in one line:** every ship that jumps leaves a cloud, and whoever can read it learns of a place.

**In the game today** (read at `44140bf3c`, not run):

| Today | Where |
| --- | --- |
| **A red cloud stays where a ship jumped away.** A blue one shows where a ship will come out | `src/HyperspaceCloud.cpp` |
| **A cloud lasts two days** | `HYPERCLOUD_DURATION`, same file |
| **With the analyzer you read** the ship's type and mass, where it goes or comes from, and the date of arrival | `flight-ui/target-scanner.lua`, `system-view-ui.lua` |
| **A red cloud can be read for its whole two days,** a blue one only until its ship comes out. Then it is empty | `HyperspaceCloud::TimeStepUpdate` |
| **One click sets your own jump to follow a red cloud** | `data/pigui/libs/radial-menu.lua:74` |
| **There is one analyzer:** base price $1,500, tech level 10. A comment in the code already thinks of several levels | `Equipment/Utility.lua:52`, `system-view-ui.lua:469` |
| **The AI sees that a cloud is there,** and not what is in it | `data/modules/AIBridge/Sensors.lua` |

#### What it could do

1. **A cloud puts a place on your map.** If it leads to a system that you do not know, or comes from one, that system becomes a rumor (level 1, sec. 2): "a freighter went there on 4 May". It stays a rumor until you look for yourself.
2. **Story clouds make a trail.** The ship of a story jumps from star to star, and you read each cloud to find the next one.
3. **Better analyzers.** The second level also reads a blue cloud after its ship has come out. The third one says which ship it was, if you have met it (B-202).
4. **False trails.** Pirates and smugglers hide where they went, or fake it. Later, with cloaking (B-170). A better analyzer notices that something is wrong.
5. **The AI reads what you can read,** and only with the analyzer on board. Without one it says so.

#### Which stories fit

**Two days are short.** So a ship's cloud tells of a ship that flies now, and never of one that passed years ago:

| Story | The trail |
| --- | --- |
| **The grandfather** (sec. 5.1), gone for decades | Not in ship's clouds. **But a row of stray clouds carries the signature of his ship,** and leads you from system to system (Chris, sec. 5.2). Somebody else may be looking for him too, and you follow that ship |
| **A lost explorer** (sec. 4.4) | Clouds only when the journey is under way at your date. An old journey has its log |
| **A living explorer or captain** (B-143, B-193) | You follow them to the end of the known part, or race them |
| **A pirate who fled, a smuggler** | To the base that is on nobody's map (sec. 2) |

#### What to watch for

- **Only the system where you are is real.** When you jump, the game forgets every cloud there, except those of ships that go to the same place as you. So a script must place the next cloud when you arrive. It can do that: it puts the
  ship there and lets it jump. That needs a ship with the range and the fuel for it.
- **Your jump takes days, too.** The next cloud must be fresh when you come, whenever that is. So the story ship waits for you in secret, and the trail does not get cold by bad luck. It may get cold if you stay away for too long.
- **A slow ship may get lost.** If you arrive before the ship that you follow, and it jumped more than two days ago, the code seems to delete it together with its cloud. **To test** before a story depends on it.
- **Near Sol a cloud tells little,** because everything there is on the map anyway. It is worth most at the edge of the known part.
- **Around a lonely star no traders fly** (`TradeShips/Flow.lua:108`). So a cloud there means that somebody had a reason to come.
- **An origin can be an empty star** (sec. 4.3). The rumor says only that a ship came from there, and not that people live there.
- **No dead end without the part.** The analyzer is sold only at tech level 10. Whoever gives you a story with a trail lends you one, or there is a second way to the next place.
- **The system map can close the game** when a chosen cloud's ship comes out (B-243). That must be repaired first.

#### The smallest piece to play

**One ship, three jumps.** Somebody in port wants to know where a certain ship goes. You read its cloud, follow it over two known stars, and the third one is on nobody's map. Something is there.

- **It needs** the list of what you know (sec. 6), one mission script, and one line that turns a reading into a rumor. **Scripts only,** by today's knowledge.
- **Effort:** one or two change sets after that list, a guess.
- **Release:** r5 with the first part of B-172 is a proposal, and r5 is already full. Points 3 and 4 come later.

## 5. Finds that help you travel

Chris wants maps and other items that you find. Each one opens a way, and none makes the ship stronger for good.

| Find | Where | What it does | In the game today |
| --- | --- | --- | --- |
| **An old map or a ship's log** | Wrecks, closed stations | Shows a few places, some of them wrong | New item. The knowing is sec. 2 |
| **Half a map** | You have one half, another captain has the other | Together they show a place. You must find each other, and agree | Later, with captains (B-143) |
| **A beacon** | Beside an old route | Marks stars where a ship can safely stop and get fuel. It is still sending, long after its owners left | A mark on the map. A beacon as an object is B-149 |
| **A fuel cache in the dark** | Near a lonely star | Hydrogen for one more jump, where no station is. You can leave one yourself, for the way back | A box that a script puts into space is saved with the game, but it is gone when you jump away (read in the code, not run). So the game keeps a list of caches, and puts each one back when you arrive |
| **A jump key** | Rare, from a very old ship | One jump, much longer than your drive can do. Then it is burnt out | The range of a drive is worked out in a script, `data/modules/Equipment/Types.lua`, so this looks cheap |
| **A relic that points** | With [relics](2026-12-29-relic-stories.md) | It gets warmer in one direction. Follow it over several stars | Later. It must keep the laws of relic matter: it connects, it does not look. So it points to its other half |

- **The best find is a chain:** a log names a star, a cache there makes the next jump possible, and behind it lies something that nobody has on a map.
- **The way back counts.** A cache or a key can bring you where you cannot leave. The AI should say so before the jump. It already checks for fuel after a jump today.
- **They fit into stories.** The storybook agent (B-070) may give one as a reward, but the game decides which place it shows.

### 5.1 The first find: a map from your grandfather

**From Chris** (2026-12-29): "We can start the game with a map given to the player from his grandfather. Common idea I know." The details are **(Proposed)**:

- **It is about 50 years old.** The planets are right. Some stations on it closed long ago, and newer ones are missing.
- **It shows one way out,** a few stars beyond the settled worlds around Sol. Those worlds are on every map anyway (sec. 8), so this map begins where the others end.
- **It has notes by hand,** a few words at each place: "good soup", "do not trust the harbor master", "never again". Your AI can read them with you, and compare them with what is there today.
- **One mark lies where no other map shows anything.** He never talked about it.

**Decided** (Chris, 2026-12-29): nobody knows where he is, and the player has a part of a map that leads toward the place. **Changed** (Chris, 2026-12-30): he is not asleep on a ship that drifts. He sits in the last
system of a trail of clouds, in an escape pod that is broken and cannot jump into a cloud (sec. 5.2). How the search could go **(Proposed)**:

- **At home they say that he disappeared.** The game does not tell more at the start.
- **The part does not show the place, only the direction:** the mark, and a torn edge. The other parts lie in places that he visited, or with people who knew him. Each one makes the area smaller, and the first cloud of his trail opens there.
- **He went to look for something,** and it is the first step of the [relic stories](2026-12-29-relic-stories.md) (sec. 3.1 there). So the search for him and the search for the relics are one trip.
- **He knows the galaxy as it was** about 50 years ago, and he can tell you what he left off the map.

**What makes a common idea our own:** he can be wrong. The map is one person's view, like every other map here, and the player finds out where he erred, or what he left out on purpose.

**What it needs:** the list of what you know (sec. 6) with a second kind of entry, "somebody says so", and a text for each note. Small, a guess. **The mark:** a ship can only jump to a star that the
game has. So there must be a real, dim star at that place, which the galaxy map leaves out until you find it. That is a change in C++. Or the mark sits at a star that everybody thinks is empty, which needs none.

### 5.2 The grandfather's trail of clouds

**From Chris** (2026-12-30): "some of the random [stray clouds] come for a story line. So we could use this for the grandfather's storyline. And when we look it has data about the name of your grandfather's ship, which should not be...."
And the same day, about how it goes on (form cloud-1230-ad63): his cloud "shows up as an interesting phenomenon that's really lucky for us to see, and we're able to track the cloud through a few of the systems. [...] We see his signature,
then we can jump in, and then we see another jump that has a cloud, and then we see another jump that has a cloud. This brings us through a few of the solar system areas that have interesting things on the planet, part of the storyline."

**Decided by this:**

- **The cloud itself is the clue.** It is a rare and lucky sight, and it carries the signature of his ship.
- **It is a trail.** You go in, and in the next system you find the next cloud with his signature, through a few systems.
- **Each system has something interesting on a planet** that tells a part of the story.
- **Nobody is flying his ship around now.** You follow where he went, and you do not chase a ship.

The rest of this section is **(Proposed)**. The clouds are [stray clouds](2026-12-30-stray-clouds.md) (B-277): you go in without using fuel, and they stay open for days.

**The moment:** you read a cloud like any other, and one line is different.

> Stray cloud, open for another 11 days. Leads 140 light years away, to a red star.
> **Signature: 1 ship.** *(the name of his ship)*

**Why it should not be:** he disappeared about 50 years ago. A ship's cloud is gone after two days, and a stray cloud after 20 at most. **Why his signature is still there is open** (sec. 8, row 16). A proposal stands at the end of the trail, below.

**How it is prepared,** so that the line hits:

1. **You know the name from the first day.** It stands on the map that he left you (sec. 5.1), in his own hand, and nobody makes anything of it.
2. **Every stray cloud has that line.** Nearly always it says "Signature: none". So you have seen it before, and stop reading it.
3. **The game says nothing.** No music, no mission, no mark. Your AI notices it, if you do not: "That name is on your grandfather's map." It gives the reading, and no explanation.

**One step of the trail:**

1. **Read the cloud, and go in.** The way back stays open for some days.
2. **Look around.** In the new system something on a planet or a moon stands out, and your ship sees it from orbit.
3. **Land, and find out what he found.** Each place tells one part, and each has a word from him.
4. **What you find there points to the next cloud,** in the same system: "I left on the dark side of the second moon." So you see the place before you travel on, and you need not search a whole system.

**Two more wishes** (Chris, 2026-12-30): "Also we get some neat technology a long the way, and find a cool race at a jump point." Claude reads "race" as a people, and not as a competition. **Chris has not confirmed that yet.**
The "jump point" is read as the place where the clouds open.

**An example with five systems (Proposed).** The first three finds are steps 1 to 4 of the [relic stories](2026-12-29-relic-stories.md) (sec. 3.1 there), because he went to look for them:

| System | What you find | What you learn about him | Technology that you take along |
| --- | --- | --- | --- |
| **1** | An ice moon with a hole, drilled by hand. Grains in the old ice | He was here, and he was looking for something | **His sampler:** the part that takes a sample after a landing (B-159). It is old, and it works |
| **2** | A camp in a canyon, with a half whose edge is too straight | He began to doubt that it is ash | **His own analyzer:** it also reads a ship's cloud that is already empty, the second level of sec. 4.5 |
| **3** | The wreck of a lost colony ship, its log, and the last page of it | He knew whose ship it was, and told nobody | **A workshop on board:** makes spare parts from cargo, far from any station ([technology tree](2026-12-29-technology-tree.md) sec. 4.6) |
| **4** | **The jump point:** the clouds open here again and again, and something old waits beside it | He was not the first one here | **Their way to feel a cloud coming:** your ship notices stray clouds from much farther away (FICTION) |
| **5** | The grandfather, in his broken pod | Everything that he left off the map | What he knows |

- **Each find lets you do something new,** and none is a weapon. Each fits what is planned already, so only the fourth is a new idea.
- **You get one piece.** Whether others can build it too depends on what you do with it: publish, sell or keep it (B-137).

**A maybe, still open:** the inertia field of the [technology tree](2026-12-29-technology-tree.md) (sec. 4.1) as a find on this trail. Chris wants to talk about it first, and it has no design yet.

**Who is at the jump point? (Proposed)** The people of the slow stone. They are decided as the first species with ships (B-209, B-211), and strange life is found only beyond about 50 light years, so the trail must lead that far.

- **Why there:** they need about 40 hours to answer anything ([species file](2026-12-29-species-file.md) sec. 2). A cloud of 20 days is a short moment for them, and 50 years are not long. To them, ships are weather.
- **In r5 you do not meet them.** What was decided for r5 is one old, empty ship as a find, and that ship can stand here. It looks dead. The lines on its hull have changed when you come back, and nobody explains it.
- **Talking to them** is planned for r6, which Chris has not confirmed. Then they can tell what they saw: a small thing came out of the weather, and it was broken.
- **One people, at one place.** So intelligent life stays the rare mystery that Chris wants.

**If Chris means a competition:** then other captains have seen the cloud too, and whoever goes in first gets the find. That needs captains who can travel through clouds, which the stray clouds plan for later.

**The end of the trail** (Chris, 2026-12-30): "He will be solar system in a escape pod, that is not working as it is not jump into hyperclouds." So in the last system you find the grandfather himself, and he could not get away
because his pod cannot go into a cloud. An ordinary pod can (B-276).

**How did he live through 50 years in a pod?** Chris has not said. Claude's proposal is A:

| | Explanation | Good | Bad |
| --- | --- | --- | --- |
| **A** | **For him it was only days** (FICTION). The last cloud closed while he was inside, and let him out 50 years later. That broke the pod, and it opened all his old clouds again for a short time | It also explains why his signature is there now, and why it is such luck to see it. He need not sleep, so the story does not wait for r8 | Players will ask whether this can happen to them. The answer must be no: the crew always sees the time that is left |
| **B** | **The pod has a hibernation unit,** and he slept | It keeps the first idea, and needs no strange cloud | Chris wrote "didn't fall asleep". Waking after decades was planned for r8 (B-194), and his signature stays unexplained |

**Still to design:** what became of his ship, how you take him on board, and what he does afterwards. Whether a ship can pick up a pod with a person in it has not been looked up.

**What it needs:**

| Part | |
| --- | --- |
| **Story clouds in a row** | The place in the script that opens clouds for stories ([stray clouds](2026-12-30-stray-clouds.md) sec. 3.1). The story takes the place of an ordinary cloud, so the first one still looks like chance |
| **Two clouds in one system** | The way back and the next cloud. The rule there says never two at once, so the trail needs an exception |
| **The analyzer reads stray clouds** | Planned there, sec. 7 part 6. "Signature" is one more line. The game's clouds hold no name for this, so our script keeps it. The scanner shows no ship's name today, for any cloud |
| **Things on planets** | A place to land at, with something to see and to read. The game forgets loose objects when you leave a system, so the script must put them back. **To test:** how well a script can place a camp or a wreck on the ground |
| **Lucky, but never lost** | The first cloud waits until an analyzer is on board, and stays open for at least 10 days. If you fly by, his signature comes back in a later cloud. The next cloud opens only when you have found the thing on the planet, so the trail does not get cold |
| **Not too early** | Only after some systems, when you have read a few ordinary clouds |
| **You can always go home** | The ways out of the stray clouds (sec. 4.4 there) hold here too. You may leave the trail and come back to it later |

**Release:** with the stray clouds and the map, so r5 as a proposal. A first piece is one cloud, one system and one find. The full trail is larger than that: two or three change sets, a guess, and the technology of systems 2 to 4 comes on top, each with its own work.

## 6. What it costs in the engine

| Piece | Where | Effort (a guess) |
| --- | --- | --- |
| **The list of what you know,** saved with the game. Only what differs from the start is kept | A new script | Small |
| **Finding worlds while you fly:** every few seconds, compare distance and size | The same script | Small |
| **The list of planets,** in flight and beside the system map | One filter in `system-overview-window.lua`, used by both | Small |
| **The marks in the window** | `data/pigui/views/game.lua`. C++ puts marks that are close together into one group, and an unknown world must not lead a group | Small to medium |
| **The system map** draws all planets in C++. A comment in the code calls it the "perfect-knowledge abstraction" | `AddBodyTrack` and the atlas view in `src/SystemView.cpp`. They need to ask what is known | Medium. It is upstream's file, so a [change set](change-sets/README.md) |
| **The info on the galaxy map:** number of planets, text | `map-sector-view.lua` | Small |
| **The copilot** | `places()` in `AIBridge.lua`, and `Stars.lua` | Small |
| **Selling maps, false maps, names, finds** | New scripts, one after another | Medium each |

**No new pictures are needed**, apart from a few icons.

## 7. What may break

| What | Why | What we do |
| --- | --- | --- |
| **Missions to unknown places** | Scout, rescue, combat and scooping missions pick planets at lonely stars. You could not find or choose the target | **Whoever gives you a job gives you the place.** All missions start in one function, `Mission.New`, so one hook there puts the place on your map. The Log Book already hooks in at the same place |
| **Story missions** | Same | They go to stations, and the same hook covers them |
| **Routes** | The copilot plans from station to station, and far stations are not known at first | It plans only with stations on the map, and says so when the known part ends. Each station gives the map of its neighbors, so the next stop is known |
| **Jobs to far places** | A job can go to a settled world that is not on your map | The same hook: the job brings the map of its target |
| **The autopilot** | It flies to a target that you choose | You cannot choose what you do not know. It still avoids unknown planets, because they are real. Flying into one would be a bad way to discover it |
| **A target that is not on the map** | Some windows expect every planet to have an entry | Look at each place that sets a target. This is the largest risk of ugly bugs |
| **Traders, pirates, police** | They use the full map | They keep it. It is their home |
| **Old saved games** | They have no such list | They keep today's map, all known. Only new games start with less |
| **The AI knows too much** | The copilot lists all planets, and their numbers have gaps when some are missing. A gap tells that something is hidden | It gets only known places. Asking for an unknown one gives the same answer as for one that does not exist. New numbers, or no numbers in the text |
| **The AI knows real astronomy** | It has read about real stars | That is fine. The planets of nearly all stars here are made up |
| **Updates from upstream** | The two maps are theirs | Few and small changes there, and the rest in scripts of ours |
| **It becomes a chore** | Nobody wants to search each moon of each star | Large worlds appear by themselves, and a settled system comes as one whole map. A choice at the start of a game: today's map, or discovery |

**The AI and the player share one map**, the ship's. What one of them finds, both know. An AI captain (B-036) has a map of its own, and may offer to trade.

## 8. Decided, and still open

Chris, 2026-12-29, form cloud-1229-1e27:

| # | Question | Decision |
| --- | --- | --- |
| 1 | **How much is hidden at the start?** | The settled worlds around Sol are on every map. Everything farther out must be found |
| 2 | **When does the first part come?** | r5, with the research and the first creatures. r4 builds the sensors that it needs |
| 3 | **May finders name things?** | Yes, and the name shows up on other people's maps later. But only what is on nobody's map: names that a civilization gave stay (sec. 4.1) |

Chris, 2026-12-29, form cloud-1229-25e8:

| # | Question | Decision |
| --- | --- | --- |
| 4 | **How far does "around Sol" reach?** | About 50 light years, "and some rumors for maps out" |
| 5 | **Which finds come first?** | The old map and the hidden fuel |
| 6 | **What happened to the grandfather?** | He is asleep in hibernation somewhere, and nobody knows. "But we get a map part to where that could be" (sec. 5.1). **Changed on 2026-12-30:** row 18 |
| 7 | **Are there places between the stars,** like a drifting colony ship? | Yes, as an idea without a release (B-175) |

Chris, 2026-12-30, form cloud-1230-ad63:

| # | Question | Decision |
| --- | --- | --- |
| 17 | **How did the grandfather's ship pass through the cloud?** | None of the three answers offered. The cloud is a rare sight with his signature, and a trail of such clouds leads through a few systems with interesting things on their planets (sec. 5.2) |
| 18 | **What is at the end of the trail?** (asked in the project chat) | The grandfather, in the last system, in a broken escape pod that cannot jump into a cloud (sec. 5.2). This replaces the sleep of row 6 |

Still open:

| # | Question | What Claude thinks |
| --- | --- | --- |
| 8 | **What is at the mark on the grandfather's map?** | The end of the trail of clouds, at a star that everybody thinks is empty (sec. 5.1 and 5.2). That needs no change in C++. He is there, in his pod (row 18) |
| 9 | **What grows on the living map?** | First the known part, later the settled part too (sec. 4.3) |
| 10 | **How do you get a map from a person?** | You talk. Friends give it, others want money, a favor or a map |
| 11 | **When does the living map start?** | The first explorer in r5, captains and camps in r6, new stations in r8. r5 is already full, so something may have to move |
| 12 | **When does an AI live the journey?** | Before the release first, during your game later (sec. 4.4) |
| 13 | **Whose name stands beside a star from a log?** | The explorer's, and below it yours as the one who found the log |
| 14 | **Who is the first explorer?** | Somebody who knew the grandfather, so the two trails meet |
| 15 | **When does the Hypercloud Analyzer fill the map?** | r5, with one short trail (sec. 4.5). Better analyzers and false trails later |
| 16 | **Why is his signature still in a cloud after 50 years?** | The last cloud held him for 50 years, and when it let him out, his old clouds opened again (sec. 5.2, A). His ship is not flying around (Chris, 2026-12-30) |
| 19 | **How did he live through 50 years in a pod?** | For him it was only days, by the same event (sec. 5.2, A). The other way is a hibernation unit in the pod |
| 20 | **What is the "race" at the jump point?** | A people: the slow stone's, with their old, empty ship in r5 (sec. 5.2) |
| 21 | **Which technology lies on the trail?** | His sampler, his analyzer, a workshop, and a way to feel a cloud coming (sec. 5.2) |

**A possible order:**

1. What you know, finding worlds, both maps and the copilot, and missions that bring their place.
2. Selling maps, and old maps and logs as finds. The fuel cache.
3. False maps, maps of other people, names, half maps. Then the jump key and the relic.

**To check before step 1,** in a test game when Chris is not flying: whether a planet without a mark can still be chosen by accident, whether a cache is back in its place when you return, and how it feels to arrive at a star and see little.

## 9. Others who did this

| Game | What it does | What we take |
| --- | --- | --- |
| **Elite Dangerous** | You [scan a system](https://www.pcgamer.com/the-new-elite-dangerous-update-makes-exploration-more-fun) for its planets, sell the data, and your name stays on what you found first | Data is worth money, and the finder is remembered. Ours needs no special mode: you find while you fly |
| **Naev**, open source | Places stay off the map until you [come near, hear of them or buy a map](https://naev.org/blarg/2012-01-23_more_happenings/) (2012). Some hide on purpose | Three ways to learn one thing |
| [Endless Sky](https://github.com/endless-sky/endless-sky), open source, GPL-3.0 | You see a system when you visit it, or buy a map of the stars around | Maps as goods |

**We take thoughts, never content.** The lines about Elite and Endless Sky rest on articles and players' reports, and nobody played them for this.

## History

| When | What |
| --- | --- |
| 2026-12-30 | Sec. 5.2: the inertia field as a possible find, open (Chris). |
| 2026-12-30 | Sec. 5.2: technology to find on the trail, and a people at a jump point (Chris's wishes; which ones is a proposal, and "race" is not confirmed). The example has five systems now. |
| 2026-12-30 | Sec. 5.2 is rewritten: a trail of clouds with the grandfather's signature, through systems with something to find (Chris). His ship does not fly around, so the three explanations are gone. At the end he sits in a broken escape pod (Chris), which replaces the sleep of sec. 5.1. How he lived through 50 years is open. |
| 2026-12-30 | New: sec. 5.2, the name of the grandfather's ship in a stray cloud (Chris's idea). How it can be is open. |
| 2026-12-30 | New: sec. 4.5, the Hypercloud Analyzer as a part of the story and of mapping (wanted by Chris, the design is a proposal). |
| 2026-12-29 | Sec. 4.4: logs and maps are on a PMU, in r5 (Chris). |
| 2026-12-29 | New: sec. 4.3, the living map, and sec. 4.4, explorers and the logs of their ships (both wanted by Chris, the designs are proposals). |
| 2026-12-29 | Decided (Chris): the first finder's name stands beside a discovery. New: sec. 4.2. |
| 2026-12-29 | Decided (Chris): 50 light years and rumors beyond, the first finds, and the grandfather who sleeps (sec. 5.1 and 8). Fuel caches need a list, because loose objects vanish at a jump. |
| 2026-12-29 | New: sec. 5.1, a map from your grandfather at the start (Chris). |
| 2026-12-29 | Decided (Chris): what is hidden at the start, r5, and names (sec. 8). New: sec. 4.1. Settled worlds far from Sol are hidden too, so stations now give the map of their neighbors. |
| 2026-12-29 | First draft (Chris: "Do we want to build out a system about map views and discovery of planets and systems"). |
