---
name: how-the-autopilot-flies
description: "How the autopilot flies and brakes from r3.2 on: when it starts to brake, why a heavy ship needs more room, how the time left sets the warp, docking and mining, what can be overruled, and what to do when an approach is too fast."
metadata:
  status: current
  title: "How the autopilot flies and brakes"
  source: "https://github.com/mrchriswanderson/pioneer"
  written: 2026-12-30
  license: CC-BY-SA-3.0
---

# How the autopilot flies and brakes

> **From r3.2.** This page is by our fork. It describes release r3.2. The autopilot of older releases brakes too late for some moons.

This page is for players who want to know what the autopilot does, and why. For the orders, read [Autopilot and warp](autopilot-and-warp.md). For the buttons and messages, read [Time acceleration](time-acceleration.md).

**In short:** the ship speeds up for a little less than half of the way, turns around, and brakes with its main engines for the rest. The autopilot always knows how fast it may be and still stop. When the goal comes near, the game slows time down, so that you and your AI can watch.

## The flight, step by step

1. **Take off.** It leaves the station or the ground, and pulls in the landing gear. Out of a station in orbit it flies straight on until it is clear of the walls.
2. **Speed up.** The main engines push at full power towards the goal.
3. **Turn around.** The bow points away from the goal, because the main engines are the strongest brakes. It begins early enough for a ship that turns slowly.
4. **Brake.** The speed falls evenly all the way to the goal.
5. **Arrive.** Near a station it hands over to the docking part. **Fly to vicinity of** ends about 15 km from a station, and much farther out from a planet or moon.

**On a short way, below 10,000 km, it first tries without turning around.** It then brakes with the weaker engines at the bow. If that is not enough, it turns.

**If a planet is in the way**, it flies around it. **If the ship falls towards a planet too fast**, saving the ship comes first: it turns to miss the planet, and goes on to the goal afterwards.

**When it leaves a moon**, it first flies along the ground and a little up, until the way is free. **When a station is far around its planet**, it follows the station in orbit, and turns towards it only when it is near. **It keeps clear of the whole station**, also of the largest ones.

## When does it start to brake?

Many times each second it asks: **how fast may I be here, and still stop at the goal?** It needs two things for that:

- **The distance** that is left.
- **The braking power:** the thrust of the engines, divided by the mass of the ship.

> Highest speed = square root of (2 x braking power x distance)

It flies at **90 %** of that speed, as a reserve. As long as the ship is slower, it speeds up. When the ship reaches that speed, it brakes.

