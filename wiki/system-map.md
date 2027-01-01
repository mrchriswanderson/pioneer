---
name: system-map
description: "Every button of the system map, its two clocks, how to find your ship, what the points L4 and L5 are, and what the hyperspace clouds mean."
metadata:
  status: current
  title: "System map"
  source: "https://github.com/mrchriswanderson/pioneer"
  written: 2026-12-30
  license: CC-BY-SA-3.0
---

# System map

> **This page is by our fork.** It is not a copy from the official wiki. It describes release r3.2. Most of the map is a part of the original game; **Find my ship** is ours.

The system map shows one star system from outside: planets, moons, stations, ships, and the paths they fly on. You can look at it at any time. It never moves your ship.

**To open it:** press **F2** for the maps, then **F6**. F2 closes the maps again.

![The system map with Mars, its moons and stations](images/system-map.png)

## Move around

| Do this | And this happens |
| --- | --- |
| Mouse wheel | Zoom. With **Shift** faster, with **Ctrl** slower |
| Hold the middle mouse button and move | Turn the view |
| Arrow keys (from r3.2) | Turn the view, as the mouse does. With **Shift** or **Ctrl**, up and down zoom |
| **Shift** with the right or left arrow key (from r3.2) | Go to the next or the previous view, in the order of the buttons at the top of the screen |
| Click something | Select it. The panel on the left tells you about it |
| Double click something | Put it in the middle |
| Double click on empty space | Set the view back |
| Right click something | A menu: **Center**, **Set as navigation target**, and for ships **Set as combat target** |
| **H** | Find your ship |
| **Tab** | Hide the panels, or show them again |

## The buttons

**At the top left:**

| Button | What it shows |
| --- | --- |
| **i** | Facts about what you selected: size, gravity, air pressure, orbit, people |
| **$** | Economy and trade |
| **Gear** | What the map draws: ships with or without orbits, L4 and L5, the grid, and which hyperspace clouds. The game remembers it |

**At the top right:** a list of all places in the system, with a search field, and the [Orbit planner](orbit-planner.md).

**At the bottom, from left to right:**

1. **Another system.** Changes between the system where you are and the one you selected on the galaxy map.
2. **Find my ship.**
3. **Reset** the view.
4. **Turn** the view. Hold the button and move the mouse.
5. **Zoom.** Hold the button and move the mouse.
6. **Ships** on or off.
7. **Hyperspace clouds** on or off.

## The two clocks

| Clock | Where | What it does |
| --- | --- | --- |
| **The game's clock** | Bottom left | The real time. Its buttons pause the game or make it faster, and everything really happens |
| **The map's clock** | Bottom right | Only a look ahead, or back. Hold a button to run it. **Nothing happens in the game** |

Use the map's clock to see where a planet will be when you arrive. **The square in the middle goes back to now.** If the ship and the planets seem to be in the wrong place, press it first.

## Find your ship

Press **H**, or the button with the pin. The map goes to the system where you are, puts your ship in the middle and goes back to now. Rings close in on the ship for four seconds.

It does not work during a jump, because the ship is in no system then. The flat overview (**F7**) shows no ships, so there it marks the station, planet or moon nearby.

## Where the ship is going

A frame marks the goal of the flight, with a line below it: *Autopilot to Thebe, 13,450 km, 6 km/s*. The last number says how fast you get closer. When nobody flies, it says *Your target*.

**The color shows who flies there:** yellow for the autopilot, light blue for the AI copilot, near white for you. The flight screen and the flat overview use the same line and colors.

## The lines and marks

- **A line** is an orbit, the path on which something falls around a planet or a star.
- **The small triangles** are the highest and the lowest point of an orbit.
- **L4 and L5** are the blue dots.

### What are L4 and L5?

They are two points on the orbit of a planet or moon. **L4 runs 60 degrees ahead of it, L5 the same distance behind.** In real space, small things can stay there for a very long time, because the pull of the star and the planet fits together. Jupiter's Trojan asteroids are the best example.

**In the game they are only marks.** We found nothing in the code that puts anything there or holds a ship there. Turn them off with the gear if they are in the way.

## Hyperspace clouds

**A hyperspace cloud is the trace of a jump between stars.** Every ship that jumps leaves one behind, and one appears where a ship is about to come out. On the map, each has a name:

| Name | Meaning | In the flight view |
| --- | --- | --- |
| **Departure** | A ship jumped away here | Red |
| **Arrival** | A ship will come out here soon | Blue |

On the map itself both look alike, so read the name. A cloud lasts for two days at most. **An arrival disappears from the map as soon as its ship has come out.** In the flight view, the empty cloud stays for a while, with the name *Arrival (Remnant)*.

When the ship of a selected arrival comes out, the selection ends. In releases before r3.2, the panel on the left went blank then, until the game was started again ([issue 154](https://github.com/mrchriswanderson/pioneer/issues/154)).

### What are they good for?

- **To see who comes.** An arrival tells you that a ship will be at that place soon. It can be a trader, and it can be a pirate. The map does not say which.
- **To follow a ship that jumped away.** This needs a **Hypercloud Analyzer** (about $1,500, sold where technology is advanced).
- **To fly there.** Right click on the cloud and choose **Set as navigation target**.

With the analyzer, the panel on the left shows the type and mass of the ship, where it comes from or goes to, and when it arrives.

**To follow a ship:**

1. Find its **Departure** cloud and select it. With the analyzer, you see the destination and the date.
2. In the flight view, hold the right mouse button on the cloud and choose **Set hyperspace target to follow this departure**.
3. Check that the star is in range and that you have fuel for the way back. Then jump.

**You do not have to fly into the cloud.** It is a trace, not a gate. Your ship makes its own jump. A faster ship can even arrive before the one it follows.

**No clouds on the map?** Look at the last button at the bottom, and at the choice behind the gear: all, only arrivals, or only departures. Often there are none. You see them only in the system where you are, not at other stars. They also stay where they are when you run the map's clock.

## Good to know

- **A star nobody has explored** shows no map.
- **Mass, drive and cargo of another ship** appear only with a target scanner.
- **F7** opens the flat overview: the same system as a tidy row of planets, without ships. Right click on something there and choose **Show in System Map** to see it on this map, in the middle.

*Read in the code of r3.1 and r3.2. The view, the lists and Find my ship were seen in the running game. Following a cloud with the analyzer was not tried.*
