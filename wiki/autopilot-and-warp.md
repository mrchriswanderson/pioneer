---
name: autopilot-and-warp
description: "How to give the autopilot an order, what it does by itself, where it is not safe, how fast time may run near planets and ships, and when to slow down."
metadata:
  status: current
  title: "Autopilot and warp"
  source: "https://github.com/mrchriswanderson/pioneer"
  written: 2026-12-30
  license: CC-BY-SA-3.0
---

# Autopilot and warp

> **This page is by our fork.** It is not a copy from the official wiki. It describes release r3.2, and says where older releases are different.

The autopilot flies from one place to another and lands. **Warp** makes the time run faster, so that a flight of hours takes minutes. Together they do most of the flying in Pioneer.

**In short:** let the autopilot fly between planets and stations. Go to 1x when anything looks wrong.

## Give an order

In the flight view, hold the **right mouse button** on a planet, station or ship, or on its name. A ring of icons opens. Move to an icon and let go.

| Target | Orders |
| --- | --- |
| **Station or port** | **Dock with**, request docking clearance, fly to vicinity of |
| **Planet or moon** | Low, medium or high orbit, fly to vicinity of |
| **Ship** | Fly to vicinity of |

**To stop it:** press the button beside the circle in the middle of the screen (**Disable autopilot**). You then have the controls, and the ship keeps its speed.

Every ship needs an autopilot on board. The ship of the Mars start has one. **A new ship from the Ship Market has none**, and a new one costs $1,400.

## What it does by itself

- It takes off when you are docked, and pulls in the landing gear.
- It turns, speeds up, turns around in the middle and brakes.
- With **Dock with**, it asks for a place within reach of the station, puts the gear out and lands.
- It keeps some fuel back for braking.
- **How it does this**, with an example and what to do when it comes in too fast: [How the autopilot flies and brakes](how-the-autopilot-flies.md).

It does **not** look for pirates, pay fines, buy fuel, or check that your mission is in time.

## When it says no

| Message about | What it means |
| --- | --- |
| Gravity too high | The engines are too weak to land or hover there |
| Air pressure too high | The hull would break. An atmospheric shield helps |
| Docking refused | No free place, or none that is large enough. Wait a little, then order it again |
| Orbit impossible | There is no safe orbit at that height |

## The moon problem

**Repaired in r3.2.** From a planet to one of its moons, or from an inner moon to an outer one, the autopilot of r3.1 and older releases can brake too late. It then flies past the moon or hits it. In a test, a ship hit Thebe, a moon of Jupiter, at 3,730 m/s. Details are in [issue 146](https://github.com/mrchriswanderson/pioneer/issues/146).

The same flight with r3.2 docked at Thebe, with the hull at 100%.

**With an older release,** fly such trips by hand, at least the last part, or get the [newest one](https://github.com/mrchriswanderson/pioneer/releases). [How to fly without autopilot](how-to-fly-without-autopilot.md) explains how.

## When the ship is stuck in a station

The autopilot does not know how to get out of a tight place inside a station. If it pushes against a wall or flies back and forth, press **Disable autopilot**. Then fly out slowly by hand, or let a connected AI do it: [Playing with your AI](playing-with-your-ai.md#when-the-ship-is-stuck).

## How fast time may run

> **Time slows down by itself while the autopilot flies,** and the last part runs at 1x. The time buttons show who set the speed, and why. The page [Time acceleration](time-acceleration.md) explains the buttons, the colors, the gray box and all messages.

You choose the speed at the bottom left, or with these keys:

| Key | Speed |
| --- | --- |
| **Page Up**, **Page Down** | One step faster or slower |
| **Shift+F1** to **Shift+F5** | 1x, 10x, 100x, 1,000x, 10,000x |
| **Shift+Esc** | Pause |

**The game sets a limit, and slows down by itself:**

| Where you are | Fastest |
| --- | --- |
| Somebody shot at you | 1x |
| Less than 1 km from something large | 1x |
| Another ship is near | 10x |
| Docking, taking off, or jumping | 10x |
| Close to a planet, up to a tenth of its radius high | 10x |
| Up to 1.5 times its radius high | 100x |
| Up to 4 times its radius high | 1,000x |
| Farther out | 10,000x |

Around large planets and stars the limits end earlier, so the numbers are only a guide.

**You can force more speed:** hold **Ctrl** while you click or press the key. It does not work while you are under fire, or during docking and jumps. **Use it rarely.** The limits are there because a ship at high warp makes large steps, and can be inside a planet before anybody can react. Ctrl also switches off the slowdown for the autopilot.

**An unknown ship sets the time to 1x**, so that the AI can look at it. This needs a radar and a [connected AI](whats-new-in-r3.1.md#the-ai-copilot). You can speed up again afterwards.

## When to slow down yourself

1. **When a ship comes closer** and you do not know what it wants.
2. **Before you give a new order.** At 10,000x, one second at the keyboard is almost three hours in the game.
3. **When you fly by hand.** Nothing slows time down for a moon or a station then. Steering is hard above 10x.
4. **After a warning about fuel.** Look first, then decide.

## Good habits

- Fill the tank before each flight. There is no fuel on the way.
- Save before a long flight, or use [the game's own saves](log-book-and-saved-games.md).
- After an arrival, check that you really are docked before you walk away from the screen.
- Look at the route on the [System map](system-map.md) when the ship flies somewhere strange. The [Orbit planner](orbit-planner.md) helps with flying by hand.

*The orders and the limits were read in the code of r3.1, and the slowdown in that of r3.2. Test flights with r3.2 went for instance from Amalthea and Io to Thebe, from Mercury to Earth, and from low orbits to ports on Mars and Earth. All of these docked with the hull at 100%. Other flights did not: see the [known faults](whats-new-in-r3.2.md#known-faults).*
