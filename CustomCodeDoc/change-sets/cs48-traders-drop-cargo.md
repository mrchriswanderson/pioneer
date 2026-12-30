---
name: cs48-traders-drop-cargo
description: Change set cs48 -- traders that are attacked drop cargo again, and the AI can pick loose cargo up. Read it before you change Ship:Jettison, the traders or Collect.lua.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs48: traders drop cargo when they are attacked

| | |
| --- | --- |
| **Change set** | cs48 |
| **Work item** | B-177 |
| **Release** | r4 |
| **Status** | `COMMITTED` on its branch. The tests pass, also in a hidden game. Nobody has played with it yet |
| **Touches** | Upstream's: `data/modules/TradeShips/Events.lua`, `data/libs/Ship.lua`. New: `data/modules/AIBridge/Collect.lua`. Ours: `data/modules/AIBridge/AIBridge.lua`, `copilot/src/server.ts` |
| **Related** | [cs32](cs32-ai-mining.md), whose flight command catches the container. B-174 (lost cargo, r5) builds on this |

## 1. Why

A trader that is hit is meant to throw some cargo out and say "take this and leave us be, you filthy pirate!" It never did. Two faults of the original game, read in its history:

| Fault | Since |
| --- | --- |
| `Ship:Jettison` needs an amount and a time since upstream's change `83ea03898` (2025-09-09). The traders' script was not changed with it, so nothing falls | 2025 |
| `Ship:Jettison` never answered `true`, although its description says so. So the trader dropped a ton without a word, and its wish to drop more did not go down | Long before |

## 2. The design

**The trader** drops one container of a twentieth of the goods that it picks, at least 1 t and at most 5 t. It floats for 30 minutes, like cargo that the player drops. Before 2025 it was
always 1 t. The size is Claude's choice: a container goes into a hold as a whole or not at all, so it must fit into a small ship. It drops nothing while it is docked.

**The player** needs a cargo scoop, and flies into the container. Nothing was changed there.

**The AI** could not pick up anything but the pieces of its own mining. New is `collect` in `pioneer_fly`, without a target:

- It takes the nearest container within 50 km, then the next, until none is left or the hold is full.
- It leaves rubbish, goods that are illegal here, and what floats within 10 km of a station or 20 km above the ground of a planet or moon.
- It stops at 25% fuel, when somebody shoots near the ship, and when the player takes the controls. A container is given up after 400 seconds.
- `picked_up` in the program shows the tons. **The AI did not buy the cargo, so the game asks before the AI sells it,** as with ore.

**The law stays:** hitting a trader is piracy, and picking up loose cargo is no crime.

## 3. Tests

| Test | Checks | Result |
| --- | --- | --- |
| `loose-cargo` | The scripts, with stand-ins for ships and space: how much falls and what the trader says, and the choices and stops of `collect` | 34 of 34. With the old scripts, 9 fail |
| `loose-cargo-flight` | A hidden game: a trader is hit, and the ship picks the container up | Passed: 3 t floated 3.3 km away, and the ship picked all of it up without damage |

**Not tried:** a trader that flees at high speed; containers that fly apart; a real AI that uses `collect`. In the forbidden system Rondel, the patrol attacks every ship that drops cargo, by its own script. A trader there would now be attacked too, if any flies there.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version. |
