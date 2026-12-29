---
name: 2026-12-29-ship-computer-and-sensors
description: The one draft design for r4 -- sensors, ports, CPU and memory as a chain, programs in Lua shut in a closed room, the program library, the manual for AI agents, and the order of work. Read it before any work on B-040, B-041, B-042, B-043, B-145 or B-150.
metadata:
  status: draft -- the main choices are made (Chris, 2026-12-29); only relic matter is open
  owner: Chris
  written: 2026-12-29
---

# The ship computer and its sensors

**What this is.** The design for r4 of the [backlog](backlog.md): B-040, B-041, B-042, B-043, B-145 and B-150 in one document. It replaces the
[design of 2026-12-26](2026-12-26-ship-computer-design.md). The [sensor concept](2026-12-26-sensors-and-ship-computer.md), "the concept" here, stays the place
for physics, the list of sensors and relic matter. **What this is not:** code. Everything marked **(Proposed)** is Claude's and can change.

> **In one sentence:** the AI writes a short Lua program, and how fast the ship reacts depends on a chain: the sensor looks, a port reads, the CPU
> thinks, and a port sends the order. The slowest part is the one worth buying.

> **The core principle (Chris, 2026-12-29): the AI is not fast enough to think and fly.** So the AI writes the code, or provides a program almost in real time. The human
> can think and react in real time. The program flies in between. Sec. 1.1 says what follows from it.

| Question | Answer |
| --- | --- |
| **What did Chris decide?** | Lua, decisions before steering, a chain of parts, and a slow first computer with one program. Then where parts and sensors go, real light, equal limits for pirates, and program changes in a fight (sec. 1) |
| **How do pirates think today?** | Short Lua scripts decide whom to attack. One C++ autopilot flies the fight, with perfect eyes (sec. 2) |
| **How fast is the first computer?** | It reacts at most 1.8 s after something happens. The best parts for every ship make that 0.5 s (sec. 3) |
| **Do the parts fit the ships?** | Yes, all 27, if they sit inside the computer (sec. 4) |
| **Is Lua safe enough?** | In our test a closed room stopped all 13 bad programs. The game's own Lua rules did not (sec. 6) |
| **What is the first thing to play?** | One practice fight, flown by the computer that comes with the ship (sec. 9) |
| **Can the AI change a program in a fight?** | Yes. The old one keeps running until the new one is ready (sec. 5.3) |
| **Is a program lost with the ship?** | No. A library on the player's Mac keeps every program, outside the saved game (sec. 5.4) |
| **Can a program mine?** | Yes. It chooses the piece and when to stop, and the autopilot aims and catches (sec. 5.5) |
| **What is still open?** | Only relic matter, and it can wait (sec. 10) |

## 1. What is decided

Chris, 2026-12-29:

| Question | Decision |
| --- | --- |
| **How are programs written?** | In a scripting language, Lua. AI agents write the programs, so they need the full rules |
| **What does a program control in r4?** | Decisions, such as attack, run, jam missiles or dock. Steering, thrusters and guns come later |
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
- **So a program of r4 sits in the upper layer**, where the pirates' scripts are. It decides when to fight, whom, and when to run. The autopilot still flies.

## 3. The chain

### 3.1 Four steps, each with its own delay

```text
sensor looks  ->  port reads  ->  CPU thinks  ->  port sends  ->  autopilot, ECM, drive
   1.0 s            0.3 s           0.3 s           0.2 s            at most 1.8 s
```

| Step | Delay | What makes it longer |
| --- | --- | --- |
| **1. Sensor** | Up to one scan. Something that happens just after a look waits for the next one | A slow sensor |
| **2. Port in** | Words to read, divided by words in a second. The own ship is 8 words, and each track 8 more | Following many ships |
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

