---
name: 2026-12-29-technology-tree
description: A first draft of the technology tree -- what the game has today, eight branches with steps that build on each other, how technology spreads between the stars and gets lost, what the player and the AI see, and ten mixed ideas, and a proposal for research. Read it before you give a new part a tech level, or work on B-131, B-132, B-134 or B-194.
metadata:
  status: draft -- the choices in sec. 2 and 9 are decided (Chris, 2026-12-29), research (sec. 10) is a proposal except for three decisions in it; nothing is built
  owner: Chris
  written: 2026-12-29
---

# The technology tree

> **Since 2026-12-31 (Chris):** research is in **r6**, also the strange star (B-138). Engines (B-112) have no release. Industry is in **r6.1**. The [backlog](backlog.md) is right where a release below differs.

**What this is.** A draft for B-132 of the [backlog](backlog.md): which technology exists, what can come, and how it moves through the galaxy. **What this is
not:** code, or a promise. Everything marked **(Proposed)** is Claude's, and every number is a first guess to be tuned in play.

> **The idea in one line: technology is a place.** A few worlds invent, ships carry it outward, a war can wipe it out, and what your map says about it is
> only what you last knew.

| Question | Answer |
| --- | --- |
| **What do we have today?** | 124 parts, each with a level from 1 to 12, or "military". Nothing builds on anything else, and nothing ever changes (sec. 1) |
| **What did Chris decide?** | It spreads along trade routes, it can be lost, young again costs money, military parts never get easier to build, and the changing map starts in r8 (sec. 2 and 9) |
| **What does the tree look like?** | Eight branches. A step needs the step before it, and sometimes one from another branch (sec. 3 and 4) |
| **How fast does it move?** | About one new thing in three years, and five light years a year (sec. 5). So a normal trip shows little, and a long sleep shows a lot |
| **What is good to do now?** | Four small habits for the parts of r4 to r7 (sec. 7) |
| **Which ideas are the best mix from other games?** | Ten, in sec. 8. Claude's favorite: discoveries feed the tree |
| **How do you research?** | You notice something odd, study it, explain it with your AI, and test it. Others can do it for you. Partly decided (sec. 10) |
| **What is open?** | The numbers, most of sec. 10, and relic matter |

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
a reason why the standstill ends now. Decided: AI captains carry knowledge across the closed borders. The history page gets a sentence about it when the tree is built.

## 2. What is decided

Chris, 2026-12-29:

| Question | Decision |
| --- | --- |
| **How does technology spread?** | From a few leading worlds, along the trade routes |
| **Can a world lose it?** | Yes, through war or disaster. Old parts become treasure |
| **What does reversing age cost?** | A lot of money, more each time. It takes no memories for now, and comes in r8 |
| **When does the changing map come?** | r8 "is a good start", with the very long sleeps (B-194) |
| **Does new technology reach the shops over the years?** | Yes (B-132) |
| **Does old technology get easier to build?** | Yes, but not the military kind |
| **What sets the speed?** | Discoveries and labs, with a shortest time for each step (sec. 10.5) |
| **How do messages cross light years?** | In four steps, found one after another: mail ships, whisper jump, relic link, and a gate between two black holes (B-158) |
| **What do we try first?** | Two small scenes: discoveries feed the tree, and trust opens the shelf (sec. 10.6) |

## 3. How the tree is built (Proposed)

