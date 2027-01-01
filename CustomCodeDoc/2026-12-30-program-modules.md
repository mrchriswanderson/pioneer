---
name: 2026-12-30-program-modules
description: Programs of the ship computer that are made of modules, how modules start each other, what the closed room needs for it, the storage and the database, the Computer panel, and a mining program with ten modules as the example. Read it before any work on B-286, on the panel, or on a mining program.
metadata:
  status: draft -- a proposal. The example ran outside the game, nothing is built in the game
  owner: Chris
  written: 2026-12-30
---

# Programs with modules, and the Computer panel

> **Moved on 2026-12-31 (Chris):** the ship computer and all its programs come in **r5**, not r4. The questions in sec. 7 keep the release of their day.

**What this is.** How one program gets several parts that can be chosen and can start each other (B-286, [issue 226](https://github.com/mrchriswanderson/pioneer/issues/226)). It adds to the [ship computer design](2026-12-29-ship-computer-and-sensors.md), "the design" here.
**What this is not:** built. Everything is **(Proposed)** by Claude, except the words of Chris.

> **Chris, 2026-12-30:** "I am thinking that we allow for programs that can execute modules in the code, so we can have a full program and a menu for the modules so we do not need to load up each time. So it would have a database and program and the programs have sub programs that can run, or run
> other subprograms." And: "Also I think we need a Computer panel so these subprograms can be selected."

| Question | Answer |
| --- | --- |
| **Does it work?** | Yes, outside the game. A mining program with ten modules flew two rounds with made-up rocks and sold 32 t (sec. 5) |
| **What is new for a program?** | Three words: `run`, `done` and `switch` (sec. 2) |
| **Does it fit into the first computer?** | One module at a time does. Filling the hold by itself needs 6 KB, the whole trip 8 to 9 KB, and the first computer has 4 (sec. 3) |
| **What does the player see?** | A panel with the modules, what runs now, and why (sec. 4) |
| **What waits for Chris?** | Whether the ground gets rich and poor spots (sec. 7, question 4). The database has three of its own ([design](2026-12-29-ship-computer-and-sensors.md) sec. 5.6) |

## 1. How it is today

In the first version (cs28, cs43, [PR 53](https://github.com/mrchriswanderson/pioneer/pull/53), not merged) a program is one text with one function, `look()`. The game calls it each time the radar has looked, up to four times a second. It reads `ship` and `tracks`, gives an order such as
`order.attack(id)`, and keeps notes in `memory`. Another job needs another program, and that replaces the first one.

## 2. Modules

**A program is one text file, as before.** Lines that begin with `--@` divide it. They are comments for Lua. The game reads them for the menu, and they need no memory.

| Line | What it means |
| --- | --- |
| `--@ program miner: ...` | The name of the program, and one sentence for the menu |
| `--@ first trip` | The module that starts when nobody chooses one |
| `--@ always guard` | It looks first, at every look, whatever else runs. Only for safety |
| `--@ module collect: ...` | Here a module begins, with its sentence for the menu |
| `--@ set heavy = 10 (1 to 100): ...` | A setting that the player or the AI can change. The module reads `set.heavy` |

**Every module has a `look()` of its own.** Only the one that was started last looks. The ones that started it wait.

| Word | What it does |
| --- | --- |
| **`run('collect')`** | Starts another module, and waits for it |
| **`done()`, `done('failed')`** | Ends this module. The one that started it goes on and finds the answer in `result` |
| **`switch('flee')`** | Ends all that run, and starts this one. For `guard` |
| **`memory`** | Belongs to the module, begins empty at each start, and is gone at the end |
| **`shared`** | Belongs to the program. All its modules read and write it, and it is saved with the game |
| **`job`** | What became of the last order of this module: `nil`, `'going'`, `'done'` or `'refused'` |

- **Why `run` is no normal call:** collecting takes minutes, but a look has to end at once. So the computer remembers who waits for whom, and that list is saved with the game.
- **A new module looks at once,** at the same readings. So a change costs no second.
- **`'done'` comes only with readings that are newer than the end of the order.** Without that, `shoot` ends before the radar has seen the new rocks.

### 2.1 What the closed room needs

| Rule | Why |
| --- | --- |
| **One limit of 2,000 steps for a look,** all modules together | Else ten modules would think ten times as long |
| **A module that runs or waits cannot be started again** | No calling in circles |
| **At most 8 modules wait for each other** | The list stays short |
| **At most 12 changes in one look,** then the look counts as failed | Two modules that start each other for ever stop at once, with a message |
| **Only one of `run`, `done` and `switch` in a look** of a module | It is always clear what comes next |
| **Each module has names of its own** | A module from somebody else cannot change the variables of another one. Only `shared` is common |
| **`order`, `math` and `table` cannot be changed** | Else one module could take the orders away from all others |
| **A failure names the module and the line** | "collect, line 12". Three in a row switch the program off, as today |

**Tried outside the game,** with the closed room of cs28, extended for this: 11 small bad programs. Nine were stopped with the right message, such as circles, a chain of 9 modules, an endless loop, and one that takes an order away. In the other two, one module tried to reach or spoil what belongs to
another one, and could not.

## 3. Memory, storage and the database

**Measured,** with the example of sec. 5. An empty module needs about 0.5 KB by itself, so ten tiny modules cost more than three good ones.

| What runs | Memory |
| --- | --- |
| **One module and `guard`**, such as `collect` | 2.3 to 3.8 KB |
| **`fill`**, which starts `collect`, `clean` and `shoot` | 5.6 KB |
| **`trip`**, the whole round | 7.5 KB, and 8.5 KB with an attack |
| **All ten at once in the memory** | 14.4 KB |

**The room must not count its own tables.** The first trial did: two of them double in size at some point, and then a program seems to need up to 1.7 KB more without having changed. The room of cs28 measures in the same way and needs the same correction.

**So the modules that do not run wait in a storage.** The computer brings a module into the memory when it starts, and clears it away when it ends. Then the size of the computer decides **how much works together**, and not how much it can do:

| Computer | What it can do with this program |
| --- | --- |
| **Mark 1**, now planned with 4 KB | One module at a time, chosen in the panel. **6 KB (Proposed)** instead, so that it fills the hold by itself |
| **Mark 2**, 12 KB | The whole trip |
| **Mark 3 and 4** | Large programs, or several modules that watch |

- **Bringing one in takes time:** at 4 KB of text in a second (a first guess), at most 0.3 s for all changes in one look. The slowest order left 1.8 s after the look. For mining that is enough. In a fight it is late, so **a fighting program stays small and in one piece.**
- **The storage is the fifth socket** that the design already has for the database (sec. 5.6 there). It now needs room for programs too. First guess for a Mark 1: 16 KB, for some programs like this one and some records.
- **Programs still come in through the port,** once, 1 s for each KB. This one has 3 KB of text. After that there is no loading by hand, and that is the wish of Chris.

**The database (B-202) stands beside the programs,** in the same storage. All modules read and write it with `db.get`, `db.find` and `db.put` (sec. 5.6 of the design). It is larger than `shared`, and outlives the program:

| | Belongs to | Example |
| --- | --- | --- |
| **`memory`** | One module, while it runs | "The third step" |
| **`shared`** | One program | "This round only the best goods" |
| **`db`** | The ship, for all programs and the AI | "At Amalthea 60 t of ore float around", "This ship attacked us before" |

Ships are only one type of record. For mining the types `place` and `price` matter: the ore that waits at a moon (B-280), and the station that pays most.

## 4. The Computer panel

It grows out of the small window of cs28, and opens on the flight screen and in a station.

```text
+- Ship computer, Mark 2 -------------- memory 5.7 of 12 KB -+
| MINER, by the AI                              [ STOP ]     |
|                                                            |
| Runs now:  Fill the hold  >  Catch the loose ore           |
| Does:      catches 3 t of metal alloys, 420 m away         |
|                                                            |
| [Start]  Round after round: fly, fill, fly back, sell      |
| [Start]  Fly to the asteroid       [Amalthea]              |
| [Start]  Fill the hold                                     |
|   runs   Catch the loose ore       heavier than [10] t     |
| [Start]  Shoot the rubbish         within [2000] m         |
| [Start]  One shot at the ground                            |
| [Start]  Fly to the station        [Ganymede High]         |
| [Start]  Sell what was mined       not in a station        |
|                                                            |
| [Save this place]                  3 places saved          |
|                                                            |
| Always on: Watches for an attack                           |
| Other programs: Careful fighter  [Choose]                  |
| Last: 12:04  a shot was refused, a station is near         |
+------------------------------------------------------------+
```

- **Start** on a module ends what runs now and starts that one. **Stop** ends the program, and the ship keeps still. **Take controls** works as today.
- **What cannot start says why,** in words: "needs a mining cannon", or "needs 8 KB of memory". The game finds that out from the words of the module and of those that it can start ([design](2026-12-29-ship-computer-and-sensors.md) sec. 5.9).
- **A setting** counts from the next look on. The game keeps it inside the limits that its line gives.
- **The agreed limits** of the design (sec. 5.3 there) hold for all modules. A module that wants more than the player agreed to does not start.
- **The AI has the same,** no more and no less: `pioneer_computer` gets `modules`, `run`, `stop` and `set`. What it does there is seen in the panel.
- **The delays** of the parts, which the window of cs28 shows, move to a second page.

## 5. The example: mining

It uses the mining of r3.2, which collects, breaks and cleans ([cs52](change-sets/cs52-real-rocks.md)). It takes the place of the example in sec. 5.5 of the design, where one order meant shot after shot:

| Order | What it does | The game has it |
| --- | --- | --- |
| **`order.mine()`** | **One** shot at the ground | `AIShootGround` |
| **`order.collect(id)`** | Catches a rock gently | `AICatch` |
| **`order.crack(id)`** | Shoots a rock. Small rubbish turns into dust. It is not called `break`, because that is a word of Lua | `AIBreak` |
| **`order.go(place)`, `order.dock(station)`** | The autopilot flies there | Yes, for the AI |
| **`order.sell()`** | Sells what was mined, at the station where the ship is | Selling, for the AI. New: only mined goods |

New to read: `pieces` with `id`, `good`, `tons` and `distance`, and `ship.near`, `ship.docked` and `ship.hold_free`.

```lua
--@ program miner: Fills the hold at an asteroid, brings it to a station and sells it
--@ first trip
--@ always guard

--@ module guard: Watches for an attack
function look()
  if ship.attacked and not shared.fled then
    shared.fled = true
    switch('flee', 'we are under attack')
  end
end

--@ module flee: Run from an attack, then stop
function look()
  if not job then order.escape('the cargo is not worth the ship')
  elseif not ship.attacked then done() end
end

--@ module trip: Round after round: fly there, fill the hold, fly back, sell
--@ set rounds = 2 (1 to 20): how many times
local STEPS = { 'approach', 'fill', 'leave', 'sell' }
function look()
  if result == 'failed' then return done('failed') end
  memory.step = (memory.step or 0) + 1
  if memory.step > #STEPS then
    memory.step, memory.round = 1, (memory.round or 1) + 1
    shared.best = not shared.best
    if memory.round > set.rounds then return done() end
  end
  run(STEPS[memory.step])
end

--@ module approach: Fly to the asteroid
--@ set place = "Amalthea, Sol": where to mine
function look()
  if ship.near == set.place then done()
  elseif not job then order.go(set.place)
  elseif job == 'refused' then done('failed') end
end

--@ module fill: Fill the hold: collect, clean up, shoot, and again
local NEXT = { collect = 'clean', clean = 'shoot', shoot = 'collect' }
function look()
  if ship.hold_free < 1 or result == 'failed' then return done() end
  memory.now = NEXT[memory.now or 'shoot']
  run(memory.now)
end

--@ module collect: Catch the loose ore, the best first
--@ set heavy = 10 (1 to 100): break rocks with more tons than this
local WORTH = { precious_metals = 4, metal_alloys = 3, metal_ore = 2, carbon_ore = 1 }
function look()
  if job == 'going' then return end
  if ship.hold_free < 1 then return done() end
  local least, pick = shared.best and 3 or 1
  for _, p in ipairs(pieces) do
    local worth = WORTH[p.good] or 0
    if worth >= least and (not pick or worth > WORTH[pick.good]) then pick = p end
  end
  if not pick then done()
  elseif pick.tons > ship.hold_free or pick.tons > set.heavy then order.crack(pick.id)
  else order.collect(pick.id) end
end

--@ module clean: Shoot the rubbish near the ship
--@ set within = 2000 (0 to 5000): meters
function look()
  if job == 'going' then return end
  for _, p in ipairs(pieces) do
    if p.good == 'rubbish' and p.distance < set.within then return order.crack(p.id) end
  end
  done()
end

--@ module shoot: One shot at the ground
function look()
  if not job then order.mine()
  elseif job == 'done' then done()
  elseif job == 'refused' then done('failed') end
end

--@ module leave: Fly to the station and dock
--@ set station = "Ganymede High, Sol": where to sell
function look()
  if ship.docked == set.station then done()
  elseif not job then order.dock(set.station)
  elseif job == 'refused' then done('failed') end
end

--@ module sell: Sell what was mined
function look()
  if not job then order.sell()
  elseif job == 'done' then done()
  elseif job == 'refused' then done('failed') end
end
```

**How it runs** (made-up rocks, a hold of 16 t, `fill` alone):

| Seconds | Runs now | Order |
| --- | --- | --- |
| 1 | fill > shoot | `mine` |
| 11 | fill > clean | `crack` a rock of rubbish |
| 19 | fill > shoot | `mine` |
| 28 | fill > collect | `crack` a rock that is too heavy |
| 35, 42 | fill > collect | `collect` two rocks |
| 49 | fill > collect | `crack` another one |
| 56 | fill > collect | `collect` it. The hold is full |

| Tried | Result |
| --- | --- |
| **Two rounds** | 32 t sold, 11 shots. At most 189 steps in a look, and 7 changes of module |
| **Six rounds** | 96 t sold, 31 shots, at most 214 steps |
| **An attack in the middle of the mining** | `guard` switches to `flee`, and the order to run leaves 0.6 s after the look. When the attack is over, nothing runs any more |

**Mining in turns (B-280):** a round takes all ore that floats there, and the next one keeps only precious metals and alloys. That is `shared.best`: one line in `trip`, and one in `collect`.

**What is not shown by this:** the rocks, the flights and their times are made up, and the test answers for the ship. It has not mined anything in the game. The speed of the storage is a guess.

**What stays outside the program:** the stops of the mining watch (sec. 5.5 of the design), for low fuel, a station that is too near, and a line of fire that is not free. A module gets `'refused'`, and cannot get around them.

**Flights between a moon and a station can take days,** so the player speeds time up. The computer waits at fast time, and goes on when the autopilot has arrived and time runs at 1x. Rules for the warp are sec. 5.7 of the design (B-236).

### 5.1 A scout that finds good spots

**(Proposed).** Chris asked for "a program to find options and insert them" into the database. One more module of the mining program: it shoots at several spots of a moon, counts the rocks with metal, and saves the good spots ([design](2026-12-29-ship-computer-and-sensors.md) sec. 5.6). It uses the module `shoot` for that.

```lua
--@ module scout: Try some spots on this moon, and save the good ones
--@ set spots = 4 (2 to 12): how many
--@ set shots = 5 (1 to 5): test shots at each spot
--@ set apart = 20 (5 to 90): degrees from one spot to the next
--@ set good = 50 (0 to 100): save a spot from so many percent of rocks with metal
local METAL = { precious_metals = true, metal_alloys = true, metal_ore = true }
port.pieces = 15

local function next_spot(p, degrees)
  local a = degrees * math.pi / 180
  local c, s = math.cos(a), math.sin(a)
  return { p[1] * c - p[2] * s, p[1] * s + p[2] * c, p[3] }
end

local function key_here()
  local here = db.near('place', 2000)[1]
  if here then return here.key end
  local n = 1
  while db.get('place', ship.near .. ' ' .. n) do n = n + 1 end
  return ship.near .. ' ' .. n
end

function look()
  if job == 'going' then return end
  if job == 'refused' or result == 'failed' or not ship.ground then return done('failed') end
  memory.spot, memory.shot = memory.spot or 1, memory.shot or 0
  if memory.shot < set.shots then
    memory.shot = memory.shot + 1
    return run('shoot')
  end
  local metal = 0
  for _, p in ipairs(pieces) do
    if METAL[p.good] then metal = metal + 1 end
  end
  local percent = math.floor(100 * metal / math.max(1, #pieces))
  if percent >= set.good then
    db.put('place', key_here(), { near = ship.near, position = ship.ground, size = 2000, metal = percent, rocks = #pieces })
  end
  if memory.spot >= set.spots then return done() end
  memory.spot, memory.shot = memory.spot + 1, 0
  order.go(ship.near, next_spot(ship.ground, set.apart))
end
```

**It ran outside the game,** two times over the same four spots, with made-up ground that has rich and poor parts. It saved the two good ones as `Amalthea, Sol 1` and `Amalthea, Sol 2`, and the second time it changed those two and made no new ones. It needs 7.7 KB with `guard` and `shoot`, so a Mark 2, and at most 273 steps.

**But today it would find only luck.** What a scout can really sense:

| What | Can it? |
| --- | --- |
| **Loose rocks after a test shot** | **Yes.** In r3.2 the radar shows the kind of each rock. From r4 on that needs a mineral scanner (B-225) or a look from 200 m. Without a scanner, metal ore and alloys are still a bit brighter, so counting metal works, only gold is missed |
| **The ground before a shot** | **No,** in no release so far. The scanner reads loose rocks, not the ground |
| **Which moon is better** | **Yes.** Each moon has one number for its metal, and no screen shows it. Test shots do |
| **Which spot on one moon is better** | **No, because all are the same.** That one number counts for the whole moon (`data/modules/Mining.lua`) |

On such even ground, the same program saved four "good" spots with 50 to 70% metal, although all had 50%. That was only chance.

**So a scout on one moon needs ground with rich and poor spots.** It is the idea in the [catalog](2026-12-29-sensor-parts.md) sec. 11.7, and small: the game knows where a shot hits, so the metal can depend on the place, with the same average for the moon as today. Then saved spots, the scout and
later a scanner for the ground are all worth something. **This waits for Chris** (sec. 7, question 4).

**How sure is a scout then?** Calculated for four spots with 20 to 80% metal: with 3 shots each it picks the best one in 55 of 100 cases, with 5 shots in 61, and with 10 in 69. The spot it picks has 62 to 65% metal, and a spot taken at random 50%.

**New for it in the game:** `order.go(moon, position)`, a flight to a spot above the ground. The autopilot in C++ can fly to a point beside a body already, but no script can ask for that.

## 6. What comes when

| Release | What |
| --- | --- |
| **r5, first** | Modules with `run`, `done` and `switch`, the storage, the panel, `pioneer_computer` for modules, and mining with `fill` and its parts |
| **r5, then** | The database (B-202), and `approach`, `leave`, `sell` and `trip`, so the whole mining trip (Chris). "Save this place" in the panel and for the AI, then the mining program that notes its ground |
| **r5, last** | The scout, when the ground has rich and poor spots (question 4) |
| **Later** | One module used by several programs, and modules that the player buys, finds or trades |

**How big it is:** the modules in the closed room are small, because the trial already works. The panel is medium. Orders outside combat practice, with everything they have to be checked for, are the largest part, and the design needs them anyway (step 2 in its sec. 9).

**Done when:** a program with modules fills a hold in the game, the player starts `clean` alone with one click, a saved game goes on in the same module, and an AI that knows only the manual writes a module that works.

## 7. What Chris decided

Questions 1 to 3 on 2026-12-30. Question 4 is open:

| # | Question | Options | Recommended | Decision |
| --- | --- | --- | --- | --- |
| 1 | **What may a program do with money?** Today: nothing | A. Sell what it mined, and buy fuel up to a sum that the player agrees to before the flight. B. Only sell. C. Nothing: it docks, and the player or the AI sells | A. With B and C a trip of several rounds ends when the fuel is low | **A** |
| 2 | **When does the database come?** | A. In r4.1, as planned. In r4 a program keeps its notes in `shared`. B. In r4 | A. Mining and fighting work without it, and r4 is large | **B**, as a simple store: "something with a type with a key pair" |
| 3 | **Is the whole mining trip in r4?** | A. Yes, after the part that fills the hold. B. Only filling the hold, and the trip in r4.1 | A. It is what makes the modules worth it | **A** |
| 4 | **Does the ground of a moon get rich and poor spots?** Today it is the same everywhere | A. Yes, in r4, with the same average as today. B. Later, with a scanner for the ground. C. No | A. Without it, saving or scouting spots on one moon has no use | |

## History

| When | What |
| --- | --- |
| 2026-12-31 | The ship computer moves from r4 to r5 (Chris). |
| 2026-12-30 | Sec. 4: how the panel knows which parts a module needs. |
| 2026-12-30 | New: a scout, sec. 5.1, and question 4 about rich and poor ground. |
| 2026-12-30 | Corrected: the memory numbers in sec. 3. The first ones counted tables of the room itself. |
| 2026-12-30 | Chris answered the three questions: money A, the database in r4, and the whole trip in r4. |
| 2026-12-30 | First version, after Chris asked for modules, a database and a Computer panel. |