- **All radars are size 1**, because 22 of 27 ships have no larger sensor slot. A larger sensor sees farther or sharper, and is not quicker.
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
| **`ship`** | `hull`, `shields`, `fuel`, `gun_heat`, `attacked`, `missile_near`, `time`, `hold_free` |
| **`tracks`**, a list | `id`, `hostile`, `kind`, `bearing`, `distance`, `closing`, `hull`, `shields`, `error`, `age` |
| **`pieces`**, a list, for mining (sec. 5.5) | `id`, `good`, `distance`, `closing` |
| **`order`** | `attack(id)`, `escape()`, `hold()`, `ecm()`, `dock()`, `jump_away()`, `tell(text)`, `mine()`, `collect(id)` |
| **`port`** | `tracks`: how many ships to read. `pieces`: how many loose pieces, 0 if the program says nothing |
| **`memory`** | Whatever it wants to keep |
| **From Lua** | `if`, loops, functions, tables, `ipairs`, `pairs`, `type`, `tostring`, `tonumber`, simple `math`, `table.insert`, `table.remove` |

**What stays as today:**

- `hostile` is a ship that has hit us, or one that the player named. An order against any other ship is refused, so no program attacks a peaceful one.
- When the AI arms a program that may attack, the game asks the player, as with today's standing order.
- **Take controls** stops it at once. The program stays loaded, and flies again only when it is armed again.
- A program cannot spend money, take missions, change settings, or use files or the network. It cannot see the library either: the game reads and writes it.
- At fast time a program only watches. When a threat appears, the game goes back to 1x before the program acts.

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

**Not the same as a captain's memory** (B-080, r6). That one holds what happened in one game, its space is limited, and it can be lost or stolen. The library holds only programs and how they did, and has no such limits.

### 5.5 Mining by program

Chris decided on 2026-12-29 that programs mine too: "the AI Agent needs to have it work with it." The details are **(Proposed)**.

**How mining works in the game.** A mining cannon breaks pieces off the ground of an asteroid, and only there. Each piece flies away at 100 to 200 m/s, and a ship with a cargo scoop catches it by touching it.
r3 has two flight commands for it, which decide nothing ([cs32](change-sets/cs32-ai-mining.md)). **The orders of r4 use the same two**, so there is only one piece of code that flies:

| Command of r3 | What it does |
| --- | --- |
| `Ship:AIShootGround(asteroid)` | Flies to 1,500 m above the ground, fires **one** shot, and ends when it has hit |
| `Ship:AICatch(piece)` | Flies into the piece, and ends when it is gone |

In r3 the script `data/modules/AIBridge/Mining.lua` decides. In r4 the program does, and a part of that script stays between the program and the ship:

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

**Where a program gets its stops.** The two flight commands have none: they do not watch the fuel, the hold or an enemy. In r3 the stops are in `Mining.lua`, together with its decisions. For r4 they move into the
mining watch, and both use it: the AI's `mine` order of r3, and `order.mine()` and `order.collect()`. So a program that forgets them is still safe. The watch ends the mining, and the ship hovers, when

- the hold is full, or 25% of the fuel is left,
- there is shooting near the ship, or a station within 60 km, because weapons are a crime within 50,
- or six shots in a row break nothing.

It also keeps the time at 1x near the ground. The program goes on after such a stop, so it can still run from an attack. The player and the AI are told the reason, and `mine()` is refused until it is gone.

| Different from r3 | r3 | A program in r4 |
| --- | --- | --- |
| **Which piece** | Always the nearest | Its own choice. The example takes the most valuable |
| **Rubbish** | Always left behind | Its own choice. The example leaves it, and carbon ore too |
| **When the hold is full** | The order ends | The mining ends too, but the program goes on, and can decide what comes next |

**What it earns** (cs32, sec. 3): one hold of 16 t was filled in about 7 minutes, 22 s for each shot, and was worth about $600. By calculation, an hour of pure mining in good ground brings about $17,000 to a ship with
a large hold. The flights to sell it are not measured. A program never gets tired, so if this is too much, the game has to change and not the program.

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

- **Aiming.** In r4 the autopilot aims, not the program. "Aiming stays with programs and sensors" therefore means: **the autopilot has to aim at the track, not at the true ship.** Until it does (step 4 below),
  a better sensor gives quicker decisions, but no better aim.
