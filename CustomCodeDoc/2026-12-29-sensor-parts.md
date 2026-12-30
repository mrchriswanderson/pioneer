---
name: 2026-12-29-sensor-parts
description: The catalog for r4 and r5 -- the sensors that a ship can buy, the upgrade modules that go into them, a mineral scanner for mining, a ping scanner, four levels of cloaking, their ranges, errors, prices and tech levels, what a new ship starts with, and how each of them shows on the radar screen. Read it before any work on B-041, B-042, B-168, B-169, B-170, B-173, B-174, B-176, B-225 or B-226, or on what the radar screen shows.
metadata:
  status: draft -- the main choices are made (Chris, 2026-12-29); the parts and numbers are a proposal, nothing is built
  owner: Chris
  written: 2026-12-29
---

# Sensor parts, cloaks, and what the radar screen shows

**What this is.** The parts list for the sensors of r4 (B-168), with the ping scanner (B-169) and cloaking (B-170) of r5, all in the [backlog](backlog.md). It belongs to the [ship computer design](2026-12-29-ship-computer-and-sensors.md), "the design" here. The physics is in the
[sensor concept](2026-12-26-sensors-and-ship-computer.md), "the concept". **What this is not:** code. Everything marked **(Proposed)** is Claude's, and every number is a first guess for the test flights.

> **Chris, 2026-12-29:** from r4 on, the radar screen shows only what the ship's sensors and drones pick up, with the same limits for the player and the AI. "We need to create the parts for sensors and the upgrade modules."

| Question | Answer |
| --- | --- |
| **What can I buy?** | Five radars, two silent sensors, three mineral scanners, and five modules that upgrade a sensor. Two ping scanners come in r5 (sec. 2, 3 and 11) |
| **What does a ping do?** | One loud shout. The answer is blurred marks: something is there, and you find out what. It follows nothing (sec. 2.3) |
| **How do I know what a loose rock is made of?** | With a mineral scanner, or by eye when it is close. The radar shows only that metal is a bit brighter (sec. 11) |
| **Does the radar show how large a thing is?** | From r4 on, yes, as an estimate from its echo. Metal looks larger, a coated ship smaller (sec. 5.4) |
| **Can others see me?** | Yes, by the same rules, and better sensors see you earlier (sec. 6.1) |
| **Can I hide?** | Yes, from r5, in four levels, from "quiet" to a rare relic cloak. None hides you from everything (sec. 6.2) |
| **What does a new ship have?** | Today's radar. It sees ships up to 100 km away (sec. 4) |
| **Is the screen empty then?** | No. Planets and stations stay, and honest ships say by radio who and where they are (sec. 4.2) |
| **What is the price of a strong radar, besides money?** | Others hear it from ten times as far as it sees (sec. 1) |
| **How does the screen show what is uncertain?** | A solid mark, a fading one, a line without an end, or a hollow mark in a circle (sec. 5) |
| **What is still open?** | No question for Chris. The numbers wait for the test flights. What is decided: sec. 8, 9.6, 10.3 and 11.1 |

## 1. Three rules behind the numbers

1. **A larger antenna sees farther, in step with its size.** Twice as wide means twice as far and half the error. So a slot of size 2 is worth something.
2. **More power helps little.** The echo fades with the fourth power of the distance (the concept, sec. 2.3). Four times the power gives only 1.4 times the range, but others hear it from twice as far.
3. **Being heard is the price of looking.** A radar is heard from about ten times its own range by a ship with a warning receiver.

**Power and heat.** The shop shows "Power draw" for each part, but the value is always 0, and the game has no limit for it (`data/modules/Equipment/Stats.lua:30`). In r4 a sensor therefore costs money, a slot and silence, not power
(Chris, 2026-12-29). A power limit for the whole ship is an idea for later (B-173). Heat counts in one way: a ship with burning engines is seen by infrared from a hundred times as far as one that drifts.

## 2. The sensors (Proposed)

### 2.1 Radars, for the sensor slot

A radar gives direction, distance and speed, on all sides. A planet blocks it.

| Radar | Slot | Sees a ship up to | Looks every | Error in direction | Heard from | Sockets | Price | Tech level |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **Radar**, today's | 1 | 100 km | 1.0 s | 0.3 degrees | 1,000 km | 1 | 680 | 3 |
| **Fast radar** | 1 | 100 km | 0.5 s | 0.2 degrees | 1,000 km | 1 | 2,400 | 6 |
| **Combat radar** | 1 | 100 km | 0.25 s | 0.1 degrees | 1,000 km | 2 | 9,500 | 10 |
| **Long radar** | 2 | 200 km | 1.0 s | 0.15 degrees | 2,000 km | 2 | 6,000 | 7 |
| **Survey radar** | 3 | 300 km | 1.0 s | 0.1 degrees | 3,000 km | 2 | 18,000 | 9 |

- **What the error means:** 0.3 degrees are 520 m at 100 km, and 21 m at 4 km, where the autopilot begins to fire. 0.1 degrees are 7 m there. So with step 4 of r4 a better radar also hits better. The error in distance is 20 m for all.
- **Small things are seen from a quarter of the range:** missiles, cargo and escape pods.
- **22 of 27 ships have no sensor slot larger than size 1.** For them, "farther" comes from a module, from infrared, or from an array. The large radars are for five big ships.
- **Weight and room:** size 1 as today's radar, 1 t and 1 m3. Size 2: 3 t and 3 m3. Size 3: 8 t and 8 m3.

### 2.2 Silent sensors, for a utility slot

They send nothing, so nobody hears them. **They give a direction, and no distance.**

