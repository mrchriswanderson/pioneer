---
name: spheres-and-distances
description: "What the circle around a station, the number under your ship and the spheres on the system map mean, and which planet or moon pulls on your ship. Planned for r4."
metadata:
  status: draft -- planned for r4, not built
  title: "Spheres and distances"
  source: "https://github.com/mrchriswanderson/pioneer"
  written: 2026-12-31
  license: CC-BY-SA-3.0
---

# Spheres and distances

> **Planned for r4, may change.** This page is by our fork. **No release shows this on the map yet.** The spheres themselves are in every release, and they are a part of the original game.

From r4 on, the [system map](system-map.md) shows how large a station is, how far your ship is from its center, and whose gravity pulls on you.

| On the map | What it means |
| --- | --- |
| **A thin gray circle around a station** | How far the station reaches, in its true size |
| **A number under your ship**, such as **463 m** | The distance from the center of your ship to the center of the station |
| **A dashed gray circle around a station** | Its sphere, 20 km from its center. A button hides it |
| **Dashed circles around planets and moons** | Their spheres. They are off at first, and you switch them on behind the gear. The one that you are in is a little brighter |

## Am I inside the station?

An icon marks only the center of a thing. So when you zoom in, your ship can seem to be beside a station while it is inside.

**Look at the thin circle.**

- **Your ship is outside the circle:** it is outside the station.
- **Your ship is inside the circle:** it is in the station or close to it. A station is not a ball, so there can be open space inside the circle. Look out of the window to be sure.

The circle appears when you zoom in far enough. Only stations in orbit have one.

## The number under your ship

It appears within 20 km of a station in orbit. **It does not tell you how far the next wall is.** At 463 m from the center you can float freely, or touch a wall.

## What is a sphere?

**A sphere is a round piece of space that belongs to a station, a planet or a moon, and moves along with it.** The game measures your place and your speed from its center. Spheres lie inside each other: Clarke's Station is in the sphere of Europa, and Europa is in the sphere of Jupiter.

| Sphere | How large | What it does |
| --- | --- | --- |
| **Station in orbit** | 20 km from its center | Your ship is carried along with the station. **Nothing pulls on it** |
| **Planet or moon, the outer one** | As far as its own gravity wins, or farther | Its gravity pulls on your ship. You can fly an orbit |
| **Planet or moon, the inner one** | To the top of the air, or a little above the highest mountains | The same gravity, and the sphere turns with the ground. If there is air, it brakes you |

Ships have no sphere of their own, so they get no circle. A base on the ground has none either: it is in the inner sphere of its planet or moon.

## Whose gravity pulls on me?

**Only one body pulls at a time:** the planet, moon or star whose sphere you are in. Near Europa it is Europa, and not Jupiter. In real space, all of them pull at once.

**Near a station in orbit, nothing pulls.** The station falls around its moon or planet, and its sphere takes your ship along. If you switch the engines off there, you float. If you drift farther than 20 km away, the moon or planet pulls on you again.

*Read in the code on 2026-12-31. The circles and the number are a plan, and were not seen in the game.*
