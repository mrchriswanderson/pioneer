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
| **Free space** | | Most rocks have 2 to 5 t. One that is heavier than the free room must be broken first |
| **Fuel** | | Mining stops at 25%, so that the ship gets home |

The small cannon breaks 1 to 3 rocks out of the ground with each shot, the big one 3 to 6, and some of those have more than 20 t. The big one is for ships with a big hold.

## 2. Which asteroid

- `pioneer_nearby` marks asteroids with `asteroid: true`. Planets and other moons do not break.
- **Not near a station.** Weapons are a crime within 50 km of one, so asteroids with a base, such as Phobos, are refused.
- Nobody can see from far away how much metal is in the ground. **Look at the first five rocks.** Mostly carbon ore or rubbish means little metal: go somewhere else.
- Choose one near a station that buys ore. The flight takes far longer than the mining.

## 3. What comes out

A rock of 1 to 12 t (up to 28 t with the big cannon) that is as wide as it is heavy: 3 t of ore are 1 m wide. Small ones fly fast, big ones slowly.

| Rock | Usual price for a ton | When |
| --- | --- | --- |
| **Precious metals** | $2,180 | Rare, always 1 t, and a big part of the money: about one rock in 30 in good ground |
| **Metal alloys** | $75 | About one in 20 |
| **Metal ore** | $43 | Most of them, in good ground |
| **Carbon ore** | $21 | In poor ground |
| **Rubbish** | You pay to get rid of it | The ship shoots it into dust. Rarely, something of value was inside |

## 4. How to do it

1. A standing order for an attack: your cannon is slow, so `escape` or `jump`.
2. `pioneer_fly` with `mine` and the asteroid. With `tons` it stops earlier. Speed up time for the flight there. While it mines, time goes at 1x.
3. `pioneer_wait` with a long time. `mined` in the program shows the goods in tons, the shots, and the rocks that were missed or broken. `shots` are those at the ground, `cleaning_shots` those at rubbish.
   After the good rocks the ship shoots the rubbish, so that the place stays clean. `clean: false` skips that and saves time.
   With `keep` you choose the kinds, such as `precious_metals, metal_alloys`, and with `max_tons` what must be broken first.
4. It stops by itself when the hold is full, at 25% fuel, when somebody shoots near the ship, or when the player takes the controls. The ship then hovers above the ground.
5. Fly to a station that buys it. **The ore belongs to the player,** so the game asks before you sell it, except in full autonomy.

**What you leave stays there.** Ore that you do not catch waits at the asteroid until you leave the star system, up to 1,000 t. `floating_ore_t` in `pioneer_nearby` shows how much. When you come back to mine, the ship collects it
before it shoots new rocks. With `keep` the visits take turns: one hold of that ore, then one hold of what you keep (`turn` in `mined`). `floating: false` leaves the ore. That pays more for each hour, so ask the captain which they want.

**One rock at a time.** `pioneer_radar` with kind `cargo` lists what floats around: handle, kind, tons, size, speed and distance. `pioneer_fly` with `catch` flies gently into the one you choose, and `break` shoots a big one
into 2 to 4 smaller ones, and rubbish up to 5 t into dust. The scoop takes only what touches the ship below 20 m/s. **Faster, it is a crash,** and a rock of 7 t at 80 m/s costs a small ship 2.5% of its hull. So never steer into rocks by other ways.

**Rubbish can hold a surprise.** One small piece in 100 is precious metals inside, and one big piece in 10 (5 t or more) holds 1 or 2 t of what the ground gives. You see it only after the shot, and an event tells you.

**A small hold is soon full.** With 16 t it is worth more to be choosy: leave carbon ore, and first catch gold and alloys.

A full hold of precious metals is what pirates look for. Think of [law and danger](law-and-danger.md) before the flight home.

## Where this was read

`data/modules/Mining.lua`, `data/modules/AIBridge/Mining.lua`, `data/economy/commodities/mining.json`, `src/MinedPiece.cpp`, `src/CargoBody.h`.