| Sensor | Slot | Sees or hears | Looks every | Error | Blind | Sockets | Price | Tech level |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **Infrared tracker** | 1 | Burning engines up to 300,000 km, a drifting ship up to 3,000 km | 1.0 s | 0.002 degrees | Within 10 degrees of the star, and behind planets | 1 | 3,200 | 7 |
| **Radar warning receiver** | 1 | A ship whose radar is on, as far as that radar is heard. Says which kind of radar, and whether it follows you | With each pulse | 5 degrees | Ships with their radar off | 0 | 1,200 | 7 |

- **Each weighs 0.5 t** and needs almost no room.
- **Radar and infrared together** make the best track: the exact distance of one, and the exact direction of the other.
- **Three of 27 ships have no utility slot:** both Kanaras and the Varada. They stay with a radar.
- **The target scanners stay as they are.** They need a fresh track of your own sensors: today they work at any distance.

### 2.3 The ping scanner, for a utility slot

**It comes in r5** (Chris, 2026-12-29).

A radar follows ships. A ping scanner does not. You press a button, it shouts once, very loud, and listens for the weakest answers.

| Scanner | Slot | Finds a ship up to | Ready again after | Heard from | Price | Tech level |
| --- | --- | --- | --- | --- | --- | --- |
| **Ping scanner** | 1 | 500 km | 60 s | 5,000 km | 1,800 | 6 |
| **Deep ping scanner** | 2 | 1,000 km | 60 s | 10,000 km | 6,500 | 9 |

- **It gives marks, not ships.** Each has a direction (10 degrees), a rough distance (20% off either way) and an age. It has no name, no kind and no speed, and it fades away within 60 s.
- **Every mark is real** (Chris, 2026-12-29). There is always something, but it need not be a ship: it can also be a wreck, a lost box or a rock (sec. 9). "Something could be out there", and you have to find out what.
- **Everybody hears it from ten times as far.** They learn your direction, and that you are looking for something. So a ping is a question that also gives an answer.
- **Why it reaches farther than a radar (PLAUSIBLE):** it collects its energy for a minute, and it gives up exactness. A radar has to be sure many times in a minute.
- **"One pulse" of a radar is something else** (step 5 of r4): one normal look, exact, and only as far as that radar sees.

### 2.4 For r4.1

| Part | Price | Tech level | Described in |
| --- | --- | --- | --- |
| **Sensor drone**, with an infrared tracker of the same kind | 2,000 | 7 | The design, sec. 11.1 |
| **Relay** | 4,000 | 8 | The design, sec. 11.1 |

Later, as in the concept: lidar, telescope, jammer, and the sensors for worlds.

### 2.5 The mineral scanner, for a utility slot

**It comes in r4** (Chris, 2026-12-30). It tells what a loose rock is made of. The three scanners and how mining changes are in sec. 11.

## 3. The upgrade modules (Proposed)

**A sensor has one or two sockets, and a module goes into a socket.** The game can do this already: a missile rack brings slots for its missiles, and the parts of the ship computer use the same way (the design, sec. 4.1). So an upgrade takes no
slot of the ship, and a cheap radar with a module can be better for you than an expensive one.

| Module | Goes into | What it does | What it costs besides money | Price | Tech level |
| --- | --- | --- | --- | --- | --- |
| **Amplifier** | A radar | Range x 1.4, so 100 km become 140 | Heard from twice as far | 1,500 | 5 |
| **Track filter** | A radar | Half the error, and a lost ship stays on the screen for 20 s, not 10 | -- | 2,000 | 6 |
| **Quiet pulse** | A radar | Heard from only half as far | Range x 0.8 | 3,500 | 8 |
| **Sun shade** | An infrared tracker | Blind only within 3 degrees of the star | -- | 800 | 5 |
| **Cooled eye** | An infrared tracker | Sees a drifting ship from twice as far, 6,000 km | -- | 2,500 | 8 |

- **One of each kind in a sensor.** Amplifier and quiet pulse do not fit together.
- **A radar that you sell takes its modules along** unless you take them out first. The shop asks.
- **Every module has a size of 1**, so all fit every sensor.
- **A second radar slot is no second module.** Two radars on one ship work side by side, and the better reading counts.

**Three ways to spend about 5,000 credits**, for a ship with a sensor slot of size 1 and one utility slot:

| Choice | Price | Good for |
| --- | --- | --- |
| **Fast radar with a track filter** | 4,400 | Fighting |
| **Today's radar with an amplifier, and a warning receiver** | 2,700 | Trading: see them early, and notice who looks at you |
| **Infrared tracker with a sun shade** beside today's radar | 4,000 | Hiding: the radar stays off until it is needed |

## 4. What a ship starts with

### 4.1 New games, new ships and old games

| Case | Today | From r4 (Proposed) |
| --- | --- | --- |
| **A new game** | All three starts have a radar on board | The same |
| **A ship bought at a station** | No radar | Today's radar is standard equipment, with its price included, like the first computer (the design, sec. 4.3) |
| **An old saved game** | A radar, if you had one | The same part under the same name. It gets the new numbers |
| **A ship without any sensor** | No radar screen at all | The screen stays, with planets, stations, and honest ships (sec. 4.2) |

**Where the parts are sold.** The game decides by tech level: a station sells everything up to its own level, and is sometimes sold out of what is near that level. By the dice alone, 93% of the stations have level 3, 76% level 5, 64% level 6, 50%
level 7, 36% level 8, 24% level 9 and 14% level 10 ([technology tree](2026-12-29-technology-tree.md), sec. 1). So the first two upgrades are easy to find, and a combat radar is worth a trip. The levels are those of sec. 7 there.

### 4.2 Honest ships say where they are

