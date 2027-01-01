---
name: 2026-12-29-ship-computer-and-sensors
description: The one draft design for r5 -- sensors, ports, CPU and memory as a chain, programs in Lua shut in a closed room, the program library, the manual for AI agents, the order of work, and a sensor array of drones for the time after r5. Read it before any work on B-040, B-041, B-042, B-043, B-145, B-150, B-162 or B-202. The catalog of sensors to buy is in 2026-12-29-sensor-parts.
metadata:
  status: draft -- the main choices are made (Chris, 2026-12-29); only a part of relic matter is open
  owner: Chris
  written: 2026-12-29
---

# The ship computer and its sensors

> **Moved on 2026-12-31 (Chris):** "Let us move all the ship computer into r5", because it "is big, and a major change". The computer, its programs and its database come in **r5**, and the array of drones in **r5.1**. The sensors that work without it come in **r4.4**, which was r4.3 until 2027-01-01
> ([which ones](2026-12-29-sensor-parts.md) sec. 7.1). In sec. 9, steps 1 and 2 are the computer, and steps 3 to 5 are mostly sensors.

**What this is.** The design for r5 of the [backlog](backlog.md): B-040, B-041, B-042, B-043, B-145 and B-150 in one document, and a first design for the sensor array after it (B-162, sec. 11). It replaces the
[design of 2026-12-26](2026-12-26-ship-computer-design.md). The parts to buy and the radar screen are in the
[catalog of sensor parts](2026-12-29-sensor-parts.md). The [sensor concept](2026-12-26-sensors-and-ship-computer.md), "the concept" here, stays the place
for physics, the list of sensors and relic matter. **What this is not:** code. Everything marked **(Proposed)** is Claude's and can change.

> **In one sentence:** the AI writes a short Lua program, and how fast the ship reacts depends on a chain: the sensor looks, a port reads, the CPU
> thinks, and a port sends the order. The slowest part is the one worth buying.

> **The core principle (Chris, 2026-12-29): the AI is not fast enough to think and fly.** So the AI writes the code, or provides a program almost in real time. The human
> can think and react in real time. The program flies in between. Sec. 1.1 says what follows from it.

| Question | Answer |
| --- | --- |
| **What did Chris decide?** | Lua, decisions before steering, a chain of parts, and a slow first computer with one program. Then where parts and sensors go, real light, equal limits for pirates, and program changes in a fight. Slow moves by program too (sec. 1) |
| **How do pirates think today?** | Short Lua scripts decide whom to attack. One C++ autopilot flies the fight, with perfect eyes (sec. 2) |
| **How fast is the first computer?** | It reacts at most 1.8 s after something happens. The best parts for every ship make that 0.5 s (sec. 3) |
| **Do the parts fit the ships?** | Yes, all 27, if they sit inside the computer (sec. 4) |
| **Is Lua safe enough?** | In our test a closed room stopped all 13 bad programs. The game's own Lua rules did not (sec. 6) |
| **What is the first thing to play?** | One practice fight, flown by the computer that comes with the ship (sec. 9) |
| **Can the AI change a program in a fight?** | Yes. The old one keeps running until the new one is ready (sec. 5.3) |
| **Is a program lost with the ship?** | No. A library on the player's Mac keeps every program, outside the saved game (sec. 5.4) |
| **Can a program mine?** | Yes. It chooses the piece and when to stop, and the autopilot aims and catches (sec. 5.5) |
| **Can the computer remember whom we met?** | Yes, with a database in the ship computer that programs read in real time (sec. 5.6). It comes in r5 (Chris) |
| **Can a program watch the warp?** | It should: it slows time down by rules of its own, on top of the autopilot's (sec. 5.7, proposed for r5) |
| **Does a program know what is on board?** | Yes: `devices` lists each part, its reach and what it measures, and `autopilot` says how the flight goes (sec. 5.9, proposed) |
| **Can a program free a stuck ship?** | Yes, with slow moves: push, turn and hold still (sec. 5.10, Chris) |
| **How do we test it?** | By playing: the AI writes programs, and the game keeps a record of each version (sec. 9.1, Chris) |
| **What does the radar screen show?** | From r4 on, only what the ship's sensors, drones and arrays pick up. The [catalog](2026-12-29-sensor-parts.md) has the parts |
| **Can drones look for the ship?** | Yes, in r5.1: a few drones form a sensor array and report by radio. It warns early, but its news is too old to aim with (sec. 11) |
| **What is still open?** | Two of the relic devices, and they can wait (sec. 10) |

## 1. What is decided

Chris, 2026-12-29:

| Question | Decision |
| --- | --- |
| **How are programs written?** | In a scripting language, Lua. AI agents write the programs, so they need the full rules |
| **What does a program control in r5?** | Decisions, such as attack, run, jam missiles or dock. **Since 2026-12-31 also simple, slow moves:** push, turn and hold still (sec. 5.10). Full steering and guns come later |
| **What makes a computer better?** | More speed, memory and sensor ports. Aiming stays with programs and sensors |
| **Is CPU speed enough?** | No: "So speed of CPU works but too simple." The speed of the sensors and the ports counts too |
| **What does a new player start with?** | A slow computer, with room for one short program that comes with the ship |
| **Where do CPU, memory and ports go?** | In sockets inside the ship computer (sec. 4.1) |
| **Where do further sensors go?** | The main sensor in the sensor slot, small listening sensors in utility slots |
| **Is light slower in fights?** | No, light is real. Sensors, ports and CPU make the delay |
| **Do pirates get the same sensor limits?** | Yes (sec. 8) |
| **May the AI change the program in a fight without asking?** | Yes, within limits that the player agrees to before the flight (sec. 5.3) |
| **Do programs outlive the ship and the game?** | Yes, in a program library: a folder on the player's Mac, outside the saved game (sec. 5.4) |
| **Do programs mine too?** | Yes, because the AI has to work with it (sec. 5.5) |
| **What does the radar screen show from r4 on?** | Only what the ship's sensors, drones and arrays pick up, the same for the player and the AI |
| **When do drones and connected sensor arrays come?** | In r5.1, a small release right after r5 (sec. 11) |
| **Can others find and shoot a drone?** | Yes |

### 1.1 The core principle: who thinks, and who reacts

| Who | How fast | Job |
| --- | --- | --- |
| **The AI** | Seconds or more for each answer | Writes programs, chooses one, improves it during the flight |
| **The program** | Within the delay of the chain: 1.8 s with the first computer and three ships around (sec. 3) | Reacts, by the rules that the AI gave it |
| **The human** | At once, with own eyes and hands | Flies whenever they want, and says what the AI may do |

What follows:

1. **Nothing in a fight waits for the AI.** An armed program flies on, also when the AI is slow, silent or gone.
2. **The AI steers by changing the program**, not by sending single orders. So loading must be possible in the middle of a fight, and quick (sec. 5.3).
3. **The human can take the controls at any moment.** That stops the program at once. The chain does not slow the human down.
4. **The game does not stop while the AI thinks.** An AI that prepared several programs before the fight is better off than one that begins to write in it.

## 2. How pirates and the AI work today

Chris asked: "How do you do the logic and coding today for the other Pirates and the AI? How complicated is that code, and how do we interact with it?" Read at `c480cd50b`:

| Layer | Written in | What it does | Size |
| --- | --- | --- | --- |
| **Who attacks, and why** | Lua, `data/modules/PirateTypes`, `TollTakers` | A scavenger waits for a weak moment, raiders come from several sides, a toll taker asks for cargo | 351 and 187 lines |
| **How good the pilot is** | Lua, `data/modules/CombatPilots` | Four levels from beginner to ace. Each is two numbers: an error in aiming and one in dodging | 83 lines |
| **The fight itself** | C++, `AICmdKill` in `src/ShipAICmd.cpp:438-599` | Aims, dodges, keeps its distance and fires within 4 km. It runs in each step of the physics, 60 times a second | About 160 lines, and the hardest of these |
| **The player's AI** | Lua, `data/modules/AIBridge` | Gives the player's ship the same fight order, and a standing order for the moment of an attack | 2,114 lines, for all that the copilot does |

- **We interact with a fight through one order:** `ship:AIKill(target)`. After that the C++ autopilot does everything until the order is changed. Nobody can tell it how to fight.
- **It cheats.** It reads the true position, speed and acceleration of its target. No sensor and no delay is in between.
- **So a program of r5 sits in the upper layer**, where the pirates' scripts are. It decides when to fight, whom, and when to run. The autopilot still flies.

## 3. The chain

### 3.1 Four steps, each with its own delay

```text
sensor looks  ->  port reads  ->  CPU thinks  ->  port sends  ->  autopilot, ECM, drive
   1.0 s            0.3 s           0.3 s           0.2 s            at most 1.8 s
```

| Step | Delay | What makes it longer |
| --- | --- | --- |
| **1. Sensor** | Up to one scan. Something that happens just after a look waits for the next one | A slow sensor |
| **2. Port in** | Words to read, divided by words in a second. The own ship is 8 words (11 with sec. 5.9), and each track 8 more | Following many ships |
| **3. CPU** | Steps used, divided by steps in a second | A long program, and many ships to compare |
| **4. Port out** | 4 words for each order | Many orders. This becomes important when programs steer |

- **All steps work at the same time**, like a conveyor belt. The sum of the delays says how old an answer is. The slowest step says how often there is one.
- **A program chooses what it reads.** `port.tracks = 3` reads only the three most important ships: enemies first, then the nearest. That is quicker, but the fourth ship is not seen.
- **Every reading has its age**, so a program can allow for old news, or wait.
- **Light is not a step of its own.** It matters only beyond about 2,500 km (the concept, sec. 2.1), and is then added to the age.

### 3.2 Why the CPU alone is not the answer

The program is the example in sec. 5.1, with three ships around. It uses at most 57 steps, measured (sec. 6.3). All speeds are **(Proposed)**.

| Ship | Sensor | Port in | CPU | Port out | **Reacts within** |
| --- | --- | --- | --- | --- | --- |
| **The first computer** | 1.00 | 0.32 | 0.29 | 0.20 | **1.8 s** |
| With a CPU 10 times as fast | 1.00 | 0.32 | 0.03 | 0.20 | 1.6 s |
| With a radar 4 times as fast | 0.25 | 0.32 | 0.29 | 0.20 | 1.1 s |
| The best parts for a size 1 computer | 0.25 | 0.08 | 0.10 | 0.05 | 0.5 s |
| The best parts for a size 2 computer | 0.25 | 0.02 | 0.03 | 0.01 | 0.3 s |

Chris was right: **a CPU 10 times as fast makes the first ship only 14% quicker.** It is worth more with a cleverer program and ten ships around, which takes 648 steps:

| Ten ships, the cleverer program | Reacts within |
| --- | --- |
| The first computer | 5.3 s |
| With a CPU 10 times as fast | 2.4 s |
| With a radar 4 times as fast | 4.6 s |
| The best parts for size 1, size 2 and size 3 | 1.6 s, 0.6 s, 0.3 s |

**Is 1.8 s too slow to fight?** Pilots dodge in bursts of 1.5 to 3.5 s, and half of the fights last about 40 s or less ([cs25](change-sets/cs25-fight-dodging.md)). For "run now" it should be enough,
for aiming it is far too slow. That fits decisions first. The test flights must confirm it.

### 3.3 What the player and the AI see

```text
SHIP COMPUTER    Careful fighter    ARMED
sensor 1.0 | port 0.3 | CPU 0.3 | port 0.2      reacts within 1.8 s
                                                slowest: the radar
shields 28, below 30: escape                    0.4 s ago
Memory 2.1 of 4 KB
```

