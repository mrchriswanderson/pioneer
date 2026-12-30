---
name: cs58-beam-saves
description: Change set cs58 -- a game that is saved while a beam laser fires can be opened again, also one saved before this change. Read it before you change how a beam, a shot or another short-lived object is saved.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs58: saved games with a beam in them

| | |
| --- | --- |
| **Change set** | cs58 |
| **Work item** | B-262, [issue 181](https://github.com/mrchriswanderson/pioneer/issues/181) |
| **Status** | `AWAITING REVIEW`, for r3.2. Seen to work in hidden games (2026-12-30) |
| **Touches** | `src/Beam.cpp`, `src/Body.cpp` |
| **Related** | [cs09](cs09-beam-crash.md), which changes `src/Beam.cpp` too |

## 1. Why

A beam is saved with the type of an ordinary shot. When the game was loaded, `Body::FromJson` built an ordinary shot from it, missed values such as `life_span`, and stopped with "corrupt". The whole saved game was lost.
It was repeated in a hidden game (sec. 4). **This is upstream's bug**, at `5aa96504b`. r2.1, r3 and r3.1 have the same code.

## 2. The design

- **The loader looks at what is saved, not only at the type.** Only a shot has a `life_span`. Without one, it is a beam.
- **So old saved games open too.** The beam is loaded and not left out, because the game finds objects by their place in the list. A gap would give others the wrong target or owner.
- **Two values are saved now that were missing:** how the beam moves, and whether it can still hit something. A beam from an old saved game stands still and hits nothing until it goes out, at most 0.1 seconds later.

**Not taken over:** the repair in pioneerspacesim/pioneer#6496, which gives the beam a type of its own. It touches seven files, does not open games that are already broken, and does not save how the beam moves. Nothing here is copied from it.

## 3. Other short-lived objects

Read in the code on 2026-12-30: does each one save what its loader needs?

| Object | Saved and loaded |
| --- | --- |
| Shot, also of a mining laser | Complete |
| Missile, with its autopilot and its target | Complete |
| Loose piece: cargo or a mined rock | Complete |
| Hyperspace cloud, with or without a ship | Complete |
| Explosion, smoke and exhaust | Loads. The size (`m_speed`) is not saved, so an explosion can have a wrong size for its last 3 seconds. Not repaired here |

## 4. Tests

`CustomCodeBuildScripts/tests/beam-saves.sh` saves while a beam is in space, together with a shot, a missile, an explosion, a loose piece and hyperspace clouds. Then it loads that game, and once more without the values that cs58 added, as an
older release saved it. It takes about 40 seconds.

| In hidden games (2026-12-30) | Result |
| --- | --- |
| Without the repair, a game saved with a beam in it | Does not load: "This saved game cannot be loaded because it contains errors." |
| With the repair, that same file | Loads with the same number of each object and the same target. The beam goes out |
| With the repair, a new saved game | The same |
| With the repair, a new one without the values of cs58 | The same |

The program without the repair was `master` at `e0e5a8abf` in `src/Beam.cpp` and `src/Body.cpp`. A saved game made by the published r3.1 app was not tried.

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version. |
