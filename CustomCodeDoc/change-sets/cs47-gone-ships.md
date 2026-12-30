---
name: cs47-gone-ships
description: Change set cs47 -- scripts take ships that no longer exist off their lists, so that they are not saved. Read it before you write a script that keeps ships in a list.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs47: ships that are gone are not saved

| | |
| --- | --- |
| **Change set** | cs47 |
| **Work item** | B-203 |
| **Status** | `LIVE-VERIFIED` in hidden games (2026-12-29), for r3.1 |
| **Touches** | Upstream's: `data/modules/PolicePatrol/PolicePatrol.lua`. Ours: `data/libs/GoneShips.lua`, and the scripts of [cs11](cs11-danger-on-the-way.md), [cs12](cs12-pirate-types.md), [cs15](cs15-standing.md), [cs18](cs18-alliances.md), [cs29](cs29-escape-pod.md) and [cs33](cs33-distress-call.md) |
| **Related** | [cs24](cs24-ships-that-vanish.md), and the loader in [cs19](cs19-log-book.md) |

## 1. Why

Chris saw this box on 2026-12-29: "Lua serializer '.Standing.hostile.<userdata>' tried to serialize an invalid object. The save file may be invalid."

Our scripts took a ship off their lists when `onShipDestroyed` came. By reading the code, that misses two cases:

- **A ship that disappears without the event:** one that jumps away and whose cloud is gone, or one that a script removes with `Explode()`.
- **A hit after the end:** when a ship is destroyed and its last shot hits the player in the same step, `onShipHit` comes second and puts the ship back on the list.

Which of them it was in the game with the box is not known.

**What it did to saved games** (master before cs47, damage made on purpose):

| Gone ship | Loading |
| --- | --- |
| Only on the lists of hostile ships, as in the box | Loads and goes on. The loader of cs19 skips it. r3 has the same loader and the same script; not run there |
| Everywhere at once, also in a call for help of an ally | Stopped after loading: `Alliances.lua:282: attempt to index field 'friend' (a nil value)`. By reading, `TollTakers.lua` has the same fault. Both need a save within a second after the ship disappears |

## 2. The design

- `GoneShips.lua` has two functions: `there(ship)`, which also accepts nothing at all, and `drop(...)`, which cleans lists that have ships as keys.
- **Standing, Alliances, TollTakers and PirateTypes** clean their lists once a second and before each save.
- **DistressCall and EscapePod** keep one ship. They forget it before a save when it is gone, and go on as before.
- **Damaged saved games load:** Alliances and TollTakers no longer expect that the ship is there.
- **PolicePatrol** of upstream kept its target in the same way. The police also waited for such a target forever, and now they look for a new one.

**Looked at and not changed:** the AI copilot's fights, its memory, the Log Book and the story missions save no ships. Upstream's `Pirates`, `Rondel`, `Scoop`, `FindPerson` and `Assassination` do keep
ships, and were only looked through with a search, not tested.

## 3. Tests

`CustomCodeBuildScripts/tests/gone-ships.sh` lets ships disappear that stand on all these lists, one of them with a hit after its end.

| | Before | With cs47 |
| --- | --- | --- |
| Saving 0.2 s later | Warnings from seven scripts | None |
| Saving again 3 s later | Warnings from Standing, EscapePod and PolicePatrol | None |
| Loading a damaged saved game | Stopped in `Alliances.lua` | Loads and goes on |
| The ship that is still there | -- | Still hostile after loading |

**Not tried:** a ship that really jumps away while it is on a list.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version (Chris saw the box). |
