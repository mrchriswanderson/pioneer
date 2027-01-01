---
name: cs89-deeds
description: Change set cs89 -- the record of what the player did, for whom, how it ended, and whether that person was happy and why. Read it before you change Deeds.lua, or need to know in a script what the player has done.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2027-01-01
---

# cs89: the game remembers what you did

| | |
| --- | --- |
| **Change set** | cs89 |
| **Work item** | The base for B-415, people who remember you, and B-414, job roles, in r4.1 |
| **Status** | On its branch. Tested without the game, not in it (sec. 6) |
| **Touches** | Nothing of upstream's |
| **Files of ours** | `data/modules/Deeds/Deeds.lua`, `data/lang/module-deeds/en.json`, `CustomCodeBuildScripts/tests/deeds.sh`, `deeds.lua` and `deeds-saved.sh`. Small changes in `LogBook.lua` ([cs19](cs19-log-book.md)) and `StoryMissions.lua` ([cs07](cs07-story-missions.md)) |

## 1. Why

Chris, 2027-01-01: "I think a databse with details of what happen makes sense [...] and maybe if they where happy with our work". The Log Book keeps finished sentences, which a player can read and a script
cannot ask. This keeps the same things as facts. **The details are Claude's choices, except the two below.**

**Chris decided** (form Mac-0101-1bd9): the record goes back with an older saved game, and a feeling is shown in words with its reason.

## 2. What you see

The Log Book says how the client felt when a mission ends: "Finished: Medicine for ward four, for Amara Osei. Paid $310. Accepted on ... Amara Osei was delighted: you came 2 days early".
Nothing else shows yet. The AI cannot read the record before `AIBridge.lua` is split (B-333), but it reads the Log Book.

## 3. A deed

| Field | Holds |
| --- | --- |
| `id` | A UUID of version 4. Its bits come from the game's own random numbers, until scripts can have those of the operating system (B-330) |
| `at`, `place`, `from` | When and where it ended, the station or else the star system, and the star system where it was accepted |
| `kind`, `title`, `story` | The type of the mission, its title, and the id of its file when it is a story mission |
| `role` | The kind of work: driver, hauler, fighter, scout, rescuer, or none |
| `client` | Name and job |
| `result` | `done`, `late`, `cargo_lost`, `passenger_lost`, `failed`, `ship_lost` or `ended` |
| `happy`, `why` | 1 to 5, and the reasons. Missing when nobody judges it |
| `pay`, `took`, `left` | Money, and seconds: how long it took, and how long was left. Below 0 means late |
| `ly`, `danger`, `attacked` | How far, how dangerous, and whether somebody shot at the ship |
| `choice` | For later: what the player chose in a story |

## 4. Were they happy?

Everybody begins at 4, glad.

| What happened | Change |
| --- | --- |
| At least half of the time was left | +1, delighted |
| Late | -2, disappointed |
| A part of the cargo was lost | -2 |
| A passenger went through a fight, and the trip failed | -1 more. If it ends well, they forgive it |
| The passenger was left behind, or the work was not done | 1, angry |
| The ship was lost, or a mission just ended | Nobody judges it |

- **A mission script can say how it ended** in `m.outcome`, as our story missions do. For the others it is seen from outside, as the Log Book does: by the pay, the status and the reputation.
- **Who pays after the deadline does not complain.** Some clients want the work in time, and the report may come later.

## 5. What is kept

- **The 500 newest deeds, and every deed of a story mission.** For each role, two numbers also count those that were forgotten: all jobs, and those done well.
- **Combat practice leaves no trace.**
- **A saved game from before this begins with an empty record.** The Log Book there has only sentences.
- **For other scripts:** `Deeds.find({ client = 'Amara Osei' }, 1)`, `Deeds.counts('driver')`, `Deeds.words(deed)`.

## 6. Tests

| Test | Result |
| --- | --- |
| `deeds`, with the game's own Lua and stand-ins | 37 checks, no failure |
| `deeds-saved`, in a hidden game | Passes on a Mac, 2027-01-01. A story mission and a late one were kept, and the older saved game had only the first |

**Not tested:** the original missions played from start to end.

## History

| When | What |
| --- | --- |
| 2027-01-01 | First version. |
