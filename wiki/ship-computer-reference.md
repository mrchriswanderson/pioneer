---
name: ship-computer-reference
description: "All words for programs of the ship computer on one page: readings, orders, modules, the database, what Lua offers, the limits and the parts. Planned for r4."
metadata:
  status: draft -- planned for r4, not built
  title: "Ship computer reference"
  source: "https://github.com/mrchriswanderson/pioneer"
  written: 2026-12-30
  license: CC-BY-SA-3.0
---

# Ship computer reference

> **Planned for r4, may change.** This page is by our fork, and **no release has this yet**. New to programming? Begin with [Programming the ship computer](programming-the-ship-computer.md).

A value that the sensors do not know is **`nil`**. Always ask first.

## What a program reads

**`ship`: your own ship**

| Word | Meaning |
| --- | --- |
| `hull`, `shields`, `fuel` | In percent |
| `gun_heat` | How hot the guns are |
| `attacked`, `missile_near` | `true` or `false` |
| `time` | The clock of the game, in seconds |
| `hold_free` | Free space in the hold, in tons |
| `near`, `docked` | The body where the ship is, and the station where it is docked, with the system: `'Amalthea, Sol'`. Also the keys for the database |
| `position` | Where the ship is: three numbers in meters, from the center of `near` |
| `ground` | The spot on the ground straight below the ship, in the same way. `nil` without ground, or too far away |

**`tracks`: a list of the ships that the sensors see**

| Word | Meaning |
| --- | --- |
| `id` | The number for orders. It is new each time a ship is found |
| `who` | The name for the database, or `nil` until the ship is identified |
| `hostile` | It has hit you, or you have named it |
| `kind` | What it is |
| `distance`, `bearing`, `closing` | How far, in which direction, and how fast it comes nearer |
| `hull`, `shields` | Its state |
| `error`, `age` | How exact the reading is, and how old |

**`pieces`: a list of the loose pieces within 10 km, for mining**

| Word | Meaning |
| --- | --- |
| `id` | The number for orders |
| `good` | `'precious_metals'`, `'metal_alloys'`, `'metal_ore'`, `'carbon_ore'` or `'rubbish'` |
| `tons` | Its weight |
| `distance` | In meters |

**`port`** says how much to read. Fewer readings make a slow computer react sooner: `port.tracks` for ships, `port.pieces` for loose pieces.

## What a program orders

| Order | What it does |
| --- | --- |
| `order.attack(id)` | Fight this ship. Refused if it is not hostile |
| `order.escape()` | Run |
| `order.jump_away()` | Leave with the hyperdrive |
| `order.hold()` | Stay |
| `order.ecm()` | Jam missiles |
| `order.tell(text)` | A message for you |
| `order.go(place)` | Fly there with the autopilot |
| `order.dock(station)` | Fly there and dock |
| `order.mine()` | One shot at the ground of the asteroid |
| `order.collect(id)` | Catch a piece |
| `order.crack(id)` | Shoot a piece: a big one breaks, small rubbish becomes dust |
| `order.sell()` | Sell what was mined, in the station where the ship is |

Orders leave when the computer and its port are done. The program sees what they did at a later look.

## Modules

| Line | Meaning |
| --- | --- |
| `--@ program name: text` | The program |
| `--@ first name` | The module that starts by itself |
| `--@ always name` | It looks first, at every look |
| `--@ module name: text` | A module begins |
| `--@ set name = 10 (1 to 100): text` | A setting. Read it as `set.name` |

| Word | Meaning |
| --- | --- |
| `run('name')` | Start a module and wait for it |
| `done()`, `done('failed')` | End this module, with an answer |
| `switch('name', 'why')` | End all that run, and start this one |
| `result` | The answer of the module that has just ended |
| `job` | The last order of this module: `nil`, `'going'`, `'done'`, `'refused'` |
| `memory` | Notes of this module, empty at each start |
| `shared` | Notes of the whole program, saved with the game |

- Only one of `run`, `done` and `switch` in a look of a module.
- A module that runs or waits cannot be started again.
- At most 8 modules wait for each other, and at most 12 changes happen in one look.
- Each module has its own names. Only `shared` is common.

## The database

| Word | Meaning | Steps |
| --- | --- | --- |
| `db.put(type, key, values)` | Write. Only the named values change | 10, and 1 for each value |
| `db.get(type, key)` | One record, or `nil` | 5 |
| `db.find(type, values, most)` | A list, the newest first, 10 if you leave out `most`. `values` can also be a function | 1 for each record it looks at |
| `db.near(type, meters, most)` | Records with a position within so many meters, the nearest first, with `distance` in meters from the edge of the spot | 2 for each record |
| `db.remove(type, key)` | Take it away | 5 |

- **Values:** numbers, texts, `true` and `false`, and lists of 1 to 8 numbers or 1 to 8 texts. At most 12 values in a record. An entry of a list costs `put` one step more.
- **By itself:** `key`, `at` and `by`.
- **For `db.near`:** `near`, the key of the body, and `position`, three numbers in meters from its center. `size` is the radius of the spot, and may be missing.
- **At most 4 writes in one look.** They count only when the look ends without a mistake.
- **In a fight use `get`.** `find` with a function is slow: about 1 second for 100 records in the first computer.

## What there is of Lua

| There is | There is not |
| --- | --- |
| `if`, `for`, `while`, functions, tables | `pcall`, `setmetatable`, `load`, coroutines |
| `ipairs`, `pairs`, `type`, `tostring`, `tonumber` | The `string` library. Join texts with `..` |
| Simple `math`, `table.insert`, `table.remove` | `io`, `os`, `debug`: no files, no internet |

## The computers

First numbers for the balance of the game. The first test flights will change them.

| Part | Mark 1, comes with the ship | Mark 2 | Mark 3 | Mark 4 |
| --- | --- | --- | --- | --- |
| **Steps in a second** | 200 | 600 | 2,000 | 10,000 |
| **Memory** | 4 KB (6 KB proposed) | 12 KB | 32 KB | 64 KB |
| **Words read in a second** | 100 | 400 | 1,600 | 6,400 |
| **Words ordered in a second** | 20 | 80 | 320 | 1,280 |

**So it takes time to react:** about 1.8 seconds with the first computer and three ships around. More readings and more steps make it longer.

**Sources:** our design documents on [the ship computer](https://github.com/mrchriswanderson/pioneer/blob/master/CustomCodeDoc/2026-12-29-ship-computer-and-sensors.md) and on [programs with modules](https://github.com/mrchriswanderson/pioneer/blob/master/CustomCodeDoc/2026-12-30-program-modules.md). Where this page and they differ, they are right.