**Gravity counts too.** Falling towards a planet costs braking power, and climbing away from it helps. A moon falls around its planet just like your ship does, so there only the difference counts. Release r3.1 got this wrong, and that was the [moon problem](autopilot-and-warp.md#the-moon-problem). A station goes around its planet quickly, so its fall counts only in part, and the autopilot keeps a quarter of its braking power back there.

**Fuel counts too.** The autopilot keeps a quarter of the tank back, or half of what is left when the tank is less than half full. With little fuel it flies slower, and glides in the middle. **Below a quarter of the tank** it can creep for hours on the last way to a station.

## Why a heavy ship brakes worse

The engines stay the same, but they have more to push. **Half the braking power means twice the way to stop.** Double speed means four times the way.

| Braking from 3 km/s | 120 t | 150 t |
| --- | --- | --- |
| Braking power, with engines of 3,000 kN | 25 m/s2 | 20 m/s2 |
| Way to stop | 180 km | 225 km |
| Time to stop | 2 minutes | 2.5 minutes |

The autopilot knows the mass at each moment, so a full hold is no danger by itself. The trip only takes longer. **You** need to know it when you fly by hand: a ship full of ore does not stop like an empty one. Burned fuel makes it lighter again.

## An example with numbers

A ship with engines of 3,000 kN, as in a Mola Mola, flies **40,000 km** from one moon to another. That is about the distance from Amalthea to Thebe, two moons of Jupiter.

| | 120 t | 150 t |
| --- | --- | --- |
| It speeds up for | 20 minutes | 22 minutes |
| Highest speed | 29.9 km/s | 26.8 km/s |
| It starts to brake, with this left | 22,100 km | 22,100 km |
| The whole flight in the game | 45 minutes | 50 minutes |
| Time goes from 100x to 10x at | 179 km, 2.7 km/s | 143 km, 2.1 km/s |

You see: **the ship is fast for a long time, and slow only at the very end.** 1,000 km sounds far, but at 6 km/s it is only a few minutes.

The numbers are calculated with the formulas of the autopilot, without the turn, gravity and the docking. A real flight takes a little longer.

## How the time left sets the warp

While the autopilot flies, the game works out in each step how soon the ship could be at the next planet, moon or station on its way. It uses the distance, the speed and the engines. **The less time is left, the slower time runs.** The steps are on the page [Time acceleration](time-acceleration.md#when-the-autopilot-slows-time-down).

- **It counts the time in the game**, not on your clock. Five minutes in the game are 3 seconds at 100x.
- **It looks ahead.** It does not wait until something is near.
- **The goal always counts.** Other bodies count when they are near the way.
- **A ship that stands still beside a station counts as near**, because at high warp it would be there at once.
- **Your speed comes back** when the way is clear.

**Warp does not make the braking worse.** In the calculated flight to Thebe, the ship arrives equally fast at 10x, 100x and 1,000x. Slow time is there for you and your AI: to look, to decide and to break off.

## Near the ground and at the station

**Docking** has three parts:

1. Fly to about 15 km from the station, and ask for a place.
2. Fly to a point in front of the dock.
3. Put the landing gear out, turn the ship the right way up, and go in slowly. Here it uses the engines at the **bottom**, which are weaker than the main engines.

If the gravity at a port is stronger than the bottom engines, or the air too thick for the hull, it refuses before the start.

**Mining** has a landing part of its own. The normal autopilot flies down to about 3 km above the asteroid, clear of the hills. On this way it keeps another 20 % of its braking power back. Then the ship points its bow at the ground, and comes down slowly until it hangs about 600 m above it. On a very small asteroid it is lower. While it mines, time stays at 1x. More about it: [Mining asteroids](mining-asteroids.md).

## What you and your AI can overrule

| Who | What | When |
| --- | --- | --- |
| **You** | Choose any speed | At any time. The limits still count |
| **You** | Force a speed with **Ctrl** | At any time, but not after shots, or while docking, taking off or jumping. Then nothing slows down for the goal either |
| **You** | Take the controls | At any time, also from the AI |
| **Your AI** | Choose any speed | While it flies. The limits still count |
| **Your AI** | Ignore the slowdown for **one** planet, moon or station | While time is slowed down for it, with a reason that you can read. **Not for the goal in the last 5 minutes** |

When the AI ignores the slowdown for something that the ship is about to hit, it gets a warning. The slowdown for the next thing on the way works again.

## When an approach looks too fast

**First check whether it really is.** Fast is normal until shortly before the end. This rule helps:

> Way to stop = speed x speed / (2 x braking power)

**Example:** 5 km/s with 20 m/s2 is 5,000 x 5,000 / 40 = 625,000 m, or **625 km**. With 900 km left, all is well. With 500 km left, the ship cannot stop in time.

If you do not know the numbers, look at the speed: it must fall steadily, and the ship must point away from the goal.

**This can still go wrong in r3.2:** a station that is behind its planet when you arrive. The autopilot can come in low or miss it. And a full DSMiner is too weak for a low orbit around a planet like Earth, and can be lost there. Save before such a flight. More: [Known faults](whats-new-in-r3.2.md#known-faults).

**If it is too fast:**

1. **Go to 1x.** It costs nothing, and gives you time.
2. **Do not just switch the autopilot off.** The ship keeps its speed, and flies on towards the ground.
3. **Order a high orbit around the same planet or moon.** It then has a goal beside the planet, not on it. Close to the ground it may only brake at first, and not climb.
4. **If there is no time even for that**, take the controls, turn the bow to the side and push. Missing the planet is enough. You do not have to stop.
5. **Then start again** from the orbit, with the same order. From there the ship begins slowly.
6. **At a station:** order the autopilot to fly to another place, and come back later.

A ship that flies past its goal is not lost. The autopilot brakes, turns and comes back. That costs fuel, so look at the tank.

*The method was read in the code of r3.2 on 2026-12-31. These flights were seen in the game, with the ship undamaged: Amalthea to Thebe, Io to Thebe, Mercury to Earth at up to 10,000x, and down to 2 km above Amalthea with a ship of 131 t. The example is calculated. The high orbit in place of a fast approach was flown once, in a test version of r3.2: ordered at 8.3 km above Amalthea and 743 m/s, the ship was down to 179 m/s at 2.6 km, undamaged. In that time it only braked, and did not climb. The other steps for a fast approach follow from how the autopilot works, and nobody has tried them yet.*
