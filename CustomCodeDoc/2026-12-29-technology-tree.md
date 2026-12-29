---
name: 2026-12-29-technology-tree
description: A first draft of the technology tree -- what the game has today, eight branches with steps that build on each other, how technology spreads between the stars and gets lost, what the player and the AI see, and ten mixed ideas. Read it before you give a new part a tech level, or work on B-131, B-132 or B-134.
metadata:
  status: draft -- four choices are decided (Chris, 2026-12-29), the rest is for Chris to mark up; nothing is built
  owner: Chris
  written: 2026-12-29
---

# The technology tree

**What this is.** A draft for B-132 of the [backlog](backlog.md): which technology exists, what can come, and how it moves through the galaxy. **What this is
not:** code, or a promise. Everything marked **(Proposed)** is Claude's, and every number is a first guess to be tuned in play.

> **The idea in one line: technology is a place.** A few worlds invent, ships carry it outward, a war can wipe it out, and what your map says about it is
> only what you last knew.

| Question | Answer |
| --- | --- |
| **What do we have today?** | 124 parts, each with a level from 1 to 12, or "military". Nothing builds on anything else, and nothing ever changes (sec. 1) |
| **What did Chris decide?** | It spreads along trade routes, it can be lost, young again costs money and memories, and the changing map starts in r8 (sec. 2) |
| **What does the tree look like?** | Eight branches. A step needs the step before it, and sometimes one from another branch (sec. 3 and 4) |
| **How fast does it move?** | About one new thing in three years, and five light years a year (sec. 5). So a normal trip shows little, and a long sleep shows a lot |
| **What is good to do now?** | Four small habits for the parts of r4 to r7 (sec. 7) |
| **Which ideas are the best mix from other games?** | Ten, in sec. 8. Claude's favorite: discoveries feed the tree |
| **What is open?** | Six choices for Chris (sec. 9) |

## 1. What the game has today

Read in the code at `241621e1b`. Nothing was run for this document.

| Fact | Where |
| --- | --- |
| **124 parts are registered.** Each has a `tech_level`: 1 to 12, or `"MILITARY"`, which counts as 11 | `data/modules/Equipment/*.lua`, `data/modules/Masks/Masks.lua` |
| **A station's level is rolled from its seed**, 1 to 12, and is always the same. A homeworld has at least 6, and very large populations raise it | `data/libs/SpaceStation.lua:33` |
| A station can sell every part up to its own level. The nearer the part is to that level, the more often it is sold out | `SpaceStation.lua:73` |
| The stock is thrown away when you leave the system, and made anew when you come back | `SpaceStation.lua`, `destroySystem` |
| Pirates and other ships are fitted out without any look at tech levels | `data/modules/MissionUtils/ShipBuilder.lua` |
| The system map shows the true level of every station, however far away it is | `data/pigui/modules/system-view-ui.lua:398` |

**The parts of today, by branch:**

| Branch | Parts, with their levels |
| --- | --- |
| **Drives** | Hyperdrives class 1 to 7 (3 to 9), military ones class 1 to 5 (10, military) |
| **Thrusters** | Default 2, improved 5, optimized 8, naval (military) |
| **Sensors** | Radar 3, orbit scanner 3 and 8, planet scanner 5 and 8, target scanner 9 and military, hypercloud analyzer 10 |
| **Computers** | Autopilot 1, trade computer 9 |
| **Weapons** | Pulse cannons 3 to 7 and military, beam lasers 4 to 6, mining cannons 5 and 8, plasma 10 and 12, missiles 1, 5, 9 and military |
| **Defense, deception** | Shields 5 to 10, cooling booster 8, shield booster 11, ECM 9 and military, simple mask 8, smuggler's hold 4 |
| **Hull and work** | Reinforced hull 4 to 8, heat shields 4 to 7, self-repair (military), fuel scoops 4 to 12, cargo scoop 5 |
| **Life** | Cabins 1, life support for cargo 2 |

**How rare a level is.** The dice alone, for a station without a large population:

| The station has at least level | 3 | 5 | 7 | 8 | 9 | 10 | 11 | 12 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **Share of stations** | 93% | 76% | 50% | 36% | 24% | 14% | 7% | 2% |

So the game already has rare places. They only have no reason, no history and no future.

