---
name: programming-the-ship-computer
description: "A guide for players who have never programmed: what a program of the ship computer is, a first tiny one, Lua in five minutes, modules, the database, the Computer panel, and the limits. Planned for r5."
metadata:
  status: draft -- planned for r5, not built
  title: "Programming the ship computer"
  source: "https://github.com/mrchriswanderson/pioneer"
  written: 2026-12-30
  license: CC-BY-SA-3.0
---

# Programming the ship computer

> **Planned for r5, may change.** This page is by our fork. **No release has this yet**, so you cannot try it in the game. The names, the numbers and the screen can still change. It follows our two design documents of 2026-12-30: [ship computer](https://github.com/mrchriswanderson/pioneer/blob/master/CustomCodeDoc/2026-12-29-ship-computer-and-sensors.md) and [programs with modules](https://github.com/mrchriswanderson/pioneer/blob/master/CustomCodeDoc/2026-12-30-program-modules.md).

From r5 on, your ship gets a computer that runs programs. A program watches the ship and reacts in about a second or two, also while you look away and your AI is still thinking.

**You do not have to program.** Your AI can write programs for you, and the ship comes with one. This guide is for players who want to understand them, change them, or write their own. You need no experience.

All words at a glance: [Ship computer reference](ship-computer-reference.md).

## Who does what

| Who | Job |
| --- | --- |
| **You** | Decide what the ship may do. You can take the controls at any moment |
| **Your AI** | Writes programs, chooses one, and improves it. It needs seconds to think |
| **The program** | Reacts at once, by the rules in it |
| **The autopilot** | Does the flying that the program orders |

## 1. What is a program?

A program is a text with rules, such as: *when somebody attacks us, run away.*

The computer reads the ship's instruments again and again, up to four times a second. Each time it calls a part of your program that has the name **`look`**. So every program answers one question: **what do I do with what I see now?**

- **Things you read** begin with `ship`, such as `ship.fuel`.
- **Things you order** begin with `order`, such as `order.escape()`.

## 2. Your first program

```lua
function look()
  if ship.attacked then
    order.escape()
  end
end
```

In words: *At every look: if the ship is under attack, then run away.*

- `function look()` begins the part that the computer calls. The last `end` closes it.
- `if ... then` asks a question. What follows happens only when the answer is yes. The first `end` closes it.

This is a complete program. It works, but it repeats its order at every look. The next one is more polite.

## 3. Your second program: remember something

```lua
function look()
  if ship.fuel < 30 and not memory.told then
    memory.told = true
    order.tell('Fuel is below 30%')
  end
end
```

This one tells you when the tank gets low, **once**. Without `memory` it would tell you four times a second.

**`memory` is the notebook of the program.** Each look begins with a fresh head, and only what is in `memory` is still there. The name `told` is our own choice.

## 4. Lua in five minutes

The language is called **Lua**. It is small, and many games use it. This is almost all you need:

| You write | It means |
| --- | --- |
| `local low = 30` | Give a value a name. `local` means: only for this part |
| `'metal_ore'` | A text stands in quotes. A number does not |
| `true`, `false`, `nil` | Yes, no, and **nothing here** or **not known** |
| `a == b`, `a ~= b` | Is it the same? Is it different? **Two** equal signs ask, **one** sets a value |
| `<`, `>`, `<=`, `>=` | Less, more, at most, at least |
| `and`, `or`, `not` | Join questions |
| `'Hull: ' .. ship.hull` | Two dots join texts |
| `-- a note` | The computer skips the rest of the line |

**Choose between several things:**

```lua
function look()
  if ship.hull < 50 then
    order.escape()
  elseif ship.missile_near then
    order.ecm()
  end
end
```

**Lists stand in braces**, and they **count from 1**, not from 0:

```lua
local wanted = { 'precious_metals', 'metal_alloys', 'metal_ore' }
local first = wanted[1]    -- 'precious_metals'
local how_many = #wanted   -- 3
```

**Braces can also hold names:**

```lua
local worth = { precious_metals = 4, metal_alloys = 3, metal_ore = 2 }
local best = worth.precious_metals   -- 4
```

**To go through a list, use `for`.** This program counts the ships around you that have attacked:

```lua
function look()
  local enemies = 0
  for _, t in ipairs(tracks) do
    if t.hostile then enemies = enemies + 1 end
  end
  if enemies > 1 and not memory.told then
    memory.told = true
    order.tell(enemies .. ' ships are against us')
  end
end
```

`tracks` is the list of ships that your sensors see. `t` is one of them at a time. The `_` stands for its place in the list, which we do not need here.

**Four mistakes that everybody makes:**

1. **A missing `end`.** Every `function`, `if` and `for` needs one.
2. **`=` in a question.** It must be `if ship.hull == 100`.
3. **A value that is not known.** A sensor may not measure the distance, and then `t.distance` is `nil`. Ask first: `if t.distance and t.distance < 1000`.
4. **Square brackets for a list.** Lua wants braces: `{ 1, 2, 3 }`.

## 5. Modules: a program with several parts

A long program is hard to read, and does not fit into a small computer. So you divide it into **modules**. Each has one job and its own `look()`. **Only one works at a time.** Three words connect them:

| Word | What it does |
| --- | --- |
| **`run('collect')`** | Start this module, and wait until it is finished |
| **`done()`** | I am finished. The one that started me goes on |
| **`switch('flee')`** | Drop everything, and do this instead |

Think of a small team. The boss says "collect" and waits. The worker collects, says "done", and the boss gives out the next job.

**Lines with `--@` divide the program** and give the names for the menu:

| Line | What it means |
| --- | --- |
| `--@ program miner: ...` | Name of the program, and what it is for |
| `--@ first fill` | This module starts by itself |
| `--@ always guard` | This one looks first, at every look, whatever else runs |
| `--@ module collect: ...` | A module begins here |
| `--@ set heavy = 10 (1 to 100): ...` | A setting that you can change without touching the program |

### The mining program

It fills the hold at an asteroid, and runs when somebody attacks. The ship must already be there.

```lua
--@ program miner: Fills the hold at an asteroid
--@ first fill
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
  local pick
  for _, p in ipairs(pieces) do
    local worth = WORTH[p.good]
    if worth and (not pick or worth > WORTH[pick.good]) then pick = p end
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
```

**How to read it:**

1. **`fill` is the boss.** It starts `collect`, then `clean`, then `shoot`, and begins again. It ends when the hold is full or a job failed.
2. **`collect`** looks through the loose pieces and takes the best one. If it is too heavy, it breaks it first.
3. **`clean`** shoots the rubbish, so that the place stays free.
4. **`shoot`** fires once at the ground. New rocks fly up, and `collect` has work again.
5. **`guard`** always watches. In an attack it switches to `flee`, and the mining ends.

**`job` tells what became of your last order:** `nil` (none given yet), `'going'`, `'done'` or `'refused'`. An order takes time, so most modules begin with that question.

**`result`** is the answer that the last module gave with `done`. Here `shoot` says `'failed'` when the ship may not shoot, and `fill` stops.

The design has a longer version. It also flies to the asteroid, back to the station, and sells, round after round.

## 6. Three kinds of memory

| Name | Belongs to | It is gone |
| --- | --- | --- |
| **`memory`** | One module | When the module ends |
| **`shared`** | The whole program | When you load another program |
| **`db`**, the database | The ship. All programs and your AI use it | When the ship is lost, unless you have a backup (planned) |

## 7. The database

The database is a card box. **Every card has a type, a key and some values.**

| Type | Key | Values |
| --- | --- | --- |
| `ship` | `AB-1042` | `kind = 'Pumpkinseed'`, `attacked = true` |
| `place` | `Amalthea, Sol` | `ore_left = 943` |
| `price` | `metal_ore @ Mars High, Sol` | `good = 'metal_ore'`, `sell = 41` |

**Five words** do everything:

```lua
-- write a card. If it is there already, only these values change
db.put('place', 'Good ground', { ore_left = 60, kinds = { 'metal_ore', 'metal_alloys' } })

-- read one card. nil if there is none
local card = db.get('place', 'Good ground')

-- find cards by their values, the newest first
local with_ore = db.find('place', { kinds = 'metal_ore' })

-- or by a test of your own
local rich = db.find('place', function(r) return r.ore_left and r.ore_left > 50 end)

-- throw a card away
db.remove('place', 'Good ground')
```

- **A value** is a number, a text, `true` or `false`, or a short list of 1 to 8 numbers or 1 to 8 texts.
- **Every card gets three values by itself:** `key`, `at` (when it last changed) and `by` (who wrote it).
- **What you get is a copy.** To change the card, use `db.put` again.

### Keep a place, and find it again

A place has **three agreed names**. All lengths are in **meters**, as everywhere in a program:

| Name | Meaning |
| --- | --- |
| `near` | The planet or moon, with its system: `'Amalthea, Sol'` |
| `position` | Three numbers, measured from the **center** of that body |
| `size` | How large the spot is, as a radius. You may leave it out |

**You never have to calculate a position.** The ship tells you:

| Reading | Meaning |
| --- | --- |
| `ship.near` | The body where the ship is, ready for `near` |
| `ship.position` | Where the ship is |
| `ship.ground` | The spot on the ground straight below the ship. `nil` if there is no ground, or it is too far away |

The fifth word, `db.near`, finds the places around the ship:

```lua
-- remember the ground below the ship, 5 km around
if ship.ground then
  db.put('place', 'Good ground', { near = ship.near, position = ship.ground, size = 5000 })
end

-- all places within 50 km, the nearest first
for _, r in ipairs(db.near('place', 50000)) do
  order.tell(r.key .. ' is ' .. math.floor(r.distance / 1000) .. ' km away')
end
```

- **The distance counts from the edge of the spot.** Inside it, `distance` is 0.
- **The position turns with the moon or planet.** So a good spot on the ground stays the same spot.
- **Do not keep the position of things that fly**, such as loose ore, ships or stations. They are somewhere else soon.
- **Write the names exactly.** With `postion`, the card is stored, but `db.near` does not find it.

### Example: warn me about old enemies

Put this into a `guard` module. It writes a card for each ship that attacks, and warns you when it comes back:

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

`t.who` is the name of the ship. It is `nil` until your sensors know who it is. **A pirate with a false name can fool this.** And a card is no permission: your ship does not shoot at somebody who did nothing this time.

### When the database is full

**This is not decided yet.** The proposal: the oldest card of the largest type goes, and cards that you or your AI have pinned stay. The first guess for the space is about 100 cards beside two programs. Two more questions are open: whether the game writes ships and places into it by itself, and whether programs may invent types of their own.

## 8. The Computer panel

You choose and watch programs in a panel, in flight and in a station. This is a sketch, not a picture from the game:

```text
+- Ship computer, Mark 2 -------------- memory 5.7 of 12 KB -+
| MINER, by the AI                              [ STOP ]     |
|                                                            |
| Runs now:  Fill the hold  >  Catch the loose ore           |
| Does:      catches 3 t of metal alloys, 420 m away         |
|                                                            |
| [Start]  Fill the hold                                     |
|   runs   Catch the loose ore       heavier than [10] t     |
| [Start]  Shoot the rubbish         within [2000] m         |
| [Start]  One shot at the ground                            |
|                                                            |
| Always on: Watches for an attack                           |
| Last: 12:04  a shot was refused, a station is near         |
+------------------------------------------------------------+
```

- **Start** ends what runs now, and starts that module. So you can use a single part, such as cleaning up.
- **Stop** ends the program, and the ship keeps still.
- **Settings** in square brackets count from the next look on.
- **What cannot start says why**, such as "needs a mining cannon".
- **Take controls** stops the program at once, as today.

## 9. What your AI does for you

Say what you want in your own words: *"Write a program that mines, but leaves carbon ore."* Your AI can then

- **write it**, and let the computer check it for mistakes, with the lines,
- **start, stop and set** the modules, as you can in the panel. You see there what it does,
- **improve it during the flight.** The old program goes on until the new one is ready,
- **keep it in the program library**, a folder on your computer. A lost ship or a new game does not lose your programs,
- **read and tidy the database.**

**The AI asks you before it starts a program that may attack.** You agree on limits before the flight: may it attack, and at what hull must it run. The game holds the ship to them, whatever the program says.

## 10. The limits

| Limit | What it means |
| --- | --- |
| **Memory** | The first computer has room for 4 KB in the plan, and 6 KB is proposed. One or two small modules fit. Modules that do not run wait in the storage. A better computer holds more |
| **Steps** | A look may use 2,000 steps, all modules together. A step is a tiny piece of work, such as one comparison. An endless loop is stopped |
| **Mistakes** | A look with a mistake does nothing, and the next one starts fresh. After three in a row the program is switched off, and you see the line |
| **Money** | A program may **sell what it mined**, and **buy fuel up to a sum that you agree to before the flight.** Nothing else |
| **Attacks** | Only on a ship that has hit you, or one that you named |
| **Never** | Take missions, change the game's settings, or use files or the internet |

**The game keeps its own stops too.** Mining ends when the fuel is down to 25 %, when a station is near, or when there is shooting. A program cannot get around that: its order is refused.

## Where to go on

- [Ship computer reference](ship-computer-reference.md): every word on one page.
- [Mining asteroids](mining-asteroids.md): what your AI can already mine today, without programs.
- [Playing with your AI](playing-with-your-ai.md).

*The examples were run with the game's own version of Lua, outside the game, with made-up ships and rocks. None has flown in the game, because the ship computer is not part of any release.*