- **A technology is not a part.** "Fast radar" is a technology. The parts of size 1 to 5 that use it all point to it. The tree knows technologies, the shop sells parts.
- **The tree and the parts are kept apart.** The tree is one file, and a part only says where it belongs. The
  [Community Tech Tree](https://github.com/post-kerbin-mining-corporation/CommunityTechTree) for Kerbal Space Program works like this, so many mods can share one tree. We take the principle, not its content.
- **Research is something you do, not a button.** You study what does not fit, explain it and test it, and you get others to research too (sec. 10). Worlds then build what was learned.
- **Each step changes what you can do**, not only a number. Where a branch has only "the same, 10% better", it is a mark and not a step.
- **No level 13.** New things appear at level 10 to 12, so only a few places can build them. The ones that are not military get easier with age (sec. 5.1).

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
| **Gate to the next galaxy** | Drive between planets, long sleep, relic matter | "One galaxy at a time": many worlds have to build it together. What it needs in the code: [messages between the stars](2026-12-29-messages-between-stars.md) (sec. 3, B-191) | New, after r10 | FICTION |
| **Better thrusters**, four grades | -- | More push | Game | REAL |
| **Ion drive** | Improved thrusters | Hardly any fuel, hard to see, very weak | r4, B-112, a proposal | REAL |
| **Fusion torch** | Naval thrusters, heat store | Very strong, thirsty, and visible from far away | r4, B-112, a proposal | PLAUSIBLE |
| **Cold jets** | Ion drive | Steering without a trace of heat, for sneaking | New | PLAUSIBLE |
| **Inertia Field Dampener** | Open | A ship turns as if it had only 25% of its weight, cargo included, in short bursts. A later upgrade brings it to 10% | r4, B-339. In shops of tech level 9 and more (Chris, 2026-12-31) | FICTION |

**The Inertia Field Dampener** has its name, its 25%, its shops and its release from Chris (forms Mac-1230-27cf and Mac-1231-3076, 2026-12-31). How it shares a ship with shield generators, and what it costs in power and heat, is still a proposal:
[issue 317](https://github.com/mrchriswanderson/pioneer/issues/317), [design](2026-12-30-inertia-field.md).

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
| **Relic link and lens** | Relic matter | A far probe reports at once | Link: B-158. Lens: open | FICTION |

### 4.3 Computers

| Step | Needs | What it changes | State | Label |
| --- | --- | --- | --- | --- |
| **Autopilot, trade computer** | -- | Fly there, know the prices | Game | REAL |
| **Ship computer, Mark 1** | Autopilot | Runs one short program | r5, B-043 | REAL |
| **Marks 2 to 4** | Mark before it | Longer programs, more ships in view | r5, B-043 | REAL |
| **Coded radio** | Mark 2 | Orders and news between your own ships that others cannot read | New | REAL |
| **Learning modules** | Mark 3 | Trained aim and evasion | B-044 | REAL |
| **The first officer's memory to carry** | Mark 2 memory | The first officer survives the loss of the ship | r6, B-080 | PLAUSIBLE |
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
| **Ghost ships** | Jammer, tracks | Escorts that are not there | r5, B-099 | REAL |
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
| **Acceleration couch** | Life support | The crew stands harder turns, so a small ship turns faster | **Dropped for now** (Chris, 2026-12-30), to keep it simpler | PLAUSIBLE |
| **Hibernation** | Escape pod, Mark 2 | Sleep for months, with a doctor or an AI on watch | r6, B-131 | PLAUSIBLE |
| **Long sleep** | Hibernation, learning modules | Sleep for decades | r8, B-194 | PLAUSIBLE |
| **Young again** | Long sleep, relic matter | Takes years off a body (sec. 4.8) | r8, B-134 | FICTION |

**What science says today:** nobody has put a human into hibernation yet, but it has been done with
[rats, by a drug into the brain](https://www.scientificamerican.com/article/can-future-astronauts-be-put-into-comas-for-space-travel-like-in-project/). Making cells young again is in its
[first test in a person](https://www.scientificamerican.com/article/world-first-therapy-to-make-cells-young-again-given-to-a-person/), in one eye, and only to see whether it is safe.

### 4.8 Young again: money

**For now it costs only money** (Chris, 2026-12-29: "Nothing, it is money for now"). This replaces the earlier decision that it also takes memories. It comes in r8, with the very long sleeps. The numbers are **(Proposed)**:

- **Each treatment takes 15 years off.** The first costs 500,000 credits, and each further one three times as much as the one before.
- **It is offered in very few places**, and those become famous for it.

## 5. How it moves (Proposed)

### 5.1 Five rules

1. **Leading worlds build it first.** What they build comes from their own work, and from what you and others find out (sec. 10). Each great power has two or three, and each has a branch it is good at. This gives a reason to travel to a certain star.
2. **Ships carry it.** A new technology moves from one inhabited system to the next, by the jumps that freighters fly. Rich systems pass it on sooner. A tense border slows it down.
3. **It gets easier.** What only a level 12 station can build at first, a level 11 station can build 20 years later. After 80 years, level 8 is enough.
   **Military parts stay military** (Chris).
4. **War and disaster take it away.** A struck world loses levels, and forgets what it learned last. If a leading world falls before its newest work has left, that work is gone everywhere, and the last working
   parts become treasure.
5. **You can be the ship that carries it** (sec. 5.4).

### 5.2 First numbers

These show the pace of a galaxy that nobody pushes. Discoveries and labs come on top (decided, sec. 10.5). The numbers are guesses.

The calendar is the game's own. A jump of 8 light years takes a small freighter between half a day and three days, and a full heavy one about a month, worked out from the formula in
`Types.lua` with estimated weights. So a year holds dozens of trips.

| What | Number |
| --- | --- |
| **A new technology appears** | About every 3 years, somewhere among the leading worlds |
| **It travels** | 5 light years in a year. Between rival powers, 5 years more |
| **A world needs to learn it** | 0 to 4 years, by its seed |
| **It gets one level easier**, if it is not military | Every 20 years, at most 4 levels |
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
| **9** | **Sleep needs a watch** | Hibernation uses power and a coolant. Who watches: a crew member who grows old, or the AI? The alarm wakes you, slowly | Escape pod, Mark 2 | Medium | r6 |
| **10** | **Raise a world** | A poor colony needs a list of goods over years. Finish it, and its level goes up for good, with your name on it | Spreading | Medium | r8, together in r9 |

**Chris chose 1 and 3 as the first scenes** (sec. 10.6). Idea 1 fits "discover the Universe" best, and gives the tree its fuel. Idea 3 is the cheapest, because standing is already there.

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

## 9. Choices

Answered by Chris on 2026-12-29, form cloud-1229-4246:

| # | Question | Decision |
| --- | --- | --- |
| 1 | **Why does technology start to move now**, after centuries of standstill? | AI captains carry knowledge across borders that were closed for centuries |
| 2 | **Does old technology get easier to build?** | Yes, but not the military kind. "We do not want to make this only about fighting and we want to explore events and learn and research" |
| 3 | **How fast does it appear and spread?** | Discoveries and labs set the speed, with a shortest time for each step (decided later that day, sec. 10.5). Chris said before that: "how we start researching and get other to research. This game might be more about that then just time and fighting and missions" (sec. 10) |
| 4 | **What does "young again" take besides money?** | Nothing for now |
| 5 | **When does "young again" come?** | r8 |
| 6 | **Which ideas do we try first**, as small scenes? | Idea 1, discoveries feed the tree, and idea 3, trust opens the shelf |

**Relic matter:** Chris wants the relic link (2026-12-29). It is one of the four steps in sec. 2, and its limits are in the design for [messages](2026-12-29-messages-between-stars.md). The other relic devices are still open in the
[computer design](2026-12-29-ship-computer-and-sensors.md) sec. 10. Here it stands at the top of four branches.

**How sure is this?** The facts about our game were read in the code. Those about other games come from their pages, their documents, or reports about them. Nobody played them for this. Some X4 pages describe older versions.

## 10. Research (Proposed)

> **This chapter is a proposal, except for three decisions** (Chris, 2026-12-29): the AI offers explanations and you choose and test one (sec. 10.1), discoveries and labs set
> the speed, with a shortest time for each step (sec. 10.5), and one strange star comes in r4, with the rest from r5 (sec. 10.7). The details and the numbers are still proposals. What is open is in sec. 10.7.

**The idea in one line:** something out there does not fit, you find out why, and what you learned changes what the galaxy can build.

### 10.1 A question, not a button

| Step | What you do | What can go wrong |
| --- | --- | --- |
| **1. Notice** | A reading does not fit: a star that dims, a wreck without a name, a moon that is too light | You fly past, because nobody looked |
| **2. Study** | Stay, with the right sensor, for long enough. Data fills the ship computer's memory | The wrong sensor, too little time, no space |
| **3. Explain** | You and your AI find two or three explanations. Each says what else should be true | All of them are wrong |
| **4. Test** | You choose one, and do what would tell it apart from the others: another sensor, another place, another date | The result fits two of them |
| **5. Decide** | Keep it, publish it, sell it or give it away (sec. 10.3) | Somebody else was first |

- **The game knows the answer, and nobody is told.** Not the player, and not the AI. The AI gets the same readings as the player and reasons from them. So its explanation is a real one, and it can be wrong.
- **Being wrong is a result.** A tested and failed explanation stays in the Log Book, and leaves fewer to test.
- **A finding has a strength:** a guess, supported, or proven. You may publish a guess. If it turns out wrong, your name suffers.
- **Without an AI it works too.** The game then offers the explanations from a list that belongs to the object, the right one among them.

### 10.2 What a finding is good for

A finding belongs to one or two branches, so what you explore decides what gets better:

| You study | It helps |
| --- | --- |
| **Strange stars, black holes** | Drives, sensors, hull |
| **Wrecks** | Whatever the ship had, and the hull |
| **Living worlds** | Life, computers |
| **Hyperspace clouds and old jump trails** | Drives, deception |
| **Ruins, relic matter** | Computers, life, and things that nobody can build yet |

Fights give no findings of their own. A wreck does, whoever made it.

**Maps are findings too.** Chris asked for a map that you discover, planet by planet (B-172). The draft: [2026-12-29-map-discovery.md](2026-12-29-map-discovery.md).

### 10.3 What you do with the result

| You | You get | The galaxy gets |
| --- | --- | --- |
| **Keep it** | A lead over everybody, until somebody else finds out | Nothing |
| **Publish it** | Your name on it, and trust with everyone who can use it | Every world near enough works on it |
| **Sell it** to one power | Money | One power is ahead, and its rivals want it too |
| **Give it** to a poor world | A friend for a long time | A new place that can do something special |

### 10.4 Getting others to research

| Helper | What it does | What it costs | What it needs in the game |
| --- | --- | --- | --- |
| **A scientist in the crew** | Studies faster, and sees what does not fit. Uses the skill "sensors", which does nothing today | Pay, and a cabin. May want to publish what you want to keep | Small. The crew and the skill exist |
| **Requests** | You offer money for a sample or a reading from a certain place, and other captains bring it. Worlds ask you the same way | A reward, paid on delivery | Medium. The bulletin board exists, but only for jobs to the player |
| **A lab at a station** | You pay for it, and choose its branch. It works while you travel or sleep | A sum each month. It needs new findings, or it slows down | Medium |
| **Shared knowledge** | A power that trusts you tells you what it knows, and what it is stuck on | Trust (standing), and your own results in return | Small, after idea 3 |
| **Rival captains** | AI captains with questions of their own. They can be first, trade a result, or work with you | A race | Large. After AI captains, r6 |

### 10.5 What sets the speed

**Decided:** discoveries and labs, with a shortest time for each step. So "one new thing in about 3 years" in sec. 5.2 is only the slow pace without you. How it works is a proposal:

- **A step of the tree needs three things:** the steps before it, a number of findings of the right kind, and work in labs.
- **It also needs a shortest time**, so that money cannot buy a century in a day. The free strategy game [FreeOrion](https://github.com/freeorion/freeorion) gives [each of its technologies](https://github.com/freeorion/freeorion/blob/master/default/scripting/techs/learning/ALGO_ELEGANCE.focs.py) a cost and a number of turns.
- **Without you, the galaxy goes on slowly**, at the pace of sec. 5.2. What you do comes on top.
- **Sleeping is no shortcut.** Your labs work on while you sleep, but only as long as their findings last. So you go out and explore, then sleep, then see what came of it.
- **It can still be worked out by date** (sec. 5.3). The saved game keeps your findings and your labs, and nothing has to run while you are away.

| First numbers | |
| --- | --- |
| **Findings for one step** | 3 supported ones, or 2 proven |
| **Work in a lab** | 2 years for one lab, 1 year for three |
| **Shortest time** | 1 year for a step of level 10, 3 years for level 12 |

### 10.6 The first two scenes

**Scene 1: one strange star** (idea 1, B-138, r4). A star near a starting place dims for some hours, on days that nobody can predict. The model is a real one: for
[Tabby's Star](https://arxiv.org/abs/1708.07556) astronomers compared the dimming in several kinds of light, from ultraviolet to infrared. The results point to dust. Fine dust hides some kinds of light more than others, and a solid thing hides them all the same.

| Explanation | What else should be true | The test |
| --- | --- | --- |
| **A cloud of dust** | Infrared dims less than visible light | Watch one dimming in both |
| **A moon that breaks apart** | The same, and there are pieces | Fly there and scan |
| **Something that was built** | Both dim the same, and it is not warm like a planet | Watch in both, then go and look |

- **The answer is rolled for each game**, so nobody can look it up.
- **Then one station wants the data**, another wants it for itself, and you choose.
- **It works when** a player who does not care about fights wants to know the answer, and when the AI is wrong now and then.

**What the game has for it:** a scanner that collects data over time while the ship is in the right place (`data/modules/Scout/ScanManager.lua`). It scans planets for missions only. Its authors note there that it cannot yet scan what the
player chooses, or find things to discover. So the scene needs: a star that dims, a scan of a star in two kinds of light, the explanations, and the choice at the end. **Effort: medium**, a guess.

**Scene 2: trust opens the shelf** (idea 3). A station shows one part that it sells only to friends, for example a better planet scanner. It says what it would take. Scene 1 can be the way to earn it: give that
power the data. A faction's opinion of you is counted from r3 on, and has [no effect yet](change-sets/cs15-standing.md). **Effort: small**, a guess.

### 10.7 Answers, and what is open

| Question | Answer (Chris, 2026-12-29) |
| --- | --- |
| **How does your AI take part?** | It offers explanations, and you choose and test one |
| **What sets the speed?** | Discoveries and labs, with a shortest time for each step |
| **Which helper comes first?** | Open. Scientist in the crew first is only a working assumption |
| **When does research start?** | A small scene with one strange star in r4 (B-138), and the rest from r5 (B-137) |

**A larger idea came with the second answer:** missions build up four areas of the universe: science, military, trade, and religion or mysticism. The draft is
[2026-12-29-tracks-and-captains.md](2026-12-29-tracks-and-captains.md). Its sec. 7.1 says how the two fit: research is the science track, and labs are a part of its stations.

## History

| When | What |
| --- | --- |
| 2026-12-31 | Sec. 4.1: the Inertia Field Dampener, 25%, in shops of tech level 9 and more, r4 (Chris). Sec. 4.7: the acceleration couch is dropped for now (Chris, 2026-12-30). |
| 2026-12-30 | The acceleration couch and an inertia field are in the tree (Chris, form Mac-1230-cb2d). The field has a place only (sec. 4.1), its design is open. |
| 2026-12-29 | Link to the [map that you discover](2026-12-29-map-discovery.md) (sec. 10.2). |
| 2026-12-29 | Four ways to send messages between the stars (sec. 2) (Chris). |
| 2026-12-29 | Chris wants the relic link (sec. 9). |
| 2026-12-29 | One strange star comes in r4, the rest of research from r5 (Chris). Link to the four tracks (sec. 10.7). |
| 2026-12-29 | Two answers about research: the AI's part, and what sets the speed (sec. 10.7). |
| 2026-12-29 | Chris answered the six choices (sec. 9). New: sec. 10, a proposal for research. |
| 2026-12-29 | First version (Chris: "What technology do we have so far that we can map out and provide?", and "start creating a mashup of concepts"). |
