---
name: 2026-12-26-sensors-and-ship-computer
description: Concept for sensors that players and AIs buy and install, and for the ship computer whose programs live on what those sensors report -- real physics, plausible future and invented sub-quantum technology, each labeled. Read it before any work on sensors, combat programs or the ship computer.
metadata:
  status: draft -- for Chris to mark up; nothing is built
  owner: Chris
  written: 2026-12-26
---

# Sensors and the ship computer

> **Since 2026-12-31 (Chris):** the ship computer is in r5. The sensors that work without it are in r4.4, which was r4.3 until 2027-01-01.

> **Since 2026-12-29 the [joined design](2026-12-29-ship-computer-and-sensors.md) decides for r4.** It replaces sec. 6 (the computer), sec. 9 (the first set) and sec. 10 (the questions) here.
> Physics, tracks, sensors, relic matter and tricks (sec. 2 to 5 and 7) stay valid. Of the questions in sec. 10, Chris decided 1 to 3 as recommended. Of question 4, relic matter, the relic link is decided (Chris, 2026-12-29). The lens and the core are open.

**What this is.** A concept for r4 of the [backlog](backlog.md): the sensors a ship can carry (B-041, B-042), the computer that uses their
data (B-043), and what a combat program sees (B-040). **What this is not:** a specification or code. Every game number here is
**(Proposed)** by Claude, to be tuned in the test flights (B-061).

> **The core rule: a program knows only what its sensors report.** It never reads another ship. It reads a **track**: what the ship's
> own sensors believe about something out there, how old that is, and how wrong it may be.

| Question | Answer |
| --- | --- |
| **What makes sensors different from each other?** | What they see, how old and how exact it is, and whether using them gives the ship away (sec. 3 and 4) |
| **Does the speed of light matter?** | Yes, across a star system. **No, in a dogfight**: there the delay comes from the sensor and the computer (sec. 2) |
| **What is the sub-quantum part?** | A real but unproven theory, and on top of it technology that we invent, with fixed rules and costs (sec. 5) |
| **How does computing power scale?** | Steps in a second, memory, and room for a machine learning module (sec. 6) |
| **What first?** | Tracks from the radar that ships already have, then two new sensors (sec. 9) |
| **What does Chris decide?** | Four points (sec. 10) |

## 1. What the game has today

Read in the code at `bb862c9a8`; the copilot in `master` at `24e0fc116`. Nothing was run for this document.

| Today | Where | What it means for us |
| --- | --- | --- |
| Radar: 680 credits, size 1, and no quality levels | `data/modules/Equipment/Internal.lua:39` | The first sensor exists and can be bought |
| Without a radar: no alert when a ship is near, fires or launches a missile | `src/Ship.cpp:1172` | In one place, sensors already decide what a pilot is told |
| Alerts look 100 km far, once a second | `src/Ship.cpp:1197` | A sensor cycle already exists |
| The contact list is kept for the player's ship only, up to 100 km, with exact positions. It does not check for a radar | `src/Sensors.cpp:118`, `124` | AI ships need a list too |
| Target scanner: hull, shields, drive and cargo of the target. Its basic and advanced versions show the same | `data/pigui/modules/flight-ui/target-scanner.lua:55` | Room for a real difference |
| Hypercloud analyzer, and four planet scanners | `data/modules/Equipment/Utility.lua` | Exploration sensors have a start |
| **Every ship has a sensor slot. 22 of 27 have exactly one, of size 1** | `data/libs/HullConfig.lua:52`, `data/ships/` | Most ships must choose. See sec. 10, question 1 |
| **Every ship has a computer slot, and 11 of 27 have only one.** The autopilot needs it | `data/ships/`, `Internal.lua:19` | The ship computer must contain the autopilot, or those ships lose it (sec. 6) |
| **15 of 27 ships have computer slots of size 1 only**, among them the ships of all three new games | `data/ships/`, `data/pigui/modules/new-game-window/class.lua:32` | Size 1 needs an upgrade of its own (sec. 6) |
| ECM destroys missiles within 4 km, by chance. It does not disturb a radar | `src/Ship.cpp:853` | Jamming is new work |
| Equipment shows "Power draw", but the value is always 0 | `data/modules/Equipment/Stats.lua:30` | The game has no power or heat budget for equipment |

**Two leaks to close, or sensors would mean nothing:**

1. **The game's combat autopilot knows everything.** It reads the target's true position, speed and acceleration (`src/ShipAICmd.cpp:424`),
   and so does the gun aiming (`src/ship/GunManager.cpp:422`). A program that says "fight that ship" would borrow perfect eyes.
