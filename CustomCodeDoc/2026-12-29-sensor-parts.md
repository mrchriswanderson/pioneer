---
name: 2026-12-29-sensor-parts
description: The catalog for r4 and r5 -- the sensors that a ship can buy, the upgrade modules that go into them, a mineral scanner for mining, the raw readings of each sensor and how the ship guesses from them what a thing is, a ping scanner, four levels of cloaking, their ranges, errors, prices and tech levels, what a new ship starts with, and how each of them shows on the radar screen. Read it before any work on B-041, B-042, B-168, B-169, B-170, B-173, B-174, B-176, B-225, B-226 to B-230, B-237 to B-241, B-355, or on what the radar screen shows.
metadata:
  status: draft -- the main choices are made (Chris, 2026-12-29); the parts and numbers are a proposal, nothing is built
  owner: Chris
  written: 2026-12-29
---

# Sensor parts, cloaks, and what the radar screen shows

> **Since 2026-12-31 (Chris):** the sensors that work without the ship computer are in **r4.4**, which was r4.3 until 2027-01-01, and what the maps show without them is in **r4**. Guessing what a thing is (B-227), scan detectors (B-238), the two fast radars, the ping scanner and cloaking are in **r5**, drones and arrays in **r5.1**, research and creatures in **r6**, new goods in **r6.1**. The [backlog](backlog.md) is right where a release below differs.

**What this is.** The parts list for the sensors of r4 (B-168), with the ping scanner (B-169) and cloaking (B-170) of r5, all in the [backlog](backlog.md). It belongs to the [ship computer design](2026-12-29-ship-computer-and-sensors.md), "the design" here. The physics is in the
[sensor concept](2026-12-26-sensors-and-ship-computer.md), "the concept". **What this is not:** code. Everything marked **(Proposed)** is Claude's, and every number is a first guess for the test flights.

> **Chris, 2026-12-29:** from r4 on, the radar screen shows only what the ship's sensors and drones pick up, with the same limits for the player and the AI. "We need to create the parts for sensors and the upgrade modules."

| Question | Answer |
| --- | --- |
| **What can I buy?** | Five radars, two silent sensors, three mineral scanners, and five modules that upgrade a sensor. Two ping scanners come in r5 (sec. 2, 3 and 11) |
| **How far is the wall?** | In r3.2 every ship measures it in six directions. From r4 on a proximity sensor does, a part to buy and install (sec. 2.6, Chris) |
| **What does a ping do?** | One loud shout. The answer is blurred marks: something is there, and you find out what. It follows nothing (sec. 2.3) |
| **How do I know what a loose rock is made of?** | With a mineral scanner, or by eye when it is close. The radar shows only that metal is a bit brighter (sec. 11) |
| **Does the radar show how large a thing is?** | From r4 on, yes, as an estimate from its echo. Metal looks larger, a coated ship smaller (sec. 5.4) |
| **How does the ship know what a thing is?** | It does not know, it guesses. The sensors give readings, and the ship computer compares them with a library (sec. 12, waits for Chris) |
| **Can others see me?** | Yes, by the same rules, and better sensors see you earlier (sec. 6.1) |
| **Can I hide?** | Yes, from r5, in four levels, from "quiet" to a rare relic cloak. None hides you from everything (sec. 6.2) |
| **What does a new ship have?** | Today's radar. It sees ships up to 100 km away (sec. 4) |
| **Is the screen empty then?** | No. Planets and stations stay, and honest ships say by radio who and where they are (sec. 4.2) |
| **What is the price of a strong radar, besides money?** | Others hear it from ten times as far as it sees (sec. 1) |
| **How does the screen show what is uncertain?** | A solid mark, a fading one, a line without an end, or a hollow mark in a circle (sec. 5) |
| **What is still open?** | Whether sec. 12 is right, and its releases. The numbers wait for the test flights. What is decided: sec. 8, 9.6, 10.3 and 11.1 |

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
- **The radar warning receiver is the first of three scan detectors.** The better ones also find the source. They are in sec. 6.5.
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

### 2.4 For r5.1

| Part | Price | Tech level | Described in |
| --- | --- | --- | --- |
| **Sensor drone**, with an infrared tracker of the same kind | 2,000 | 7 | The design, sec. 11.1 |
| **Relay** | 4,000 | 8 | The design, sec. 11.1 |

Later, as in the concept: lidar, telescope, jammer, and the sensors for worlds.

### 2.5 The mineral scanner, for a utility slot

**It comes in r4** (Chris, 2026-12-30). It tells what a loose rock is made of. The three scanners and how mining changes are in sec. 11.

### 2.6 The proximity sensor: how far the hull is from a wall (B-350)

Chris, 2026-12-31: "So the AI Agent can control, and also knows when near or hitting something." And: "A wall like this is part of the physics of space in the game, so the program knows when it hits that, so can a sensor know how far a point of the ship is from the other object edge?" **Yes.** A first version comes with r3.2.
**Decided for r4 (Chris, 2026-12-31):** the proximity sensor is a "real part that you buy and install". Its numbers, and what a ship can do without it, are **(Proposed)**.

| Part | Slot | Reaches | Looks in | Looks every | Error | Says | Price | Tech level |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **Proximity sensor** | Utility, 1 | 200 m | 26 directions: sides, edges and corners | 0.1 s | 0.05 m | The free distance, how fast the gap closes, and what is there: a station, a ship, a rock | 1,200 | 5 |

