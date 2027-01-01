---
name: star-jumps
description: Flying to other stars in Pioneer -- range, fuel, routes with stops, what waits at the other end, and the jump as an escape. Read it before the first jump.
metadata:
  status: draft -- the jumps were tried in the running game, the rest was read in the code
  owner: Chris
  written: 2026-12-26
---

# Jumping to other stars

**What this is.** How a captain gets to another star and back. **What this is not:** a list of stars. `pioneer_stars` knows them.

## 1. What a jump needs

- **A hyperdrive with fuel.** It has a tank of its own, apart from the main one. Fill both at every docking.
- **Range.** It falls with the weight of the ship, so a full hold reaches less far. `pioneer_stars` shows the range now and with a full tank.
- **Distance from a station or planet.** 1 km from an orbital station, 10 km above a planet. Closer costs a fine. `pioneer_jump` takes care of it.
- **Days.** A jump of 10 light years takes about a day, one of 30 about five, with a small ship and drive. Count them for a deadline.

## 2. Before you jump

1. `pioneer_stars` with the star: a station there? How safe? Can the ship get away again?
2. `pioneer_check` with the star, and solve what it says.
3. **A standing order** for an attack (sec. 4).
4. Tell the player in a sentence: where to, why, how many days.

**Never strand the ship.** No station means no fuel. The game asks the player before such a jump, except in full autonomy, and you should have a very good reason.

## 3. When the star is too far

`pioneer_stars` gives a route in which every stop has a station. At each stop: dock, fill the hyperdrive, jump on. Each stop costs about a day, because the ship
arrives far from the stations.

## 4. After the arrival

- The ship is near the star, hours from any station. The handles of places are new: ask `pioneer_nearby`.
- **Pirates look at a full hold** where the law is weak, and there is nobody to help. An unarmed ship with a full hold was destroyed in a test, on its way to the station.
- **The best escape is another jump.** The drive is ready in about ten seconds, and a station can be hours away. So with fuel left in the hyperdrive, the standing
  order `jump` is the right one for an unarmed ship. It goes to the nearest safe star with a station.
- Keep that much fuel back when you plan. When to jump: [pirates-with-a-weak-ship.md](pirates-with-a-weak-ship.md).

## 5. Is the mission worth it?

Jobs to other stars pay far more than local ones, and take days or weeks. Fuel for a jump is cheap. Your time, the risk and the way home are the real price. Look for a
second job in the same direction, and for one that brings you back.

## Where this was read

`data/modules/Equipment/Types.lua`, `data/libs/Ship.lua`, `data/modules/Pirates.lua`; `src/Space.cpp`, `src/Ship.cpp`.