Chris decided on 2026-12-29 that traders and police say where they are, and pirates stay silent. The details are **(Proposed)**. Without this, the screen would be nearly empty: 100 km is little in a star system. Real ships and aircraft have the answer. They have a **transponder**, a small radio that says again and again who and where they are.

- **Every ship has one**, and it costs nothing. It is heard up to 1,000,000 km away, at the speed of light. It gives the name, the kind of ship and the place.
- **Traders, police and station traffic leave it on.** So the screen looks alive, as today.
- **Pirates switch it off.** So does anybody who hides. Finding those is what sensors and arrays are for, and "no transponder" is a warning by itself.
- **Yours can be switched off too**, by you, your AI or a program. Near a station that is against the law, and the first time brings only a warning.
- **It can lie**, later: false names (B-105) fit here.

## 5. The radar screen

### 5.1 One list for everybody

Today four places show ships, each in its own way, and all of them know the exact truth:

| Place | Shows ships up to | Where |
| --- | --- | --- |
| **The radar screen** | 1,000,000 km | `data/pigui/modules/radar.lua:20`, `:275` |
| **The marks in space**, through the window | 1,000 km | `data/pigui/views/game.lua:33` |
| **The map of the star system** | Everywhere | `SystemView::RefreshShips`, `src/SystemView.cpp:136` |
| **The target scanner** | Any distance, once a ship is chosen | `data/pigui/modules/flight-ui/target-scanner.lua` |

**From r4 all four read one list: the tracks of your ship.** The AI and the programs read the same one. In r3.1 the AI gets what the screen shows. That step stays useful: in r4 the list behind both is replaced once. If one of the four is forgotten,
the sensors are worth nothing, because everybody looks there.

**What stays:** your eyes. A ship that is close is seen through the window, with or without a sensor. It then has no mark. Planets, moons and stations are on the map and stay on the screen.

### 5.2 How each kind of knowledge looks

| Known by | On the radar screen | Example of its label |
| --- | --- | --- |
| **Your radar** | A solid square, as today | `small ship, about 15 m, 42 km` (sec. 5.4). With a target scanner: `Pumpkinseed, 42 km` |
| **A transponder** | A solid square, smaller | `MV Dorothea, 80,000 km, says so itself` |
| **Your radar, some seconds ago** | The square fades, and a circle around it grows: the ship is somewhere in it. Gone after 10 s, or 20 s with a track filter | `42 km +/- 1 km, 6 s ago` |
| **Infrared or the warning receiver alone** | A line from the middle to the rim, without an end: the direction is known, the distance is not | `burning engine, distance unknown` |
| **A ping** (r5) | A soft patch without a border, which fades. It cannot be chosen as a target | `something, about 300 km, 20 s ago` |
| **An array alone** (r4.1) | A hollow square in another color, in a circle as large as the error. The age stands beside it | `ship, 61,000 km +/- 60 km, 12 s old` |

- **Color never says it alone.** Solid, hollow, faded, patch and line can be told apart without color.
- **When the circle is larger than the distance,** the mark becomes a line: only the direction is left.
- **A ring shows how far your own radar sees.** Outside it, everything comes from others or from silent sensors.
- **A click chooses a ship as today.** Attack and the target scanner need a fresh track of your own sensors.

**One line under the screen** says what is working:

```text
Radar 100 km, heard from 1,000 km  |  Infrared  |  Array 3 of 3, 12 s
Radar OFF                          |  Infrared  |  Array WEAK, 2 of 3, 14 s
```

**What the AI reads** is the same: for each ship `seen_by`, `distance`, `error`, `age` and the size (sec. 5.4), and for each sensor its range, its state, its modules, and from how far it is heard. It cannot know more than the screen.

### 5.3 What could break

- **Jobs that need a far ship.** Some missions send you to a ship. If its transponder is off, the job has to say where it was last seen. Each kind of mission has to be checked before the screen changes.
- **Pirates.** They must live by the same list, or they have perfect eyes and you do not (B-042). That is why the screen changes in the same step.
- **Upstream's files.** The radar screen, the marks and the map belong to upstream, so this needs a [change set](change-sets/README.md).

### 5.4 The size of a thing

It is B-226, for r4. Chris, 2026-12-30: "For real radar, we should provide a size of an object, what does the radar provide today?" That there is a size is Chris's wish. How it works is **(Proposed)**.

**Today there is none.** Read in the code, not run: the screen shows where a thing is, a color for its kind (ship, cargo, missile, station), and its name under the mouse. All marks are equally large. The AI gets no size either, but it gets the exact type
of every ship, which is more than a radar could know. r3.2 adds a size for mined rocks (B-217).

**From r4 on, every contact of the radar has a size:** ships, rocks, cargo and missiles.

1. **Far away it is an estimate from the strength of the echo.** So the material counts as well as the size:

   | Thing | Looks as large as |
   | --- | --- |
   | A ship, a box, a missile, a rock of metal ore or metal alloys | It is |
   | A rock of plain stone, of carbon ore or with precious metals | Half its size |
   | A ship with a coating (sec. 6.2) | A quarter of its size. This follows from its range: found from half as far means a sixteenth of the echo |

2. **Nearer than 10 km the radar also measures the length itself,** as good radars really do. The size is then right within 10% for everything. A strong echo for its length means metal: that is the brighter dot of sec. 11. Farther away, nobody can
   tell a small metal rock from a large stone.
3. **A better radar guesses more exactly:**

   | Radar | Error of the size, far away |
   | --- | --- |
   | **Radar**, today's | 50% either way |
   | **Fast radar** | 35% |
   | **Long radar** | 25% |
   | **Combat and survey radar** | 20% |
   | **With a track filter** | Half of that |

