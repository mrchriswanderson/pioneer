---
name: orbit-planner
description: "What the Orbit planner on the system map is for, what each of its rows does, and one example: plan a push, see the new orbit, and fly it."
metadata:
  status: current
  title: "Orbit planner"
  source: "https://github.com/mrchriswanderson/pioneer"
  written: 2026-12-30
  license: CC-BY-SA-3.0
---

# Orbit planner

> **This page is by our fork.** It is not a copy from the official wiki. It describes release r3.1. The planner itself is a part of the original game.

The planner answers one question: **if I push now, or later, where will I go?** You choose a push, and the map draws the new orbit beside the old one. It uses no fuel and does not steer. You fly the push yourself.

![The Orbit planner with its five rows](images/orbit-planner.png)

**To open it:** press **F2** for the maps, then **F6** for the system map. Click the planet with a ring, at the top right.

## The five rows

Each row has **-**, a button in the middle, and **+**. The middle button sets the row back.

| Row | What it sets | **+** means |
| --- | --- | --- |
| **1. Step** (the letter delta) | How much one step changes the rows below. **10 x** is 10 m/s, or 10 seconds in row 2 | Five times larger: 10, 50, 250, 1,250 and so on. **-** goes down to 2, 0.4 and less |
| **2. Start** (clock) | When you push. **Now** at first | Later |
| **3. Prograde** | Push along your flight | Faster: the other side of the orbit rises. **-** lowers it |
| **4. Normal** | Push sideways, out of the plane of the orbit | Tilts the orbit. **+** is the side from which you see your ship go round counterclockwise |
| **5. Radial** | Push away from the planet, or towards it | Away from the planet |

**Use the mouse wheel.** With the pointer on any button of a row, one notch is one step. A click often counts as several steps, because the button repeats very fast while it is down.

## What you see

- **Bright blue** is your orbit now. **Dark blue** is the planned one.
- The small triangles are the highest and the lowest point of each orbit.
- **The clock at the bottom right** moves the map through time. Both ships then move along their orbits, so you see where you would be. The square in the middle goes back to now.
- **The flight screen shows the plan too:** a marker for the direction, and below the circle the time left, the speed that is still missing, and about how long the engine must burn.

## Example: raise your orbit

You are in orbit around a planet, and want to go higher on the other side.

1. Open the planner. In row 1, turn the wheel up two notches, to **250 x**.
2. In row 2, turn it up four notches. The push is now 1,000 seconds away, which is nearly 17 minutes.
3. Click the middle of row 1. It says **10 x** again.
4. In row 3, turn it up ten notches, to **100 m/s**. The dark blue orbit grows on the side across from the push.
5. Press **F1** for the flight screen, and turn the ship until the bow points at the marker.
6. **Start at half the burn time before zero.** If it says about 20 seconds, start 10 seconds early. Hold **W** until the missing speed is close to zero.

To clear the plan, click the middle button of rows 3, 4 and 5, and then of row 2.

## Good to know

- **Only in flight.** Docked or landed, the map draws no orbit for your ship.
- **One planet at a time.** The planner counts only the gravity of the body you fly around now. It does not show how a moon on the way would bend your path. When you come close to another body, clear the plan and make a new one.
- **A jump to another star clears the plan.**
- **The time in row 2 runs down.** After the start it goes below zero. Then make a new plan.
- **The autopilot does not follow the plan.** To fly to a place without planning, see [Manual](manual.md) and [Flight UI](flight-ui.md).

This page comes from reading the game's code. The example has not been flown yet. If you see something else, please [tell us](https://github.com/mrchriswanderson/pioneer/issues/new/choose).