**One conflict to solve.** Our [history](../business-brain/world/history.md) sec. 3 tells captains: "Hyperdrives have not improved for centuries." A tree that grows needs
a reason why the standstill ends now (sec. 9, question 1).

## 2. What is decided

Chris, 2026-12-29:

| Question | Decision |
| --- | --- |
| **How does technology spread?** | From a few leading worlds, along the trade routes |
| **Can a world lose it?** | Yes, through war or disaster. Old parts become treasure |
| **What does reversing age cost?** | A lot of money, more each time, and some memories |
| **When does the changing map come?** | r8 "is a good start", with hibernation |
| **Does new technology reach the shops over the years?** | Yes (B-132) |

## 3. How the tree is built (Proposed)

- **A technology is not a part.** "Fast radar" is a technology. The parts of size 1 to 5 that use it all point to it. The tree knows technologies, the shop sells parts.
- **The tree and the parts are kept apart.** The tree is one file, and a part only says where it belongs. The
  [Community Tech Tree](https://github.com/post-kerbin-mining-corporation/CommunityTechTree) for Kerbal Space Program works like this, so many mods can share one tree. We take the principle, not its content.
- **You never "research" a button.** Worlds invent. You find, carry, sell, protect or steal. That fits a captain better than a laboratory.
- **Each step changes what you can do**, not only a number. Where a branch has only "the same, 10% better", it is a mark and not a step.
- **No level 13.** New things appear at level 10 to 12, so only a few places can build them, and get easier with age (sec. 5.1).

Each entry has a state and a label:

| State | Means |
| --- | --- |
| **Game** | In the game today |
| **r4, B-041** | Planned, with release and backlog number |
| **Design** | Described in one of our documents, without a number of its own |
| **New** | An idea of this document |

| Label | Means, as in the [sensor concept](2026-12-26-sensors-and-ship-computer.md) sec. 2 |
| --- | --- |
| **REAL** | Works today, or in the same way |
| **PLAUSIBLE** | Known physics allows it. Nobody can build it this small or this good |
| **FICTION** | We invent it. It breaks or goes beyond known physics |

## 4. The eight branches

The steps that need another branch, in one picture. The tables below have all of them:

```mermaid
flowchart LR
  subgraph Computers
    C1[Ship computer] --> C2[Better marks] --> C3[Learning modules]
  end
  subgraph Sensors
    S1[Radar] --> S2[Fast and combat radar] --> S4[Lidar]
    S3[Silent sensors]
  end
  subgraph Hull
    H1[Reinforced hull] --> H2[Heat store]
  end
  subgraph Life
    L1[Escape pod] --> L2[Hibernation] --> L3[Long sleep] --> L4[Young again]
  end
  subgraph Drives
    D1[Military drive] --> D2[Quick drive] --> D3[Drive between planets] --> D4[Gate to the next galaxy]
  end
  R[Relic matter]
  C2 --> S3
  C2 --> S4
  C2 --> L2
  C3 --> L3
  H2 --> D3
  L3 --> D4
  R --> D4
  R --> L4
```

### 4.1 Drives and thrusters

| Step | Needs | What it changes | State | Label |
| --- | --- | --- | --- | --- |
| **Hyperdrive**, civilian and military | -- | Jumps to other stars | Game | FICTION |
| **Quick drive** | Military drive | The same range in about half the time. The game's sum already has a number for this, and no drive uses it (`factor_time` in `Types.lua`) | New | FICTION |
| **Drive between planets** | Quick drive, heat store | Crosses a star system without speeding up the clock | r8, B-056 | FICTION |
| **Gate to the next galaxy** | Drive between planets, long sleep, relic matter | "One galaxy at a time": many worlds have to build it together | New, after r10 | FICTION |
| **Better thrusters**, four grades | -- | More push | Game | REAL |
| **Ion drive** | Improved thrusters | Hardly any fuel, hard to see, very weak | r4, B-112, a proposal | REAL |
| **Fusion torch** | Naval thrusters, heat store | Very strong, thirsty, and visible from far away | r4, B-112, a proposal | PLAUSIBLE |
| **Cold jets** | Ion drive | Steering without a trace of heat, for sneaking | New | PLAUSIBLE |

### 4.2 Sensors

| Step | Needs | What it changes | State | Label |
| --- | --- | --- | --- | --- |
| **Radar, scanners** | -- | See ships and planets | Game | REAL |
| **Fast and combat radar** | Radar | A look every 0.5 or 0.25 s | r4, B-041 | REAL |
| **Silent sensors**: infrared, radar warning | Mark 2 port | See without being seen | r4, B-041 | REAL |
| **Lidar** | Combat radar, Mark 3 CPU | Exact aim and shape | Design | REAL |
| **Deep scanner** | Advanced target scanner, lidar | Shows devices and cargo, sees through good masks | Design | PLAUSIBLE |
| **Sensors for worlds**: telescope, gravity, neutrinos | Planet scanner, Mark 3 memory | Hidden moons, hollow rocks, reactors behind a planet | Design | REAL to PLAUSIBLE |
| **Shared eyes** | Silent sensors, coded radio | Two ships join their readings into one better track | New | REAL |
| **Relic link and lens** | Relic matter | A far probe reports at once | Design, open | FICTION |

### 4.3 Computers

| Step | Needs | What it changes | State | Label |
| --- | --- | --- | --- | --- |
| **Autopilot, trade computer** | -- | Fly there, know the prices | Game | REAL |
| **Ship computer, Mark 1** | Autopilot | Runs one short program | r4, B-043 | REAL |
| **Marks 2 to 4** | Mark before it | Longer programs, more ships in view | r4, B-043 | REAL |
| **Coded radio** | Mark 2 | Orders and news between your own ships that others cannot read | New | REAL |
| **Learning modules** | Mark 3 | Trained aim and evasion | B-044 | REAL |
| **A captain's memory to carry** | Mark 2 memory | An AI captain survives the loss of the ship | r6, B-080 | PLAUSIBLE |
| **Relic core** | Relic matter, Mark 3 | One look without any delay | Design, open | FICTION |

### 4.4 Weapons

| Step | Needs | What it changes | State | Label |
| --- | --- | --- | --- | --- |
| **Pulse, beam, mining, plasma, missiles** | -- | Today's fights | Game | REAL to PLAUSIBLE |
| **Point defense** | Beam laser, fast radar | Shoots missiles down one after the other. ECM works by chance, and only within 4 km | New | REAL |
| **Disabling shot** | Beam laser, target scanner | Stops an engine without a wreck. So a fight can end with prisoners, tolls and talk | New | PLAUSIBLE |
| **Railgun** | Reinforced hull, Mark 2 | Hits hard and far, but the target can see it coming and step aside | New | REAL |
| **Missiles that talk** | Smart missile, coded radio | They share targets and come from several sides | New | REAL |

### 4.5 Defense and deception

| Step | Needs | What it changes | State | Label |
| --- | --- | --- | --- | --- |
| **Shields, ECM, simple mask, smuggler's hold** | -- | Survive, or not be worth a look | Game | REAL to FICTION |
| **Decoys and flares** | ECM | A second track for the enemy | Design | REAL |
| **Noise jammer** | ECM, Mark 2 | Blurs radars, and shouts where you are | Design | REAL |
| **Good and military mask** | Simple mask | Fools better scanners | Design | PLAUSIBLE |
| **Ghost ships** | Jammer, tracks | Escorts that are not there | r4, B-099 | REAL |
| **False name** | Coded radio | Another ship's papers | r6, B-105 | REAL |
| **Shaped shields** | Shields size 3, Mark 2 | All shields to one side: strong in front, open behind | New | FICTION |

### 4.6 Hull and work

| Step | Needs | What it changes | State | Label |
| --- | --- | --- | --- | --- |
| **Strong hull, heat shields, scoops, self-repair** | -- | Land, mine and take hits | Game | REAL to PLAUSIBLE |
| **Self-closing hull** | Reinforced hull | Small holes close by themselves. It keeps air, not strength | New | REAL |
| **Heat store and radiators** | Reinforced hull | Go cold for a few minutes, then you must cool (the concept, sec. 7) | Design | REAL |
| **Workshop on board** | Self-closing hull, an engineer | Makes spare parts from cargo, far from any station | New | REAL |
| **Grown hull** | Self-repair, workshop | Heals slowly and fully, if you feed it metal | New | PLAUSIBLE |

### 4.7 Life

| Step | Needs | What it changes | State | Label |
| --- | --- | --- | --- | --- |
| **Cabins, life support** | -- | Carry people and animals | Game | REAL |
| **Escape pod** | -- | Losing the ship is not the end | r3.1, B-121 | REAL |
| **Acceleration couch** | Life support | The crew stands harder turns, so a small ship turns faster | New | PLAUSIBLE |
| **Hibernation** | Escape pod, Mark 2 | Sleep for months, with a doctor or an AI on watch | r8, B-131 | PLAUSIBLE |
| **Long sleep** | Hibernation, learning modules | Sleep for decades | New, part of B-131 | PLAUSIBLE |
| **Young again** | Long sleep, relic matter | Takes years off a body (sec. 4.8) | B-134 | FICTION |

**What science says today:** nobody has put a human into hibernation yet, but it has been done with
[rats, by a drug into the brain](https://www.scientificamerican.com/article/can-future-astronauts-be-put-into-comas-for-space-travel-like-in-project/). Making cells young again is in its
[first test in a person](https://www.scientificamerican.com/article/world-first-therapy-to-make-cells-young-again-given-to-a-person/), in one eye, and only to see whether it is safe.

### 4.8 Young again: money and memories (Proposed)

- **Each treatment takes 15 years off.** The first costs 500,000 credits, and each further one three times as much as the one before.
- **It is offered in very few places**, and those become famous for it.
- **A crew member** loses a part of one skill, and may no longer know why they like you.
- **The player** loses pages of the Log Book: entries older than some years turn blank. **Your AI captain still knows them**, and can tell you who you were. It is the one who remembers.
- The game says before the payment how many pages will go. Nothing is really deleted from the saved game.

## 5. How it moves (Proposed)

### 5.1 Five rules

1. **Leading worlds invent.** Each great power has two or three, and each has a branch it is good at. This gives a reason to travel to a certain star.
2. **Ships carry it.** A new technology moves from one inhabited system to the next, by the jumps that freighters fly. Rich systems pass it on sooner. A tense border slows it down.
3. **It gets easier.** What only a level 12 station can build at first, a level 11 station can build 20 years later. After 80 years, level 8 is enough. So today's military parts become ordinary one day.
4. **War and disaster take it away.** A struck world loses levels, and forgets what it learned last. If a leading world falls before its newest work has left, that work is gone everywhere, and the last working
   parts become treasure.
5. **You can be the ship that carries it** (sec. 5.4).

### 5.2 First numbers

The calendar is the game's own. A jump of 8 light years takes a small freighter between half a day and three days, and a full heavy one about a month, worked out from the formula in
`Types.lua` with estimated weights. So a year holds dozens of trips.

| What | Number |
| --- | --- |
| **A new technology appears** | About every 3 years, somewhere among the leading worlds |
| **It travels** | 5 light years in a year. Between rival powers, 5 years more |
| **A world needs to learn it** | 0 to 4 years, by its seed |
| **It gets one level easier** | Every 20 years, at most 4 levels |
| **War or disaster** | About one struck world within 50 light years in 10 years |
| **A struck world** | Loses 2 to 4 levels, and what reached it in the last 20 years. It gets back one level in 5 years |

**Example.** New Hope invents the quick drive. Sol is 10.5 light years away, across a border: 2 years of travel, 5 for the border, 0 to 4 to learn it. So Sol builds it 7 to 11
years later, and only where a station has level 12. A friendly captain with a sample could cut this to one year.

| You were away or asleep for | New technologies | They have come as far as | Of stations with the knowledge, these can build a new level 12 part |
| --- | --- | --- | --- |
| **1 year** | 0 or 1 | 5 light years | 2% |
| **10 years** | 3 | 50 light years | 2% |
| **30 years** | 10 | 150 light years | 7% |
| **50 years** | 16 | 250 light years | 14% |
| **100 years** | 33 | 500 light years | 36% |

**So one year changes little, and thirty change a lot.** That is what makes the choice to sleep exciting. The branches in sec. 4 hold 38 steps that the game does not have. About
10 of them are planned before r8, and the rest is enough for about eighty years. After that, marks with small gains go on.

### 5.3 How the game can do this for a whole galaxy

**Nothing is simulated.** When somebody looks at a world, the game works out its technology from three things: the date, the world's seed, and the way to the leading worlds. The saved game keeps only what
does not follow from these: what you carried, and what a story destroyed. So it stays small, and it does not matter how long you slept.

**Not known yet:** how long it takes to find the way along the inhabited systems. The first version can use the straight distance and the border, and still feel like trade routes.

### 5.4 What a captain can do

| Action | How it works | Price |
| --- | --- | --- |
| **Bring a sample** | Sell a working part to a world that cannot build it. If it is at most 2 levels short, its shops have it after a year | The part, and its space in the hold |
| **Bring a plan** | Data in the ship computer's memory. Shops have it after 90 days | It fills memory that a program needs, and somebody owns it |
| **Search a wreck** | A ship from a richer world may still have a part that works | Time, and others who search too |
| **Bring discoveries** | A leading world needs data from strange stars for its next step (sec. 8, idea 1) | Going there |
| **Keep it secret** | Sell to one power only, for a better price | The others hear of it (standing, B-079) |

## 6. What the player and the AI see

- **The map shows what the ship last knew, with its date:** "Level 9, seen 12 March 3227". The older it is, the paler.
- **It learns in three ways:** you were there, somebody told you, or you bought a map from a trader. Bought maps can be old, or wrong.
- **The tree is a screen of its own:** what you have seen, what you have heard of, and gray places for what must exist because two known steps lead there.
- **The AI gets the same and no more.** It is told the date of each entry. That a 30 year old entry is probably wrong is the captain's own thought.
- **The system map must stop showing true levels** of far stations (sec. 1), or none of this matters. This is upstream's file, so it needs a [change set](change-sets/README.md).

## 7. What is cheap to do now

For the parts of r4 to r7, so that they fit into the tree later. Only the levels in point 3 are something that a player notices:

1. **Each new part says its technology and its step**, for example `technology = 'sensors.radar', step = 2`. `EquipType.New` keeps fields that it does not know, so this needs no change to upstream's files.
2. **Never rename or remove the id of a part.** Saved games use it.
3. **Give new parts levels that are apart**, so that some places are better than others from the start:

   | r4 part | Mark 1 | Mark 2 | Mark 3 | Mark 4 | Fast radar | Combat radar | Infrared, radar warning |
   | --- | --- | --- | --- | --- | --- | --- | --- |
   | **Level** | 1 | 5 | 8 | 11 | 6 | 10 | 7 |

4. **The Log Book notes the level of each station at docking**, with the date. Then the map of r8 has a past to show, also in old games.

Today's 124 parts get their place in one list of ours, in r8. Upstream's files stay as they are.

## 8. Ten mixed ideas

Chris asked for ideas from the internet, above all Kerbal mods and X4, and a mix of them. These are our own designs. "Seen in" names where a thought comes from. **Effort** is a guess: small is one change set, medium is two or three, large is a piece of a release.

| # | Idea | What you do | Needs first | Effort | Release |
| --- | --- | --- | --- | --- | --- |
| **1** | **Discoveries feed the tree** | Scan strange stars, wrecks and ruins. The data takes time to collect and fills memory. You choose which world gets it, and that world's next step comes sooner | Planet scanner. Better with the ship computer | Medium | First scene in r5, in the tree in r8 |
| **2** | **Take it from a wreck** | After a fight, search what is left. A part you do not know can be used as it is, or given to a world to learn from | Target scanner, cargo scoop | Medium | r5 |
| **3** | **Trust opens the shelf** | Some parts are sold to friends only. Do jobs for a power or a band, and its better shelf opens | Standing (in r3) | Small | r5 |
| **4** | **Common knowledge, private plans** | Everybody learns that a thing is possible. How to build it stays with one power, until it is sold, copied or stolen | Idea 3, spreading | Medium | r8 |
| **5** | **What captains do steers progress** | Many long jumps near a world push its drives, many fights its shields. The galaxy grows toward the way you play | Spreading | Small, after r8's base | r8 |
| **6** | **Parts wear out** | Cheap ones fail sooner. The engineer and the spare parts decide a long trip. A second radar is a real choice | Engineer skill. Later the workshop | Medium | r5 |
| **7** | **Heat is the budget** | Every strong thing makes heat: torch, laser, shields, CPU. Radiators cool, and make you visible | Infrared tracker | Large | After r4, with B-112 |
| **8** | **Signals take time** | A probe or a second ship is minutes or hours away. Its program acts alone until your message arrives | Ship computer, coded radio | Large | r6 |
| **9** | **Sleep needs a watch** | Hibernation uses power and a coolant. Who watches: a crew member who grows old, or the AI? The alarm wakes you, slowly | Escape pod, Mark 2 | Medium | r8 |
| **10** | **Raise a world** | A poor colony needs a list of goods over years. Finish it, and its level goes up for good, with your name on it | Spreading | Medium | r8, together in r9 |

**Claude would start with 1, then 3.** Idea 1 fits "discover the Universe" best, and gives the tree its fuel. Idea 3 is the cheapest, because standing is already there.

| Seen in | What we learned | For idea |
| --- | --- | --- |
| [X4: Foundations](https://wiki.egosoft.com/X4%20Foundations%20Wiki/Manual%20and%20Guides/Objects%20in%20the%20Game%20Universe/Research/) | Research is paid in goods, plans come from trust or from spying, and whole planets can be changed | 3, 4, 10 |
| [Kerbalism](https://kerbalism.readthedocs.io/en/latest/) | Parts fail by quality, science takes time and storage | 1, 6 |
| [SCANsat](https://github.com/KSPModStewards/SCANsat) | A map is something you earn by scanning | 1 |
| [Near Future](https://github.com/post-kerbin-mining-corporation/NearFutureElectrical) and Far Future Technologies | Strong engines and reactors come with heat, and each engine has a weakness | 7 |
| [RemoteTech](https://remotetechnologiesgroup.github.io/RemoteTech/guide/overview/), kOS | Late signals make programs on board necessary | 8 |
| [DeepFreeze](https://github.com/JPLRepo/DeepFreeze) | Sleep has a running cost and a risk | 9 |
| [Terra Invicta](https://wiki.hoodedhorse.com/Terra_Invicta/Projects) | Public science, private projects | 4 |
| Stellaris, [Aurora 4X](https://erikevenson.github.io/aurora-manual/17-exploration/17.3-xenoarchaeology.html) | Wrecks and ruins teach what no laboratory does | 1, 2 |
| Civilization VI | Doing a thing helps to understand it | 5 |

**We take thoughts, never content.** No code, art, names or texts. If we ever want a file, check its license first: the Community Tech Tree and DeepFreeze forbid commercial use, and the art of
Near Future, Far Future and MKS is "all rights reserved". Neither fits our GPL-3.0.

## 9. To decide

| # | Question | Options | Recommended |
| --- | --- | --- | --- |
| 1 | **Why does technology start to move now**, after centuries of standstill? | A. AI captains carry knowledge across borders that were closed for centuries. B. Relic matter was found. C. There was no standstill, and we change that sentence | **A.** It puts AI captains at the center of the story |
| 2 | **Does old technology get easier to build**, the military kind too? | A. Yes, one level in 20 years. B. Yes, but military parts stay military. C. No | **A.** |
| 3 | **How fast?** | A. As in sec. 5.2: thirty years change a lot. B. Three times as fast, so that it shows without sleeping. C. Slower | **A.** |
| 4 | **Which memories does "young again" take from the player?** | A. Old pages of the Log Book, and the AI still knows them. B. Skills and standing. C. Both | **A.** |
| 5 | **When does "young again" come?** | A. r8, with hibernation. B. r5, with old age | **A.** |
| 6 | **Which of the ten ideas do we try first**, as a small scene? | A. 1, discoveries feed the tree. B. 3, trust opens the shelf. C. Another one | **A.** |

**Relic matter** is still open from the [computer design](2026-12-29-ship-computer-and-sensors.md) sec. 10. Here it stands at the top of four branches, so a yes there matters more now.

**How sure is this?** The facts about our game were read in the code. Those about other games come from their pages, their documents, or reports about them. Nobody played them for this. Some X4 pages describe older versions.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version (Chris: "What technology do we have so far that we can map out and provide?", and "start creating a mashup of concepts"). |