4. **The error stays the same for one contact,** as long as it is on the screen. A number that jumps with each look would be hard to read, and an average over many looks would make a cheap radar exact.

**On the screen** it is a word and a number in the label: `small ship, about 15 m, 42 km`. The square does not change, because a smaller square already means a transponder.

| Word | Length | Ships, for example |
| --- | --- | --- |
| **Small** | Up to 20 m | Kanara 8 m, Pumpkinseed 16 m, Coronatrix 18 m |
| **Medium** | 20 to 40 m | Sinonatrix 22 m, Wave 23 m, Natrix 38 m |
| **Large** | More than 40 m | Bluenose 43 m, Lodos 59 m, Malabar 67 m |

The lengths are read from the collision models of the ships. With an error of 50%, a medium ship can be called small or large. So "large" is a reason to look closer, not a fact.

**What other sensors say about the size:**

| Known by | Size |
| --- | --- |
| **A transponder** | It names the kind of ship, and so the size. It is only what the ship says |
| **A target scanner, or nearer than 10 km** | The real one |
| **Infrared or the warning receiver alone, or a ping** (r5) | None |
| **An array** (r4.1) | As from the best radar that sees the thing |

- **What this adds to the game:** a raider with a coating looks like a harmless small ship until it is near. And a mask changes what the target scanner says, but not the echo: a "strong" ship that looks 8 m long is worth a doubt.
- **The AI reads the same,** and no more: `size_m`, `size_error_percent` and the word. Programs get the size in `tracks`. **The exact type of a silent ship has to go** from `pioneer_radar`, and from the estimate of a fight, until the ship is identified
  (sec. 6.4). Before that, the estimate has to use what ships of that size usually carry.
- **Pirates guess our size too,** by the same rules (B-042). A pirate may leave a large ship alone, or look for one.

**Done when:** each contact of the radar has a size on the screen, the AI reads the same number, the same ship has a smaller error with a combat radar than with today's, and a rock of metal looks larger than a stone of the same size at 15 km.

## 6. Being seen, and hiding

Chris, 2026-12-29: "If other ships have better sensors and arrays then they can see us. We also want cloaking and different levels and also we should have a scanner we can use to scan when we want that does not track but create a ping,
that is some kind of technology so we know something could be out there." The ping is in sec. 2.3. The rest is here. The details are **(Proposed)**.

### 6.1 Others see you by the same rules

- **Every ship knows only its own list of tracks:** pirates, police, traders and you. A pirate with an amplifier sees you from 140 km, and you see it with today's radar from 100 km. Then it knows of you first.
- **Better parts belong to better pilots.** A weak pirate has today's radar. Raiders and veterans have an amplifier or a fast radar, and some an infrared tracker. The police have a long radar where the ship can carry one.
- **Arrays of others see you too** (r4.1): a station's array sees who flies around it, and a band's array sees who enters its area. That is one more reason to be a friend.
- **Meetings have to follow from this.** Today a script lets raiders appear 90 to 110 km from you, whether they could know of you or not (`data/modules/PirateTypes/PirateTypes.lua`). From r4 a pirate should come because it noticed you. So a quiet
  ship meets fewer of them, and hiding is worth something in every flight.
- **The line under the screen says how visible you are,** and why:

```text
Seen from:  radar 100 km  |  infrared 300,000 km, engines burn  |  transponder ON
```

### 6.2 Four levels of cloaking

**Levels 1 to 3 come in r5** (Chris, 2026-12-29).

| Level | What it is | Part | What it costs in use | Label |
| --- | --- | --- | --- | --- |
| **1. Quiet running** | Radar and transponder off, engines cold. You drift | None. Every ship can | No speed changes, no own radar | REAL |
| **2. Coating** | A skin that swallows radar | Utility slot, size 1. 12,000 credits, tech level 9 | Nothing. It is always on | REAL |
| **3. Active cloak** | A field that leads radar and heat around the ship | Utility slot, size 2, which 15 of 27 ships have. 45,000 credits, military | The heat stays inside: 5 minutes at most, then 10 minutes to cool, and meanwhile you shine. **No shooting, no radar, no ping** while it is on | FICTION |
| **4. Relic cloak** | For a short time, there is almost nothing to find | Found by research, never sold | 60 s for each use, and it spends relic matter | FICTION |

**From how far a ship is found,** by today's radar, an infrared tracker and a ping scanner:

| You | Radar | Infrared | Ping |
| --- | --- | --- | --- |
| **Fly normally**, engines burning | 100 km | 300,000 km | 500 km |
| **Level 1** | 100 km | 3,000 km | 500 km |
| **Levels 1 and 2** | 50 km | 3,000 km | 250 km |
| **Level 3**, drifting | 10 km | 300 km | 50 km |
| **Level 3**, engines burning | 10 km | 30,000 km | 50 km |
| **Level 4** | 1 km | 1 km | 1 km |

**No level hides you from everything:**

- **Heat.** A burning engine gives away also a ship with an active cloak, only from less far. When it cools, it is seen from ten times as far as a drifting ship.
- **Two sides.** The active cloak works against one direction. When somebody else looks from another side, at least 60 degrees apart, both see you from half the normal distance. **So an array is the answer to a cloak,** and a pair of police ships is too.
- **Nearness.** Whoever is close sees you through the window.
- **Your own noise.** A radar pulse, a ping, a message or a transponder tells where you are, whatever you wear.

**The law.** Near a station a ship has to be visible: transponder on, active cloak off. The first time brings a warning. The parts themselves are legal, as the mask is.

### 6.3 Cloak and mask

They answer two different questions, so a ship may own both:

| | Hides | Works against | When |
| --- | --- | --- | --- |
| **Cloak** | **That** you are there | Radar, infrared, ping | Before you are found |
| **Mask** ([cs14](change-sets/cs14-mask.md)) | **What** you are | The target scanner | After you are found |

- **A mask fits with levels 1 and 2:** hard to find, and when found, a false picture.
- **It does not work together with levels 3 and 4.** A mask sends out a false picture, and that is heard. The cloak switches it off, and it comes back when the cloak ends.
- **The cloak cannot be faked by a mask,** and a target scanner sees no cloak on a ship. But a ship that suddenly is gone from the screen says enough.

### 6.4 Three levels of knowledge

What the screen, the AI and the programs know about a ship grows in steps (the ping from r5):

| Level | You know | Comes from |
| --- | --- | --- |
| **1. Something is there** | A direction, perhaps a rough distance. It may be a ship or a thing that floats | Ping, warning receiver, infrared alone |
| **2. Known** | Place, speed and an estimated size (sec. 5.4) | Radar, infrared together with a radar, an array of two or more |
| **3. Identified** | The kind of ship, its name, and its state | A target scanner, or nearer than 10 km. A transponder says name and kind too, but that is only what the ship says |

A mask makes level 3 false. A cloak keeps you from level 1.

### 6.5 For programs and the AI

All but `ship.seen_from` come in r5, with the parts that they need.

| New word | What it means |
| --- | --- |
| **`order.ping()`** | One ping. Refused while the scanner charges |
| **`pings`**, a list | `bearing`, `distance` and `age` of each mark: 3 words. **No `id`**, so nothing can be attacked or followed by it. `port.pings` says how many to read, 0 if the program says nothing |
| **`order.quiet(true)`** | Level 1: radar and transponder off, engines cold. `false` ends it |
| **`order.cloak(true)`** | Level 3 on. `false` ends it |
| **`ship.seen_from`** | How far away today's radar could see you now, in meters |

### 6.6 When

Chris decided on 2026-12-29 that the ping scanner and cloaking come in r5. As Claude reads it, that means levels 1 to 3 together. The rest is **(Proposed)**.

| Release | Part | Why there |
| --- | --- | --- |
| **r4**, step 4 | Others see you by the same rules, and meetings follow from it | It is the same list of tracks |
| **r4.1** | Arrays of stations and bands that see you | They are the answer to a cloak, so they come first |
| **r5** | Ping scanner, levels 1 to 3 | They fit smugglers (B-102) and bounty hunters (B-100). They use "radar on, off and one pulse" from step 5 of r4 |
| **After research** (B-137), no release yet | Level 4 | It needs relic matter |

## 7. The order of work

The steps are those of the design, sec. 9:

| Step of r4 | Sensors in it |
| --- | --- |
| **3. Parts to buy** | Fast and combat radar, sockets, amplifier and track filter. The ranges count for programs |
| **4. Equal limits** | One list of tracks for all ships, the radar screen and the other three places, transponders, long and survey radar. Others see you by the same rules (sec. 6.1) |
| **5. A second kind of sensor** | Infrared tracker, warning receiver, radar on, off and one pulse, and the other three modules |

**Done when:** a pirate with its transponder off is not on the screen at 150 km, but it is with an amplifier at 130 km, and a ship with infrared sees a line toward it from much farther away when its engine burns.

**Not known yet:** what the tracks of all ships cost in speed. How crowded the screen is with transponders in a busy system. Whether sockets inside a sensor look right in the equipment screen, and whether the radar of an old saved game gets them.

## 8. What Chris decided

All four on 2026-12-29. Later that day Chris moved the ping scanner and all of cloaking to r5, so the releases of levels 1 and 2 in question 3 no longer hold:

| # | Question | Options | Recommended | Decision |
| --- | --- | --- | --- | --- |
| 1 | **Do honest ships say by radio where they are?** | A. Yes, traders and police do, pirates do not. B. No, only sensors show ships, so the screen is nearly empty at first | A. The screen stays alive, and what is hidden becomes interesting | **A** |
| 2 | **Does a sensor need power?** | A. Not in r4: its price is that others hear it. B. Yes, with a power limit for the whole ship | A. B would change every part and ship of the game | **A**, and B goes into the backlog (B-173) |
| 3 | **When does the active cloak, level 3, come?** Levels 1 and 2 come in r4 and r4.1 | A. In r5, with smugglers and bounty hunters. B. In r4.1, with the arrays | A. The arrays, its answer, should exist first, and r4.1 stays small | **A** |
| 4 | **May a ping show something where nothing is?** | A. Yes, about one mark in ten. B. No, every mark is real | A. It is what "could be out there" means | **B.** Real things that float in space come in its place (sec. 9) |

## 9. Things that float in space

Chris, 2026-12-29: "let us talk about objects that appear that are just floating items, and Debris and comets and other types of items that are flying through space Because I think that's happening often in today's world." It is B-174.
What Chris decided is in sec. 9.6. The rest is **(Proposed)**.

### 9.1 How it is today, in the real world

