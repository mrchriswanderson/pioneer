---
name: mining
description: Mining asteroids in Pioneer -- what the ship needs, how to choose an asteroid, what comes out of the ground, what it earns, and when to stop. Read it before the first mining.
metadata:
  status: draft -- the mining was tried in the running game on one asteroid
  owner: Chris
  written: 2026-12-29
---

# Mining asteroids

**What this is.** How a captain fills the hold with ore. **What this is not:** a way to steer the ship. You give one order, and the ship aims, fires and catches by itself.

## 1. What the ship needs

| Part | Price, about | Good to know |
| --- | --- | --- |
| **Mining cannon** | $3,700 (5 MW), $10,600 (17 MW) | The small one needs a weapon place of size 2, the big one size 4. **It takes the place of a laser,** so in a ship with one place you cannot fight well |
| **Cargo scoop** | From $2,900, more for a big ship | It catches the pieces |
| **Free space** | | One ton for each piece |
| **Fuel** | | Mining stops at 25%, so that the ship gets home |

Both cannons break one piece with each shot. The big one only shoots a little slower and hits ships harder, so the small one is enough for mining.

## 2. Which asteroid

- `pioneer_nearby` marks asteroids with `asteroid: true`. Planets and other moons do not break.
- **Not near a station.** Weapons are a crime within 50 km of one, so asteroids with a base, such as Phobos, are refused.
- Nobody can see from far away how much metal is in the ground. **Look at the first five pieces.** Mostly carbon ore or rubbish means little metal: go somewhere else.
- **Look for an order first.** Some stations ask on the Bulletin Board for ore, "ORE WANTED", at a fixed price of 1.5 to 2.2 times the usual one. Accept it, mine, and dock there: they take the ore and pay. It may come in
  parts, but it must be complete by the date.
- Choose one near a station that buys ore. The flight takes far longer than the mining.

## 3. What comes out

| Piece | Usual price for a ton | When |
| --- | --- | --- |
| **Precious metals** | $2,180 | Rare, and most of the money: about one shot in 30 in good ground |
| **Metal alloys** | $75 | About one in 20 |
| **Metal ore** | $43 | Most of them, in good ground |
| **Carbon ore** | $21 | In poor ground |
| **Rubbish** | You pay to get rid of it | The ship leaves it behind |

## 4. How to do it

1. A standing order for an attack: your cannon is slow, so `escape` or `jump`.
2. `pioneer_fly` with `mine` and the asteroid. With `tons` it stops earlier. Speed up time for the flight there. While it mines, time goes at 1x.
3. `pioneer_wait` with a long time. `mined` in the program shows the goods, the shots, and the pieces that were missed.
4. It stops by itself when the hold is full, at 25% fuel, when somebody shoots near the ship, or when the player takes the controls. The ship then hovers above the ground.
5. Fly to a station that buys it. **The ore belongs to the player,** so the game asks before you sell it, except in full autonomy.

A full hold of precious metals is what pirates look for. Think of [law and danger](law-and-danger.md) before the flight home.

## Where this was read

`data/modules/Mining.lua`, `data/modules/AIBridge/Mining.lua`, `data/economy/commodities/mining.json`, `src/Projectile.cpp`.