- **In r3.2 every ship measures without the part.** That version is simpler: six directions, and a stop before a wall.
- **From r4 on you need the sensor (Proposed),** as with the mineral scanner. Without it there are no measured distances, and the ship does not stop by itself before a wall. Push, turn, hold still and flying to a point still work, but blind.
- **The alternative (Claude):** the six directions and the stop stay on every ship, and the part only adds to them.
- **Two models are possible:** a simple one with the six directions of r3.2, and this one as the better one.
- **Why 200 m:** from 20 m/s, the limit planned for r3.2, the weakest ship with a pilot, the Pumpkinseed of the police, needs 64 m to stop. All others need less. (Calculated: its weakest direction gives 3.1 m/s2 with a full hold and a full tank.)
- **It measures from the hull, not from the middle of the ship.** Several lines leave each side, because one line from the middle misses what a wide wing would touch. A thin pole between two lines can still be missed.
- **It is quiet.** The waves are weak: by rule 3 of sec. 1 others hear them from about 2 km.
- **The two Kanaras and the Varada have no utility slot.** So they could not carry the sensor, and would fly blind near walls from r4 on. **Open:** a way for these three, such as a place in the sensor slot or the computer.
- **REAL:** cars park with short radar waves, which tell apart things [4 cm](https://www.ti.com/lit/pdf/spry331) from each other, by the maker's own numbers. Parking sensors that use sound would hear nothing in space. For docking, NASA flew a [flash lidar](https://ntrs.nasa.gov/api/citations/20110014651/downloads/20110014651.pdf) on the Shuttle.

**What the game has** (read in the code, not tried):

| Needed | Today |
| --- | --- |
| **Where a line meets a wall** | Yes: `CollisionSpace::TraceRay` finds the first thing on a line, and can leave out our own ship. Lasers, bullets and the camera use it |
| **The ground of a planet** | **Not exactly.** That search knows a planet only as a smooth ball, without its mountains. Near the ground the height above it (`GetTerrainHeight`) has to be used too |
| **That we touched something** | Yes, `Ship::OnCollision`. No script reads the distance before it |
| **Things that cannot be seen** | The search uses the shape for collisions, not the picture. So it also finds an invisible wall (B-275), which helps |

**On the screen:** six small numbers around the ship when something is nearer than 50 m, yellow, and red when the ship cannot stop in time. The player, the AI and the programs read the same numbers.

**Not known yet:** what 26 directions with several lines each cost in speed, when it looks 10 times a second near a large station. Whether the walls and doors of every station are found from inside. The work on r3.2 answers the second one.

**Done when** a ship flies out of a station along points, by program, and stops by itself in front of a wall that was put in its way.

## 3. The upgrade modules (Proposed)

**A sensor has one or two sockets, and a module goes into a socket.** The game can do this already: a missile rack brings slots for its missiles, and the parts of the ship computer use the same way (the design, sec. 4.1). So an upgrade takes no
slot of the ship, and a cheap radar with a module can be better for you than an expensive one.

| Module | Goes into | What it does | What it costs besides money | Price | Tech level |
| --- | --- | --- | --- | --- | --- |
| **Amplifier** | A radar | Range x 1.4, so 100 km become 140 | Heard from twice as far | 1,500 | 5 |
| **Track filter** | A radar | Half the error, and a lost ship stays on the screen for 20 s, not 10. It may also link the radar to one object (sec. 12.5) | -- | 2,000 | 6 |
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
- **Lights are a switch of their own:** see [navigation lights](2026-12-31-navigation-lights.md) (B-357).
- **It can lie**, later: false names (B-105) fit here.

## 5. The radar screen

### 5.1 One list for everybody

Today four places show ships, each in its own way, and all of them know the exact truth:

| Place | Shows ships up to | Where |
| --- | --- | --- |
| **The radar screen** | 1,000,000 km | `data/pigui/modules/radar.lua:20`, `:275` |
| **The marks in space**, through the window | 1,000 km | `data/pigui/views/game.lua:33` |
| **The map of the star system** | Everywhere | `SystemView::RefreshShips`, `src/SystemView.cpp:136` |
| **The target scanner** | Any distance, once a ship is chosen | `data/pigui/modules/object-data.lua` |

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
| **An array alone** (r5.1) | A hollow square in another color, in a circle as large as the error. The age stands beside it | `ship, 61,000 km +/- 60 km, 12 s old` |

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

4. **The error stays the same for one contact,** as long as it is on the screen, unless the radar is linked to it (sec. 12.5). A number that jumps with each look would be hard to read, and an average over many looks would make a cheap radar exact.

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
| **An array** (r5.1) | As from the best radar that sees the thing |

- **What this adds to the game:** a raider with a coating looks like a harmless small ship until it is near. And a mask changes what the target scanner says, but not the echo: a "strong" ship that looks 8 m long is worth a doubt.
- **The AI reads the same,** and no more: `size_m`, `size_error_percent` and the word. Programs get the size in `tracks`. **The exact type of a silent ship has to go** from `pioneer_radar`, and from the estimate of a fight, until the ship is identified
  (sec. 6.4). Before that, the estimate has to use what ships of that size usually carry. Chris confirmed this rule on 2026-12-30 (sec. 6.4).
- **Pirates guess our size too,** by the same rules (B-042). A pirate may leave a large ship alone, or look for one.

**Done when:** each contact of the radar has a size on the screen, the AI reads the same number, the same ship has a smaller error with a combat radar than with today's, and a rock of metal looks larger than a stone of the same size at 15 km.

### 5.5 Details of a ship on the system map (B-237)

**The direction for the system map** (Chris, 2026-12-30): "I love the system Map and think it would be a go to place to do things." So what you find there, you should also be able to act on there. This holds for sec. 5.5 to 5.9.

Chris, 2026-12-30: "Can we have the ability to click on the info panel and get more details, like distance speed, mass extra... What meta data does the scanner get?"

**What the game shows today** (read in the code):

| Place | Without a target scanner | With one |
| --- | --- | --- |
| **The info panel of the system map** | The type | Hyperdrive, mass and cargo too |
| **The target scanner on the flight screen** | Nothing | Name, type, hyperdrive, mass, cargo, shields and hull |

- **Distance and speed are in neither.** They are on the flight screen, next to the ship that you have chosen.
- **It works at any distance,** and the values are exact. Only a mask can make shields and hull false (cs14).
- **The advanced target scanner finds more, but the screen does not show it.** It also reads guns, shield generators and missiles, and only the AI gets them ([issue 149](https://github.com/mrchriswanderson/pioneer/issues/149)). And it sees through a
  mask sooner ([cs14](change-sets/cs14-mask.md) sec. 3).

**The new view (Proposed, r4).** A click on the info panel opens it, and a second click closes it. Each line shows only what our own sensors or the other ship's beacon provide:

| Line | Comes from | Without it |
| --- | --- | --- |
| **Distance, speed, closing speed** | A track of our own radar, or of an array | "Not known" |
| **Course or orbit** | The same track. For an orbit: the highest and the lowest point, and around what | "Not known" |
| **Time to reach it** | Calculated for our own ship, so only a guess: the other one can turn | No line |
| **Name and type** | Beacon, target scanner, or nearer than 10 km (sec. 6.4) | The guess of sec. 12.3: "small ship, 15 m" |
| **Size** | Radar (sec. 5.4) | No line |
| **Hyperdrive, mass, cargo** | A target scanner | "Needs a target scanner" |
| **Hull and shields** | A target scanner. A mask can make them false | "Needs a target scanner" |
| **Guns, shield generators, missiles** | An advanced target scanner. A mask can make guns and shields false | "Needs an advanced target scanner" |
| **How old, and how sure** | With each reading (sec. 12.1) | |

- **Two buttons:** set it as target, and fly there with the autopilot.
- **A missing line says what it needs.** So you see what a better sensor would give you.
- **With the advanced target scanner** the view also shows guns, shield generators and missiles, as the AI reads them today. How they look is below.
- **The map can show another time.** Its buttons move the planets and ships forward. The view then says "now" for all its values, because sensors see no future.
- **The AI reads the same lines,** and no more, by the same way as the radar (`pioneer_radar`).
- **Without the sensor work** a small version is possible earlier: distance, speed and closing speed of any ship on the map, exact as everything there is today.

**Weapons and defense.** Chris wants guns, shield generators and missiles in the info that opens when you click on a ship (2026-12-30), and asked how it will look. **Decided (Chris, 2026-12-30): this layout,** "That looks good." The same block stands in two places:

| Place | Where the block stands |
| --- | --- |
| **The flight screen** | In the panel of the target scanner, under type, hyperdrive, mass and cargo |
| **The system map** | In the details view, after the same lines |

```text
PIRATE 1                        Pumpkinseed
Hyperdrive                      Class 1
Mass                            14 t
Cargo                           2 t
WEAPONS AND DEFENSE             As reported
Guns                            1MW pulse cannon
Shield generators               1
Missiles                        2
Shields  [########  ]           80%
Hull     [##########]           100%
```

- **Without the advanced scanner** the block has one line: "Needs an advanced target scanner".
- **A value that the scanner could not read says "unknown",** never 0. "None" means that it looked and found none.
- **A mask can make these values false.** So the block has the note of today's panel: "As reported", "Does not add up" or "Wears a mask" ([cs14](change-sets/cs14-mask.md) sec. 5).
- **Screen and AI read the same report,** `Scan.report`. So they cannot differ, and issue 149 is solved by this.
- **The report counts shields in tons of hull,** and the block turns that into a number of generators.

**Done when:** a click opens the view for a ship with its beacon on, for a silent one and for one that is out of reach, each with the right lines, and the AI reads the same three.

### 5.6 Rocks and other things on the system map (B-239)

Chris, 2026-12-30: "Can we have an option to show Space Objects (Rocks, other things) like ships with two option like "Object Display Mode" and options: "None", "All Objects", "Large Objects", "Large Objects with Orbits"? As I think only Large Objects would have an Orbit?" And later that day: "This would show the rocks and rubbish and other objects. It would be on and off like the ships?" The picture is in [issue 209](https://github.com/mrchriswanderson/pioneer/issues/209).

**What the map does today** (read in the code):

- **No loose piece ever reaches the map.** `SystemView::RefreshShips` in `src/SystemView.cpp` takes only ships from the list of bodies. Planets, stations and hyperspace clouds have ways of their own.
- **The ship display mode** is a list with "Ships Only" and "Ships with Orbits" in the settings of the map, and a button. The button only switches ships on and off: clicking it again does not change the mode. The one for hyperspace clouds works the same way. The choice is kept in the game's settings. A second list of this kind can use the same Lua code.
- **It shows every ship of the system,** however far away, whether a sensor could see it or not. From r4 on it has to follow sec. 5.1.

**Do small things have orbits too?** Yes: everything that flies without engines does, however small. Their lines would only fill the map. So Chris's four options are right as they are:

| Option | Shows |
| --- | --- |
| **None** | Nothing, as today |
| **All Objects** | Every loose thing that we know of |
| **Large Objects** | Only large ones |
| **Large Objects with Orbits** | The same, with a line for each |

**The rest is (Proposed):**

- **The button** stands between the ones for ships and for clouds, and switches the objects on and off, like those two (Chris). Off is None. The other three options are in the list of the settings.
- **Colors as on the radar:** each kind of rock has its own (cs52), and rubbish is dim gray (cs51).
- **Many rocks on one spot get a number of their own,** such as "Amalthea, 12 objects". Today's number, such as "(2)", counts all that lies there, also the moon itself. A click opens a list, nearest first.
- **Large means: 6 t and more, or 10 m and more.** 10 m alone would show nothing: the largest rock of r3.2 has 28 t, and that is only about 3 m of stone. 6 t is where the big rocks of r3.2 begin, those that a small hold cannot take in one piece. Later, wrecks and comets count too.
- **A line is not always a circle.** A rock that a shot throws up falls back, or leaves for good if it is faster than the asteroid can hold: 12 m/s for a stone of 10 km radius. The line shows which of the two it is, and that is useful for mining.
- **Only what we know is shown.** Things in reach of our own sensors, or of an array, are solid. Older sightings fade, as in sec. 5.2. Loose rocks are gone after 24 hours anyway, or after a jump.
- **A click opens the details** of sec. 5.5: kind, size, tons, distance, speed. The buttons: fly there, set as target, and for rocks catch, break or mine.
- **The AI gets the same list,** with the same filter, through `pioneer_radar`.

**What many objects cost.** Not measured. For each thing the map calculates an orbit and a place in every picture, and a line has 100 points. Things that lie close together become one icon, and for that each one is compared with all icons so far.
A few dozen rocks are no problem (a guess). For hundreds, the list needs a limit, such as the 200 nearest. It costs something only while the map is open.

**When:** with r4, after r3.2. It does not wait for the things of B-174 (r5), because the rocks and the rubbish of r3.2 are there to show. They lie close to the ship, so the number and the list above matter from the first day.

**How big it is:** medium. The engine has to pass on the objects, with a limit (`src/SystemView.cpp`), and the map needs a list, a button and an icon (`data/pigui/modules/system-view-ui.lua`). The number and the list for a spot are the larger part.

**Done when:** each option shows the right things, a line meets the place where the rock really is a minute later, a rock out of reach is not on the map, and 200 rocks do not make the map jerk.

### 5.7 The true size of a body on the system map (B-240)

Chris, 2026-12-30: "In star map view, does it make any sense to have the circle of the object be at least bigger for very large object like the planets, so wehn you zoom in it show this?" As Claude reads it, this is the system map with the orbits.

**What the map does today** (read in the code; the icon on top of the true disk was also seen in r3.2 test 1):

- **Each icon has the same size,** 18 x 18 pixels: a star, a gas giant and a station (`bodyIconSize` in `data/pigui/modules/system-view-ui.lua`).
- **The true size is drawn already,** as a flat disk in one color for all bodies (`RenderBody` in `src/SystemView.cpp`). It is hidden behind the icon until you are very near. The icon never goes away: it stays in the middle of the disk.
- **Only the middle can be clicked,** 13 pixels around the center, however large the disk is.
- **The other view, the atlas,** has sizes that fit: they grow slowly with the radius (`get_body_radius`).

**When the disk becomes larger than its icon,** calculated for a window with 1,080 lines:

| Body | When the window shows less than |
| --- | --- |
| **The Sun** | 84 million km from top to bottom, 0.56 AU |
| **Jupiter** | 8.4 million km |
| **Earth** | 760,000 km, about the whole orbit of the Moon |
| **The Moon** | 210,000 km |

**Decided (Chris, 2026-12-30), after a review with a picture of the map:** the idea is cut down, "as the clcik in looks great".

| | |
| --- | --- |
| **Dropped** | Larger icons for large bodies when zoomed out. The map is crowded already, and larger circles would hide ships and names |
| **Kept** | Once the true disk is larger than the icon, the icon goes away, and the whole disk can be clicked |

- **(Proposed)** Moons, stations and ports in front of the disk stay on top, and a click there takes them. The clickable area is never smaller than today.
- **What it needs:** a few lines in C++, because the map does not yet tell the scripts how large a disk is on the screen (`AddProjected` gets no size in this view), and the drawing in `system-view-ui.lua`.
- **It needs no sensors,** because planets are on the chart. r4 is the proposal, and it could wait until after r4. Chris has not decided that. The request is [issue 148](https://github.com/mrchriswanderson/pioneer/issues/148).

**Done when:** zoomed in on Mars, only the disk is left and no white dot, a click near its rim chooses Mars, and a click on Phobos in front of it chooses Phobos.

### 5.8 Your own ship on the system overview (B-241)

Chris, 2026-12-30: "On system Overview, it would be nice to see your ship." It is the view that lines up the planets and moons, with sizes that fit (the atlas in the code). There is a picture in [issue 150](https://github.com/mrchriswanderson/pioneer/issues/150).

**Today** (read in the code): this view draws only stars, planets, moons and stations. **Find my ship** ([cs38](change-sets/cs38-find-my-ship.md)) centers it on the body where the ship is and draws rings there for 4 seconds, but never the ship. The map with the orbits does show it.

**The change (Proposed, r4):**

| The ship is | The icon stands |
| --- | --- |
| **Landed, docked or in orbit** | Beside that body, on the side without moons and stations |
| **On its way** | On a line between the nearest body and its target, as far along as it has come. Without a target: beside the nearest body |
| **In a jump** | Nowhere, because it is in no system |

- **It is always there,** not only after the button. The name stands next to it, and pointing at it shows the target.
- **A click opens the ship info** of sec. 5.5, for our own ship.
- **Not other ships.** The view is a list and not a true map, and many ships would hide the moons. For those there is the map with the orbits.
- **The AI has the same already:** `pioneer_status` tells it the place and the target.

**Done when:** the icon is beside the right body when landed, docked and in orbit, it moves along the line during a flight from one planet to another, and it hides no moon.

### 5.9 Only the hostile ships (B-279)

Chris, 2026-12-30: "Maybe we have ship filter for Hostile ships": [issue 210](https://github.com/mrchriswanderson/pioneer/issues/210).

**Today** (read in the code): the map shows all ships or none, all in one color. Only the target and our own ship are marked. A ship close to a planet or station disappears into its icon.

**The change (Proposed, r4):**

- **A second list** below the ship display mode: All Ships, Hostile Only, Friends Only. The button for ships still switches them on and off.
- **Our own ship, the target and the selected ship** are always shown.
- **Hostile ships stand out in every mode,** by color and by shape. In a group they mark the whole group, also under the icon of a planet.

**Who is hostile?** Only what the player can know, never what the game knows:

| Hostile | Not hostile |
| --- | --- |
| It hit us, or fired a missile at us | A ship without a transponder: that is unknown |
| It demanded our cargo | A pirate who has done nothing yet |
| The player marked it | A ship that attacks somebody else |

**A trap in our own code:** `Standing.lua` calls a pirate hostile as soon as it starts to attack, before the first shot. The player cannot see that, so the map must not use that list as it is. The programs of the ship computer have the right rule already: hit us, or named by the player.
**One list for all:** the map, the programs and the AI ask the same place. A friend is a ship that the player marked, or one that tells us alone where it is.

**How big it is:** small, once the map follows the tracks of sec. 5.1 (B-168). It is one list, one color and one shape.

**Done when:** a pirate shows as hostile after its first hit and not before, also in a group under a moon, and "Hostile Only" hides a trader but not our target.

### 5.10 How large a station is, and the spheres (B-355)

Chris, 2026-12-31, with the ship inside Clarke's Station: "when I zoom in on the Solar System Map the ship seems to be outside of the station but maybe we want to show the Sphere of influence around the ship": [issue 346](https://github.com/mrchriswanderson/pioneer/issues/346).

**Today** (read in the code at `efa011fb3`, and seen in a picture from r3.2 test 8):

- **The places are right,** but each icon stands for a center point. The ship was 463 m from the station's center, so the two icons had empty space between them.
- **A station has no size on the map.** `RenderBody` in `src/SystemView.cpp` draws a disk for stars, planets and moons, and returns at once for a station.
- **The spheres are there, but not shown.** They are the frames that `MakeFramesFor` in `src/Space.cpp` makes.

**Decided (Chris, 2026-12-31):**

- **The icons and names stay as they are,** for ships and for the station. "I think it's good that we have it like this and keep it that way."
- **No circles around ships.** "You just put the circle around the Clark station."
- **A thin gray circle around the station,** so that one sees how large it is and which ships are near its center.
- **The station's influence can be seen too,** its 20 km sphere, in the same quiet gray: "that gray circle or a capability for us to know the influence of the space station".
- **Only the number under our own ship,** such as "463 m". "It will be understood to be the distance to the center." Few words on the map, and a wiki page explains it: [the draft](../wiki/spheres-and-distances.md).

**How it works (Proposed):**

| Part | How it works |
| --- | --- |
| **1. The circle for the size** | Around each station in orbit, always on, a solid line. It appears as soon as it is larger than the icon. The radius is `GetPhysRadius()`, the distance from the center to the farthest point of the collision mesh |
| **2. The number** | Under our own ship, while it is in the station's 20 km sphere |
| **3. The station's sphere** | A dashed line in the same gray, so that it is not taken for the size. A button switches it, and **it starts on** |
| **4. The spheres of planets and moons** | A choice behind the gear, **off at first**. The same button switches them |

- **Why the station's sphere starts on:** Chris wants to see it, and nobody looks for a button they do not know. It rarely gets in the way: zoomed in on the station it is larger than the window, and zoomed out it becomes smaller than the icon and goes away. The spheres of planets and moons are large and lie inside each other, so they would fill the map.
- **The sphere that our ship is in** is a little brighter. The game remembers the button and the choice, like the others.

| Sphere | Radius | Gravity in it (`DynamicBody::CalcExternalForce`) |
| --- | --- | --- |
| **Station in orbit** | 20 km | None. The sphere carries the ship along |
| **Planet or moon, outer** | The largest of its Hill radius, 4 times its own radius, and what its moons and stations need | Its own, and no other |
| **Planet or moon, inner,** which turns with the ground | The top of the air, or 1 km above the highest possible ground if that is more | The same, plus air drag and the forces of the turning |

- **Ships get no sphere.** They have none in the game. A ring for the reach of the proximity sensor (sec. 2.6) may follow.
- **A station is not a ball.** Outside the circle a ship is surely outside. Inside it, it can still be in open space. The map must not say "inside".
- **Only in the system where the ship is.** Elsewhere there are no frames and no station models to measure.
- **Stars get no circle.** With one star, its sphere has no limit.
- **Bases on the ground get none either.** They are in the inner sphere of their planet or moon.
- **It needs no sensors:** stations and planets are on the chart.

**Done when:** with the ship docked at Clarke's Station and the map zoomed in, the icon of the ship is inside the circle, and the number under it is the same as the distance that Lua measures. After 20 km the number goes away. Other ships keep their icons and names, without circles. In a new game the station's dashed circle is there and those of planets and moons are not, and the button hides it. Then a picture goes into the wiki page, and the page is published with r4, not before.

### 5.11 The path of a ship only when you click it (B-392)

Chris, 2026-12-31: "Can we have an object option for ships in the System Map to not display the flight path blue line but only when it is clicked to display the flight line? Add to r4": [issue 411](https://github.com/mrchriswanderson/pioneer/issues/411).

**Today** (read in the code at `6fe9d948f`): "Ship Display Mode" in the map's settings has "Ships Only" and "Ships with Orbits". With orbits every flying ship has a blue line, and the clicked one an orange line. Without them the clicked ship has none either.

**How it works (Proposed):**

- **A third choice, "Ships, Path of the Clicked One".** Icons and names of all ships stay.
- **A click on a ship** shows its path, in the orange of today. A click on another object moves on to that one, and a click on empty space hides it.
- **The same click opens the panel with the ship's data** (B-389). Closing the panel leaves the path.
- **It is the choice from the start**, also for a player who has "Ships with Orbits" now. After that the map remembers what is chosen, as today.
- **Our own path and the orbits of planets, moons and stations** stay as they are.
- **A docked or landed ship** has no path, as today.

**How to build it:** a new value of `ShipDrawing` in `src/SystemView.h`, and `SystemView::AddShipTracks` then draws the line only for the selected ship. The choice goes to the end of the list in `data/pigui/modules/system-view-ui.lua`. A new name for the setting makes it the choice from the start, also for a player who has saved another one. It does not need the sensors.

**Why a second click on the same ship does not hide it:** two clicks are a double click, which brings the map to the ship.

## 6. Being seen, and hiding

Chris, 2026-12-29: "If other ships have better sensors and arrays then they can see us. We also want cloaking and different levels and also we should have a scanner we can use to scan when we want that does not track but create a ping,
that is some kind of technology so we know something could be out there." The ping is in sec. 2.3. The rest is here. The details are **(Proposed)**.

### 6.1 Others see you by the same rules

- **Every ship knows only its own list of tracks:** pirates, police, traders and you. A pirate with an amplifier sees you from 140 km, and you see it with today's radar from 100 km. Then it knows of you first.
- **Better parts belong to better pilots.** A weak pirate has today's radar. Raiders and veterans have an amplifier or a fast radar, and some an infrared tracker. The police have a long radar where the ship can carry one.
- **Arrays of others see you too** (r5.1): a station's array sees who flies around it, and a band's array sees who enters its area. That is one more reason to be a friend.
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

**The type of a ship is free only when its beacon sends it** (Chris, 2026-12-30): "So ships and type would be a scanner and radar capability that would be paid for if the information isn't sent from a beacon inside the ship." The beacon is the
transponder of sec. 4.2. How the type is found without it is **(Proposed)**:

| With the beacon off | You learn |
| --- | --- |
| **Today's radar** | The rough size, and no type |
| **A combat or survey radar,** or a track filter | A closer size, and so a short list: "Natrix or Deneb" |
| **A target scanner** (in the shop today, 900 credits, tech level 9) | The type and its state |
| **Your eyes,** nearer than 10 km | The type. This costs no money, but you have to go there |

**A beacon can lie** (B-105). A size or a scan that does not fit gives it away: it says "Lodos", 59 m long, and the echo says 15 m.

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
| **r5.1** | Arrays of stations and bands that see you | They are the answer to a cloak, so they come first |
| **r5** | Ping scanner, levels 1 to 3 | They fit smugglers (B-102) and bounty hunters (B-100). They use "radar on, off and one pulse" from step 5 of r4 |
| **After research** (B-137), no release yet | Level 4 | It needs relic matter |

### 6.5 Scan detectors: who looks at us, and from where (B-238)

Chris, 2026-12-30: "we also can purchase scanner detectors, and other ships might have them, and know what direction a scanner came from and maybe event the soiurce of the scan with a good enough detector." The details are **(Proposed)**.

**Three levels,** each for a utility slot of size 1:

| Detector | Tells | Error of the direction | Price | Tech level | Release | Label |
| --- | --- | --- | --- | --- | --- | --- |
| **1. Radar warning receiver** (sec. 2.2) | The direction, the kind of scan, and whether it follows us | 5 degrees | 1,200 | 7 | r4, step 5 | REAL |
| **2. Scan locator** | Also how far away the source is, roughly | 1 degree | 3,500 | 8 | r4, step 5 | REAL |
| **3. Scan analyzer** | Also **which ship** it is, if we have met it before | 1 degree | 8,000 | 10 | r5.1, with the database (B-202) | REAL |

**How level 2 gets a distance.** One direction alone never gives one. There are three ways:

| Way | How | How good |
| --- | --- | --- |
| **How loud it is** | Each kind of radar has a known power, and a signal gets weaker with the square of the distance. Real receivers do [the same](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/9753123), and only roughly | At once, about 40% off. **A module fools it:** a radar with an amplifier sounds as if it were at half its distance, one with a quiet pulse as if at twice |
| **Fly sideways** | Two directions from two places cross where the source is. We have to change our own course for it, and the other one must fly straight on meanwhile | 12% off at 100 km, after 20 km sideways. That takes 45 s at 20 m/s2. At 1,000 km the same 20 km are useless |
| **Two ears** | A drone of our array hears it too (r5.1), and the two directions cross at once | The farther apart, the better |

**How level 3 knows a ship.** No two transmitters are quite alike, and small flaws in the signal [tell one from another](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC9003364/). The detector compares them with our records (sec. 12.7) and says "probably the Kestrel, 85%".

- **It must have heard that radar before,** from a ship that was identified. The first time, it can only write it down.
- **It knows the radar and not the ship.** A new name does not help the other one (B-105), but a new radar does. And a radar that was sold or stolen leads to the wrong ship.

**What each scan gives away:**

| Scan | Who notices it | From how far |
| --- | --- | --- |
| **A radar that searches** | Any detector | Ten times its own range |
| **A radar that follows one ship** (also the link of sec. 12.5) | Any detector on that ship, and it says "follows us" | The same |
| **A ping** (r5) | Everybody, also without a detector. A detector gives the better direction | Ten times its range |
| **A target scanner** | Any detector on the ship that is scanned, and nobody else | Wherever it works |
| **A mineral or laser scanner** | Level 2 and 3, on a ship that the laser hits. On a rock, nobody notices | Its range |
| **Infrared, a detector, eyes** | Nobody. They only listen or look | -- |

**Others have detectors too,** by the same rules (B-042). They react only to what their own detector has heard:

| Who | Detector | What they do when we scan them |
| --- | --- | --- |
| **Weak pirates** | None | Nothing, they do not know |
| **Raiders** | Level 1 | They know they are seen. They come at once, or turn away if they wanted to surprise us |
| **Veterans** | Level 2 | They switch their radar off and come from another side |
| **Leaders of a band** | Level 3 | They know us again, and what we did to the band |
| **Police** | Level 2, and 3 in rich systems | Nothing for a radar. When a target scanner is used on them, they ask what we want. A radar that follows a trader for long is a reason to come and look |
| **Traders** | Some have level 1 | They keep away from a ship that follows them, or call for help |

- **It changes how a fight begins.** Whoever looks first knows more, but the other one knows that somebody looked. With the radar off, infrared alone, nobody is warned.
- **It helps at high warp.** Today's radar sees 100 km, but a detector hears that same radar from 1,000 km. So a program gets the warning ten times as early ([design](2026-12-29-ship-computer-and-sensors.md) sec. 5.7), if the other one has its radar on.
- **On the screen:** a line from the middle to the rim for level 1 (sec. 5.2). With a distance, the line gets an end, as long as the error is large.
- **The AI and the programs read the same:** the kind of scan, direction, distance with its error, whether it follows us, and the most similar record. The AI is told once for each source, not at each pulse.
- **An open question:** a target scanner works silently today. If others notice it, a look at a pirate has a price.

**Done when:** a ship that looks at us gives a line in the right direction, level 2 gives a distance that gets better when we fly sideways, and a raider reacts to our radar only when it carries a detector.

## 7. The order of work

The steps are those of the design, sec. 9:

| Step of r4 | Sensors in it |
| --- | --- |
| **3. Parts to buy** | Proximity sensor (sec. 2.6), fast and combat radar, sockets, amplifier and track filter. The ranges count for programs |
| **4. Equal limits** | One list of tracks for all ships, the radar screen and the other three places, transponders, long and survey radar. Others see you by the same rules (sec. 6.1) |
| **5. A second kind of sensor** | Infrared tracker, warning receiver, radar on, off and one pulse, and the other three modules |

**Done when:** a pirate with its transponder off is not on the screen at 150 km, but it is with an amplifier at 130 km, and a ship with infrared sees a line toward it from much farther away when its engine burns.

**Not known yet:** what the tracks of all ships cost in speed. How crowded the screen is with transponders in a busy system. Whether sockets inside a sensor look right in the equipment screen, and whether the radar of an old saved game gets them.

### 7.1 Which sensor work needs the ship computer (2026-12-31)

Chris moved the ship computer to r5: "we can focus on the game interface and play". **Decided (Chris, 2026-12-31, form cloud-1231-ea49):** the sensors that work without it stay in r4, as its last part. That was **r4.3**, and is **r4.4** since 2027-01-01, when the story release went first (Chris). B-227 and B-238 go to r5. The split inside B-168 and B-041 is a proposal:

| Work | Without the computer? | Release |
| --- | --- | --- |
| **B-168**, parts, modules, and a radar screen that shows only what they pick up | **Yes.** Exception: a radar that looks more often helps mostly programs, and aiming only after step 4 | r4.4: the limits, the amplifier, transponders. r5: the fast and the combat radar (Proposed) |
| **B-041**, sensors as limits | **Half.** Range and accuracy count for the screen and the AI. The delay counts for programs | r4.4: range. r5: the delay (Proposed) |
| **B-042**, the same limits for pirates | **Yes** | r4.4, with B-168. Otherwise only the player is limited |
| **B-225**, mineral scanner | **Yes** | r4.4 |
| **B-226**, the size of a thing | **Yes** | r4.4 |
| **B-227**, readings, and a guess what it is | **Mostly.** The radar itself can compare the readings with the library. Programs for the radar need the computer | r5. It is large, and its programs and records come there. Only the size (B-226) is needed before |
| **B-228**, six kinds of rock | **Yes** for the kinds and the ice. Their readings belong to B-227 | r4.4: the kinds, seen by the mineral scanner. r5: the readings, with B-227 |
| **B-238**, scan detectors | **Levels 1 and 2, yes.** Level 3 needs the database (B-202) | r5, with the infrared tracker and the other silent sensors. Little in r4 depends on it |
| **B-350**, proximity sensor | **Yes,** for the player and the AI copilot. Only the words for programs wait | r4.4 |
| **B-279**, only the hostile ships on the map | **Yes,** but after B-168 | r4.4 |

**The code that exists** ([PR 106](https://github.com/mrchriswanderson/pioneer/pull/106) and [PR 115](https://github.com/mrchriswanderson/pioneer/pull/115)) was built on top of the computer's branch ([PR 53](https://github.com/mrchriswanderson/pioneer/pull/53)). Its own scripts,
`Tracks.lua` and `Chase.lua`, do not use the computer. So the part for r4.4 can move to a branch of its own, without the few lines that the computer and the practice fights need. This was read in the code, not tried.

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
- **It is silent.** Nobody hears it. Only a ship that its laser hits can notice that, with a good detector (sec. 6.5).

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

**(Proposed)** by Claude, not decided: the scanner could show good spots on the ground before you shoot. **The ground has no such spots today:** one number, the metallicity, counts for the whole asteroid. So the ground has to change first. A program that scouts for spots needs that too: [program modules](2026-12-30-program-modules.md) sec. 5.1, where the question for Chris stands.

### 11.8 When, and how to test it

**After r3.2 is published,** because the colors and the stones come from there.

**Done when:** without a scanner all rocks have one color, with the metal ones brighter, and neither the label nor the AI knows more. With one, a rock gets its color at 2 km. The autopilot fills a hold without a scanner and takes no rubbish
that it could have avoided. With one it needs less time for the same load.

**Not known yet:** whether the ship can turn away at 200 m, which depends on how fast rocks fly in r3.2. Whether "a bit brighter" can be seen on the small radar screen. What a player says whose colors are gone after the change from
r3.2 to r4: a message in the game should explain it once.

## 12. Readings, and what a thing might be

Everything here is **(Proposed)** and waits for Chris, except Chris's own words. It is B-227. Chris, 2026-12-30:

> "I am thinking that scanning and radar should be like a system today that we an take the data feed and understand what the object might be. Density and other details that would be part of a radar and scanner."
>
> "We can have modules upgrades to link the radar to an object. Or maybe even have coding for the radar like we do for ships, with databases and link to objects we scanned."
>
> "Also when we get logs and tech from ships we could get the scanning info for new items, but things like rock in known space that would be available."

**In short:** a sensor measures, and never says what a thing is. The ship computer compares the readings with a library and names a guess with a percentage. Your AI reads the readings themselves and notices what does not fit. You decide.

### 12.1 What each sensor measures

| Sensor | Reading | Error | How far | Label | Release |
| --- | --- | --- | --- | --- | --- |
| **Radar** | Distance | 20 m | Its range | REAL | r4 |
| | Speed toward us, and from it the acceleration | 1 m/s | Its range | REAL | r4 |
| | Size | Sec. 5.4 | Its range | REAL | r4 |
| | **Echo for its size:** 1 is bare metal, 0.5 plain stone, 0.25 a coated ship | 0.05 | 10 km, where the length is measured too | REAL | r4 |
| | Spin: one turn in how many seconds | 10% | 10 km | REAL | r4 |
| **Infrared** | Temperature of the surface | 5 degrees | As in sec. 2.2: a drifting ship up to 3,000 km | REAL | r4, step 5 |
| | Engine: off or burning, and its power | 30% | 300,000 km | REAL | r4, step 5 |
| **Laser scanner** (sec. 11) | Shape, and so the volume | 10% | 2, 5 or 10 km | REAL | r4 |
| | Material of the surface | Right, but only the surface | 2, 5 or 10 km | PLAUSIBLE | r4 |
| **Mass, in three ways** (sec. 12.2) | Mass | 20 to 30% | Depends on the way | REAL to FICTION | r5 |
| **Worked out** | **Density** = mass / volume | About 25%, with the laser's volume | As the mass | -- | r5 |

- **The laser scanner is the mineral scanner of sec. 11,** which then also gives the shape, and works on ships and wrecks too.
- **Without the laser there is no useful density.** An error of 10% in the length is an error of about 30% in the volume, and 50% in the length makes the volume worthless.
- **Each reading has its error and its age,** and a reading that nobody made is missing. It is never 0.

**What is real about it:**

- **Metal and radar.** The metal-rich asteroid Psyche reflects [0.34 to 0.37 of a radar pulse](https://authors.library.caltech.edu/94929), and asteroids of its class [0.28 on average, more than every other class](https://ui.adsabs.harvard.edu/abs/2010Icar..208..221S/abstract).
  So a strong echo does hint at metal. The classes overlap, so it is a hint and no proof. The numbers 1, 0.5 and 0.25 are ours.
- **The laser.** The rover Curiosity reads rocks from [1.3 to 7 m](https://pubs.usgs.gov/publication/70044375). Kilometers are our step into the future.
- **Temperature.** A dark rock in sunlight settles at about 278 kelvin (5 degrees C) as far from the Sun as Earth, 225 at Mars, and 122 at Jupiter: the warmth falls with the root of the distance. A ship with people in it stays near 290. **So near Earth a rock is almost as warm as a ship,
  and farther out it is not.** The computer knows the star and the distance, and so what to expect.

### 12.2 Mass and density (r5)

**No sensor can feel the mass of a ship or a small rock today.** In the quantity that such an instrument measures, a ship of 1,000 t at 1 km is about 75 times weaker than the noise of ESA's satellite GOCE, taken as
[10 mE](https://www.gis.uni-stuttgart.de/forschung/doc/Knabe_2019.pdf). The [concept](2026-12-26-sensors-and-ship-computer.md) says the same in sec. 4.1: a gravity sensor finds worlds, not ships. So there are three ways:

| Way | Works for | Error | Needs | Label |
| --- | --- | --- | --- | --- |
| **Watch it fly.** The power of its engine and its acceleration give its mass | Ships with burning engines | 30% | Radar and infrared | REAL |
| **Push it and watch.** A shot of the mining cannon, and the radar sees how much faster it moves | Rocks, wrecks, boxes. On a ship it is an attack | 20% | Radar and a cannon | REAL. NASA's [DART](https://www.nature.com/articles/s41586-023-05878-z) changed the path of an asteroid by 2.7 mm/s, and that was measured |
| **Mass scanner,** a new part | Everything within 1 km | 20% | Utility slot, size 2. 12,000 credits, tech level 10 | FICTION |

- **"Watch it fly" shows who is loaded.** A freighter of a known kind that speeds up slowly has a full hold. Pirates can see that too.
- **For an asteroid** the way of a ship around it gives the mass. That is how the density of [Bennu](https://pmc.ncbi.nlm.nih.gov/articles/PMC6557581) was found: 1.19, so light that about half of it must be holes.

| Thing | Density, water is 1 | Where from |
| --- | --- | --- |
| A ship | 0.02 to 0.1 | Mass and outer size of four ships of the game, without cargo |
| Ice | 0.9 | Common knowledge |
| Carbon ore | 1.6 to 2.1 | Meteorites richest in carbon and water, the [CI kind](https://www.wikipedia.org/wiki/CI_chondrite). Coal is lighter still, 1.2 to 1.8 |
| Plain stone | 2.6 to 3.0 | [Table](https://www.eoas.ubc.ca/courses/eosc350/content/foundations/properties/density) |
| Precious metals in quartz | About as plain stone | Nearly all of it is quartz |
| Metal ore | 4.5 to 5 | [Rocks rich in iron oxide](https://sites.wustl.edu/meteoritesite/items/density-specific-gravity) |
| Metal alloys, like iron meteorites | 7 to 8 | The same page |

- **Density tells carbon ore from rubbish,** which radar cannot. It does not find gold: for that you need the laser.
- **A thing that is too light for its material is hollow.** A stone with a density of 1 is a pile of rubble, or somebody lives in it.
- **The real weights of mined rocks** (B-217, r3.2) should use the same numbers.

### 12.3 How the guess is made

**The ship computer does it, not the AI,** because it has to be there in a fight. It is part of the game's own code and needs no program.

1. **The library** has an entry for each kind of thing: which reading to expect, how much it varies, and how common the kind is here. A temperature is worked out from the star and the distance.
2. **Each reading is compared with each entry.** The better it fits, the more points. The error of the sensor counts, so a bad sensor decides little.
3. **The points of all readings are multiplied,** together with how common the kind is, and shared out as percentages. A missing reading changes nothing.
4. **"No match"** is the answer when the best entry is far off in any reading. The nearest kind is then named as a comparison only.
5. **Never above 95%** before the thing is identified (sec. 6.4). Under 60% the screen shows the two best.

**An example, calculated:** something 8 km away near Mars, without a transponder. The four entries are made up for this example.

| Known so far | Stone | Coated ship | Ordinary ship | Bare metal |
| --- | --- | --- | --- | --- |
| **Nothing:** how common they are | 60% | 5% | 25% | 10% |
| **Radar:** echo for its size 0.27 | 51% | 49% | 0% | 0% |
| **And infrared:** 292 kelvin, where a rock would have 225 | 2% | 98%, shown as 95% | 0% | 0% |

With 230 kelvin and an echo of 0.3 it would be a stone, with 99.9%. **So one more kind of sensor is worth more than a better one of the same kind.**

- **No dice.** The errors are drawn once for each contact, as in sec. 5.4, so the guess does not jump.
- **The guess reads only the readings,** never the real thing behind them. Otherwise it could not be wrong.
- **Pirates guess with the same code** (B-042).

### 12.4 The library

**The rule is Chris's:** common things in known space, such as rocks, are there from the start. New things come from the logs and the technology of other ships.

| Entry | From | Release |
| --- | --- | --- |
| **Common rocks, ores, metals, boxes, and the usual human ships** | In the library from the start | r4 |
| **What a log or a PMU holds** (B-193, B-206) | A lost explorer, a wreck, a friend, a trader | r5 |
| **A part that you studied** (B-137) | A wreck or a deal | r5 |
| **A thing that you scanned yourself,** several times and from near | Your own work: three good scans make an entry, and you name it | r5 |

- **Everything else gives numbers and "no match".** That is not a failure but the best moment of a flight: here is something that nobody has in a book.
- **An entry says where it is from.** A stranger's entry can be wrong, or a lie: a pirate sells a record that calls its own ship a harmless stone. So the screen shows `(from a stranger)`, and your own scans can prove it false.
- **A record from others is data and never an order,** as everything on a PMU ([design](2026-12-29-ai-box-and-backups.md) sec. 9).

### 12.5 Linking the radar to one object

**It extends the track filter of sec. 3,** which so far halves the error and keeps a lost ship for 20 s. A second part is not needed, only a better one:

| Module | Links to | Error of a linked object | Finds it again | Price | Tech level |
| --- | --- | --- | --- | --- | --- |
| **Track filter** (sec. 3) | 1 object | Falls to half after 30 s, and to a quarter after 2 minutes | Within 1 minute | 2,000 | 6 |
| **Large track filter** | 4 objects | The same | Within 5 minutes | 6,000 | 9 |

- **More exact** counts for direction, size, echo and spin. A radar without a link does not get better by waiting (sec. 5.4), so the link is a choice: which one do I want to know?
- **Finds it again:** the thing was hidden behind a moon, or left the range. When something comes up where it should be, with the same readings, it gets its old name back. After a hard turn in hiding it does not.
- **It can be wrong.** Two alike rocks can be mixed up. The label says `probably the same`.
- **The other one notices.** A ship with a warning receiver reads that a radar follows it (sec. 2.2). Whoever looks closely shows interest.

### 12.6 Radar programs

**The same language and the same computer as for flying** ([design](2026-12-29-ship-computer-and-sensors.md) sec. 5). The AI writes them, and they go into the library of programs. A radar program watches, filters and warns, and it cannot steer:

| New word | What it means |
| --- | --- |
| **`t.size`, `t.echo`, `t.spin`, `t.temperature`** | The readings, `nil` when there is none. `mass` and `density` come in r5 |
| **`t.guess`, `t.sure`** | The best kind, and its percentage |
| **`order.link(t.id)`** | Links the radar to this object. When all links are taken, the oldest one ends |
| **`order.tell(text)`** | Exists. The AI and the player read it |

An example: it links to whatever may be a coated ship, and warns when it is fairly sure.

```lua
memory.told = memory.told or {}

function look()
  for _, t in ipairs(tracks) do
    if not memory.told[t.id] and t.guess == 'coated ship' and t.sure >= 50 then
      order.link(t.id)
      if t.sure >= 80 then
        memory.told[t.id] = true
        order.tell('It looks like a stone, but it is as warm as a ship')
      end
    end
  end
end
```

It was run on 2026-12-30 with the game's own Lua, outside the game, with a stand-in for the new words.

- **Room:** the first computer holds one short program, so it flies or it watches. From a Mark 2 on, both run beside each other and share the CPU: a clever watch makes the pilot slower.
- **More words through the port** for each object, so a slow port reads fewer of them. A program chooses which readings it wants.
- **No permission to fly is needed,** because it cannot fly, shoot or spend money.

### 12.7 Records of what was scanned

The database of the ship computer (B-202) comes in r5 and has types of records ([design](2026-12-29-ship-computer-and-sensors.md) sec. 5.6). In r5.1 the type `object` is added, and it then holds **every object and not only ships:**

| In a record | Example |
| --- | --- |
| **The readings**, with errors, and when they were made | Size 14 m, echo 0.27, 292 kelvin |
| **The guess** at that time, and what it turned out to be | Stone 51%. It was a coated ship |
| **Where and when** | Near Mars, 3 January 3201 |
| **Names**, all of them | "MV Dorothea", before that "Kestrel" |

- **A ship with a new name can be recognized** by its readings, but only as "could be the same". Two ships of one kind look alike. A coating or another load changes them.
- **So the rule of the database changes a little.** At first it finds a ship only when that is identified. A contact without a name would get `db.like(t)`: the most similar records, with a percentage.
- **Rocks and boxes are gone after a jump,** as the game deletes them. A record of one is a note about a place and not a thing to return to. Asteroids and stations stay.
- **Records can move on a PMU, and be sold:** stations want data on strange things (B-138).

### 12.8 What the AI reads

For one contact on request, not for all at once, so that the list stays short:

```text
contact T7, 8.0 km, no transponder
  size         14 m  +/- 1.4     radar        2 s old
  echo         0.27  +/- 0.05    radar        2 s old
  spin         none seen         radar
  temperature  292 K +/- 5       infrared     1 s old
  engine       off               infrared     1 s old
  shape, material                NOT MEASURED: no laser scanner on board
  guess        coated ship 95%, stone 2%
  odd          for a stone: 67 K too warm here
```

- **The readings, the guess, and what is odd,** and what is missing with the part that would measure it. So the AI can say "fly nearer" or "buy a laser scanner", and why.
- **The AI may think differently from the computer,** and says so as its own opinion. It knows stories, places and what happened before, and the computer does not.
- **It never gets the truth,** not even as a hint in an error message. The player's screen shows the same readings on a page of the target.
- **You decide.** Neither the guess nor the AI's opinion allows an attack: the rule about ships that did nothing stays.

### 12.9 Fooling it

One reading is easy to fake, all of them together hardly:

| Trick | Fakes | What still tells |
| --- | --- | --- |
| **Coating** (sec. 6.2) | A small, weak echo | Temperature. Within 10 km the length does not fit the echo |
| **Balloon with a metal skin** | A large, strong echo | Its density is almost nothing, and it has no engine |
| **Mask** ([cs14](change-sets/cs14-mask.md)) | What the target scanner says | Size, shape, and how fast it speeds up |
| **Cold ship:** engine off, heat stored | Temperature, for 2 minutes | Echo and shape |
| **False transponder** (B-105) | Name and kind | Everything else, if somebody looks |
| **A lie in the library** (sec. 12.4) | The guess itself | The raw numbers. That is why the AI reads them |

### 12.10 What there is to scan (B-228, B-229)

Chris, 2026-12-30: "I'm thinking we'll have different types of rocks and other items that are floating in space." Each kind has readings of its own. **Density** counts from r5 on.

| Thing | Density | Echo for its size | Laser and other signs | Release |
| --- | --- | --- | --- | --- |
| **Plain stone** | 2.6 to 3.0 | Weak | Gray stone | r4, as the rubbish of today |
| **Carbon rock** | 1.6 to 2.1 | Weak | Very dark | r4, as carbon ore |
| **Metal ore rock** | 4.5 to 5 | Strong | Rust and iron | r4 |
| **Metal rock** | 7 to 8 | Strongest | Bare metal | r4, as metal alloys |
| **Precious metal rock** | 2.7 to 3 | Weak | **Only the laser tells:** gold in quartz | r4 |
| **Ice rock** | 0.9 | Weakest | Bright, and it gives off gas near a star | r4 |
| **Cargo box, escape pod** | About 0.1 | Strong | A clean shape, and maybe a signal | Pods r3.1, lost boxes r5 (B-174) |
| **Wreck, debris** | Under 0.1 as a whole ship, 3 to 8 as a piece | Strong | Metal, cold, and it tumbles | r5 (B-174) |
| **Relic** | Does not fit its size | Any | **"No match"** | r5 (B-137) |
| **A living thing** | About 1, silicon life 2 to 3 | Weak | Warm, or it changes its course without an engine | r5, the first creature (B-159) |
| **Hollow asteroid** | Under 1.5, too light for its stone | Weak | Stone | r5 or later |
| **Dust cloud** | Almost 0 | A blur | It hides what is behind it, from the laser more than from radar | No release yet, with B-218 |
| **Comet** | [0.5](https://www.nature.com/articles/nature16535) | Weak | Ice and dust, and a tail near the star | No release yet: the tail needs new C++ (sec. 9.4) |

**Some look alike on purpose,** so that one reading is not enough:

| These two | Look alike to | What tells them apart |
| --- | --- | --- |
| Plain stone and precious metal | Radar and density | The laser |
| Plain stone and carbon rock | Radar | Density, or the laser |
| Plain stone and a coated ship | Radar | Temperature, far from the star |
| A comet far from its star and a hollow asteroid | Radar and density | The laser: ice or stone |
| Metal rock and a wreck | Radar | Shape, or density |
| A cold living thing and an ice rock | Radar and density | Patience: only one of them moves by itself |

- **Ice comes from icy asteroids.** Scripts can already read how much ice a body has (`volatileIces`), so it is a small change in `data/modules/Mining.lua`. The good is `water`, which exists: $13.50 a ton. **Making fuel from it is B-185, in r5,**
  with the refinery ([industry](2026-12-29-industry.md) sec. 3.1). So ice in r4 is only worth a little money.
- **Rocks that nobody shot loose,** drifting near asteroids and rings, belong to B-174.
- **The densities** are looked up where a source is named here or in sec. 12.2. Those of boxes, wrecks and relics are calculated or made up.

### 12.11 Elements (B-230)

Chris, 2026-12-30: "Have a bunch of different elements and other things and add into the backlog."

**Most elements are already in a good of the game.** The industry design has a rule for this: only goods that exist, because each new one changes the markets (sec. 2 there). So an element is first of all something that **the laser reads in a rock**, and only a few become goods.

| Element | In which good it is today | Use | A good of its own? |
| --- | --- | --- | --- |
| **Iron, nickel** | Metal ore, metal alloys | Hulls, stations | No |
| **Copper** | Metal ore | Wiring | No |
| **Gold, platinum** | Precious metals | Sensors, trade | No |
| **Carbon** | Carbon ore | Plastics, composites | No |
| **Water ice** | Water | Fuel, air | No |
| **Ammonia and methane ice** | Chemicals, fertilizer | Fuel, air for farms | No |
| **Rare earths** | None | Magnets, scanners: the workshop needs them for sensors | **Yes, r5** |
| **Titanium** | None | Light, strong parts from the workshop | **Yes, r5** |
| **Uranium, thorium** | None. `Radioactives` is waste, which you pay to get rid of | Power for plants. Police and stations notice it when they scan you | **Yes, r5** |
| **Helium-3** | None. The game's fuel is hydrogen | Fuel for another kind of engine (B-112) | **Yes,** when there is such an engine |
| **Silicon** | Computers, robots | Computers, and food for silicon life (B-159) | Later, with the silicon people (r7) |
| **Lithium** | None | Batteries | Later, with a power limit for ships (B-173) |
| **Invented ones** | None | Relic matter, research (B-137) | One, r5 or later. The scanner says "no match" |

**What comes when:**

| Release | What |
| --- | --- |
| **r4** | No new goods. The laser shows what a rock holds, such as `iron 61%, nickel 8%`. It makes the kinds of rock more real, and shows how good the ground is |
| **r5** | Three new goods: rare earths, titanium, and uranium with thorium. They come with the workshop (B-186), which is their use |
| **Later** | Helium-3, silicon, lithium and the invented one, each when something needs it |

- **A good without a use is only another number.** That is why the list is short.
- **Where they are found:** each in its own place, so that there is a reason to fly there. Helium-3 lies in the dust of old moons without air, put there by the wind of the star: on our Moon about
  [4 to 10 parts in a billion](https://arxiv.org/pdf/1410.6865), and up to 18 in one set of samples. So a kilogram takes 100,000 t of dust, or a gas giant. The game has to be far kinder.
- **Not looked up:** in which kind of asteroid titanium, rare earths and uranium are found, and how much.
- **The danger is in the markets.** Every good in `data/economy/commodities/` gets a price and a stock at every station, also in saved games. The safe way (inferred, not tried) is to sell the new ones only to those who ask: orders on the Bulletin Board (B-152) and plants. That needs a test first.

### 12.12 When, and what it costs

| Release | Part |
| --- | --- |
| **r4** | Readings of radar and laser, and of infrared with step 5. Six kinds of rock, ice among them. What a rock holds. The guess, the common library, the link, and what the AI reads. Radar programs come with the ship computer, in r5 |
| **r5.1** | Records of every object, in the database of r5 (B-202) |
| **r5** | Mass and density. Learning from logs, PMUs, parts and own scans. Wrecks, debris, lost boxes, relics and the first creature. Three new goods |

**The work,** a guess: readings and the guess are one change set, in scripts. The page on the screen, the link and the programs are one more each. The library of ships can be worked out from the game's own data, and that of rocks is short. Together it makes r4 clearly larger.

**The smallest piece to try:** size, echo and temperature with the guess, for stones, ships and boxes, on the page of the target. Then a coated practice pirate between stones.

**Not known yet:** whether the numbers are fun or only work. How often the guess is wrong in real flights: it has to be measured with a few hundred contacts, as the fights were. Whether spin says anything useful about ships.

**Open, for Chris:** is this what you mean, and does the split into r4, r5.1 and r5 fit, also for the objects and elements?

## History

| When | What |
| --- | --- |
| 2027-01-01 | Sec. 5.5 is built as [cs96](change-sets/cs96-data-panel.md), without what needs the sensors. They change only the table `read` in `data/pigui/modules/object-data.lua`. |
| 2027-01-01 | The release of the sensors without the ship computer is r4.4 now, and was r4.3 (Chris). Older rows keep the release of their day. |
| 2026-12-31 | Decided (Chris): the sensors that work without the ship computer come in r4.3, B-227 and B-238 in r5. |
| 2026-12-31 | New, sec. 7.1: which sensor work needs the ship computer, which is in r5 now (Chris). The recommendation is a proposal. |
| 2026-12-31 | New, sec. 5.11: the path of a ship only when you click it (Chris). How it works is a proposal. |
| 2026-12-31 | Sec. 5.10: the gray circle around a station is decided, icons stay as they are, and ships get no circles (Chris). The station's sphere starts on: a proposal. |
| 2026-12-31 | New, sec. 5.10: how large a station is on the system map, the distance under the ship, and the spheres (Chris). The number without words is decided, the rest is a proposal. |
| 2026-12-31 | Decided (Chris): the proximity sensor is a real part to buy and install, in r4. The numbers stay a proposal. |
| 2026-12-31 | New, sec. 2.6: a sensor for the distance between the hull and a wall (Chris asked for it). A part to buy in r4 is a proposal. |
| 2026-12-30 | Sec. 5.7 is cut down (Chris): no larger icons, but the icon goes away when the true size is larger. |
| 2026-12-30 | New, sec. 5.8: your own ship on the system overview (Chris asked for it). How it looks is a proposal. |
| 2026-12-30 | Sec. 5.5: guns, shield generators and missiles belong to the ship info, and the layout is decided (Chris). |
| 2026-12-30 | New, sec. 5.7: large bodies look large on the system map (Chris's idea). The sizes are a proposal. |
| 2026-12-30 | New, sec. 5.6: rocks and other things on the system map, with the four options that Chris named. For Chris, the map could be "a go to place to do things". The rest is a proposal. |
| 2026-12-30 | New, sec. 6.5: scan detectors in three levels, and others have them too (Chris's idea). The levels, prices and reactions are a proposal. |
| 2026-12-30 | New, sec. 5.5: details of a ship on the system map (Chris asked for it). What it shows and the release are a proposal. |
| 2026-12-30 | New, sec. 12: sensors give readings, and the ship guesses what a thing is. Also linking the radar to an object, radar programs, records, a library that grows, a list of objects, and elements (Chris's ideas; the details are a proposal). |
| 2026-12-30 | Decided (Chris): the type of a ship is free only when its beacon sends it, otherwise a part that you pay for has to find it out (sec. 6.4). |
| 2026-12-30 | New for r4: the radar shows the size of a thing, sec. 5.4 (Chris's wish; how it works is a proposal). |
| 2026-12-30 | New for r4: the mineral scanner, sec. 11 (Chris agreed). The three parts, the numbers and the mining without a scanner are a proposal. |
| 2026-12-29 | Chris moved debris and lost cargo to r5 too, together with the ping scanner. |
| 2026-12-29 | Chris moved the ping scanner, cloaking and the fines for dumping to r5. Debris and lost cargo stay in r4. |
| 2026-12-29 | Chris decided the rules for dumping, for r4: every ship can be fined, ten minutes to clean up, good cargo counts too, and stations pay for cleaning (sec. 10.3). |
| 2026-12-29 | Chris decided about things that float in space: debris and lost cargo first, in r4, how often depends on the distance, and they can damage the ship, with a warning. New: a rule for the distance, sec. 9.7, and an idea for fines, sec. 10. |
| 2026-12-29 | Chris decided the four questions of sec. 8: honest ships say where they are, no power limit in r4, the active cloak in r5, and every mark of a ping is real. New: an idea for things that float in space, sec. 9. |
| 2026-12-29 | New: the ping scanner, being seen by others, and four levels of cloaking (Chris). The levels, numbers and releases are a proposal. |
| 2026-12-29 | First version, after Chris decided that the radar screen shows only what sensors, drones and arrays pick up, and asked for the parts and the upgrade modules. |