Chris is right about the space near Earth. ESA counts about [1.2 million pieces of 1 to 10 cm](https://sdup.esoc.esa.int/discosweb/statistics/) around it (May 2025), and about
[40,000 objects are tracked](https://www.esa.int/Space_Safety/Space_Debris/ESA_Space_Environment_Report_2025). Visitors from other stars exist too: in July 2025 the [third one](https://science.nasa.gov/solar-system/comets/3i-atlas/3i-atlas-facts-and-faqs/)
was found, the comet 3I/ATLAS. **But far from planets, space is almost empty.** Between two planets, a real ship would meet nothing for years. So the game needs places where things are, and a reason why they are there.

### 9.2 Which kinds (Proposed)

| Kind | Where | Why a player cares |
| --- | --- | --- |
| **Debris of a fight** | Where a ship was destroyed | Metal and cargo to pick up, and a sign that somebody shoots here |
| **Lost things**: cargo, a tool, an escape pod | Along the trade routes, near stations | Bring it back, keep it, or save somebody |
| **Wrecks** | Off the routes, near old stations | Parts, a ship's log, an old map ([map design](2026-12-29-map-discovery.md) sec. 5). The best find of all |
| **Old satellites and beacons** | In orbits | Some still send. Others are only scrap |
| **Rocks**, some meters wide | Near asteroids and rings | Ore, a hiding place, and a danger |
| **Comets** | On long orbits, bright near the star | Ice for fuel, and a sight to fly to. A tail hides a ship from infrared |
| **A visitor from another star** | Once in a long while, very fast | Few have seen one. You have days to reach it, then it is gone. It fits research (B-137) |

### 9.3 What the game has today

Read in the code at `cd745de37`, not run.

| Today | Where |
| --- | --- |
| **A script can put a loose object into space,** with any model, a speed, and a time to live. 0 means for ever. A ship with a cargo scoop picks it up. It is saved with the game | `Space.SpawnCargoNear`, `src/lua/LuaSpace.cpp:746`, and `src/CargoBody.cpp` |
| **One kind of mission makes a debris field already:** some boxes, waste and escape pods around a planet | `data/modules/Scoop/Scoop.lua` |
| **Asteroids are places,** like planets, with ground and an orbit. No loose rocks | `src/galaxy/` |
| **No comets.** The code does not know them | -- |
| **Models:** a cargo box, an escape pod, a missile, and the ships. **No rock, no broken ship, no satellite** | `data/models/` |

### 9.4 What it costs

- **Debris and lost things are cheap:** scripts only, with the models we have. The mission above shows how.
- **A wreck is a ship without a pilot.** It must not be a loose object, or a large cargo scoop would swallow it whole. A broken look needs new models.
- **Rocks need models too,** a few shapes in several sizes.
- **Comets are the most work.** The place can be an icy asteroid on a long orbit, but the tail is new drawing code in C++.
- **Everything is gone after a jump,** as with drones (the design, sec. 11.5). So what should stay is kept in a list, and becomes a real thing only when a ship is near. The game's own authors write in `CargoBody.cpp` that they delete loose cargo after
  some time, so that it does not clutter the star system.
- **How many at once?** A few dozen near the ship should be no problem, a guess. It has to be measured.
- **Speed is a danger, and also a problem.** Two things in different orbits meet at several kilometers in a second. At 10 km/s a thing moves 167 m in one step of the game, so it may pass through a ship without a hit. Things near the player should
  drift slowly, or be only seen.

### 9.5 How a ping tells them from ships

**It does not, and that is the point.** Every mark is real (Chris), but it only says "something is there". Finding out what is the player's job:

| Look with | A ship that hides | A thing that floats |
| --- | --- | --- |
| **A ping** | A soft patch | The same patch. A small box shows only within a quarter of the range, 125 km |
| **A second ping, a minute later** | May have changed its course | Has moved exactly as things fall |
| **Infrared** | Warm: seen from 3,000 km, also when it drifts | Cold: seen only from close by |
| **Radar** | A track with a size | A track with a size too, and never a change of speed |
| **Target scanner, or nearer than 10 km** | The kind of ship | "Wreck", "cargo", "rock" |

- **On the radar screen** a thing gets its own sign, a small cross, once it is known. Before that it looks like everything unknown.
- **For a program** it is in `tracks` with `kind = 'object'`, and is never `hostile`.
- **A trap for later:** a pirate that drifts cold between wrecks looks like one of them, until you come near.

### 9.6 What Chris decided

All on 2026-12-29:

| # | Question | Decision |
| --- | --- | --- |
| 1 | **Which kinds first?** | Debris of fights and lost cargo, with the ping scanner. First planned for r4, then moved to r5 with it. Then wrecks, then comets |
| 2 | **How often?** | "It should be by distance traveled as time is not the idea here but yes more where we see more ships" (sec. 9.7) |
| 3 | **Can they damage the ship?** | Yes, if you fly into them, and your AI warns you first |

**The warning (Proposed)** comes from the ship computer, not from the language model, which is too slow. It can only warn of what a sensor sees. The radar that a new ship has sees small things from 25 km, and at 10 km/s that is 2.5 seconds. So the game
never puts a solid thing on the course of a fast ship.

### 9.7 How often, by distance (Proposed)

One number per kilometer does not work: a flight between two planets is hundreds of millions of kilometers long, and a flight around a station a few thousand. So a kilometer counts more where ships are:

| Where you fly | One find, on average, in | Why |
| --- | --- | --- |
| **Near a port:** up to 100,000 km from a station or its planet | 1 million km | All ships come through here, and here they lose things |
| **Between the planets** | 1,500 million km, ten times the way from the Sun to Earth | Space is almost empty |

**Then traffic counts:** the odds are multiplied by a number from 0.25 in a quiet system to 3 in a busy one. The game already knows how many trade ships fly in each system and to each station.

**Example:** a flight of 225 million km between two planets gives 0.35 finds at normal traffic, so one in about three flights. In a busy system it is one in each flight, and in a quiet one, one in eleven.

- **Faster time changes nothing,** because only the way counts.
- **Flying in circles does not count.** Otherwise a ship in orbit at 10,000 times the speed of time would collect finds in seconds. A port gives at most one find for each arrival and each departure.
- **A find waits until the ship is slow enough,** under about 10 km/s. Nobody can stop for a box while passing it at a thousand kilometers in a second. So most finds lie near ports, where a flight begins and ends.
- **A fight is extra.** What a destroyed ship leaves behind is there because of the fight, and is not counted.
- **One thing to repair first (B-177):** traders are meant to drop cargo when they are attacked. In the code, `data/modules/TradeShips/Events.lua:261` does not say how much, and `Ship:Jettison` then does nothing. Read, not run.

## 10. Fines for dumping

Chris, 2026-12-29: "we should talk about fines in trading spaces in case ships dump or do not clean up after themselves." It is B-176, for r5. What Chris
decided is in sec. 10.3. The rest is **(Proposed)**.

### 10.1 What the game has today

Read in the code at `cd745de37`, not run.

- **There is a fine for dumping:** up to 10,000 credits, less in a lawless system. It counts within 50 km of the nearest station (`data/libs/Legal.lua`, `data/libs/SpaceStation.lua:525`).
- **Only for waste and illegal goods.** Whoever drops good cargo pays nothing (`data/modules/CrimeTracking/CrimeTracking.lua`).
- **Only for the player.** Other ships are never fined.
- **It is hard.** Above 5,500 credits of fines the police may come after you, so in a lawful system one box of waste can be enough.
- **Nobody can clean up.** Picking the box up again does not take the fine back.

### 10.2 How it works (Proposed, except the four rules in sec. 10.3)

1. **A clean zone** around each station, 50 km as today. The station says so by radio when you arrive.
2. **Everything you drop there counts,** also good cargo, and the debris of a fight that you started. Not what you drop because a pirate forces you, and not an escape pod.
3. **First a warning, then the fine.** You have ten minutes to pick it up. If you do, you pay nothing.
4. **The fine fits what you left:** a small sum for each ton of good cargo, more for waste, most for dangerous goods such as radioactive ones.
5. **Somebody must see it.** The station sees far, but outside the zone nobody does. So dumping in the dark is possible, and somebody may find it later.
6. **The same rules for all ships.** Traders lose things too, and pay.
7. **Cleaning is a job:** the station pays for each thing that you bring in. That is a simple first income for a new pilot with a cargo scoop.

**What it costs:** scripts only, a guess. The fine, the radio message and the scoop exist. New are the ten minutes, a list of who dropped what, and the job.

### 10.3 What Chris decided

On 2026-12-29 Chris said yes to all four rules, and later moved them from r4 to r5:

| # | Rule |
| --- | --- |
| 1 | **Every ship can be fined,** not only the player |
| 2 | **Ten minutes** to pick it up before you pay |
| 3 | **Good cargo counts too,** with a small fine |
| 4 | **Stations pay a little** for cleaning up |

**Your AI can clean up as well (Proposed):** it finds the things with the ship's sensors, flies there and scoops them up, like any other job that you give it.

## 11. The mineral scanner

It is B-225, for r4.

### 11.1 What is decided

Claude proposed it on 2026-12-30, and Chris agreed: "Yes that sounds great for the scanner."

| # | Decision |
| --- | --- |
| 1 | **In r3.2 everybody sees a color for each kind of rock** on the radar screen |
| 2 | **From r4 on, the colors need a mineral scanner,** a part that you buy |
| 3 | **Without it, all loose rocks are the same dot,** and metal is a bit brighter |
| 4 | **It works first for rocks close by,** and better ones reach farther |

The rest of this section is **(Proposed)**.

### 11.2 Why a radar cannot tell

- **Radar** gives distance, speed and rough size. Metal sends back a stronger echo, so it is brighter. Coal and plain stone look alike.
- **A laser analyzer** heats a tiny spot, and the color of the flash shows what is in it. NASA's Mars rovers do this from a few meters away. That it works over kilometers is our step into the future (PLAUSIBLE).

### 11.3 The three scanners

| Scanner | Slot | Tells the kind of a rock up to | Weight | Price | Tech level |
| --- | --- | --- | --- | --- | --- |
| **Mineral scanner** | 1 | 2 km | 0.5 t | 1,800 | 5 |
| **Long mineral scanner** | 1 | 5 km | 0.5 t | 4,500 | 7 |
| **Deep mineral scanner** | 2 | 10 km | 1 t | 9,000 | 8 |

- **Why these ranges:** the mining autopilot shoots from 1.5 km above the ground, so the first one reads a rock soon after it breaks off. 10 km is as far as the autopilot goes for a piece, so more would be of no use.
- **Why these tech levels:** 5 is the level of the small mining cannon and of the cargo scoop, and 8 that of the big cannon. So a station of that level can sell the whole set.
- **Why this price:** the first one costs less than the average load of 16 t in good ground, about 2,400 ([cs32](change-sets/cs32-ai-mining.md) sec. 3).
- **Which ships:** 24 of 27 have a utility slot, and 15 have one of size 2. Both Kanaras and the Varada have none and mine by eye. A small ship has to choose: the scanner, or a mask, a target scanner or an infrared tracker.
- **It needs a radar,** which shows where the rock is. It reads all rocks in range at once, but not through the ground.
- **What was read stays known** as long as the rock is on the screen, also when it flies out of range.
- **It is silent.** Nobody hears it.

### 11.4 What you know about a rock

| You have | On the radar screen | Its label |
| --- | --- | --- |
| **Radar only** | A dot. Metal ore and metal alloys are a bit brighter, everything else is plain | `rock, about 2 m, 3.2 km` or `rock, about 2 m, bright echo, 3.2 km` |
| **A mineral scanner, and the rock is in range** | The color of its kind, as in r3.2 | `metal ore, about 2 m, 1.4 km` |
| **Your eyes, nearer than 200 m** | The color too, from then on | `metal ore, 150 m` |

- **Precious metals look plain,** because they are thin veins of gold in quartz: nearly all of the rock is stone. So the best find hides among the rubbish, and the scanner is worth its money. The other choice is that they are bright as well. Then
  the radar alone sorts out nearly everything, and the scanner is worth little.
- **By eye:** from r3.2 on, each kind has its own stone, so a player sees through the window what it is. The label and the AI learn it at the same moment, at 200 m. That number has to be tried in the game.
- **A color never says it alone:** the label names the kind.
- **Boxes are not rocks.** Cargo that ships drop is shown as before. So are pieces in a saved game from before r3.2, which are boxes.
- **What is in the hold is known,** of course.

### 11.5 The AI knows no more than the screen

Today it does. All of these read the true kind of a piece, and from r4 they must ask one function, which answers "unknown" for a rock that nobody has read or seen up close:

| Place | What it gives away today |
| --- | --- |
| `data/modules/AIBridge/Mining.lua`, `choose` | The autopilot leaves rubbish alone from 10 km away |
| `data/modules/AIBridge/Sensors.lua`, `M.seen` | The list for the AI has the name of each piece |
| `pieces` for programs, in the design, sec. 5.5 | `good`. It becomes empty for an unknown rock, and a new word `bright` is true or false. The example program there must be able to deal with that |
| The radar screen, the marks in space and the name of a chosen target | The label. For the player, but it is the same rule |
| The new mining tools of r3.2 (B-217) | To be checked when r3.2 is published |

### 11.6 Mining without a scanner

**The autopilot works, but it has to go and look.**

1. After a shot it flies to the nearest rock, whatever it is.
2. At 200 m it sees the kind, as the player does. If it is wanted, the ship catches it.
3. **If not, the ship turns away,** marks the rock as left, and takes the next one. Rubbish is never wanted.
4. **If the ship is too fast to turn away,** the rock lands in the hold. The AI says so, and it counts as `caught_unwanted`.

**When it was told what to keep,** the echo helps to choose, and nothing more:

| Keep | It flies to |
| --- | --- |
| Everything but rubbish | Every rock, nearest first |
| Metal ore or metal alloys | Only bright rocks |
| Precious metals or carbon ore | Only plain rocks |

**With a scanner** it flies only to rocks that it wants. Rocks out of the scanner's range are treated as above.

**What that costs,** calculated from the chances in `data/modules/Mining.lua`, not measured:

| Of 100 rocks | Good ground (metallicity 0.7) | Poor ground (0.2) |
| --- | --- | --- |
| **Bright:** metal ore and alloys | 66 | 19 |
| **Plain, and worth money:** precious metals, carbon ore | 4 (all precious) | 31 (1 precious) |
| **Rubbish:** a way for nothing without a scanner | 30 | 50 |

- **So the scanner saves about 3 to 5 of 10 ways.** It does not make the ore worth more.
- **It is worth more when one shot breaks off several rocks** (B-217): they fly apart, and only the scanner shows which one to take first.
- **For the AI:** its tools say whether a scanner is on board and how far it reaches, and a rock says `unknown` and not "rubbish". The handbook page about mining gets a line about it.

### 11.7 Rich spots on an asteroid (an idea)

**(Proposed)** by Claude, not decided: the scanner could show good spots on the ground before you shoot. **The ground has no such spots today:** one number, the metallicity, counts for the whole asteroid. So the ground has to change first.

### 11.8 When, and how to test it

**After r3.2 is published,** because the colors and the stones come from there.

**Done when:** without a scanner all rocks have one color, with the metal ones brighter, and neither the label nor the AI knows more. With one, a rock gets its color at 2 km. The autopilot fills a hold without a scanner and takes no rubbish
that it could have avoided. With one it needs less time for the same load.

**Not known yet:** whether the ship can turn away at 200 m, which depends on how fast rocks fly in r3.2. Whether "a bit brighter" can be seen on the small radar screen. What a player says whose colors are gone after the change from
r3.2 to r4: a message in the game should explain it once.

## History

| When | What |
| --- | --- |
| 2026-12-30 | New for r4: the radar shows the size of a thing, sec. 5.4 (Chris's wish; how it works is a proposal). |
| 2026-12-30 | New for r4: the mineral scanner, sec. 11 (Chris agreed). The three parts, the numbers and the mining without a scanner are a proposal. |
| 2026-12-29 | Chris moved debris and lost cargo to r5 too, together with the ping scanner. |
| 2026-12-29 | Chris moved the ping scanner, cloaking and the fines for dumping to r5. Debris and lost cargo stay in r4. |
| 2026-12-29 | Chris decided the rules for dumping, for r4: every ship can be fined, ten minutes to clean up, good cargo counts too, and stations pay for cleaning (sec. 10.3). |
| 2026-12-29 | Chris decided about things that float in space: debris and lost cargo first, in r4, how often depends on the distance, and they can damage the ship, with a warning. New: a rule for the distance, sec. 9.7, and an idea for fines, sec. 10. |
| 2026-12-29 | Chris decided the four questions of sec. 8: honest ships say where they are, no power limit in r4, the active cloak in r5, and every mark of a ping is real. New: an idea for things that float in space, sec. 9. |
| 2026-12-29 | New: the ping scanner, being seen by others, and four levels of cloaking (Chris). The levels, numbers and releases are a proposal. |
| 2026-12-29 | First version, after Chris decided that the radar screen shows only what sensors, drones and arrays pick up, and asked for the parts and the upgrade modules. |
