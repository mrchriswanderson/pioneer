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
| **Status** | `AWAITING REVIEW`, for r3.2 |
| **Touches** | `src/Beam.cpp`, `src/Body.cpp` |
| **Related** | [cs09](cs09-beam-crash.md), which changes `src/Beam.cpp` too |

## 1. Why

A beam is saved with the type of an ordinary shot. When the game was loaded, `Body::FromJson` built an ordinary shot from it, missed values such as `life_span`, and stopped with "corrupt". The whole saved game was lost.
**This is upstream's bug**, at `5aa96504b`. r2.1, r3 and r3.1 have the same code.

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

`CustomCodeBuildScripts/tests/beam-saves.sh` saves while a beam is in space, together with a shot, a missile, an explosion, a loose piece and two clouds. Then it loads that game, and once more without the values that cs58 added, as an older
release saved it. **Not run yet** (2026-12-30).

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version. |
