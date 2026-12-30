---
name: mining-asteroids
description: "How to mine an asteroid by hand or with the AI copilot, what the ship needs, what comes out, and what it earns."
metadata:
  status: current
  title: "Mining asteroids"
  source: "https://github.com/mrchriswanderson/pioneer"
  written: 2026-12-29
  license: CC-BY-SA-3.0
---

# Mining asteroids

> **This page is about our fork, from release r3 on,** not about the original Pioneer. It is not a copy from the official wiki. Please do not report problems with
> these parts to the Pioneer team.

A mining cannon breaks pieces off an asteroid, and a cargo scoop catches them. Mining by hand is a part of the original game. **New in r3 of this fork:** the AI copilot does it with one order.

## What your ship needs

| Part | Price, about | Good to know |
| --- | --- | --- |
| **Blast-mining cannon** | $3,700 for 5 MW, $10,600 for 17 MW | The small one is enough: each shot breaks off one piece with both. It takes the place of a laser, of size 2 or 4 |
| **Cargo scoop** | From $2,900 | Without it, the pieces only damage your ship |
| **Free space** | | 1 t for each piece |

Not every station sells them.

## Which asteroid

- **Only asteroids break.** Planets and other moons do not.
- **Not near a station.** Shooting within 50 km of one is a crime.
- **Look at the first five pieces.** Mostly carbon ore or rubbish means poor ground. Go somewhere else.
- **Close to a station that buys ore** is best, because the flight takes longer than the mining.

## By hand

1. Fly to the asteroid and come close to the ground, about 1 or 2 km above it. Stop there.
2. Point the bow at the ground and fire the cannon.
3. A piece flies off at 100 to 200 m/s. Fly into it. The scoop takes it, and the game says what you have collected.
4. Leave the rubbish. You would have to pay to get rid of it.
5. Before you fire again, look at your height.

This needs practice. When your hold is full, do not fly into more pieces.

## With the AI copilot

You need a [connected AI](https://github.com/mrchriswanderson/pioneer/wiki/Connect-an-AI-copilot).

1. Press **Let the AI fly**.
2. Write for instance: `Find an asteroid without a station and mine it until the hold is full.`
3. The ship flies there, shoots, and catches the pieces. It leaves the rubbish.
4. You can take over at any time with **Take controls**. The ship then stops above the ground.

It stops by itself when the hold is full, when the fuel is down to 25%, or when somebody shoots near the ship. It asks you before it sells the ore, except in **full autonomy**.

## What comes out

| Piece | Usual price for 1 t | How often in good ground |
| --- | --- | --- |
| **Precious metals** | $2,180 | About one shot in 30 |
| **Metal alloys** | $75 | About one in 20 |
| **Metal ore** | $43 | Most of them |
| **Carbon ore** | $21 | Mostly in poor ground |
| **Rubbish** | You pay for it | Mostly in poor ground |

**Most of the money is in the precious metals,** so it takes luck. We measured one trip: 16 t in about 7 minutes, worth about $600, without any precious metals. With average luck
in good ground, 16 t should bring about $2,400.

A full hold is what [pirates](pirates.md) look for, and with a mining cannon you have one laser less. Plan the way home.
