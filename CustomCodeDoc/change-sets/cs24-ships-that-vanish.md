---
name: cs24-ships-that-vanish
description: Change set cs24 -- a ship that is destroyed by heat or air pressure is reported to the scripts, so none of them keeps using a ship that is gone. Read it before you change how a ship takes damage.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-28
---

# cs24: the scripts hear about every ship that is destroyed

| | |
| --- | --- |
| **Change set** | cs24 |
| **Work item** | B-116 |
| **Status** | `LIVE-VERIFIED` in test copies |
| **Touches** | `src/Ship.cpp` |

## 1. Why

When a ship is shot down or crashes, the game sends the event `onShipDestroyed`, and the scripts take the ship off their lists. A ship that was destroyed by heat or air pressure
sent nothing. It stayed on the lists, and that did two kinds of harm:

- **The game stopped.** `Pirates.lua` looks at every waiting pirate once a minute. One that was gone gave the error "Object is no longer valid".
- **The saved game could not be loaded.** A list with ships as keys was saved with an empty key. [cs19](cs19-log-book.md) has made the loader accept that (B-113). r2 and r2.1 do not have it.

Upstream has the same code. By reading, these scripts of upstream also use such lists without a check: `PolicePatrol.lua`, `Rondel.lua`, `CargoRun.lua`, `Combat.lua`, `Scoop.lua` and
`FindPerson.lua`. Our own scripts of cs11, cs12, cs15 and cs18 check with `exists()` before they use a ship, but some kept its key until the next jump.

## 2. The design

`Ship::DoDamage` now sends `onShipDestroyed` too, before the ship explodes. The attacker is the planet, as in a crash into it. So one change covers all scripts, and none of them had to be
changed. A pirate that burns up is now replaced by a new one, as after a crash.

`ship:Explode()` from a script still sends nothing. The scripts that call it take care of their lists themselves.

## 3. Tests (2026-12-28, hidden test copies)

Eight pirates of `Pirates.lua` were put 12 km above Venus, where the air crushes them. The player was docked with a full hold.

| | Before | With cs24 |
| --- | --- | --- |
| The pirates are destroyed | No event | Eight events, each "by Venus" |
| Saving | Eight messages "tried to serialize an invalid object" | No message |
| The next minute | The game stopped: `Pirates.lua:138: Object is no longer valid` | It went on |
| Loading the saved game | r2.1 stopped at "table index is nil". Master with cs19 loads it | Loads |

The other scripts of the list were not tried one by one, and neither was a ship that burns up from heat. It takes the same way through the code.

## History

| When | What |
| --- | --- |
| 2026-12-28 | First version. |
