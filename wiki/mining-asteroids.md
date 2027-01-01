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

> **This page is about our fork, and describes release r3.2,** not about the original Pioneer. It is not a copy from the official wiki. Please do not report problems with
> these parts to the Pioneer team.

A mining cannon breaks pieces off an asteroid, and a cargo scoop catches them. Mining by hand is a part of the original game. In this fork the AI copilot can do it with one order (since r3), and the pieces are rocks with real weight (since r3.2).

## What your ship needs

| Part | Price, about | Good to know |
| --- | --- | --- |
| **Blast-mining cannon** | $3,700 for 5 MW, $10,600 for 17 MW | The small one breaks 1 to 3 rocks out of the ground with each shot, the big one 3 to 6. The big one is for ships with a large hold. It takes the place of a laser, of size 2 or 4 |
| **Cargo scoop** | From $2,900 | Without it, the pieces only damage your ship |
| **Free space** | | Most rocks have 2 to 5 t |

Not every station sells them.

## Which asteroid

- **Only asteroids break.** Planets and other moons do not.
- **Not near a station.** Shooting within 50 km of one is a crime.
- **Look at the first five rocks.** Mostly carbon ore or rubbish means poor ground. Go somewhere else.
- **Close to a station that buys ore** is best, because the flight takes longer than the mining.

## The rocks

**A rock is as heavy as it is large.** Each one has a label, such as *Metal ore, 1.2 m, 5 t*.

| | |
| --- | --- |
| **Weight** | Most have 2 to 5 t. The small cannon breaks out up to 12 t, the big one up to 28 t. Precious metals always have 1 t |
| **Speed** | Small rocks fly off with 20 to 45 m/s, big ones much slower |
| **Too heavy for the hold?** | Shoot it. It breaks into 2 to 4 smaller ones, and nothing is lost. A rock of 1 t is destroyed |

**Catch them gently.** The scoop takes only what touches your ship at **less than 20 m/s**. A faster rock hits the hull and bounces off. In a test, a rock of 7 t at 80 m/s cost the ship of the Mars start 2.5% of its hull.

**The color on the radar shows the kind:**

| Rusty red | Silver white | Gold | Violet | Dim gray |
| --- | --- | --- | --- | --- |
| Metal ore | Metal alloys | Precious metals | Carbon ore | Rubbish |

On the flight screen, only the 5 nearest rocks and the 5 nearest precious ones show their names. Hold the mouse over a dot to see the others.

## By hand

1. Fly to the asteroid and come close to the ground, about 1 km above it. Stop there.
2. Point the bow at the ground and fire the cannon.
3. Fly slowly towards a rock, and touch it at less than 20 m/s, compared with the rock. The game says what you have collected.
4. Shoot the rubbish, or leave it. In the hold it is worth nothing, and you would have to pay to get rid of it.
5. Before you fire again, look at your height.

This needs practice. **Look at what is behind a rock before you shoot at it.** A shot flies on.

## Shoot the rubbish

Rubbish up to 5 t turns into dust. Bigger rubbish breaks first. **Sometimes something of value was inside:** precious metals in about 1 of 100 small pieces, and 1 or 2 t of what the ground gives in 1 of 10 big ones. Nobody can see it before the shot.

## With the AI copilot

You need a [connected AI](https://github.com/mrchriswanderson/pioneer/wiki/Connect-an-AI-copilot).

1. Press **Let the AI fly**.
2. Write for instance: `Find an asteroid without a station and mine it until the hold is full.`
3. The ship flies there, shoots, and catches all good rocks before the next shot. It breaks the ones that are too heavy, and shoots the rubbish.
4. You can take over at any time with **Take controls**. The ship then stops above the ground.

**More to say:**

| You want | Say for instance |
| --- | --- |
| Only the best | `Mine, but keep only precious metals and alloys.` |
| One rock | `What rocks are around us?`, then `Catch the one with 5 t.` or `Break the big one.` |
| No cleaning | `Mine, and leave the rubbish alone.` |

**What you leave waits for you.** Ore that nobody caught stays at the asteroid until you leave the star system, up to 1,000 t. When the AI comes back to mine, it collects that ore first. If it keeps only the best, the visits take turns: one hold of the waiting ore, then one hold of the best. By hand, you do not find this ore again.

**It keeps its distance from the ground.** While it catches rocks, the ship looks ahead, stays about 120 m up, and climbs over hills. It leaves a rock that lies lower.

It stops by itself when the hold is full, when the fuel is down to 25%, or when somebody shoots near the ship. It asks you before it sells the ore, except in **full autonomy**.

## What comes out

| Rock | Usual price for 1 t | How often in good ground |
| --- | --- | --- |
| **Precious metals** | $2,180 | About one rock in 30 |
| **Metal alloys** | $75 | About one in 20 |
| **Metal ore** | $43 | Most of them |
| **Carbon ore** | $21 | Mostly in poor ground |
| **Rubbish** | You pay for it | Mostly in poor ground |

**Most of the money is in the precious metals,** so it takes luck.

| Way to mine | What it brings |
| --- | --- |
| **Catch everything** | A hold of 16 t is full after about 3 shots and one minute. With average luck it is worth about $1,200 |
| **Keep only the best** | Much more for each hold, but it takes longer. An AI filled 32 t with precious metals and alloys in 12 minutes, worth about $33,000 |

The first line is calculated with the usual prices. The second is one flight of a real AI in a test version of r3.2, without shooting the rubbish. With that, it takes longer. The flights to the station come on top.

A full hold is what [pirates](pirates.md) look for, and with a mining cannon you have one laser less. Plan the way home.