The AI reads the same with `pioneer_computer`: the delay of each step, the slowest one, and how much the program used.

## 4. The parts

### 4.1 Where they fit

The ships do not have room for four separate parts in their own slots:

| Counted in `data/ships/`, 27 ships | Ships |
| --- | --- |
| Have a single computer slot, which the autopilot needs | 11 |
| Can carry a computer of size 1, 2, 3 | 27, 12, 8 |
| Can carry a sensor of size 1, of size 2 or more | 27, 5 |
| Have no utility slot | 3 |

**The computer goes into the ship's computer slot, and has four sockets of its own** (Chris, 2026-12-29): CPU, memory, port in, port out. The game can already do this: a missile rack
brings slots for its missiles (`provides_slots` in `data/libs/EquipSet.lua:596`). A socket has the size of the computer, so size decides which parts fit. The sensor stays in the ship's sensor slot.

### 4.2 First numbers (Proposed)

| Part | Mark 1, comes with the ship | Mark 2 | Mark 3 | Mark 4 |
| --- | --- | --- | --- | --- |
| **Needs a computer of size** | 1 | 1 | 2 | 3 |
| **CPU**, steps in a second | 200 | 600 | 2,000 | 10,000 |
| **Memory** | 4 KB | 12 KB | 32 KB | 64 KB |
| **Port in**, words in a second | 100 | 400 | 1,600 | 6,400 |
| **Port out**, words in a second | 20 | 80 | 320 | 1,280 |

| Sensor | Scan every | Slot |
| --- | --- | --- |
| **Radar**, today's | 1.0 s | sensor, size 1 |
| **Fast radar** | 0.5 s | sensor, size 1 |
| **Combat radar** | 0.25 s | sensor, size 1 |

- **These three radars are size 1**, because 22 of 27 ships have no larger sensor slot. A larger sensor sees farther or sharper, and is not quicker. All sensors, their ranges, prices and upgrade modules are in the
  [catalog](2026-12-29-sensor-parts.md).
- **Each further sensor sends its own readings through the same port.** So more sensors need a better port.
- **Mark 4 shows only in a crowd.** With three ships and a short program, it gains 0.05 s over Mark 3. It is for clever programs, and later for learning modules.
- **These numbers are game balance, not physics.** Any phone is faster. The first test flights will change them.

### 4.3 The first computer

- **The autopilot becomes the first computer (Proposed).** Today's item `misc.autopilot` costs 1,400 credits, uses a computer slot of size 1, and is on board in all three new games. It gets the
  sockets, the Mark 1 parts and the program **Careful fighter**, at the same price. So no slot is lost, and there is no new way to earn money by selling it.
- **A ship bought at a station has none today**, only a drive, a thruster and such. It gets one as standard equipment, with its price included (Proposed).
- **Without a radar, or without a CPU, the autopilot still flies as today.** Only programs stop.

## 5. A program

### 5.1 An example

This is the text that was measured:

```lua
local RUN_BELOW = 30
memory.mode = memory.mode or 'watch'

local function nearest()
  local best
  for _, t in ipairs(tracks) do
    if t.hostile and t.distance and (not best or t.distance < best.distance) then best = t end
  end
  return best
end

function look()
  if ship.missile_near then order.ecm() end
  local enemy = nearest()
  if memory.mode == 'run' then
    if not enemy then memory.mode = 'watch' end
  elseif enemy and (ship.shields < RUN_BELOW or ship.hull < 50) then
    memory.mode = 'run'
    order.escape()
  elseif enemy and ship.attacked then
    if memory.mode ~= 'fight' or memory.target ~= enemy.id then
      memory.mode, memory.target = 'fight', enemy.id
      order.attack(enemy.id)
    end
  end
end
```

### 5.2 The rules (Proposed)

- **The game calls `look()` when new readings are in and the CPU is free.** It runs to its end, and then waits for the next call. A program never waits or sleeps by itself.
- **Everything to be remembered goes into `memory`.** It may hold numbers, texts, true or false, and tables of these.
- **Orders leave after the CPU and the port are done.** The program does not see their effect before a later look.
- **An unknown value is `nil`.** Without a sensor that measures distance, `t.distance` is `nil`, and a program has to check for it.
- **Memory counts the loaded program and `memory`**, after clearing up. The example needs 2.1 KB, so it fits the first computer, and no second one does.

| A program can use | First list |
| --- | --- |
| **`ship`** | `hull`, `shields`, `fuel`, `gun_heat`, `attacked`, `missile_near`, `time`, `hold_free`, `near`, `docked`, and the flight (sec. 5.9) |
| **`devices`, `autopilot`** | What is on board and what it can do, and how the flight goes (sec. 5.9) |
| **`tracks`**, a list | `id`, `hostile`, `kind`, `bearing`, `distance`, `closing`, `hull`, `shields`, `error`, `age` |
| **`pieces`**, a list, for mining (sec. 5.5) | `id`, `good`, `distance`, `closing` |
| **`order`** | `attack(id)`, `escape()`, `hold()`, `ecm()`, `dock()`, `jump_away()`, `tell(text)`, `mine()`, `collect(id)`, and the slow moves `push`, `move`, `turn` and `still` (sec. 5.10) |
| **`port`** | `tracks`: how many ships to read. `pieces`: how many loose pieces, 0 if the program says nothing |
| **`memory`** | Whatever it wants to keep |
| **From Lua** | `if`, loops, functions, tables, `ipairs`, `pairs`, `type`, `tostring`, `tonumber`, simple `math`, `table.insert`, `table.remove` |

**What stays as today:**

- `hostile` is a ship that has hit us, or one that the player named. An order against any other ship is refused, so no program attacks a peaceful one.
- When the AI arms a program that may attack, the game asks the player, as with today's standing order.
- **Take controls** stops it at once. The program stays loaded, and flies again only when it is armed again.
- **Money:** a program sells what it mined, and buys fuel up to a sum that the player agrees to before the flight (Chris, 2026-12-30). It cannot spend money on anything else.
- A program cannot take missions, change settings, or use files or the network. It cannot see the library either: the game reads and writes it.
- At fast time a program only watches. When a threat appears, the game goes back to 1x before the program acts. How it watches is in sec. 5.7.

### 5.3 Changing a program in flight, or in a fight (Proposed)

| Way | What the AI does | Ready after |
| --- | --- | --- |
| **Change a setting** | The program names a few numbers that may change, such as "run below 30". The AI sends a new one | The next look |
| **Switch** | Chooses another program that is already in the computer's memory | The next look |
| **Load** | Sends a new or changed program | 1 s for each KB with a Mark 1 port in, so about 1 s for the text of the example. A Mark 2 port needs a quarter of that |

- **The old program keeps running** while the new one arrives and is checked. The new one waits beside it, and does not use the computer's memory yet. The change comes between two looks.
- **If the check finds a mistake, nothing changes.** The old one flies on, and the AI gets the lines to mend.
- **The current order goes on** until the new program gives another one, so a fight does not stop for the change.
- **`memory` stays** when it is a new version of the same program. Another program begins with an empty one.
- **The first computer has room for one program**, so its AI can change settings or load, but not switch. That is a reason to buy memory.
- **No question in the middle of a fight** (Chris, 2026-12-29). Before the flight, the player agrees to limits: may it attack, and below what hull must it run. The game holds the ship to them, whatever the program says. A new
  program inside these limits needs no new yes. One that wants more has to ask, and the old one flies until the answer. Today's standing order already works like this (`riskier` in `AIBridge.lua`).

**The time the AI needs to write is the longest part.** It is not measured yet. Step 2 (sec. 9) measures it for a short change and for a new program.

### 5.4 The program library

Chris said yes to this on 2026-12-29: a folder outside the saved game, where the AI keeps every ship program it writes, with versions and notes on how each one did in fights. So a lost ship does not mean lost
work, a new game can start with the best programs, and one program can be shared as one small file. In the story, the library is the AI's own memory. The details below are **(Proposed)**.

**Where it is.** `programs/` in the game's user folder, beside `savefiles/`. On a Mac that is `~/Library/Application Support/Pioneer/programs/`. All games of this player use the same one.

```text
programs/
  careful-raider/
    1.lua         the first version
    2.lua         the next one
    record.json   how each version did, and the AI's notes
  from-others/    the player puts shared files here
```

- **A program file is plain Lua text.** Its first lines are comments: the name, the version, who wrote it, and one sentence on what it is for.
- **The game writes the files, not the AI app.** So it works the same with every AI, and there is one place that checks names and sizes. A name has only small letters, digits and hyphens.
- **A version is never changed or overwritten.** A change becomes the next number. The same text again makes no new version.
- **The AI cannot delete anything.** The player can, in the Finder. The game's scripts have no order for deleting files today, and need none.

**How a program gets in, and into a ship:**

| Step | What happens |
| --- | --- |
| **The AI sends a new program** | When it passes the check, the game puts a copy into the library by itself. Nobody has to remember to save |
| **The AI looks for one** | `library` lists the programs: what each is for, its record, and whether it fits this computer |
| **The AI loads one by its name** | The game reads the file and does the same as with a program just written: the check, the time through the port (sec. 5.3), the agreed limits, and arming. The library is no short cut |

- **The ship flies its own copy.** The text is in the saved game too (sec. 6.4). So a saved game works when the library is empty, and a changed file changes no ship until it is loaded again.
- **A better library does not make a better computer.** In a new game, a program that is too large for the first computer does not load.

**The record.** After each fight the game writes for that version: won, escaped, lost, or no winner, against how many ships, with which parts and settings, and whether it was practice. The AI adds a note, such as
"runs too late against two raiders". It always shows the number of fights, because three wins prove little. When an older saved game is loaded, the record stays: the AI remembers a fight that this game no longer knows.

