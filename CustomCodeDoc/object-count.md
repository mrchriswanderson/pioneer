---
name: object-count
description: How many objects the game can handle at once -- what each one costs in the C++ code, what grows faster than the number, how measure-objects.sh gets its numbers. Read it before you design something that adds many objects or records.
metadata:
  status: draft -- the code is read, the measurement is still to come
  owner: Chris
  written: 2026-12-30
---

# How many objects can the game handle?

**What this is.** What an object costs, read in the code on 2026-12-30, and how [measure-objects.sh](../CustomCodeBuildScripts/measure-objects.sh) measures it.
**What this is not:** the numbers. They go on a page of the wiki, with a table for each processor.

> **Chris, 2026-12-30:** "How many object could this engine support to track in the game with the c++ code?"

## 1. In short

- **No fixed limit was found.** The list of bodies grows as needed (`Space::m_bodies`), and the time for each step sets the limit.
- **Every object in the star system costs time in each step,** also one that is far away.
- **There are 60 steps in a real second at every time speed.** Faster time makes a step longer, not more frequent (`Game::GetTimeStep`).
- **A picture holds at most 3 steps** (`MaxPhysicsCyclesPerRender` is 4, and the fourth is dropped, in `GameLoop::Update`). Below about 20 pictures a second the clock of the game runs too slowly.

So 60 pictures a second leave 16.7 ms for one step and one picture, and 30 leave 33.3 ms for two steps and one picture.

## 2. What grows how

| Work | Where | Growth |
| --- | --- | --- |
| Gravity, moving, change of frame, height above the ground | `Space::TimeStep`, `DynamicBody::TimeStepUpdate`, `CollideWithTerrain` | In a straight line |
| Collisions | `CollisionSpace`: a tree that is built anew in each step | A little faster than a straight line. With the square when many overlap |
| The sorted list for "who is near" | `BodyNearFinder::Prepare` | A little faster than a straight line |
| **A ship with a radar looks for others within 100 km** | `Ship::UpdateAlertState`, once per second of game time for each ship | **With the square,** when the ships are near each other. From 100x on it happens in every step |
| **Objects that go away** | `Space::UpdateBodies` tells every other object about each | **The number that goes, times the number that is there** |
| Drawing | `Camera::Update` looks at every object, and draws those in view | In a straight line |
| **Labels in space** | `GetProjectedBodiesGrouped` compares each object in view with each group of labels. Ships, cargo and clouds count up to 1,000 km | **With the square,** when they are spread over the screen |
| Radar screen | `GetTargetsNearby` makes a table for each object in reach, in each picture | In a straight line |
| Events for scripts | `Event:_Emit` takes each one from the front of its list | With the square, for many events in one step |
| Saving | `Space::ToJson`. `GetIndexForBody` searches the whole list for each reference to another body | In a straight line, and with the square for ships that have a target |

"Near" in `BodyNearFinder` means a similar distance from the center of the star system. It is a shell, not a ball, so the exact distance is checked afterwards.

## 3. Live objects and records

A **live object** is in space now. It has a model, a place and a speed, and costs time in each step. A **record** is only data, such as a mapped rock
that is not loaded. It costs nothing in a step, only memory and room in the saved game. When the ship leaves the star system, the game throws the live objects
away ([ids for everything](2026-12-30-ids-for-everything.md) sec. 5), so what must last has to be a record.

## 4. How it is measured

1. A hidden copy of the game starts, and puts the ship at rest halfway to Neptune. No planet is drawn there.
2. It adds objects of one kind in steps, and measures at each number:

| Number | How |
| --- | --- |
| **One step** | The script makes each picture 52 ms long, so that three steps follow each other in one picture. The time from the end of one to the end of the next is exactly one step |
| **One picture** | The time from picture to picture while the game is paused |
| **Pictures a second, game clock** | Counted at 1x, without waiting for the screen |
| **Memory** | What the system says the program holds (`rss`) |
| **Saving** | The time of `Game.SaveGame`, and the size of the file |
| **Fixed sum** | A sum that is always the same. When it takes longer, the processor became slower, for example from heat |

3. It stops when a step and a picture together take longer than 50 ms.
4. The numbers for 60 and 30 pictures a second are calculated: a straight line between two measured numbers.

**The kinds:** cargo containers (a rock of a mining cannon is the same class, `CargoBody`), ships at rest with a radar, ships that fly to Neptune by autopilot, and records with an id, a
kind, a weight and a place. "near" is 5 to 50 km from the ship, "close" is 0.2 to 2 km, and "far" is spread over the star system.

**What the numbers do not include:**

- **Showing the picture on a screen.** The window is hidden, so a visible game may be slower.
- **Fights,** cities, planets in view, and a second program such as the AI copilot.
- **The normal traffic is included.** Row 0 of each table shows what the game costs without the added objects.

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version, before the measurement. |
