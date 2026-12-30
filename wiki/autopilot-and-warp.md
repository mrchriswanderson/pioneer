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

> **This page is by our fork.** It is not a copy from the official wiki. It describes release r3.1, and says what changes with r3.2, which is not published yet.

The autopilot flies from one place to another and lands. **Warp** makes the time run faster, so that a flight of hours takes minutes. Together they do most of the flying in Pioneer.

**In short:** let the autopilot fly between planets and stations. Watch it near moons. Go to 1x when anything looks wrong.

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
- **How it does this**, with an example and what to do when it comes in too fast: [How the autopilot flies and brakes](how-the-autopilot-flies.md) (from r3.2).

It does **not** look for pirates, pay fines, buy fuel, or check that your mission is in time.

## When it says no

| Message about | What it means |
| --- | --- |
| Gravity too high | The engines are too weak to land or hover there |
| Air pressure too high | The hull would break. An atmospheric shield helps |
| Docking refused | No free place, or none that is large enough. Wait a little, then order it again |
| Orbit impossible | There is no safe orbit at that height |

## The moon problem

**From a planet to one of its moons, or from an inner moon to an outer one, the autopilot of r3.1 can brake too late.** It then flies past the moon or hits it. In a test, a ship hit Thebe, a moon of Jupiter, at 3,730 m/s. **It is not the fault of warp**: it also happens at 1x. Details are in [issue 146](https://github.com/mrchriswanderson/pioneer/issues/146).

**From r3.2:** the autopilot brakes in time for moons, and time slows down before the ship arrives. The flight that hit Thebe was repeated with the repair, and the ship docked with its hull at 100%. The repair is still being tested ([pull request 145](https://github.com/mrchriswanderson/pioneer/pull/145)).

**In r3.1:**

- **Fly such trips by hand, at least the last part.** [How to fly without autopilot](how-to-fly-without-autopilot.md) explains how.
- If you use the autopilot, watch the distance and the speed. Half of the way should be braking.
- Not every flight goes wrong. In another test, two trips to Deimos and back were fine.

## How fast time may run

> **From r3.2** the time buttons show who set the speed, and why, and time slows down by itself while the autopilot flies. The page [Time acceleration](time-acceleration.md) explains the buttons, the colors, the gray box and all messages. The keys and limits below stay the same.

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

**You can force more speed:** hold **Ctrl** while you click or press the key. It does not work while you are under fire, or during docking and jumps. **Use it rarely.** The limits are there because a ship at high warp makes large steps, and can be inside a planet before anybody can react. From r3.2, Ctrl also switches off the slowdown for the autopilot.

**An unknown ship sets the time to 1x**, so that the AI can look at it. This needs a radar and a [connected AI](whats-new-in-r3.1.md#the-ai-copilot). You can speed up again afterwards.

## When to slow down yourself

1. **On the last part of a flight to a moon.** 10x or less, with a hand near the controls. From r3.2 the game does this by itself while the autopilot flies.
2. **When a ship comes closer** and you do not know what it wants.
3. **Before you give a new order.** At 10,000x, one second at the keyboard is almost three hours in the game.
4. **When you fly by hand.** Steering is hard above 10x.
5. **After a warning about fuel.** Look first, then decide.

## Good habits

- Fill the tank before each flight. There is no fuel on the way.
- Save before a long flight, or use [the game's own saves](log-book-and-saved-games.md).
- After an arrival, check that you really are docked before you walk away from the screen.
- Look at the route on the [System map](system-map.md) when the ship flies somewhere strange. The [Orbit planner](orbit-planner.md) helps with flying by hand.

*The orders and the limits were read in the code of r3.1. Test flights went from Mars to Mars High and to Earth, and docked there.*