2. **The copilot lists every ship within 100 km** with name, type and distance, also without a radar (`data/modules/AIBridge/AIBridge.lua:150`).

## 2. The physics that become rules

Each thing in this document has one of these labels, and the game should show it too:

| Label | Means |
| --- | --- |
| **REAL** | Works today |
| **PLAUSIBLE** | Known physics allows it. Nobody can build it this small or this good |
| **THEORY** | Published by scientists, but there is no evidence for it |
| **FICTION** | We invent it. It breaks or goes beyond known physics |

### 2.1 Light takes time

A radar waits for its echo, so its news is as old as the way there and back. A camera waits for one way only.

| Distance | Example | Echo comes back after | Passive picture is old by |
| --- | --- | --- | --- |
| 4 km | The longest shot of the game's combat autopilot | 0.03 ms | 0.01 ms |
| 100 km | Today's alert range | 0.7 ms | 0.3 ms |
| 2,500 km | -- | 17 ms, one step of the game | 8 ms |
| 300,000 km | About 1 light-second | 2 s | 1 s |
| 1,000,000 km | The widest zoom of today's radar screen | 6.7 s | 3.3 s |
| 150,000,000 km | Earth to the Sun | 16.6 min | 8.3 min |

**So distance costs time only beyond about 2,500 km.** In a dogfight, light is as good as instant. If data in a fight should be old, and
Chris wants that to be a part of the game, the age has to come from two honest causes: **how often the sensor looks, and how long
the computer thinks**. That is also true of real fighters.

**How much delay is felt?** A target that accelerates by 50 m/s2 is off its predicted place by 6 m after 0.5 s, 25 m after 1 s and 100 m after
2 s. Ships are tens of meters long. So the useful range for a combat sensor is **one look every 0.1 to 2 seconds**. Anything
faster than that cannot be noticed.

### 2.2 Wavelength decides detail

A sensor blurs what it sees. The blur grows with the wavelength and shrinks with the size of the opening (the diffraction limit).
With an opening of 1 m, at 100 km:

| Sensor | Wavelength | Blur |
| --- | --- | --- |
| Radar | 3 cm | 3.7 km |
| Infrared | 0.01 mm | 1.2 m |
| Lidar (laser radar) | 0.001 mm | 12 cm |
| Visible light | 0.0005 mm | 6 cm |

A radar still finds the middle of its blur more exactly than this, and it measures distance very well. But it can never tell the **shape**
of a ship at that range. A larger slot is a larger opening, so **size buys detail**. That gives the slot sizes a physical reason.

### 2.3 Who shouts is heard