**What a lost ship takes along (Claude's idea, not decided by Chris):** its computer, its parts, the programs loaded in it, and what they kept in `memory`. That fits the escape pod (B-121), where the equipment is
lost too. The library stays, so the AI loads the program again as soon as it has a ship with a computer.

**Sharing one program:**

- **To give one away,** the player sends a version file, such as `2.lua`. The record and the notes stay at home. The name of the player is not put into the file by itself.
- **To use one,** the player puts it into `from-others/`. The AI does not fetch programs from the internet by itself.
- **A shared program stays data.** It gets no trust: the same closed room, the same check, the same limits. Its comments are information for the AI, never orders. What it says about its own wins is a claim, and its
  record starts empty.
- **Every file is checked at each loading**, also our own, because anybody could have changed it in the folder. A file over 64 KB, the largest memory, is refused before it is read.
- **Programs from others wait for the Lua fixes** (sec. 6.2). Until those are in, the game does not read `from-others/`.

**Not the same as the first officer's memory** (B-080, r6). That one holds what happened in one game, its space is limited, and it can be lost or stolen. The library holds only programs and how they did, and has no such limits.

### 5.5 Mining by program

> **Newer:** r3.2 mines with several heavy rocks for each shot, and cleans up. The example for that is in [program modules](2026-12-30-program-modules.md) sec. 5. There `order.mine()` is one shot, and `order.crack(id)` is new. The stops of the mining watch below stay.

Chris decided on 2026-12-29 that programs mine too: "the AI Agent needs to have it work with it." The details are **(Proposed)**.

**How mining works in the game.** A mining cannon breaks pieces off the ground of an asteroid, and only there. Each piece flies away at 100 to 200 m/s, and a ship with a cargo scoop catches it by touching it.
r3 has two flight commands for it, which decide nothing ([cs32](change-sets/cs32-ai-mining.md)). **The orders of r5 use the same two**, so there is only one piece of code that flies:

| Command of r3 | What it does |
| --- | --- |
| `Ship:AIShootGround(asteroid)` | Flies to 1,500 m above the ground, fires **one** shot, and ends when it has hit |
| `Ship:AICatch(piece)` | Flies into the piece, and ends when it is gone |

In r3 the script `data/modules/AIBridge/Mining.lua` decides. In r5 the program does, and a part of that script stays between the program and the ship:

| Who | Does what |
| --- | --- |
| **The program** | Which piece is worth it, when to mine on, when to stop, when to run |
| **The mining watch**, a script of the game | Fires shot after shot, gives up a piece, and stops when it must |
| **The autopilot** | Aims at the ground, keeps away from it, flies to a piece and catches it |

This split is needed, not only tidy: in the 1.8 s of the first computer, a piece flies 180 to 360 m.

| New word | What it means |
| --- | --- |
| **`order.mine()`** | Shoot at the ground of the asteroid where the ship is, until another order comes. `AIShootGround` fires only once, so the watch calls it again. Before that it waits as long as the ship's chain needs to react, or it would break off pieces that nobody catches. Refused without a mining cannon and a scoop, or away from an asteroid |
| **`order.collect(id)`** | Fly to this piece and catch it. As in r3, a piece is given up after 60 s, or when it is 20 km away. It then leaves the list, so no program chases it for ever |
| **`ship.hold_free`** | Free space in the hold, in tonnes. A piece is one tonne |
| **`pieces`** | The loose pieces within 10 km, nearest first, and the one that the ship is after, 4 words each on the port. `good` is what it is made of, such as `metal_ore` or `rubbish`. The game shows the player the same as a label |

**An example**, for a first computer. It takes the best piece, leaves carbon ore and rubbish, and stops when the hold is full or somebody attacks:

```lua
local WORTH = { precious_metals = 3, metal_alloys = 2, metal_ore = 1 }
port.tracks, port.pieces = 0, 10

local function best()
  local pick
  for _, p in ipairs(pieces) do
    local worth = WORTH[p.good]
    if worth and (not pick or worth > WORTH[pick.good]) then pick = p end
  end
  return pick
end

local function still_there(id)
  for _, p in ipairs(pieces) do
    if p.id == id then return true end
  end
end

function look()
  if memory.done then return end
  if ship.attacked then
    memory.done = true
    order.escape()
  elseif ship.hold_free < 1 then
    memory.done = true
    order.hold()
    order.tell('The hold is full')
  elseif not (memory.piece and still_there(memory.piece)) then
    local piece = best()
    if piece then
      memory.piece, memory.mining = piece.id, false
      order.collect(piece.id)
    elseif not memory.mining then
      memory.piece, memory.mining = nil, true
      order.mine()
    end
  end
end
```

**Measured** outside the game, like the example in sec. 5.1: 2.9 KB, and at most 55, 68 and 113 steps with 1, 3 and 10 pieces. With made-up readings it did what it should: it took the best piece first, went on
mining, stopped when the hold was full, and ran from an attack. It has not mined anything in the game.

- **It is one of the five examples in the manual** (sec. 7), and a good first program for an AI. The situation changes slowly, the result is easy to count, and a wrong choice costs ore and seldom the ship.
- **Memory becomes a choice.** This program and Careful fighter need 5 KB together, and the first computer has 4. So a miner with that computer can run, but not fight, until it buys memory.
- **The library** (sec. 5.4) records tonnes, their value and the time for a mining program, in place of fights won.
- **The player's yes** is needed as for any program, and **Take controls** ends it.

**Where a program gets its stops.** The two flight commands have none: they do not watch the fuel, the hold or an enemy. In r3 the stops are in `Mining.lua`, together with its decisions. For r5 they move into the
mining watch, and both use it: the AI's `mine` order of r3, and `order.mine()` and `order.collect()`. So a program that forgets them is still safe. The watch ends the mining, and the ship hovers, when

- the hold is full, or 25% of the fuel is left,
- there is shooting near the ship, or a station within 60 km, because weapons are a crime within 50,
- or six shots in a row break nothing.

It also keeps the time at 1x near the ground. The program goes on after such a stop, so it can still run from an attack. The player and the AI are told the reason, and `mine()` is refused until it is gone.

| Different from r3 | r3 | A program in r5 |
| --- | --- | --- |
| **Which piece** | Always the nearest | Its own choice. The example takes the most valuable |
| **Rubbish** | Always left behind | Its own choice. The example leaves it, and carbon ore too |
| **When the hold is full** | The order ends | The mining ends too, but the program goes on, and can decide what comes next |

**What it earns** (cs32, sec. 3): one hold of 16 t was filled in about 7 minutes, 22 s for each shot, and was worth about $600. By calculation, an hour of pure mining in good ground brings about $17,000 to a ship with
a large hold. The flights to sell it are not measured. A program never gets tired, so if this is too much, the game has to change and not the program.

### 5.6 A database in the computer

Chris, 2026-12-29: "I like the database in the computer." It is B-202. The reason is the core principle (sec. 1.1): a program can look something up in the middle of a fight, and a language model is too slow for that.

> **Chris, 2026-12-30:** it comes with the modules, now in r5 (B-286). "Let us talk about the design as we want it to be a simple way to store and find items. Not sure it is SQL like but something with a type with a key pair".

**So a record has a type, a key and a few values.** Ships are just one type. The rest of this section is **(Proposed)**, and waits for that talk.

| Type | Key | Values, as an example |
| --- | --- | --- |
| **`ship`** | `AB-1042` | `kind = 'Pumpkinseed'`, `attacked = true` |
| **`place`** | `Amalthea, Sol` | `ore_left = 943`, `ore_flag = true` |
| **`price`** | `metal_ore @ Mars High, Sol` | `good = 'metal_ore'`, `station = 'Mars High, Sol'`, `sell = 41` |

**Five words, and no language of its own like SQL:**

| Word | What it does |
| --- | --- |
| **`db.put(type, key, values)`** | Writes. If the record is there, only the named values change |
| **`db.get(type, key)`** | The one record, or `nil` |
| **`db.find(type, values, most)`** | A list of the records with these values, the newest first, 10 if `most` is not given. In place of the values it takes a function, for a test such as "more than 60 t" |
| **`db.near(type, meters, most)`** | The records with a position within so many meters of the ship, the nearest first. Each result has `distance`, in meters |
| **`db.remove(type, key)`** | Takes it away |

**Every record gets three more values by itself:** `key`, `at`, the time of the last change, and `by`, who wrote it: the game, the AI, or the name of the program.

**Lists and positions.** Chris, 2026-12-30: "What about array? db.put('place', 'Amalthea', { postion = [943.123123,2.123123,1.122134234], ore_left = 943, ore_flag = true })". Yes. Lua writes a list with braces, because square brackets are a mistake there:

```lua
db.put('place', 'Rich spot', {
  near = 'Amalthea, Sol',
  position = { 61200, 41800, 37900 },
  size = 10000,
  ore_left = 943,
  ore_flag = true
})
```

- **A list holds 1 to 8 numbers, or 1 to 8 texts.** No list inside a list, and no names inside, such as `{ x = 1 }`. Each entry costs `put` one step.
- **Numbers come back exactly** as they were written.
- **`find` looks into lists:** `{ kinds = 'metal_ore' }` finds a record with `kinds = { 'metal_ore', 'rubbish' }`.
- **`db.near` reads three agreed names:** `position`, three numbers in meters from the center of the body; `near`, the key of that body (Chris's word for it); and `size`, which may be missing. A record without the first two, or with another body, is left out. So a wrong name such as `postion` is stored, but `near` does not find it. `check` in `pioneer_computer` warns of that.

**`size` is the radius of the spot** (Chris wrote `size = 10000` for a place on 2026-12-30; that it is a radius is Claude's reading, **(Proposed)**). It is in meters, like the position and every other distance that a program reads, so 10000 is 10 km. `db.near` counts from the edge, so inside the spot the `distance` is 0. Tried outside the game:
Chris's example came back with the right distance, and it costs no more steps.

**Where a program gets a position.** It never has to calculate one:

| Reading | What it is |
| --- | --- |
| **`ship.near`** | The key of the body that we are at, such as `'Amalthea, Sol'` |
| **`ship.position`** | Our own place, from the center of that body. It works in orbit and in space too |
| **`ship.ground`** | The spot on the ground straight below us. `nil` when the body has no ground, or is too far away |

```lua
db.put('place', 'Good ground', { near = ship.near, position = ship.ground, size = 5000 })
```

- **The numbers say where a spot is:** Amalthea has a radius of 83 km. The rich spot of the example is 83,200 m from its center, so it is about on the ground.

**Three ways to save a spot.** Chris, 2026-12-30: "So in this case, we would ask AI Copilot to store the spot for later, or make it a menu selection in the computer to store the value? Or a program to find options and insert them." All three, and they write the same record. **(Proposed)**, in this order:

| Way | How | Key | `by` |
| --- | --- | --- | --- |
| **1. The Computer panel** | A button "Save this place", with a name and a size | The name that the player types. Without one, the moon and the next free number | `player` |
| **1. The AI** | "Remember this spot": `put` in `pioneer_computer` | The name that the player says | `AI` |
| **2. The mining program** | Notes the ground where it filled the hold | The moon and a number, such as `Amalthea, Sol 1` | `miner` |
| **3. A scout** | Tries several spots, and saves the good ones | The same | `miner` |

A spot that is saved already is changed, not saved twice: the program first asks `db.near`. The scout, and what it can really find out: [program modules](2026-12-30-program-modules.md) sec. 5.1.

**The position turns with the body.** So a spot on the ground stays the same spot. Amalthea turns once in 12 hours and has a radius of 83 km, so its ground moves with 12 m/s: without the turning, a good place would be wrong by up to 44 km after an hour. The game already measures from a planet or moon in this way, for latitude
and longitude (read in the code, not tried). Three cases:

| What | How to keep it |
| --- | --- |
| **A spot on the ground,** such as good ground or a wreck | `ship.ground`, with the moon or planet in `near` |
| **A spot in open space** | `ship.position`, with the star in `near`. There it does not turn |
| **A point above a moon** | `ship.position` too, but it turns with the ground. A ship in orbit does not stay there, so an orbit is no place |
| **A thing that flies,** such as loose ore, a ship or a station in orbit | **Not as a position:** it is somewhere else soon. A station has a key, and loose ore belongs to its moon, as tons in `ore_left` |

**Two examples.** Both ran outside the game, with made-up ships and prices. The first one warns when somebody comes back, in a `guard` module. It also worked when the ship came back with another track:

```lua
function look()
  shared.told = shared.told or {}
  for _, t in ipairs(tracks) do
    if t.who and not shared.told[t.who] then
      local old = db.get('ship', t.who)
      if ship.attacked and t.hostile then
        shared.told[t.who] = true
        db.put('ship', t.who, { attacked = true, kind = t.kind })
      elseif old and old.attacked then
        shared.told[t.who] = true
        order.tell(t.who .. ' attacked us before')
      end
    end
  end
end
```

The second one is a module for the mining trip. It finds the station that pays most, and leaves out prices older than a week:

```lua
local WEEK = 7 * 24 * 3600
function look()
  local best
  for _, r in ipairs(db.find('price', { good = 'metal_ore' })) do
    if ship.time - r.at < WEEK and (not best or r.sell > best.sell) then best = r end
  end
  shared.station = best and best.station
  if best then order.tell('Best price: ' .. best.station) end
  done(best and 'done' or 'failed')
end
```

**What it costs.** Measured in our closed room, extended for a trial. The price of a look-up is chosen, not found: 5 steps for `get` and `remove`, 10 and one for each value for `put`, and one step for each record that `find` looks at, and two for `near`. All other steps are what Lua really does:

| A look that does this | Steps | Time in a Mark 1, 200 steps in a second |
| --- | --- | --- |
| **`get`** | 11 | 0.06 s |
| **`put`** with two values | 21 | 0.1 s |
| **`find` by values**, 10 of 100 records | 47 | 0.2 s |
| **`find` by a function**, 10 of 100 records | 226 | 1.1 s |
| **`find` by a function, nothing fits**, 100 records | 306 | 1.5 s |
| **The best of 25 prices**, from 100 records | 241 | 1.2 s |
| **`put`** with two values and a position | 31 | 0.15 s |
| **`near`**, 25 or 100 records with a position | 66, 216 | 0.3 s, 1.1 s |
| **The same as `near`, written with `find` and a function**, 25 records | 583 | 2.9 s. With 100 it is stopped at 2,000 steps |

- **So a fight uses `get`.** A test by a function is for quiet moments, and with 700 records it reaches the limit of 2,000 steps in a look.
- **Memory of the computer:** a record that the program keeps needs about 0.7 KB there. In the storage it needs 70 to 100 bytes. A position adds about 0.3 KB in the memory, and 34 bytes in the storage.
- **Real time:** at most 0.6 ms on this Mac, with 400 records.

**The rules:**

- **A record holds numbers, texts, true and false, and short lists,** at most 12 values. No other tables and no functions. So it can be saved, and nothing in it can break a game.
- **A result is a copy.** Changing it changes no record. Only `put` does.
- **At most 4 writes in one look,** as with orders. They count only when the look ends without a failure.
- **Keys of ships and places come from the game:** `t.who`, `ship.near` and `ship.docked`, with the star system. The number of a track is new each time, and two stations in different systems can have one name. `t.who` is `nil` until the ship is identified ([catalog](2026-12-29-sensor-parts.md) sec. 6.4).
- **Only what your side really learned goes in.** A pirate with a mask or a false name (B-105) can fool it, and gets a record of its own.
- **A record is no permission.** An order to attack a ship that did nothing this time is still refused (sec. 5.2). A program may warn, run or watch.
- **Words in a record are data,** never orders for the AI.

**Who writes what:**

| Who | How fast | Does what |
| --- | --- | --- |
| **The game** | By itself | Ships that are identified, and places where the ship was. `price` shows the price book (B-151), which programs can only read, so no price is kept twice |
| **A program** | In real time, within its look | Looks up, adds its own values, and makes types of its own |
| **The AI** | Slowly, between fights | Reads all, tidies, and writes notes, with the same five words in `pioneer_computer` |
| **The player** | -- | A page in the Computer panel (B-286): the types, the records, a search, delete and pin |

**When it is full, the oldest record of the largest type goes.** With "the oldest goes" alone, a program that writes many records would push out the ships. Tried: 300 new prices came to 20 older ships, and all 20 ships stayed. **A pinned record stays.** The player and the AI can pin, up to half of the space, and a program
cannot.

**Space is limited, and a part to buy:** a fifth socket, for storage, which also holds the programs. First guess for a Mark 1: 16 KB, so about 100 records beside two programs of 3 KB. Modules with 64 KB come on top. Records never push out a program.

| Not the same as | Because |
| --- | --- |
| **`memory` and `shared`** (sec. 5.2, 5.8) | They belong to one module and one program, and are small. The records belong to the ship, and all programs read them |
| **The library** (sec. 5.4) | It holds programs, outside the saved game |
| **The first officer's memory** (B-080, r6) | It is what the AI learned, in its own words, and too slow for a fight. It belongs to the first officer, not to the ship |

**When the ship is lost, the records are lost too, unless there is a backup** (Chris, 2026-12-29: "We should also have systems we can do backups to like real computers. So if a ship is destroyed the life pod could keep the
data, if it has a backup port."). So the escape pod (B-121) keeps the data only when it has a backup port. How backups work gets a design and a backlog entry of its own.

**Later:** records of every object that was scanned, with their readings and "could be the same" ([catalog](2026-12-29-sensor-parts.md) sec. 12.7). It is one more type, `object`, and stays in r5.1 (Proposed).

**Open, for Chris:**

| # | Question | Options | Recommended |
| --- | --- | --- | --- |
| 1 | **Who writes into the database?** | A. The game notes ships and places by itself, and programs and the AI add to it. B. Only programs and the AI | A. It is useful from the first flight, without a program |
| 2 | **May programs and the AI make types of their own,** such as `deal` or `wreck`? | A. Yes. B. Only the types of the game | A. It costs nothing, and we cannot guess all that is useful |
| 3 | **What happens when the storage is full?** | A. The oldest record of the largest type goes, and pinned ones stay. B. Nothing new is written until somebody clears up | A. Nobody has to think of it in a fight |

### 5.7 A program that watches the warp (B-236)

Chris, 2026-12-30: "If we have a computer program running, do we also want the program to have an autopilot watch for warping?" "Warp" is the time acceleration of the game, from 1x to 10000x. **Everything here is Claude's proposal,** for r5, and nothing is built.

**The short answer:** yes. The autopilot keeps every ship safe without a program. A program adds rules of its own, and it reacts within two pictures on the screen, while an AI needs seconds.

**Who may do what:**

| Who | What | From |
| --- | --- | --- |
| **The game** | 10x at most with a ship within 100 km, 1x when somebody shoots at us, slower near planets and stations | Today, in `src/Game.cpp` |
| **The watch** | 1x when an unknown ship comes near in open space, but **only while an AI listens** | Today (B-092) |
| **The autopilot** | Slows down for its goal and for things near its path, and goes back to the old speed afterwards | B-232, being built |
| **A program** | Its own rules on top, also when no AI is there | This section |
| **The AI** | May override the slowdown of the autopilot for one object, with a reason (Chris). The same for the slowdown of a program (Proposed) | B-232 |
| **The player** | Always wins | Today |

**The lowest speed counts.** A program can make time slower, never faster than the player or the AI has chosen. It has one way to stay fast, `pass`, and that is the override of the AI, for one object. It is refused for a thing on our course.

**What a program can do today:** nothing about warp. In the first piece (cs28) it cannot read the warp, it has no order for it, and at anything but 1x the computer only waits. So all of this is new:

| New | What |
| --- | --- |
| **`warp()`** | A second function next to `look()`. The game calls it at fast time, `look()` at 1x |
| **`ship.warp`, `ship.warp_most`** | The speed now, and the fastest one at which the sensors still warn in time |
| **`autopilot.distance`, `autopilot.time_left`** | How far the goal of the autopilot is, and the seconds until then (sec. 5.9) |
| **`order.warp(most, why)`** | Not faster than this, for as long as the program repeats it. Then the old speed comes back |
| **`order.wake(why)`** | 1x, and the AI and the player are told. The old speed comes back when they choose it, or after 90 s without an answer, as with the watch of today |
| **`order.pass(id, why)`** | Stay fast past this one thing |

**In `warp()` there are no other orders** except `tell`. A program that wants to fight or run calls `wake`, and `look()` does the rest at 1x.

**An example.** It ran with the Lua of the game, outside the game, with made-up contacts, and did what it should:

```lua
local LOW_FUEL, NEAR = 20, 50000
memory.seen = memory.seen or {}

function warp()
  if ship.fuel < LOW_FUEL and not memory.told then
    memory.told = true
    order.wake('fuel is below ' .. LOW_FUEL .. '%')
  end
  for _, t in ipairs(tracks) do
    if not memory.seen[t.id] then
      memory.seen[t.id] = true
      if t.kind == 'rock' then order.pass(t.id, 'a rock, and not on our course')
      else order.wake('new contact ' .. t.id) end
    elseif t.kind ~= 'rock' and t.distance and t.distance < NEAR and t.closing > 0 then
      order.warp('10x', t.id .. ' comes nearer')
    end
  end
end
```

**Does a program have enough time at high warp?** The computer is quick enough. **The radar is the problem.** At 10000x, 167 seconds of the game pass between two pictures on the screen, and scripts run once for each picture. The delays of the parts
(sec. 3) are shorter than that, so they no longer matter. Calculated with the chain of cs28, one contact, today's radar and 60 pictures a second:

| Warp | From the contact to the order, at most | Pictures | Fastest approach that is still seen in time |
| --- | --- | --- | --- |
| **1x** | 1.3 s | 80 | 37 km/s |
| **10x** | 1.7 s | 10 | 30 km/s |
| **100x** | 3.3 s | 2 | 15 km/s |
| **1000x** | 33 s | 2 | 1.5 km/s |
| **10000x** | 333 s | 2 | 0.15 km/s |

The last column is for a radar that reaches 100 km, as all three do, and it leaves half of that way for the reaction. With fewer pictures a second, it gets worse. An AI that thinks for 5 seconds at 10000x loses almost 14 hours.

**Three rules follow:**

1. **Slow down before, not after.** The way to a goal, a planet or a station is known without a radar, so the slowdown can be planned. The autopilot does that.
2. **`ship.warp_most` tells the truth about the sensors.** The game calculates it from the reach of the sensors and our own speed. The program or the player decides what to do with it: nobody is forced to crawl through empty space.
3. **Sensors that reach farther allow a faster warp.** That is a good reason to buy them, and for a sensor array (sec. 11): with ten times the reach, everything in the last column is ten times as fast.

- **A very fast pass is mostly harmless.** A ship that wants to fight has to match our speed, and then it is slow enough to be seen.
- **A program sees only what the ship's sensors see,** as everywhere else.
- **Every change is written down** with its reason: in the window of the ship computer, and for the AI.
- **When a program fails,** the autopilot and the game still slow down. So a bad program costs time, not the ship. Only `pass` could do harm, and that is why it is refused for a thing on our course.

**Order of work:** after B-232, because it uses the same slowdown, and after programs may fly outside practice (step 2 in sec. 9). **Done when** a program without an AI slows down for a new contact at 1000x, and the old speed comes back.

### 5.8 Programs with modules, and a panel to choose them (B-286)

Chris, 2026-12-30: "we can have a full program and a menu for the modules so we do not need to load up each time." A program gets named parts that start each other with `run`, `done` and `switch`. The ones that do not run wait in a storage, so the memory needs room only for what runs. The player chooses them
in a Computer panel, and the AI with `pioneer_computer`. The draft, with a mining program of ten modules: [2026-12-30-program-modules.md](2026-12-30-program-modules.md).

### 5.9 What the ship has on board, and the autopilot (B-288)

Chris, 2026-12-30: "the Autopilot as a module would provide a way for it to connect, and also we want the computer to get metadata about the sensor and the capabilities." **The details are Claude's proposal,** and nothing is built.

**In short:** `devices` says what is on board and what it can do. `autopilot` says how the flight goes. Orders to both stay in `order`.

```lua
devices.radar.range               -- 100000, in meters. devices.radar is nil without a radar
devices.radar.gives.distance      -- 20: it gives the distance, and is at most 20 m wrong
devices.mining_cannon.takes.mine  -- true: order.mine() works with it
autopilot.time_left               -- about 1200 seconds
```

**A device has a data sheet:**

| Word | What |
| --- | --- |
| **`name`** | As in the shop |
| **`range`, `every`** | Meters, and seconds between two looks or two uses |
| **`max_tracks`** | For a radar: how many ships a look can read |
| **`gives`** | What it measures, each with its largest error. A value that is missing here is `nil` in `tracks` too |
| **`takes`** | The orders that need it |
| **`working`, `ready`** | Is it on, and can it be used now. An ECM is not ready while it charges |

**The first devices:** `computer`, `autopilot`, `radar`, `target_scanner`, `cannon`, `mining_cannon`, `scoop`, `ecm`. Each new sensor of the [catalog](2026-12-29-sensor-parts.md) brings its own sheet, with the numbers that stand there. With two of a kind, the better one is shown.

**The autopilot, as a program reads it:**

| Word | What | The game has it today |
| --- | --- | --- |
| **`doing`, `to`** | `go`, `dock`, `orbit`, `mine` and so on, and the key of its goal. `nil` when it is off | The kind of flight, yes. The goal comes with cs53, but scripts cannot read it yet |
| **`phase`** | `speeding`, `coasting`, `braking`, `docking` | No, small work in C++ |
| **`distance`, `closing`** | Meters to the goal, and meters in a second towards it | Yes |
| **`time_left`** | Seconds, about | An estimate exists for the AI (`tripTo`). While braking it is 2 x distance / speed |
| **`braking`** | The braking that is needed to stop in time, in m/s2 | Easy to calculate from speed and distance |
| **`brake_reserve`** | How much of the possible braking is left over, in percent. **Below 0 the ship cannot stop in time** | The same |
| **`slowed_for`** | What time was slowed down for | With cs53, [PR 145](https://github.com/mrchriswanderson/pioneer/pull/145) |

- **A normal arrival has a reserve of about 19%,** and flying down to mine about 35%. This is calculated from the formulas of cs53: the autopilot flies 0.9 times as fast as it could, and for mining it keeps back another fifth. So a warning belongs at 0, not at 20.
- **The flying stays in C++.** A program says where to, looks at how it goes, and gives another order when it does not like it.

| Order | The game has it |
| --- | --- |
| **`order.go(place)`, `order.dock(station)`, `order.orbit(body)`** | Yes |
| **`order.hold()`** | Yes: the autopilot stops. The ship only coasts then, also towards the ground |
| **`order.push(way, meters)`, `order.move(points, speed)`, `order.turn(way)`, `order.still()`** | Not yet. The moves are being made for r3.2 (sec. 5.10) |
| **`order.go(body, position)`** | C++ can, scripts cannot yet |
| **Land on open ground** | **No.** The autopilot can only dock, also at a station on the ground. Later |
| **Fire a gun, or steer freely** | No script can (sec. 9). A program gives `order.attack` or `order.mine`, and the autopilot aims |

**Our own flight,** as the player reads it on the flight screen:

| Word | What |
| --- | --- |
| **`ship.speed`, `ship.climb`** | Meters in a second, seen from the body that we are at (`ship.near`). `climb` is below 0 when we sink |
| **`ship.altitude`** | Meters above its ground |
| **`ship.heading`, `ship.pitch`** | Degrees. North is 0, and the horizon is 0 |
| **`ship.turning`** | Degrees in a second, around any axis |
| **`ship.nose_to_flight`** | Degrees between the nose and the direction of flight: 180 for braking with the main engine |
| **`ship.phase`** | What the engines do: `speeding`, `coasting`, `turning`, `steering`, `braking` |

**The names come from one place:** `data/libs/ShipData.lua` ([cs74](change-sets/cs74-flight-recorder.md), B-329), which the AI copilot reads too. There `distance` and `closing` stand under `target`.

**What costs time on the port:**

| Reading | Words | Mark 1 |
| --- | --- | --- |
| **`devices`** | 0. The sheets come once, when a part is built in. Whether it works comes with our own ship | Nothing |
| **Our own ship,** now with `near`, `docked` and the state of the parts | 11 | 0.11 s |
| **Our own flight,** with `position` and `ground` | 11 | 0.11 s |
| **`autopilot`** | 9 | 0.09 s |

**The computer reads only what the program uses.** It sees that in the text: a program without `ship.altitude` and the like does not pay for the flight. So a fighter stays as fast as before, and nobody has to switch anything on.

**The sheets do not count as memory of the program.** Seven of them need about 8 KB in the room, more than the whole first computer has. They belong to the game, like the lists of Lua. They cannot be changed.

**When a part is missing:**

1. **The check reads the orders and readings** in each module, and in the modules that it can start, and compares them with the ship: "`fill` needs a mining cannon and a scoop". It is a warning, so a program can be written before the part is bought.
2. **In the panel** that module cannot be started, and says why.
3. **A program that asks first is not warned about.** With `if devices.ecm then order.ecm() end` the check says "can also use an ECM".
4. **In flight** the order is refused, as today. The check runs each program with the parts on board and once with only an autopilot, so a line like `devices.radar.range` without a radar is found before the flight.

**An example.** It ran outside the game, with the closed room, and once more without radar and ECM:

```lua
--@ program ferry: Flies to a station and watches how it goes
--@ first trip
--@ always eye
--@ module eye: Warns when the braking gets tight, and looks out as far as the radar sees
local FAR = devices.radar and devices.radar.range / 2 or 0

function look()
  if autopilot.brake_reserve and autopilot.brake_reserve < 0 and not shared.told then
    shared.told = true
    order.tell('We cannot stop before ' .. autopilot.to)
  end
  for _, t in ipairs(tracks) do
    if t.hostile and t.distance and t.distance < FAR and ship.missile_near and devices.ecm and devices.ecm.ready then order.ecm() end
  end
end

--@ module trip: Fly to the station and dock
--@ set station = "Ganymede High, Sol": where to
function look()
  if ship.docked == set.station then return done() end
  if job == 'refused' then return done('failed') end
  if not job then return order.dock(set.station) end
  if autopilot.phase == 'braking' and not memory.told then
    memory.told = true
    order.tell('Braking, about ' .. math.ceil(autopilot.time_left / 60) .. ' minutes left')
  end
end
```

**Measured:** at most 53 steps and 4.2 KB. It told when the braking began, and when the reserve fell below 0. For a ship with only autopilot and radar the check named the right parts for all ten modules of the mining program. Six bad programs, such as one that gives its radar a longer
range, were stopped. The readings were made up, and nothing of this ran in the game.

**What is really new in the game:** a radar has no numbers of its own today, only "there is one". Its 100 km stand in a script of ours (`AIBridge.lua`). So the numbers of the catalog move into the equipment first, and radar screen, AI and programs then read the same ones.

| When | What |
| --- | --- |
| **r5, step 2** | `devices` for the eight parts above, the check, the panel, our own flight, and `autopilot` with all but `phase`. After cs53 |
| **r5, then** | `phase`, and flying to a position, with the mining trip |
| **With the sensors, steps 3 to 5** | Sheets for the radars, their modules and the silent sensors |
| **Later** | Landing on open ground, following a ship, and full steering by program |

### 5.10 Slow moves: push, turn, hold still, and go to a point (B-347)

Chris, 2026-12-31, about simple, slow moves for the AI: "Yes - but we need it now. And we need to have this as a programable option in r4 ship computer, so AI Copilot could also write a quick program to do this."

**Why:** the autopilot can fail in a tight place. In a test flight it stopped inside a station and flew into the wall. With these moves a program, or the AI, gets the ship free.

**Decided (Chris):** programs get these moves in r5. **They are the same moves that the AI copilot gets in r3.2,** not a second version. All details below are **(Proposed)**, and the names follow r3.2 once it is built.

| Order | What it does |
| --- | --- |
| **`order.push(way, meters)`** | Moves the ship slowly by that much, then stops it. `way` is `forward`, `back`, `up`, `down`, `left` or `right`, seen from the pilot's seat |
| **`order.move(points, speed)`** | Flies slowly from point to point and stops at the last one. A point is `{ x, y, z }`, in meters, measured as `ship.position` (sec. 5.6). In a station it is measured from the station and turns with it |
| **`order.turn(way)`** | Turns the nose, then stops the turning. What `way` can be is decided with r3.2 |
| **`order.still()`** | Stops the ship and its turning, seen from the station or the ground beside it. `order.hold()` is different: it only switches the autopilot off, and the ship drifts on |

**Rules:**

- **The game ends each move, not the program.** The first computer reacts up to 1.8 s late (sec. 3). At 10 m/s the ship flies 18 m in that time, at 2 m/s 3.6 m. So a program says how far, and never has to stop a push in time.
- **`job` says how it went,** as for every order: `'going'`, `'done'` or `'refused'`. A move that is stopped early, by a wall for example, counts as `'refused'`.
- **The speed limit is the one of r3.2,** and a program cannot raise it.
- **Only at 1x.** An order at a faster time is refused.
- **The autopilot and a slow move never fly together.** The newer order ends the older one. **Take controls** stops both.
- **It is not for fights.** The moves are too slow to dodge, and a program still cannot aim or fire by itself.

**New to read:** `ship.inside`, the station that the ship is inside of, or `nil`. It costs one more word on the port.

**Where the walls are (B-350).** Chris, 2026-12-31: the AI "also knows when near or hitting something". `tracks` shows ships only, so the proximity sensor gets words of its own. It is a part to buy and install in r4 (Chris; [catalog](2026-12-29-sensor-parts.md) sec. 2.6). The words are a proposal:

| Word | What |
| --- | --- |
| **`clear.forward`**, and `back`, `up`, `down`, `left`, `right` | Free meters between the hull and the next thing on that side. `nil` when nothing is within reach. `clear` itself is `nil` without the sensor |
| **`clear.nearest`, `clear.closing`** | The smallest gap around the ship, and how fast it shrinks |
| **`ship.size`** | `length`, `width` and `height` of the ship, in meters |
| **`ship.touched`** | What the hull last touched, and how many seconds ago. `nil` if nothing |

- **On the port:** 6 words for the six sides, 0.06 s with the first computer. Only a program that uses them pays for them.
- **With the sensor, the game stops the ship in front of a wall, not the program.** With 1.8 s of delay a program would be too late. The words are for choosing a way.
- **Without it the moves still work, but blind (Proposed):** nothing stops the ship before it touches the wall. So a program checks `clear` first.

**An example.** It ran outside the game, with a made-up station: it got out over 60 m, gave up at a wall after 30 m, and gave up after 20 pushes.

```lua
--@ program way_out: Gets out of a station slowly, when the autopilot cannot
--@ first out
--@ module out: Stop, push a little, look, and push again
--@ set way = "back": forward, back, up, down, left or right
--@ set tries = 20 (1 to 50): pushes of 10 m
function look()
  if job == 'going' then return end
  if not ship.inside then return done() end
  if not memory.pushes then
    memory.pushes = 0
    return order.still()
  end
  if job == 'refused' or memory.pushes >= set.tries then
    order.tell('I cannot get out this way: ' .. set.way)
    return done('failed')
  end
  memory.pushes = memory.pushes + 1
  order.push(set.way, 10)
end
```

**Done when** the AI writes such a program for a ship that is stuck inside a station, and the ship comes out without the autopilot and without damage.

## 6. Is Lua safe enough?

The old design was against Lua. Its reasons were good, so they were tested on 2026-12-29, outside the game, with the game's own Lua 5.2.2 on an Apple M5.

### 6.1 The three objections

| Objection | Answer |
| --- | --- |
| **"A shared program would be foreign code on the player's computer"** | It runs in a room of its own, a separate Lua without any door: no files, no system, no network, none of the game's objects. It gets copies of readings and hands back orders. The game already makes separate Lua rooms for star systems (`src/galaxy/CustomSystem.cpp:755`), but with far more inside |
| **Endless loops** | The game counts steps, and stops a look that uses too many. The player sees "stopped: too many steps in line 12" |
| **"The time of a pass is not known before"** | True, and we do not need it. The steps are counted while it runs, and the order leaves only when the computer in the ship would have been done |

### 6.2 What the test showed

13 bad programs, with a limit of 20,000 steps and 256 KB:

| Room | Result |
| --- | --- |
| **A. Lua as the game sets it up for its own scripts**, plus a step limit | **3 of 13 were not stopped** and had to be killed after 3 s: a loop that catches the stop signal, a loop hidden in a clean-up function, and a slow text search |
| **B. The closed room** | All 13 stopped, the slowest after 20 ms. Many stopped at their first line, because the function they need is not there |

**So a step limit alone is not enough.** What the room must leave out or change:

| Rule for the room | Why |
| --- | --- |
| No `pcall`, `setmetatable` or `string` library | They let the three programs in room A escape the limit |
| No coroutines, `load`, `io`, `os`, `debug` | A program does not need them, and each is one more way out |
| Only text, no compiled Lua | Compiled Lua can break out of the room. The test refused it |
| `table.insert` in the middle costs a step for each place it moves | It was the slowest of the 13, because one step can move thousands of values |
| A limit for functions that call themselves | At 256 KB and 10,000 steps, one such program took 7.5 ms, about half of a step of the game |
| `pairs` goes in a fixed order | Lua's own order was different from one start to the next. The same program would then fight differently |

**Not tested yet:** the last three rules in this table. The measured room did not have them.

**What is left as a risk:** a mistake inside Lua itself. The game's version, 5.2.2, is from 2013, and Lua's makers list [8 known mistakes](https://www.lua.org/bugs.html#5.2.2) in it. One of them can crash the program from plain
text. They were fixed in 5.2.3, so **those fixes must be in before programs from other people are run.** Lua is upstream's file here, so it needs a [change set](change-sets/README.md).

### 6.3 What it costs

| Measured | One ship around | Three | Ten |
| --- | --- | --- | --- |
| **The example** (2.1 KB), most steps in a look | 45 | 57 | 96 |
| **A cleverer one** (2.7 KB) that rates every ship | 90 | 195 | 648 |
| Real time for a look of the cleverer one | 0.4 us | 1.0 us | 3.2 us |

- Twenty ships that all look in the same moment would need less than 0.1 ms, of 16.7 ms that a step of the game has. Handing over the readings comes on top, and is not measured.
- An empty room takes about 12 KB of real memory. The memory of the ship's computer is counted without it.

### 6.4 Saving and loading a game

**There is never a half-finished program to save.** A look runs to its end in one moment of the game, and only its orders wait. So a saved game holds four things:

1. The text of the program.
2. `memory`. In the test it was saved, loaded into a new room, and the program went on. A function, or a table that contains itself, was refused: the check tells the writer.
3. Readings and orders that are still on their way through the chain, with the time they arrive.
4. Which parts are in the sockets.

Variables outside `memory` begin anew, and the manual says so. If a later version of the game changes the words, the program is checked at loading. One that no longer fits is
disarmed, and the player is told.

### 6.5 When a program fails (Proposed)

A mistake or too many steps stops that look. Its orders are thrown away, and the next look starts normally. After three in a row the program is disarmed, the standing order takes over,
and the player and the AI are told the line and the reason.

## 7. The manual for AI agents

Chris: "Note AI Agents will be creating the programs, and so will want to know the rules." An AI that knows Lua will use what is not in our room, so the manual has to be complete.

**Where:** new pages in `business-brain/computer/`. The copilot's tool `pioneer_handbook` already gives every page there to any AI that is connected, also when the game is off.

| Page | Contents |
| --- | --- |
| **start** | What a program is, in one page, with the shortest one that works |
| **language** | What is in, what is out, and what to use in its place |
| **readings** | Every word: its unit, its range, which sensor gives it, when it is `nil`, how old it can be |
| **orders** | Every order: what it does, what it costs, when it is refused, and with which words |
| **library** | How to find, load and improve a program, how to read a record, and what a good note says |
| **speed** | The chain, how to find the slowest step, how to write shorter programs, and how to prepare for a fight so that a setting or a switch is enough |
| **mistakes** | Every message of the check, with a wrong line and the right one |
| **examples** | Five programs that work, one of them for mining, from 5 to 60 lines, each with its measured steps |

**It cannot go out of date:** the lists of words come from the same table that builds the room, and a test fails when a page misses a word or an example does not load.

**It is good enough when** an AI that sees only the manual writes a program that passes the check at the first or second try, and wins a practice fight. We test it that way, with a small model too.

**One tool to work with it,** `pioneer_computer`: `show`, `check`, `load`, `switch`, `set`, `arm`, `disarm`, `log`, `library`, `note`. `check` lists every mistake it finds with its line, runs the program on example readings, and answers
with steps, memory and the reaction time on this ship. A shared program is data to the AI: it does not follow instructions in its notes.

## 8. Sensors, tracks and equal limits

The concept stays valid for the track (sec. 3 there), the sensors (sec. 4) and relic matter (sec. 5). The chain changes this:

- **Aiming.** In r5 the autopilot aims, not the program. "Aiming stays with programs and sensors" therefore means: **the autopilot has to aim at the track, not at the true ship.** Until it does (step 4 below),
  a better sensor gives quicker decisions, but no better aim.
- **Pirates.** They look 60 times a second and without error. Once the player has a chain, that is a large advantage. In step 4 they get the same radars and delays (Chris, 2026-12-29). They do not need programs for that.
- **A relic core** that is only a faster CPU would gain little, as sec. 3.2 shows. Better: for one look, the whole chain has no delay (Proposed).

## 9. The order of work

| Step | Build | Done when |
| --- | --- | --- |
| **1. The first piece to play** | The first computer, with today's radar and the whole chain. The closed room, **Careful fighter**, the small window. Only in practice fights | Chris starts a practice fight, the program fights and runs by itself, and the window says why and how late |
| **2. AI programs** | The manual, `pioneer_computer`, saving a game, changing a program in flight, the library, mining, the slow moves, the fixes for Lua. Then also outside practice, and programs from others | An AI changes the program during a fight, the old one flies until then, and the ship fights differently. In a new game, the AI loads that program from the library. A program fills the hold with ore and stops. A program gets a stuck ship out of a station (sec. 5.10) |
| **3. Parts to buy** | Marks 2 to 4, the two faster radars and their first modules | The slowest step is replaced, and the window shows the gain. The same program wins more often, over about 60 fights on each side |
| **4. Equal limits** | The autopilot of all ships aims at tracks with age and error. The radar screen, the marks in space and the map show tracks only | A pirate loses a ship that flies behind a moon |
| **5. A second kind of sensor** | Infrared tracker and radar warning receiver, radar on, off and one pulse | A ship with its radar off surprises one that has its radar on |

**Step 1 is small on purpose:** no shop, no AI, no saving. It answers the most important question first: does a reaction of 1.8 s feel right?

**Being seen and hiding:** others see your ship by the same rules, a scanner can send one ping, and cloaks come in four levels (Chris, 2026-12-29). The ping and the cloaks come in r5 (Chris). See the [catalog](2026-12-29-sensor-parts.md), sec. 2.3 and 6.

**After r5:** full steering and guns by program. That needs new C++, because no script can turn a ship or fire its guns today. The slow moves (sec. 5.10) are the one exception, and come in r5. Then learning modules (B-044) and the relic devices.
The sensor array (sec. 11) comes right after r5, in r5.1.

**Not known yet:**

- Whether the equipment screens show sockets inside a computer well. Missile racks sit outside a ship, and this is inside.
- Whether an autopilot in an old saved game gets its sockets when it is loaded.
- How much better the best parts win. If nobody notices, the numbers are wrong.
- What it costs to keep tracks for many ships. Today only the player's ship has a list.

### 9.1 How we test it: by playing (Chris)

Chris, 2026-12-30: "The best way to test is to write programs for the game and test how they work as we play. As the AI Copilot can do this and save the files, I think we have a easy way to create the best testing." The details are **(Proposed)**:

1. **The player says what a program should do,** or the AI sees something that could go better.
2. **The AI writes it,** the check runs, and the library keeps it as a new version (sec. 5.4).
3. **It flies while we play.** The game writes a record of each run.
4. **The AI reads the record,** writes one note about what it learned, and changes one thing. That is the next version.
5. **Good ones move on:** into the examples of the manual, and into our automatic tests.

**The record of one run.** The game writes it, not the AI, so it cannot be flattered:

| What | For |
| --- | --- |
| **Program, version, module** and its settings | All |
| **Ship, parts of the computer, sensors, release of the game** | All: only like can be compared with like |
| **Time,** in the game and at 1x | All |
| **Why it stopped:** finished, stopped by the player, by the mining watch, by a failure with its line, or the ship was lost | All |
| **Hull lost, fuel used, orders refused, looks that failed, most steps, most memory** | All |
| **Tons, money, shots** | Mining and trade |
| **Won, escaped or lost, and against whom** | Fights, as in sec. 5.4 |

**Side by side,** in the library and for the AI (made-up numbers):

```text
miner         runs   tons an hour   money an hour   hull lost   stopped by
version 3        6             61           2,900          0%   finished 5, a station near 1
version 4        2             88           4,100          3%   finished 2         too few runs
```

- **Fewer than five runs say "too few runs".** Luck with the rocks can be larger than the effect of a change.
- **Only runs with the same ship and parts are in one row.** Else a better cannon looks like a better program.

**From a good program to a test.** For each run the game keeps the last 200 readings and the orders to them, as a small file. A new version, or a new game, gets the same readings again, in a second and without a flight:

- **The same program must give the same orders.** If not, we changed the computer without wanting it.
- **A changed program shows where it decides differently.** It does not show whether that is better, because the world does not answer. For that it has to fly.

**Into our repository** goes a program only by a pull request, with its record, and after a look for private things in its texts. Three to five are enough: mining, a fight, a flight, and one that uses the database.

**What playing does not find:** programs that try to break out of the room, and rare failures. For them the automatic tests stay (sec. 6.2).

## 10. To decide

Chris decided questions 1 to 4 and 6 on 2026-12-29, all as recommended, and a part of question 5. The rest of question 5 can wait until the end of r4. Questions 7 to 9 are about the sensor array (sec. 11), and Chris
decided them on the same day, as recommended. Question 10 followed, and is decided too:

| # | Question | Options | Recommended | Decision |
| --- | --- | --- | --- | --- |
| 1 | **Where do CPU, memory and ports go?** | A. In sockets inside the computer. B. Each in a slot of the ship | A | **A** |
| 2 | **Where do further sensors go?** | A. The main sensor in the sensor slot, small listening ones in utility slots. B. A sensor array with 2 or 3 places on every ship. C. One sensor for each ship | A | **A** |
| 3 | **Is light slower in fights?** | A. No, real light. B. Yes | A | **A** |
| 4 | **Do pirates get the same limits?** | A. Yes. B. No, only ships with programs | A | **A** |
| 5 | **Is relic matter our sub-quantum technology?** Rare, spent by use, found by exploring | A. Yes. B. It can be bought like other equipment. C. Another idea | A | **The relic link: yes** (Chris, 2026-12-29, B-158). **Open:** the relic lens and the relic core |
| 6 | **May the AI change the program in a fight without asking?** | A. Yes, inside the limits agreed before. B. It asks each time | A | **A** |
| 7 | **What does the radar screen show far away?** Today: every ship up to 1,000,000 km, exact and at once | A. Only ships that your own sensors or your array know. B. Everything, as today | A. With B, an array is worth little | **A**, from r4 on |
| 8 | **When does the array come?** | A. In r4.1, a small release right after r4. B. In r5, with the living stories. C. Together with satellites and your own station | A | **A**, "Drones and connected sensor arrays" |
| 9 | **Can a drone be lost?** | A. Yes, others can hear it, find it and shoot it. B. No, it is safe | A. It makes the place of a drone matter | **A** |
| 10 | **Whose arrays can you link into?** (sec. 11.7) | A. Your own, a station's for a fee, and a friendly band's by a deal. B. Your own and a station's. C. Only your own | A. Friends and fees make arrays useful before you own one | **A**, "and also our own drones and satellites" |

Questions 2 to 5 were the concept's questions 1 to 4.

## 11. After r5: a sensor array that helps the ship computer

Chris, 2026-12-29: radio inside one star system comes first after the ship computer, with relays and watch drones, and "let us think about a sensor array that can help ship computers." This section is that
thought. **Decided by Chris on the same day:** it comes in r5.1, others can find and shoot a drone, and the radar screen shows only what sensors and arrays pick up. The rest is **(Proposed)** unless it names Chris.

> **In one sentence:** you leave a few drones in space, they look for other ships and send what they see by radio, and your ship's program reads it as old news from far away.

**What it gives a ship that no sensor on board can:**

| Gain | Why |
| --- | --- |
| **See without being heard** | The ship keeps its own radar off and only listens. The drones do the looking |
| **Distance without a radar** | One silent sensor knows only a direction. Two that are far apart know the place (sec. 11.2) |
| **Look behind a planet** | A drone on the other side sees what the planet hides from the ship |
| **A longer warning** | Minutes before somebody arrives, not seconds |

**What it does not give:** aim. The news is too old for that, and sec. 11.2 shows it with numbers.

### 11.1 The pieces

| Piece | What it does | First price and size |
| --- | --- | --- |
| **Sensor drone** | Looks around with an infrared tracker, and reports every 10 s. It sends nothing else, and has no program yet | 2,000 credits, 2 t in the hold |
| **Relay** | Passes reports on: farther than a drone's small radio, or around a planet | 4,000 credits, 4 t in the hold |
| **Your own station** (B-148), later | A member of the array with a much larger sensor, and a relay too | Not before B-148 |
| **The ship** | Receives. Every ship has a radio already, so no slot is needed | Nothing |

For comparison, today's radar costs 680 credits and the autopilot 1,400.

- **You put a drone down where your ship is.** It takes over the ship's orbit and stays in it. So you build the array by flying, and where you put the drones is the skill in it. Exact orbits (B-146) help.
- **At most four drones in the first array.** Two give a place. The third and fourth cover what a planet hides, and replace a lost one.
- **One drone is the hub.** It collects the reports, works out the places, and sends one list. When it is lost, the next drone takes over.
- **You can pick a drone up again,** and use it elsewhere.
- **Your satellites belong to the array too** (Chris, 2026-12-29). As Claude reads it: a satellite with a sensor is the same part as a sensor drone, left in an orbit for good, so it can come in r5.1. Satellites with
  other jobs stay in B-147, and one that you build later joins the array like a drone.

### 11.2 How exact, and how old

**How exact.** A drone sees only a direction. Two directions cross at the place of the ship. The farther the drones are apart, the better. Calculated for a lens of 30 cm and infrared light (the concept, sec. 2.2), with its whole
blur as the error, for a ship straight in front of the pair:

| Distance to the ship | Drones 1,000 km apart | 10,000 km apart | 100,000 km apart |
| --- | --- | --- | --- |
| **10,000 km** | 6 km | 0.6 km | -- |
| **100,000 km** | 575 km | 58 km | 6 km |

With one drone, `distance` is `nil`. A ship in line with both drones has a poor distance too, and that is a reason for a third.

**How old.** Light goes from the ship to the drone, and radio from there to the hub and to you, all at the speed of light. The last column is how far a ship can be from where the news puts it, if it pushes with
20 m/s2 all that time:

| Whole way | The news is old by | The ship may be off by |
| --- | --- | --- |
| **100,000 km** | 0.3 s | 1 m |
| **1,000,000 km** | 3.3 s | 110 m |
| **10,000,000 km** | 33 s | 11 km |
| **150,000,000 km**, Earth to the Sun | 8.3 min | 2,500 km |

Up to 10 s come on top, because a drone reports only every 10 s. **So near the array, the lens sets the error. Far away, the age does,** and no better lens helps against it. Better parts and good places both matter, each in its own situation.

**How the game does it.** When a drone looks, the game writes the report down with the time at which it arrives: the look, plus the whole way divided by the speed of light. Nobody sees it earlier, not on the screen and not
through the AI. The ship moves while the radio is on its way. The game ignores that, which changes the delay by less than 1% up to a speed of 3,000 km/s.

### 11.3 How a program reads it

The array has a list of its own. **It is not mixed into `tracks`**, or a program such as Careful fighter would try to attack a ship that only a drone sees.

| New word | What it means |
| --- | --- |
| **`port.array`** | How many ships of the array to read. 0 if the program says nothing, so older programs work as before |
| **`array`**, a list, nearest first | `id`, `kind`, `bearing`, `distance`, `closing`, `hostile`, `error`, `age`: 8 words each on the port, like a track |
| **`link`** | `age` of the last report, `members`, how many drones are in it, and `state` and `expected` (sec. 11.8): 4 words. All are `nil` without an array |

- **All places are given as seen from your ship, for now.** The game moves the last known place on in a straight line. `error` contains the blur, and it grows with the age.
- **`hostile` is mostly `nil`, not known.** Infrared sees a burning engine, not a name. It is true or false only if your own sensors knew this ship before, and the array has not lost it since.
- **A ship that your own sensors see too is in both lists,** with the same `id`. If it left `array`, Quiet watcher below would think that it is gone, and switch the radar off again.
- **An order needs your own eyes.** `order.attack(id)` is refused for a ship that is only in `array`. The program can warn, run, or switch its own radar on.
- **No news is news.** When `link.age` grows, a drone may be lost, or a planet is in between. A good program checks this first.

**An example, Quiet watcher.** It keeps the radar off as long as nobody comes. It tells the player, and switches the radar on, when a ship could arrive within ten minutes, or when the array is silent:

```lua
local SOON, TOO_OLD = 600, 60
local SAY = { quiet = 'Array: nobody is coming', near = 'Array: a ship is coming', blind = 'Array: no news' }
port.tracks, port.array = 0, 5

local function soonest()
  local best
  for _, a in ipairs(array) do
    if a.distance and a.closing and a.closing > 0 then
      local left = (a.distance - a.error) / a.closing
      if not best or left < best then best = left end
    end
  end
  return best
end

function look()
  local state = 'quiet'
  if not link.age or link.age > TOO_OLD then
    state = 'blind'
  else
    local left = soonest()
    if left and left < SOON then state = 'near' end
  end
  if state ~= memory.state then
    memory.state = state
    order.radar(state == 'quiet' and 'off' or 'on')
    order.tell(SAY[state])
  end
end
```

**Measured** outside the game, like the examples in sec. 5: 2.6 KB, so it fits the first computer, and at most 82, 112 and 217 steps with 1, 3 and 10 ships in the list. With made-up readings it gave the right orders in 11 situations. It has
not run in the game. `order.radar()` is new, and comes with step 5 of r5 (sec. 9).

**The first computer is fast enough for it.** With three ships, port, CPU and port out take about 1.3 s. The report itself is up to 10 s old, plus the light. So for an array the slowest step is outside the ship, and a faster computer
does not help. More drones, better places and a relay do.

### 11.4 What keeps it fair

| Limit | How it works |
| --- | --- |
| **Range of the lens** | A burning engine up to 300,000 km. A ship that only drifts, up to 3,000 km. So a pirate can still sneak in with cold engines |
| **Range of the radio** | A drone's own radio reaches 1,000,000 km. A relay reaches 1,000,000,000 km, a little beyond Jupiter from Earth |
| **Planets are in the way** | For the look and for the radio. That needs a small calculation, because the game has none that a script can use |
| **It can be heard** | A drone sends, so a ship with a warning receiver finds it from 10,000 km away. A relay from farther |
| **It can be shot** | A drone has no shield and no gun. You see only that its reports stop |
| **It is work to build** | Money, room in the hold, and the flights to put it in place |
| **One array in each star system** | With at most 10 ships in its list, the most dangerous first: those that come closer the fastest |
| **The same for others** | "If other ships have better sensors and arrays then they can see us" (Chris, 2026-12-29). Stations and bands have arrays too, with the same limits, and they see you in their area. They come with step 4 (sec. 11.6) |

**One thing must change in the game, or nobody needs an array.** Today's radar screen shows every ship up to 1,000,000 km away, at its true place and without delay (`data/pigui/modules/radar.lua:20` and `:275`). The ship's own
list ends at 100 km (`src/Sensors.cpp`). Chris decided on 2026-12-29 that from r4 on the screen shows only what your sensors, your drones and your array know. Planets and stations stay, because they are on the map. Three more places show
ships today, and the [catalog](2026-12-29-sensor-parts.md) (sec. 5.1) names them.

### 11.5 What the game can do today

Read in the code at `ac1467178`. Nothing was run in the game.

| Question | Answer |
| --- | --- |
| **Can a script put a drone into space?** | Yes, as a small ship of its own type: `Space.SpawnShipOrbit` and similar commands (`src/lua/LuaSpace.cpp:1076`). Each kind of ship is a data file, as missiles are. There is no model for a drone yet |
| **Does it stay when you jump away?** | **No.** The game throws away the whole space around you, with the ships in it, except those on the same jump, and builds the new star system (`Game::SwitchToNormalSpace` in `src/Game.cpp`) |
| **Does it keep its orbit?** | **Not a low one, at the fastest time.** One step of the game is then 167 s. Calculated outside the game with its way of moving things: 400 km above Earth the height swings by 500 km and more within 30 days, so the drone hits the ground. At 35,800 km it stays within 1% |

**So a drone is a line in a list, and only sometimes a thing in space.** The list holds its orbit, and a formula says where the drone is at any time. Only while a ship is within 1,000 km does the game put a real one there, to be seen, shot or
picked up. This solves both problems, costs almost nothing, and is saved with the game. The other captains are planned [in the same way](2026-12-29-tracks-and-captains.md) (sec. 4 there).

- **While you are in another star system, the drones wait.** The game moves ships only where you are, so there is nothing to see. When you come back, the array works again, but it cannot say who was there. That needs captains who live on
  while you are away (B-143).
- **Reports on their way are saved.** At the distance of the Sun, 10 ships with one report every 10 s are about 500 short lines.
- **At fast time** reports arrive as usual. When the program gives an order because of one, the game goes back to 1x, as for any threat.
- **Not known yet:** what the looking costs in a system with many traders, and how the array is best shown on the map.

### 11.6 When, and in which order

**Release: r5.1,** a small release right after the ship computer (Chris, 2026-12-29, then r4.1). It cannot come earlier, because it needs the programs and steps 4 and 5 of sec. 9: tracks with age and error, and the infrared tracker. It also builds the first piece of the
communication network (B-158), so mail and news between the stars can use it later.

| Step | Build | Done when |
| --- | --- | --- |
| **1. One watch drone** | Buy it, put it down, pick it up. Its reports come by radio with the real delay | It warns of a ship behind a planet, by direction only, and the window shows how old the news is |
| **2. The array** | Two to four drones, places with their error, the new words, and Quiet watcher | A ship with its radar off knows that somebody comes, and where, before the other one is within 100 km |
| **3. Relays** | Range, and the way around a planet | An array near a planet reports to a ship on the other side of the star system |
| **4. Arrays of others** | Stations and bands have arrays that see you. Links to a station's array and a friendly band's (sec. 11.7) | A new player pays a station, and sees a pirate that the ship's own radar cannot see |

**Later, each on its own:** your station as a member (B-148), drones with programs of their own (B-157), and science. For science, drones far apart can act like one very large telescope, which helps research (B-137). With
a relic link (B-158), one drone could report without delay.

### 11.7 Linking your ship into an array

Chris, 2026-12-29: "We should have a sensor array design so we can see ships if the sensor array is working for us to link into." So an array can belong to somebody else, and your ship can use it. Chris
decided on the same day: your own, with your drones and satellites, a station's for a fee, and a friendly band's by a deal. The details are **(Proposed)**.

| Whose array | Where | What it asks | What it does not show |
| --- | --- | --- | --- |
| **Yours** | Where you put the drones | Nothing | -- |
| **A station's**, to guide the traffic | Around stations of tech level 7 and more, up to 1,000,000 km from them | 100 credits for 30 days. Free from a standing of 40 with its faction, refused below -10 | Police and military ships. It says that it leaves some out |
| **A band's**, "shared eyes" | In the area of a band that has one | A deal, like those of [cs18](change-sets/cs18-alliances.md): a standing of 40, for 90 days | Its own ships, unless you have the deal of mutual help |

**How it goes:**

1. **You arrive.** Your ship hears which arrays are there: yours by itself, a station's because it says so, a band's only with the deal.
2. **You or the AI ask to link.** The fee is shown first, and it counts as spending for the AI's rules. The request and the answer travel at the speed of light, so far away it takes minutes.
3. **You receive a key, and from then on you only listen.** The ship can go silent.
4. **Your own array and one other can be linked at the same time.** A ship that both see is shown once, with the smaller error. That is how two arrays are connected.

**What a link gives away:** the owner knows that you are here, and where you were when you asked. A ship with a warning receiver hears the request from 10,000 km away. So asking a station for help is a choice, not only a fee. Your own drones ask nothing.

**A link ends** when its time is over, when you leave the star system, or when the owner no longer trusts you: after an attack on one of theirs, at once.

### 11.8 Is it working?

You and the AI see five states. **The game says what is missing, and gives a reason only when your side could know it.**

| State | When | What you notice |
| --- | --- | --- |
| **Working** | All members report | Normal age and error |
| **Weak** | A member is missing, but at least one reports | Larger errors. With only one left, directions without a distance |
| **Jammed** | Noise on the radio: fewer than half of the reports arrive. Not before a jammer exists in the game | The news gets old, and jumps. The drones know the direction of the noise |
| **Silent** | Three reports in a row are missing, so at least 30 s | The last picture stays, its circles grow, and it is gone after 2 min |
| **Not linked** | No array here, no key, or too far away | Nothing |

**The reasons that your side can know:**

- **A planet is in between.** The orbits are known, so the game says when the drone comes back: "silent, back in 14 min".
- **Somebody was there.** If the last reports of a drone showed a ship coming closer, it says so: "silent for 4 min, a ship was near". That is a hint, not a proof.
- **Otherwise "silent, reason unknown".** You have to fly there and look.

```text
ARRAY   Mars watch    WEAK, 2 of 3    news 12 s old
drone 1   working, hub         drone 3   silent for 4 min, a ship was near
drone 2   working              4 ships are known only through the array
```

- **When the state changes,** you get one line, and the AI's wait ends, as with other events. The drones and their states are also on the map of the star system.
- **A program reads it too.** `link` gets two more words: `state`, one of the five in small letters, and `expected`, how many members there should be. A better Quiet watcher treats `weak` as a warning, because a drone that falls silent may be the first
  sign of an attack.
- **How such ships look on the radar screen** is in the [catalog of sensor parts](2026-12-29-sensor-parts.md), sec. 5.2: a hollow mark, in a circle as large as the error, with its age.

## 12. Drones: small ships without a crew

> **Chris, 2026-12-30:** "Like missiles, do you suggest the same design for drones?" And: "Or is a drone just a small ship design?"

**(Proposed) A drone is a small ship without a crew.** It has a data file, slots, a hold, fuel, the same physics as every ship, and a small ship computer that runs one program. Only the bay and the launch come from the missiles. The releases stay as they are: the sensor drone in r5.1 (B-162), collector drones (B-219) and drones that you program (B-157) without a release.

### 12.1 Why not a missile

Read in the code at `bb2edd898`. Nothing was run in the game.

| | A missile today (`src/Missile.cpp`) | So a drone |
| --- | --- | --- |
| **What it is in the code** | A kind of object of its own, not a `Ship`. It shares the data files, the engine and the fuel | Is a `Ship` |
| **Orders** | One: fly into the target | Needs the orders of a ship: fly to a place, enter an orbit, catch a piece. Scripts have all three |
| **When something touches it** | It explodes, also at a gentle touch | Would explode in its own bay |
| **When its ship is lost** | It explodes | Stays, and others can find it |
| **Slots, hold, computer** | None | Needs them |
| **ECM** | Can destroy it | Is safe, because ECM looks only for missiles |

### 12.2 What can be shared

| From | What |
| --- | --- |
| **Missiles** | Slots with a size, and racks and bays that give slots (`data/modules/Equipment/Weapons.lua`). The way of launching: take the part out of its slot, put the craft into space in front of and below the ship, 40 m/s faster than the ship. A drone should leave more slowly |
| **The escape pod** (cs29) | A `Ship` with the tag `static` in its data file. Such a ship is not for sale, is not used for traders or pirates, and does not set off the alarm "a ship is near". That alarm limits time to 10x, so without the tag your own drone would slow you down |
| **Mining** (cs32, cs52) | `AICatch` flies any ship gently into a rock, and a ship with a scoop and room in its hold takes it at up to 20 m/s. So a collector drone could use what is there |

### 12.3 What is missing

1. **The way back in.** Ships dock only at stations. (Proposed) The drone flies to its ship and stops near the bay. At less than 2 m/s it becomes a part in the slot again, with its fuel, damage and load. No moving doors at first.
2. **A missile in its rack cannot be seen,** and neither can any other part (B-335, [issue 302](https://github.com/mrchriswanderson/pioneer/issues/302)). A drone in its bay needs that work first. In space it needs a model of its own.
3. **A part with a state.** Fuel, damage, program and load must stay with the drone while it is in the bay. [Spare parts](2026-12-30-spare-parts.md) (B-312) need the same.
4. **A lasting id** (B-330), so that you know which one you lost.
5. **No crew.** Every `Ship` turns as gently as a crew can stand (cs16). A drone may turn faster, so the code must know that nobody is on board.
6. **A jump.** Everything in space is gone when the ship leaves the star system. The game must ask first: "Two drones are still outside." What stays behind is a line in the list (sec. 11.5).

### 12.4 The bay

| | (Proposed) |
| --- | --- |
| **Slot** | A type of its own, `drone_bay`, with a size. Not a missile rack: that one only lets go. The DSMiner has a slot `vehicle_bay` for a shuttle already, and nothing in the game fits into it. It could take larger drones |
| **Size** | By the drone's mass, as for missiles, where size 3 is 0.5 t and size 4 is 1 t. A collector of 0.5 t is as heavy as a missile of size 3. A sensor drone of 2 t is heavier than every missile |
| **In the bay** | It gets fuel from the ship's tank, and programs from the ship computer. Repairs need spare parts |
| **Without a bay** | A sensor drone can still be carried in the hold and put down, as in sec. 11.1 |

### 12.5 The kinds

| Kind | What it does | Needs |
| --- | --- | --- |
| **1. Watch drone** | Sees farther for you (sec. 11) | r5.1 |
| **2. Collector** (B-219) | Picks up rocks while you keep shooting | A bay, a hold, a scoop. A rock of 1 t doubles or triples its mass, so it flies back slowly |
| **3. Repair drone** | Works on the hull in space | Spare parts, and staying close to a hull without a crash |

**The program:** one for each drone, from the same library as for the ship, with fewer words. It flies alone. The ship can only say "go", "come back" and "stop", and only while the radio reaches it. Without radio it finishes its job and comes back to where it left the ship.

### 12.6 Does the code speak against it?

**Not for a few drones.** The game moves every object in the star system 60 times a second, so each drone costs as much as any other small ship. There is no fixed limit. Two things keep it low:

- **No radar on a drone that does not need one.** Ships with a radar look at all others near them, and that work grows fastest with many ships.
- **A drone that only waits is a line in a list,** not a thing in space (sec. 11.5).

How many ships fit was not measured yet. A measurement is planned. **Until then (Proposed): at most four drones outside for each ship,** and swarms wait for the numbers.

## History

| When | What |
| --- | --- |
| 2026-12-31 | The computer moves from r4 to r5, and the array from r4.1 to r5.1 (Chris moved the computer; the array follows it). Older rows and the questions in sec. 10 keep the release of their day. |
| 2026-12-31 | Sec. 5.10: flying to points at a low speed, and reading how far the walls are (Chris). The words are a proposal. |
| 2026-12-31 | Chris: programs get simple, slow moves in r4, the same ones as the AI copilot in r3.2. Sec. 5.10 is new, and its details are a proposal. This changes "decisions first, steering later" for these moves only. |
| 2026-12-30 | New: sec. 12, drones as small ships without a crew (Chris asked). A proposal, no release is changed. |
| 2026-12-30 | New: sec. 5.9, devices and the autopilot, and sec. 9.1, testing by playing. Chris asked for both. The details are a proposal. |
| 2026-12-30 | Sec. 5.6: three ways to save a spot (Chris named them). The order and the keys are a proposal. |
| 2026-12-30 | Sec. 5.6: a place can have a size (Chris). New as a proposal: `ship.position`, `ship.ground`, and meters for places, as for every other distance of a program. |
| 2026-12-30 | Sec. 5.6: records can hold short lists, such as a position (Chris). `db.near` and the rule that a position turns with its body are a proposal. |
| 2026-12-30 | Chris: the database comes in r4, as a simple store with a type and a key. Sec. 5.6 is new, with measured look-ups and three questions. A program may sell what it mined and buy fuel up to an agreed sum. |
| 2026-12-30 | New: programs with modules and a Computer panel, sec. 5.8 (Chris asked for it). The details are a proposal, in a [draft](2026-12-30-program-modules.md) of their own. |
| 2026-12-30 | New: a program that watches the warp, sec. 5.7 (Chris asked for it). The details and the release are a proposal. |
| 2026-12-29 | Sec. 5.6: the records are lost with the ship, unless there is a backup. An escape pod with a backup port keeps them (Chris). |
| 2026-12-29 | New: a database in the ship computer, sec. 5.6 (Chris wants it). The details and the release are a proposal. |
| 2026-12-29 | Chris decided question 10: your own array with drones and satellites, a station's for a fee, and a friendly band's by a deal. |
| 2026-12-29 | Chris decided questions 7 to 9: the radar screen shows only what sensors pick up, arrays come in r4.1, and drones can be shot. New: linking into an array (sec. 11.7), its state (sec. 11.8), and the [catalog of sensor parts](2026-12-29-sensor-parts.md), with a ping scanner and cloaks. |
| 2026-12-29 | New: a sensor array for the time after r4, sec. 11, after Chris asked for one. A proposal, with questions 7 to 9 in sec. 10. The relic link is decided (Chris). |
| 2026-12-29 | Sec. 5.5 fits the mining of r3 now (cs32): one shot for each command, and the stops in a script of the game, not in the autopilot. |
| 2026-12-29 | New: programs mine too, sec. 5.5 (Chris). The words and the example are a proposal. |
| 2026-12-29 | New: the program library, sec. 5.4 (Chris said yes to it for r4). The details are a proposal. |
| 2026-12-29 | Chris decided five of the six questions in sec. 10. Relic matter stays open. |
| 2026-12-29 | First version. It joins the sensor concept and the computer design, after Chris chose Lua, decisions first, a chain of parts, and a slow first computer with one program. |
