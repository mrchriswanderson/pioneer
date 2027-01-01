---
name: 2026-12-30-ids-for-everything
description: The design of a lasting unique id for every single thing in the game -- ships, people, parts, rocks, bodies -- and what an unknown contact shows. Read it before you store a record about a thing, create a part or a person with a state, or show an id to the AI or a program.
metadata:
  status: draft -- decided by Chris where it says so; the rest is a proposal, and nothing is built
  owner: Chris
  written: 2026-12-30
---

# A unique id for everything

> **Since 2026-12-31 (Chris):** this is in **r5**, with the database of the ship computer, its first user.

**What this is.** How each thing gets an id that stays the same through saving, loading and sharing (B-330, [issue 293](https://github.com/mrchriswanderson/pioneer/issues/293)). For r5. **What this is not:** code.

> **Chris, 2026-12-30:** "What do you think about a UUID for every object that is in the game, so we can keep everything unique?" And: "So when we get to a multi-player game it will make sense."

## 1. Decided by Chris

1. **Every object has a UUID.**
2. **What we do not know has the value `UNKNOWN`,** and still has a UUID behind the scenes.
3. **Rocks that we know and map have a UUID too.**
4. **The ids are stored in the saved game.**
5. **Missiles have a UUID too** (Chris, 2026-12-30: "as they could just continue on in space if they do not hit anything").

Everything below is **(Proposed)**.

## 2. Two kinds of ids

| | Which things | How |
| --- | --- | --- |
| **Calculated** | Stars, planets, moons and stations of the galaxy | A UUID version 5, from the place: galaxy generator and its version, sector, system and body number. The same in every game and on every computer |
| **Random** | What is born in a game: ships, missiles, people, parts, missions, wrecks, drones, your own station | A UUID version 4, 122 random bits, made once and saved |

- **Not version 7,** although databases like it: it holds the time when it was made, and so tells how old a ship is.
- **Goods in bulk get none.** 32 t of ore are 32 t of ore. The container has one.
- **When the galaxy generator changes,** the calculated ids change too, because the same number could then mean another moon.

## 3. Can two games make the same id?

**Practically never, if the random bits come from the operating system.** With 122 random bits, even a billion ids give a chance of about 1 in 10 billion billion for one pair.

**Not with the game's own random numbers.** `Pi::rng` starts from the clock, in whole seconds (`src/Pi.cpp`). Two games started in the same second would make the same ids. The AI bridge already takes its key from the operating system, and the ids must do the same.

**A copied saved game has the same ids, on purpose:** it is the same ship. But then the two games go different ways. So each saved game also needs an id of its own, and a record that is shared (r9) or a game with several players (r10) names both. **When the copy is made, the game cannot notice it.** What a shared game does then belongs to r9.

## 4. Unknown contacts

A ship that hides must not be given away by its id. So there are two:

| Id | Who sees it |
| --- | --- |
| **The real id** of the ship | Only the game |
| **A contact id,** new at first sight | The AI, programs and the database |

```lua
{ id = '7f3a91c2-...', name = 'UNKNOWN', type = 'UNKNOWN', position = { 1200, -340, 8800 }, seen_by = 'radar', age = 0.5 }
```

1. **At first sight** it gets a contact id, and shows as "UNKNOWN 3".
2. **When it is identified,** the record keeps its id and gains name and type. If we already know this ship, the two records are joined, and the older id stays.
3. **When it is lost and comes back unknown,** it is a new contact. That is fair: nobody on board could know better.
4. **With a mask** it is identified as what the mask shows. The game never says that both are the same ship.

`Sensors.lua` stays the only place that decides what is visible.

## 5. Rocks

- **A rock gets a lasting record when it is scanned or mapped,** not every splinter of a shot.
- **Loose pieces do not last.** When the ship leaves the star system, the game throws the whole space away and takes only hyperspace clouds along (`Game::SwitchToHyperspace` in `src/Game.cpp`). A rock that floats is then gone, and its record can only say where it was last seen.
- **A mining spot lasts,** because it is a place on a moon with a record of its own ([program modules](2026-12-30-program-modules.md)).

## 6. Missiles

**What happens to a missile that misses, today** (`src/Missile.cpp`, read at `bb2edd898`):

| Case | Today |
| --- | --- |
| **It has a target, no fuel, and flies away from the target** | It destroys itself (cs23) |
| **It was fired without a target** | It flies on, until it comes near something or is hit |
| **The ship that fired it is gone** | It explodes at once |

**(Proposed)**

- **It gets its id when it is made,** and keeps it in the rack, in flight and as a find.
- **The record keeps who fired it,** and where and when it was last seen. Others learn who fired it only when they find and examine the missile. On a radar it is a missile, and no more.
- **A few missiles fail and drift on as duds,** in place of destroying themselves. A dud is a rare and dangerous find among the debris (B-174).
- **They must not pile up.** A dud that nobody has seen is removed after a while. One that was seen leaves its record, with the place where it was last seen. When the ship leaves the star system, all loose missiles are gone, as rocks are.

## 7. In the code

**One function for all:** `Ids.of(thing)` in a new `data/libs/Ids.lua`. It gives the id, and makes one if there is none yet. `Ids.new()` makes a random one.

| Thing | Where the id is kept |
| --- | --- |
| **Bodies of the galaxy** | Nowhere: calculated |
| **Ships, missiles, containers, rocks** | A property of the body. The game saves those already (`Body::SaveToJson`) |
| **People, parts, missions** | A field `uuid` in their own table |

- **Old saved games need no change.** A thing gets its id when somebody asks for the first time.
- **Work that creates parts and people now,** such as spare parts (B-312) and crew (B-059), should call `Ids.of` when it exists, and not make up a number of its own.
- **C++ is needed for one thing:** random bits of the operating system for scripts. SHA-1 for version 5 is small, and can be written in Lua or C++.

**The handles of today** (`ship:2`, `cargo:5`) are counted anew in each game that is loaded, so `ship:2` can be another ship afterwards. `body:12` is the number in the star system: it stays, but means another body in another system. The AI can keep the short handles, because long ids cost tokens. Programs and the database use the id.

**A short form for people** has 8 characters, such as `ship-7f3a91c2`. With 4 characters, two of 300 things would share one in about half of all games.

**Cost:** an id is 36 characters, so 1,000 things add about 50 KB to a saved game before it is packed. How many things live at once was not counted yet.

## 8. Tests

- Save and load: each id stays, also for a ship that is docked.
- An old saved game loads, and gets ids.
- 100,000 new ids: no two are the same, and none after a second start in the same second.
- The calculated id of a moon is the same in two new games.
- A masked ship, seen twice: nothing that the AI or a program gets links the two contacts.

## History

| When | What |
| --- | --- |
| 2026-12-30 | Chris: missiles have a UUID too. New: sec. 6, a missile that misses. Its details are a proposal. |
| 2026-12-30 | First version. Sec. 1 is Chris's. |