A radar pulse weakens on the way there and again on the way back, so its echo falls with the **fourth** power of the distance
([radar equation](https://www.mathworks.com/help/radar/ug/radar-equation.html)). To see twice as far takes 16 times the power. The target
gets the pulse after one way only. So **it can notice the radar from much farther away than the radar can see it.** Using an active
sensor is a decision with a price, and this is the best source of tactics in this whole concept.

### 2.4 Heat cannot be hidden, only delayed

A ship makes heat, and space is cold behind it. It can store the heat for a while or send it away from the watcher, but not make it vanish.

## 3. What a sensor delivers: the track

All sensors write into one list. The player's screen, the copilot and the programs read the same list.

| Field | Example | Comes from |
| --- | --- | --- |
| `id` | `T7` | Given by the list. It is lost when the track is lost |
| `bearing`, `bearing_error` | 12 degrees left, +/- 0.5 | Every sensor |
| `distance`, `distance_error` | 41 km, +/- 0.2; or **unknown** | Active sensors only |
| `velocity` | 300 m/s, closing | Several looks one after the other |
| `age` | 0.8 s | Sensor cycle, plus light, plus computing |
| `kind`, `kind_certainty` | "small fighter", 70% | Sensors with detail |
| `state` | hull, shields, drive | The target scanner |
| `seen_by` | radar, infrared | All sensors that agree |

**Rules (Proposed):**

1. Between two looks the track is **predicted** in a straight line, its error grows, and after 10 s without a look it is lost.
2. **Two sensors beat one.** Infrared knows the direction exactly but not the distance. A radar knows the distance exactly but the direction only roughly. Together they make a track good enough
   to shoot at. This makes combinations more interesting than "buy the best one".
3. A false track is possible (sec. 7). Nothing in the list says so.
4. **The same limits hold for the player's programs, the AI captains and the pirates.** Otherwise the fight is not fair either way.
5. A human still sees through the window. That is a sensor too, and we leave it alone.

## 4. The sensors

"Slot" follows the game's own slot types. **Active** means that using it gives the ship away.

### 4.1 Real and plausible

| Sensor | Label | Active? | Good at | Bad at | Slot |
| --- | --- | --- | --- | --- | --- |
| **Radar** (exists) | REAL | **Yes** | Distance and speed, all around | Shape. Everybody hears it | sensor |
| **Radar warning receiver** | REAL | No | "Someone looks at you, from there", long before they see you | Silent ships | utility |
| **Infrared tracker** | REAL | No | Direction. Burning engines, from very far | Distance. A cold ship. Looking toward a star | utility |
| **Lidar** | REAL | **Yes** | Very exact distance and shape: the best aiming | A narrow beam: it must be told where to look | sensor |
| **Telescope** | REAL | No | What kind of ship, planets from far away, reading a name | Narrow and slow, needs light on the target | sensor |
| **Entangled radar** | PLAUSIBLE | Yes, softly | Seeing a little farther in noise and jamming | Expensive for a small gain | sensor, size 2 or more |
| **Gravity sensor** | PLAUSIBLE | No | Planets, moons and masses hidden in or behind something | Ships. See below | sensor, size 3 |
| **Neutrino telescope** | PLAUSIBLE | No | Running reactors, through a whole planet | Slow, coarse and huge | sensor, size 4 |

**What is known about the last three:**

- **Entangled radar** ("quantum illumination"). In theory it gains 6 dB, a factor of 4, when a weak echo drowns in noise. Experiments
  have shown about 20%, and reviewers expect no commercial product soon ([review](https://arxiv.org/abs/2310.06049)). By the fourth power
  rule, even the full factor of 4 is only **1.4 times the range**. It is an upgrade, not a miracle.
- **Gravity sensor.** In 2022 a quantum sensor in Birmingham found a [tunnel of 2 by 2 m under a road](https://physicsworld.com/a/quantum-gravity-gradient-sensor-used-outdoors-to-find-tunnel/).
  But a ship of 1,000 t at 1 km pulls about 20 million times more weakly than the Earth does at its surface, in the quantity such a sensor
  measures. So ours finds **worlds, not ships**. That suits exploration.
- **Neutrino telescope.** Neutrinos pass through planets, and also through detectors. A planned detector with about 1,000 t of water was
  to notice a power station from [some 10 to 25 km away](https://arxiv.org/abs/1502.01132). Ours is far better than anything known, and it only
  works if the game says that ship reactors make neutrinos.

### 4.2 For fighting and for exploring

| | Fight | Explore |
| --- | --- | --- |
| **Radar, warning receiver, infrared, lidar** | Find, notice, follow, aim | Avoid collisions, find wrecks |
| **Telescope** | Identify before it is close | Map a system without flying through it |
| **Gravity, neutrino** | Little | Hidden moons, hollow asteroids, reactors behind a planet |
| **Hypercloud analyzer** (exists) | Follow a ship that fled | Read where others went |
| **Relic devices** (sec. 5) | One moment of advantage | Send a probe and see at once |

## 5. The sub-quantum technology

### 5.1 The theory we start from

**What is known (REAL):** entangled particles show connected results at any distance, but
[nobody can send a message with them](https://en.wikipedia.org/wiki/No-communication_theorem). "Entangled radio, faster than light" is
therefore wrong as real physics, however often it is told.

**What a physicist has proposed (THEORY):** in the "pilot wave" view of quantum physics there is a deeper level below it. Antony Valentini calls
it **subquantum**. In his [paper of 2002](https://arxiv.org/abs/quant-ph/0203049) the ban on messages is not a basic law. It holds because
all matter we know has settled into a balance. Matter that never settled, left over from the early universe, could send signals at once,
measure more exactly than quantum physics allows, and compute faster than a quantum computer. **Nobody has ever found such matter.**

This fits Chris's idea closely: one theory that would help **both** the sensors and the processing.

### 5.2 Our invention (FICTION): relic matter

In our game such matter has been found. We call it **relic matter (Proposed)**. It is rare, it lies in old and remote places, and each use
lets it settle a little, until it is ordinary matter. **So it is spent like fuel, and the only way to get more is to explore.** That ties the best
technology to the goal of the project.

| Device | What it does | What it costs |
| --- | --- | --- |
| **Relic link** | Two halves of one piece. What a sensor beside one half sees arrives at the other half without delay | One half must be **carried there first**, at normal speed, on a probe or another ship |
| **Relic lens** | Makes one look of another sensor much more exact than its wavelength allows | One look, then it cools for a minute |
| **Relic core** | A burst of computing: the ship computer tries many ways at once and keeps the best | Heat: every infrared tracker around sees the flash |

### 5.3 The laws of relic matter

Invented technology feels real when it cannot do everything. These laws hold in every mission, story and program:

1. **It connects, it does not look.** A link shows only what an ordinary sensor at the far end sees. There is no scan of a place where nothing of ours is.
2. **Two halves only.** A link cannot be moved to a third place, copied or tapped.
3. **Every use spends it**, and nothing charges it again.
4. **Use makes heat**, so it is never silent.
5. **There is one "now" for the whole universe.** In real relativity, messages faster than light could reach the past. We rule that out by decision. The game has one clock already.

The game's hyperdrive already travels faster than light. Relic matter is not needed to explain it, and we leave that story alone.

## 6. The ship computer

It has three figures, and each has an effect that can be felt:

| Figure | What it limits | Felt as |
| --- | --- | --- |
| **Steps in a second** | How often a program can look at everything and decide | Reaction time |
| **Memory** | How long a program is, and how much it remembers | Cleverness |
| **Learning room** | The size of a machine learning module (B-044) | Aim and evasion that rules cannot describe |

The [design of the ship computer](2026-12-26-ship-computer-design.md) works this out. Its table (Proposed), with the learning room added:

| Computer | Slot | Steps in a second | A program of 70 steps reacts after | Memory | Learning room | Ships that can carry it, of 27 |
| --- | --- | --- | --- | --- | --- | --- |
| **Flight computer** | 1 | 100 | 0.7 s | 128 words | none | 27 |
| **Flight computer II** | 1 | 300 | 0.2 s | 256 words | none | 27 |
| **Combat computer** | 2 | 1,000 | 0.07 s | 512 words | 100 weights | 12 |
| **Tactical computer** | 3 | 5,000 | 0.01 s | 2,048 words | 1,000 weights | 8 |

These four are REAL. The **relic core** (FICTION) is an addition to a computer: 10 times as many steps, for 5 s.

- **So few steps are on purpose.** The game moves 60 times a second. With 100 or more steps in each of these moments, every computer would finish a program
  of 70 to 200 steps within about 0.03 s, and nobody would feel which one is on board.
- **Thinking takes time by itself.** If one weight costs one step, a module of 100 weights needs 0.1 s on a combat computer, and one of 1,000 weights
  0.2 s on a tactical one. The age of the track grows by that. A small, quick module can win. Whether so few weights are of use is not known.
- **These figures are game balance, not physics.** Even a phone today does far more. Physics is no limit either: computers now use about
  [a billion times](https://en.wikipedia.org/wiki/Landauer%27s_principle) the least energy that one step needs. The box should say "certified for flight" and not pretend that this is all the
  future can build.
- **The autopilot goes inside.** Each ship computer includes it, because 11 ships have one computer slot only.
- **Too slow is visible.** The screen shows the reaction time, and says when something happened between two looks.
- **Time acceleration.** At 10000x one step of the game is 167 s. When a track shows a threat, time goes back to 1x before a program fights.

**Three speeds of thinking.** The language model needs seconds. It writes the program, chooses the module and changes the plan between fights. The program
decides in a second or less. The module only advises the program with a number, such as "turn left: 0.8".

### 6.1 How a combat program reads sensors

An illustration of the idea only. The [design](2026-12-26-ship-computer-design.md) sec. 3 proposes the language:

```text
each pass
    target = nearest track that is hostile

    if warned by radar and no target
        turn cold side to the warning          # stay hidden, keep listening

    if target.distance is unknown
        radar pulse once                       # one short shout, to get the distance

    if target.age > 1 s or target.distance_error > 200 m
        hold fire                              # the data is too old to aim with

    if shields < 30 %
        drop decoy, engines away from target, run
```

A program has three kinds of words: **read** (tracks and its own ship), **sense** (switch a sensor, point it, pulse once), and **act** (fly, fire, decoy). It
can reach nothing else: no files, no network, and no other part of the game.

## 7. Tricks and answers

Each sensor needs something that beats it, and each trick needs an answer.

| Trick | Beats | The answer | Label |
| --- | --- | --- | --- |
| **Radar off** | Warning receivers | Infrared | REAL |
| **Engines off, heat stored.** Works for 2 min, then the ship must cool or takes damage | Infrared | Radar, or patience | PLAUSIBLE |
| **Noise jammer.** Adds error to radar tracks | Radar | It shouts too: aim at the noise. Entangled radar | REAL |
| **Flare or decoy.** Makes a second track | Infrared, missiles | Two sensors together, or a telescope: a decoy has the wrong shape | REAL |
| **False echo.** Makes a radar track that does not exist | Radar | Infrared sees nothing there | REAL |
| **Star behind you, planet between you** | Infrared; everything | Move. A link to a probe on the other side | REAL |
| **Laser into the lens** | Telescope, lidar | Close the shutter: blind for 5 s | REAL |

## 8. What must be fair, and fun

- **No best sensor.** If all test flights are won by one combination, its price or numbers are wrong.
- **Nothing hidden without a reason.** The screen shows the error as a cloud around the track, and the age as fading. The player sees why the program held fire.
- **The simple game stays.** A new pilot with a radar and the autopilot plays as today. Programs are for those who want them.
- **AI against AI is decided by choices**: which sensors, how loud, which program. It should not be decided by which language model answers faster.

## 9. A first set for r4

The smallest set in which hiding, listening and shouting already work against each other:

| Step | Build | Done when |
| --- | --- | --- |
| **1. Tracks** | One list per ship, filled by the existing radar, with age and error. The copilot reads this list in place of the true positions | A ship without a radar reports no ships, and a track fades when the target flies behind a planet |
| **2. Computer** | The flight computers of size 1 first, then the combat computer, and programs that read tracks | The same program loses more often with a slower computer, over about 60 test flights with each |
| **3. Two new sensors** | The infrared tracker and the radar warning receiver. Radar gets on, off and one pulse | A ship with its radar off surprises one that has its radar on |
| **4. One trick** | The decoy | A program with one sensor shoots at it, and one with two does not |

**Why 60 flights:** with 60 on each side, a difference as large as 50% against 75% wins shows in about four of five comparisons. With 20 it is easily chance. A smaller
difference needs many more.

**Leak 1 of sec. 1 comes with step 2.** At first, "fight" is only accepted for a fresh track, and it ends when the track is lost. After that, the autopilot
must aim at the track in place of the true ship. This changes `src/ShipAICmd.cpp` and `src/ship/GunManager.cpp`, which are upstream's files, so it needs
a [change set](change-sets/README.md). The pirates get the same limits then, or they keep an unfair advantage.

**Later:** lidar, telescope and jammer; then learning modules, gravity and neutrinos for exploring; the relic devices last, together with places to find them.

**Not known yet:**

- What tracks for many ships cost in speed. Today only the player's ship keeps a list.
- Whether old saved games accept new sensors and a changed autopilot.
- How well the combat autopilot fights with old, inexact data. B-026 tests it with perfect data first.

## 10. To decide

| # | Question | Options | Recommended |
| --- | --- | --- | --- |
| 1 | **Where do sensors go on a ship?** 22 ships have one sensor slot, 3 have no utility slot | A. The main sensor in the sensor slot, small passive ones in utility slots. B. A sensor array with 2 or 3 places on every ship. C. One slot, one sensor | **A for r4.** It needs no change to a ship, and it follows the game's own scanners. B is closer to "sensor array", but it changes the balance of every ship |
| 2 | **Real light delay, or exaggerated in fights?** | A. Real. B. Light is slower in fights | **A.** The delay in fights comes from the sensor and the computer |
| 3 | **Do pirates and other ships get the same limits?** | A. Yes. B. Only ships with programs | **A.** |
| 4 | **Is relic matter the right idea for sub-quantum?** Rare, spent by use, found by exploring | A. Yes. B. It can be bought like other equipment. C. Another idea | **A.** |

## History

| When | What |
| --- | --- |
| 2026-12-29 | Sec. 6, 9 and 10 are replaced by [the joined design](2026-12-29-ship-computer-and-sensors.md). |
| 2026-12-28 | Moved with the ship computer from r3 to r4 (Chris). |
| 2026-12-26 | Corrected after the [design of the ship computer](2026-12-26-ship-computer-design.md): a second computer for size 1, far fewer steps, smaller learning modules (sec. 1 and 6), and 60 test flights in place of 20 (sec. 9). |
| 2026-12-26 | First version (Chris: "Part of this computer will be sensor type we can buy and install in the sensor array"). |
