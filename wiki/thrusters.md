---
name: thrusters
description: How ships and missiles push and turn with their thrusters, what it costs in fuel, and how to place thrusters on a ship model. Coming in r3 of our fork.
metadata:
  status: current
  title: "Thrusters"
  source: "https://github.com/mrchriswanderson/pioneer"
  written: 2026-12-28
  license: CC-BY-SA-3.0
  categories: ["Ships"]
---

# Thrusters

> **Coming in r3.** This page is about our fork. In r2, a ship turns with one force from its data file, wherever its thrusters
> sit, and turning costs no fuel.

## Why the place matters

In space there is no air to push against. A ship turns only because a thruster pushes past its middle:

- **Twice as far out, twice the turn.** The same thruster turns a ship twice as hard when it sits twice as far from the middle.
- **Through the middle, no turn.** A thruster that points straight through the middle only pushes.
- **Always in pairs.** One thruster at the nose alone would push the whole ship sideways. So one at the nose pushes left while one at the
  tail pushes right, equally hard.
- **Weight counts.** A full hold makes the ship slower to turn. A long ship is harder to pitch and yaw than to roll.

## How the game works it out

1. **Place and direction** come from the ship's model, where every nozzle is marked.
2. **Strength** comes from the size of the nozzle. The main engines have a known thrust. Every other nozzle pushes as hard for its area as they do.
3. **The flight computer** fires all nozzles that help, in balanced pairs, those furthest out first. Engines at stern and bow help too:
   push on one side and brake on the other.
4. **The crew** sets the limit: at most 6 turns a minute, and at most 1 g at the seat. A small ship often could turn faster than its pilot can stand.

## Fuel

- **Main engines** throw out hydrogen at 7,900 to 18,900 km/s, so they use very little.
- **Side thrusters** are simple hydrogen rockets with 10 km/s. They use far more fuel for the same push.
- **Turning uses fuel**, for starting the turn and for stopping it. With an empty tank a ship can no longer turn.

## Missiles

A missile has no crew, so only its engine limits it.

- Its engine at the tail tilts by up to 8 degrees and steers. That works only while the engine burns.
- Small thrusters turn it when the engine is off, much more slowly.
- It carries 0.4 tonnes of fuel, enough for one to two minutes at full thrust, and gets lighter as it burns.
- Out of fuel it coasts. When it then flies away from its target, it destroys itself.

## For ship builders

- Mark nozzles in the model as `thruster_...`, or as `thruster_linear_...` when they mostly lift, brake or drive the ship. Both kinds can turn it.
  See [Creating ships and stations](creating-ships-and-stations.md).
- Put side thrusters close to the nose **and** the tail, and as many at one as at the other. What has no partner does not count.
- Give a fighter larger side nozzles. The area counts: twice the width is four times the push.
- For rolling, put them far out at the sides, at the top and at the bottom.