- **Pirates.** They look 60 times a second and without error. Once the player has a chain, that is a large advantage. In step 4 they get the same radars and delays (Chris, 2026-12-29). They do not need programs for that.
- **A relic core** that is only a faster CPU would gain little, as sec. 3.2 shows. Better: for one look, the whole chain has no delay (Proposed).

## 9. The order of work

| Step | Build | Done when |
| --- | --- | --- |
| **1. The first piece to play** | The first computer, with today's radar and the whole chain. The closed room, **Careful fighter**, the small window. Only in practice fights | Chris starts a practice fight, the program fights and runs by itself, and the window says why and how late |
| **2. AI programs** | The manual, `pioneer_computer`, saving a game, changing a program in flight, the library, mining, the fixes for Lua. Then also outside practice, and programs from others | An AI changes the program during a fight, the old one flies until then, and the ship fights differently. In a new game, the AI loads that program from the library. A program fills the hold with ore and stops |
| **3. Parts to buy** | Marks 2 to 4 and the two faster radars | The slowest step is replaced, and the window shows the gain. The same program wins more often, over about 60 fights on each side |
| **4. Equal limits** | The autopilot of all ships aims at tracks with age and error | A pirate loses a ship that flies behind a moon |
| **5. A second kind of sensor** | Infrared tracker and radar warning receiver, radar on, off and one pulse | A ship with its radar off surprises one that has its radar on |

**Step 1 is small on purpose:** no shop, no AI, no saving. It answers the most important question first: does a reaction of 1.8 s feel right?

**After r4:** steering, thrusters and guns by program. That needs new C++, because no script can turn a ship or fire its guns today. Then learning modules (B-044) and the relic devices.

**Not known yet:**

- Whether the equipment screens show sockets inside a computer well. Missile racks sit outside a ship, and this is inside.
- Whether an autopilot in an old saved game gets its sockets when it is loaded.
- How much better the best parts win. If nobody notices, the numbers are wrong.
- What it costs to keep tracks for many ships. Today only the player's ship has a list.

## 10. To decide

Chris decided questions 1 to 4 and 6 on 2026-12-29, all as recommended. One is open, and it can wait until the end of r4:

| # | Question | Options | Recommended | Decision |
| --- | --- | --- | --- | --- |
| 1 | **Where do CPU, memory and ports go?** | A. In sockets inside the computer. B. Each in a slot of the ship | A | **A** |
| 2 | **Where do further sensors go?** | A. The main sensor in the sensor slot, small listening ones in utility slots. B. A sensor array with 2 or 3 places on every ship. C. One sensor for each ship | A | **A** |
| 3 | **Is light slower in fights?** | A. No, real light. B. Yes | A | **A** |
| 4 | **Do pirates get the same limits?** | A. Yes. B. No, only ships with programs | A | **A** |
| 5 | **Is relic matter our sub-quantum technology?** Rare, spent by use, found by exploring | A. Yes. B. It can be bought like other equipment. C. Another idea | A | **Open** |
| 6 | **May the AI change the program in a fight without asking?** | A. Yes, inside the limits agreed before. B. It asks each time | A | **A** |

Questions 2 to 5 were the concept's questions 1 to 4.

## History

| When | What |
| --- | --- |
| 2026-12-29 | Sec. 5.5 fits the mining of r3 now (cs32): one shot for each command, and the stops in a script of the game, not in the autopilot. |
| 2026-12-29 | New: programs mine too, sec. 5.5 (Chris). The words and the example are a proposal. |
| 2026-12-29 | New: the program library, sec. 5.4 (Chris said yes to it for r4). The details are a proposal. |
| 2026-12-29 | Chris decided five of the six questions in sec. 10. Relic matter stays open. |
| 2026-12-29 | First version. It joins the sensor concept and the computer design, after Chris chose Lua, decisions first, a chain of parts, and a slow first computer with one program. |
