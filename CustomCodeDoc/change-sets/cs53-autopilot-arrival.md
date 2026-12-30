---
name: cs53-autopilot-arrival
description: Change set cs53 -- the autopilot brakes in time for a moon, and slows time down by itself before it arrives. Read it before you change how the autopilot brakes, or how fast time may run.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs53: the autopilot arrives safely

| | |
| --- | --- |
| **Change set** | cs53 |
| **Work item** | B-232, [issue 146](https://github.com/mrchriswanderson/pioneer/issues/146) |
| **Status** | `LIVE-VERIFIED` in hidden games: sec. 5 |
| **Touches** | `src/ShipAICmd.cpp`, `src/ShipAICmd.h`, `src/Game.cpp`, `src/Game.h`, `src/lua/LuaGame.cpp`, `data/meta/CoreObject/Game.meta.lua` |
| **Files of ours** | `src/AutopilotArrival.h`, `src/test/TestAutopilotArrival.cpp`, `CustomCodeBuildScripts/tests/autopilot-arrival.sh`, and small additions to `data/modules/AIBridge/AIBridge.lua` and `copilot/src/server.ts` |
| **Related** | [Ships turn like real ships](cs16-ship-turning.md), [the escape pod](cs29-escape-pod.md) |

## 1. Why (Chris, 2026-12-30)

The AI had the autopilot dock at Thebe Gas Refinery, 40,000 km from Amalthea, at 100x. The ship hit Thebe at 4.1 km/s. The escape pod saved everybody.

## 2. The mistake

The autopilot (`AICmdFlyTo`) works out how hard it can brake. It counted the gravity of the body that it flies around, here Jupiter. On the way outward,
Jupiter pulls the ship back, so the autopilot counted on that help. **But Thebe falls around Jupiter too.** What counts is only the difference between the two, and that is
small. The autopilot therefore braked too late. Its thrusters also held the ship against the whole pull, so it braked with less than full thrust.

The result does not depend on how fast time runs. It is worst straight outward and over a short distance. The code is the same in r3.1, and comes from upstream.

**Now** the fall of the target counts too (`GetTargetFall`, `BrakingAccel`). For a place that does not fall, such as a spot on the ground below, nothing changes.

**Only the part along the way to the target counts,** in the braking and in the steering. A first version also corrected the sideways steering. That led the ship 7,000 km nearer to Jupiter, where the check
against falling into the planet turned it again and again: a trip from Io took 63% of the fuel in place of 16%. So keep `targfall` along `reldir`.

## 3. Time slows down by itself (Chris, 2026-12-30)

"We should have it slow down but it will restart the warp to the level it was."

While the autopilot flies, each frame looks for the body that the ship would reach first, by its speed and distance. Planets, moons and stations count, which are on every map.
The time left is counted in seconds of game time, for a ship that brakes evenly:

| Time may run at | When at least this is left |
| --- | --- |
| 10,000x | 10 hours |
| 1,000x | 1 hour |
| 100x | 5 minutes |
| 10x | 2 minutes |

- **The goal of the autopilot always counts,** also when the ship flies a little sideways or around a moon. Other bodies count when they are near the ship's path.
- **A ship that hardly moves counts too.** At 10,000x it gains about 2 km/s in one step of the physics, so beside a station it would be there at once. The time left is therefore the fewest seconds in
  which the ship can speed up and stop again. Below 2 minutes only the present speed counts, so a slow ship goes on docking at 10x. A body also counts when it is between the ship and its goal, even before the ship flies that way. This is one way to get the crash into station rings
  at 10,000x that the original project has as issue 6169. That crash was not repeated here.
- **What it does not do:** the autopilot does not steer around a station that is not its goal. Slow time gives the AI and the player the chance to act, no more. And with Ctrl, or when the AI overrules it
  for that body, nothing slows time for it.
- **The numbers are in one place,** `SECONDS_FOR` in `src/AutopilotArrival.h`. Chris agreed to the steps on 2026-12-30, after the first, longer limits kept time at 1x for too long. After a flight he changed the last one from 30 seconds to 2 minutes,
  so that the AI and the player have more time to look and act.
- **The chosen speed comes back** when the way is clear, with a margin of 25%, so that time does not jump up and down.
- **Another speed that is chosen during the flight** is the one that comes back.
- **After shots or a missile** time stays at 1x until the player or the AI asks for more (Proposed).
- **It is planned ahead,** in the game itself and in each frame, from the map. It does not wait until a body is near, and no script is in between.
- **Other ships:** as before, time runs at 10x at most when one is within 100 km. **At high speed this comes too late:** at 1,000x it helps only when the two come together at less than
  about 1.5 km/s (calculated, not measured). A slowdown for a ship gives no message of its own.
- **The watch for unknown ships (B-092)** goes to 1x while an AI listens, and it remembers the speed that was asked for, not the slowed one. So both go back to the same speed.
- **`SlowDownFor`** in `src/Game.cpp` is the one place that slows time for a thing: a limit and the thing. The programs of the ship computer (B-236, r4) can use it too.
- **The player can force a speed** with Ctrl, as before. A flight by hand has the old limits only.

## 4. The AI knows, and may overrule it

- The AI and the player are told what is in the way, how far it is, the old and the new speed, and which speed comes back. The first step down and the way back end the AI's wait.
- The AI may overrule a slowdown (Chris: "I am also good to have the AI Overwrite the warp change for that event/object"): `pioneer_time` with `ignore_slowdown` and a short reason. It counts for
  that one body, until the ship has passed it. **The goal itself cannot be overruled in the last 5 minutes,** and the AI is told so (Proposed): at 10,000x the ship would fly through the station.
  The reason is in the chat window and the game's log. The AI is warned when the ship is on course to hit the body, but it is not stopped.

## 5. Tests

- **The unit test** checks the formulas.
- **The flight was calculated outside the game** (2026-12-30), with a copy of the autopilot's formulas and the moons as in Chris's saved game. The model leaves out the flight around a moon to its far side.

  | Amalthea to Thebe, 40,000 km | Speed when it comes near Thebe |
  | --- | --- |
  | Before, at 10x, 100x and 1,000x | 3.7 to 5.7 km/s. In the real crash: 4.1 |
  | Now, at 10x, 100x and 1,000x | 1.1 to 1.2 km/s |

- **The flight of the crash was repeated in the game** (2026-12-30), from the same place and at 100x:

  | Game | What happened |
  | --- | --- |
  | r3.1 | The ship hit Thebe at 3.7 km/s |
  | With cs53 | 1.2 km/s at 196 km from Thebe. Time slowed to 10x and then 1x, and the ship docked, with its hull at 100% |

- **More flights in the game** (2026-12-30), old and new braking from the same start. All ships docked or stopped with their hull at 100%:

  | Flight | Before | With cs53 |
  | --- | --- | --- |
  | Amalthea to Thebe past Jupiter, 390,000 km | Overshot: still 5.9 km/s at 1,119 km, then came back | Straight in, 3 hours in 3.0 real minutes |
  | Io to Thebe, 513,000 km | Overshot by 17,700 km, 16% fuel | Straight in, 11% fuel |
  | Docking from a low orbit of Thebe, 131 t | Docked, needed 7.2 m/s2 at most | The same |
  | Down to 2 km above Amalthea, as for mining, 131 t, from its orbit and from Thebe | Not flown | Stopped there at 70 m/s |
  | Mercury to Earth, 0.59 AU, up to 10,000x, tank kept full | Not flown | Docked, 40 hours in 1.9 real minutes |
  | At rest 462 km from an orbital station, 10,000x asked | Up to 1,000x beside the station | 10x at most, docked |
  | Mars, Cydonia, from a low orbit, tank kept full | Not flown | Docked, 4.0 real minutes |
  | Earth, London, from a low orbit, tank kept full | Not flown | Docked, 2.6 real minutes |

  10,000x past a planet near the path has not been flown. The second and third flight and those to Amalthea and from Mercury were flown before a ship that hardly moves counted, and before the faster docking.

- **The test `autopilot-arrival`** flies a similar trip with a ship of 81 t. With the old braking it fails: 6.0 km/s at 200 km from Thebe, now 1.2. It also checks that the old speed comes back, that the AI hears both, and that the AI can overrule the slowdown for one body.

## 6. Later

- **B-234:** the autopilot also speeds time up by itself. **B-235:** a window with options for all this.
