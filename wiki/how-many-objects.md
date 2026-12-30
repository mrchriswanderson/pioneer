---
name: how-many-objects
description: "How many ships, containers and rocks the game can handle at once, measured on each processor, and how to measure your own computer."
metadata:
  status: work-in-progress
  title: "How many objects can the game handle"
  source: "https://github.com/mrchriswanderson/pioneer"
  written: 2026-12-30
  license: CC-BY-SA-3.0
---

# How many objects can the game handle

> **Not measured yet.** This page is by our fork. The way of measuring is ready, and the tables are still empty.

**There is no fixed limit that we know of.** The game moves every object in the star system 60 times a second, near or far. The more objects there are, the longer that takes, and at some number the picture starts to stutter. That number depends on your computer.

**Faster time does not add steps.** At 10,000x the game still calculates 60 steps in a real second. Each step just covers more time.

## Live objects and records

| | What it is | What it costs |
| --- | --- | --- |
| **Live object** | A ship, container or rock that is in space now | Time in every step, memory, and room in the saved game |
| **Record** | Only data, such as a rock on a map that is not loaded | Memory and room in the saved game, but no time in a step |

So the game can keep many more records than live objects.

## Results

The number of added objects at which the game falls below 60 and below 30 pictures a second. The normal traffic of the Solar System comes on top.

### Apple M5

| Machine | |
| --- | --- |
| Processor | Apple M5, 10 cores |
| Memory | 32 GB |
| Computer | MacBook Air, without a fan |
| System | *not measured yet* |
| Game version | *not measured yet* |
| Measured on | *not measured yet* |

| Kind of object | Below 60, at 1x | Below 30, at 1x | Below 60, at 10,000x | Below 30, at 10,000x |
| --- | --- | --- | --- | --- |
| Containers, 0.2 to 2 km away | | | | |
| Containers, 5 to 50 km away | | | | |
| Containers, all over the star system | | | | |
| Ships at rest, 5 to 50 km away | | | | |
| Ships at rest, all over the star system | | | | |
| Ships on autopilot, starting 5 to 50 km away | | | | |
| Ships on autopilot, all over the star system | | | | |

| Records | Memory | Time to save | Size of the saved game |
| --- | --- | --- | --- |
| 1,000 | | | |
| 10,000 | | | |
| 100,000 | | | |

**Does it slow down when it gets warm?** *Not measured yet.*

### Other processors

None yet. [Measure yours](#measure-your-own-computer) and send the numbers.

## How it is measured

A script starts a hidden copy of the game, parks the ship in empty space halfway to Neptune, and adds objects of one kind in steps. At each number it takes the time for one step and for one picture, the memory, and the time and size of a saved game.

- **60 pictures a second** leave 16.7 ms for one step and one picture.
- **30 pictures a second** leave 33.3 ms for two steps and one picture.

**What the numbers leave out:** showing the picture on a screen, because the window is hidden, and also fights, cities, planets in view and the AI copilot. **In a real game the limits are probably lower.**

The details are in [object-count.md](https://github.com/mrchriswanderson/pioneer/blob/master/CustomCodeDoc/object-count.md).

## Measure your own computer

The script was written for a Mac. It has parts for Linux, but nobody has tried them. It does not run on Windows.

1. Get the source code, and build the game. On a Mac, follow [mac-build.md](https://github.com/mrchriswanderson/pioneer/blob/master/CustomCodeDoc/mac-build.md).
2. Close the game and other large programs. Plug a laptop in.
3. Run this in the folder of the source code. It starts eight hidden games, one after another. Each one is stopped after 5 minutes at the latest:

   ```sh
   CustomCodeBuildScripts/measure-objects.sh > objects.txt
   ```

4. Look through `objects.txt`. It names your processor, memory, system and game version, and should hold no names or folders.
5. Open [a new issue](https://github.com/mrchriswanderson/pioneer/issues/new) with the title "Object count: *your processor*", and paste the text. Say whether the computer has a fan.

Your saved games and settings are not touched.
