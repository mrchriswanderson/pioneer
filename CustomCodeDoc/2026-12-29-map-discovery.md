---
name: map-discovery
description: Draft design for a map that you discover (B-172) -- what is hidden and what is public, how planets are found, maps that people own, sell and fake, finds that help you travel, and what it costs in the engine and may break. Read it before you change what the galaxy map, the system map or the copilot shows about a star system.
metadata:
  status: draft -- decided by Chris (2026-12-29) are the seven answers in sec. 8 and the finder's name on the map (sec. 4.2); the rest is a proposal, and nothing is built or tested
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

> **Barnard's Star c** -- found by Ana Reyes, 14 May 3203

- **The date stands beside the name.**
- **It covers** star systems, planets, moons, and finds such as wrecks and relics.
- **Others can be first too:** other captains, and AI captains when they come (B-143). So you sometimes read somebody else's name, and that is what makes your own worth something.
- **Finding and naming are two things.** The finder's name stays, whatever the place is called later. You need not think of a name to get the credit.
- **Where people live, nobody "found" it.** The place has its own name (sec. 4.1), and no pilot stands beside it. The first pilot from outside to visit gets a line in the Log Book.
- **First means first to publish,** as with names. A find that you keep secret shows your name only on your own map, and somebody else can still be first.
- **Your AI tells you** when a place has no finder yet, and when you have just become one.

**In the game today** (read at `1fa31ac8e`, not run): when you are the first to explore a star system, the game keeps the date and shows it in the short text of the system. It keeps no name, and nothing for single planets. The pilot has a
name already, and the Log Book uses it. So the finder and the date go into the new list of what you know (sec. 6), one entry for each find. Small, a guess.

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

**Decided** (Chris, 2026-12-29): he is asleep in hibernation somewhere, and nobody knows. The player has a part of a map that leads toward the place. How that could go **(Proposed)**:

- **At home they say that he disappeared.** The game does not tell more at the start. The player finds out step by step that he sleeps.
- **The part does not show the place, only the direction:** the mark, and a torn edge. The other parts lie in places that he visited, or with people who knew him. Each one makes the area smaller.
- **He went to look for something,** and it is the first step of the [relic stories](2026-12-29-relic-stories.md) (sec. 3.1 there). So the search for him and the search for the relics are one trip.
- **Waking him comes late.** Hibernation for ships comes in r8 (B-131). His unit is an old one, and nobody knows whether it can be opened safely. Until then you can find traces, and perhaps the unit.
- **He has slept for decades,** so he may be hardly older than you (B-130). And he knows the galaxy as it was.

**What makes a common idea our own:** he can be wrong. The map is one person's view, like every other map here, and the player finds out where he erred, or what he left out on purpose.

**What it needs:** the list of what you know (sec. 6) with a second kind of entry, "somebody says so", and a text for each note. Small, a guess. **The mark:** a ship can only jump to a star that the
game has. So there must be a real, dim star at that place, which the galaxy map leaves out until you find it. That is a change in C++. Or the mark sits at a star that everybody thinks is empty, which needs none.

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
| 6 | **What happened to the grandfather?** | He is asleep in hibernation somewhere, and nobody knows. "But we get a map part to where that could be" (sec. 5.1) |
| 7 | **Are there places between the stars,** like a drifting colony ship? | Yes, as an idea without a release (B-175) |

Still open:

| # | Question | What Claude thinks |
| --- | --- | --- |
| 8 | **What is at the mark on the grandfather's map?** | The place where he sleeps, at a star that everybody thinks is empty (sec. 5.1). That needs no change in C++ |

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
| 2026-12-29 | Decided (Chris): the first finder's name stands beside a discovery. New: sec. 4.2. |
| 2026-12-29 | Decided (Chris): 50 light years and rumors beyond, the first finds, and the grandfather who sleeps (sec. 5.1 and 8). Fuel caches need a list, because loose objects vanish at a jump. |
| 2026-12-29 | New: sec. 5.1, a map from your grandfather at the start (Chris). |
| 2026-12-29 | Decided (Chris): what is hidden at the start, r5, and names (sec. 8). New: sec. 4.1. Settled worlds far from Sol are hidden too, so stations now give the map of their neighbors. |
| 2026-12-29 | First draft (Chris: "Do we want to build out a system about map views and discovery of planets and systems"). |
