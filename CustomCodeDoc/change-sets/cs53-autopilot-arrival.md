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
| **Work item** | B-232, [issue 146](https://github.com/mrchriswanderson/pioneer/issues/146). Also B-298, [issue 241](https://github.com/mrchriswanderson/pioneer/issues/241), and B-296, [issue 242](https://github.com/mrchriswanderson/pioneer/issues/242) |
| **Status** | `LIVE-VERIFIED` in hidden games: sec. 5 |
| **Touches** | `src/ShipAICmd.cpp`, `src/ShipAICmd.h`, `src/ShipAICmdMine.cpp`, `src/SpaceStation.cpp`, `src/SpaceStation.h`, `src/Game.cpp`, `src/Game.h`, `src/lua/LuaGame.cpp`, `data/meta/CoreObject/Game.meta.lua` |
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

**How much is in reserve:** the autopilot plans with 81% of its braking (upstream aims at 0.9 of the possible speed), so docking keeps about 20% back. The way down to a mining site ('mine')
keeps another 20% back, so about 35%, and its fast part ends 3 km above the ground (`RESERVE` and `FAST_HEIGHT` in `src/ShipAICmdMine.cpp`), because hills came close before.

### Turning at 1x (B-298)

At 1x the autopilot turned the ship around one axis after the other, with the engines off until it was done. That comes from upstream and looks good with quick ships. Our heavy ships turn slowly (cs16), so a ship coasted
when it had to brake: at 455 m/s past its station. **Now** the autopilot's flights turn and thrust at once, as they always did at 10x and more. Fights and missiles keep the old way (`WaitForTurns`).

**The crash of 2026-12-30 beside the port of Thebe is not repeated.** A copilot switched from 10x to 1x on the way down, and the ship hit the ground. This coasting fits, but it is not proven to be the cause.

### Turning fuel (B-251)

At 1x the direction the autopilot flies in trembles by up to 0.0006 from one step to the next. The ship followed that 60 times a second, often with strong thrust, so its turning thrusters burned most of the fuel: about 0.3% of the tank
in 5 seconds of even braking, against 0.003% for the engines. **Now** the autopilot's flights come on target in about half a second (`AIM_SECONDS` in `src/AutopilotArrival.h`). At 100x and more nothing changes. Fights and missiles aim as before.

Beside a turning orbital station the ship did the same around its long axis: `AIFaceUpdir` knew how fast the station turns, but not in which direction, and turned with and against it in turn. Now it turns along with the station.

### Leaving a moon (B-341)

The straight way to a goal can be clear of the moon that the ship leaves, and the thrust still leads into it: most of the thrust matches the speed of the goal, in another direction. From an orbit of Amalthea to Thebe a ship came down to the
height of the highest mountains, and burned about 5% of its tank there. **Now** the autopilot looks ahead (`ThrustsInto`). When its thrust leads too near to the moon, it first flies along the ground and up a little, until the way is free.
Only when the goal is elsewhere, not in an orbit around the same body.

### A station that flies away around the planet (B-300)

From Mars the ship often reaches Earth far behind Torvalds Platform. It flies around Earth after the station. As soon as the straight way was clear, it turned towards the station and matched its speed, which so far around the planet points down into it. The ship
sank, saved itself, and began again until the tank was empty. r3.1 does the same. **Now** it looks ahead here too, and keeps flying around the planet until the station is near enough (`m_chasesAround`).

### A station that goes around its planet while the ship brakes (B-400)

Two rules above went too far when the station is in an orbit near its planet and the ship comes from another planet. r3.1 does not have these two faults.

- **Braking:** the autopilot counted the fall of the station as help, as for a moon. But a station near a planet goes around several times while the ship brakes, so its fall points to all sides and adds up to nothing. A loaded Kanara braked too late and flew past Torvalds Platform at 80 km/s. **Now** the fall counts
  only as far as it lasts for the whole braking (`LastingFall`): all of it for a slow moon, almost nothing for such a station. A quarter of the braking stays in reserve for the station's own speed (`ORBIT_RESERVE`).
- **Flying around:** the rule of B-300 began far away from the planet, when the ship still had the whole way to brake. It used up the fuel, and led low over the ground. **Now** it begins within three times the distance of the station from the middle of the planet (`CHASES_WITHIN`).

From a saved game, to Metzger Orbiter behind Haas Settlement, with three weights of the ship: before, it sank to between 133 and 242 km. Now it stays above 9,400 km, as in r3.1, and docks with as much fuel.

Tested too with a loaded Kanara to Torvalds Platform, the station at eight different places: 6 of 8 docked, r3.1 5 of the same 8. [Issue 444](https://github.com/mrchriswanderson/pioneer/issues/444).

**Still open:** a heavy ship can miss a station that is behind its planet when it arrives, and needs a lot of fuel to catch it. r3.1 has that too (B-403, [issue 436](https://github.com/mrchriswanderson/pioneer/issues/436)).

### A port on the ground (B-391)

The rule for a station that flies away (B-300, above) also worked for a port on the ground of the planet. The way there always leads down, so after every pass over the port the ship flew around once more. At Histone it went back and forth some 86 to 115 km above the port,
for 20 minutes and more, and used almost 5% of its fuel in 15 minutes. Giving the order again did not help. **Now** the rule leaves out every goal that belongs to the planet itself (`goalOnBody`). Tested by `land-from-above`: ports with strong gravity for their size, hardly any gravity, thin air and about 1 g, and a
station in orbit. r3.1 does not have this fault. [Issue 410](https://github.com/mrchriswanderson/pioneer/issues/410).

### The size of a station (B-402)

The autopilot kept clear of a station by its parking distance and 1 km more. That is 4 km for every station, and the largest kind reaches out 6.8 km. When the entrance of the bay was on the far side and the straight way passed between 4 and 6.8 km from the middle, the autopilot took it for free. A ship
struck Metzger Orbiter and was lost. **Now** it keeps clear by at least the size of the station (`MaxEffectRad`). 140 ships of ten kinds docked at the seven stations of Altair, at 10x: 5 struck a large station hard before, none after. r3.1 has the fault too. Tested by `dock-large-station`. [Issue 435](https://github.com/mrchriswanderson/pioneer/issues/435).

### A closed exit (B-409)

A station closes an exit while a ship takes off there. When that ship was destroyed on its way out, nobody opened the exit again, and every ship behind it stayed docked for good, also after loading. **Now** an exit stays closed only while a ship really takes off there (`SpaceStation::FreePorts`). The station looks when a ship is gone,
and when a game loads, so a saved game that has the fault frees itself. This is no fault of the autopilot: it was found with its takeoffs. r3.1 has it too. Tested by `closed-exit`. [Issue 447](https://github.com/mrchriswanderson/pioneer/issues/447).

### A ship that appears in a used bay (B-410)

A ship does not always fly into its bay. After the escape pod the player's new ship appears there, and so do traders and ships of missions. The station placed such a ship where the last one in that bay had ended its takeoff, and not on the pad: up to 1 km beside it in the largest stations, and mostly farther with each ship.
Its takeoff led the whole way back. **Now** it starts in the middle of its pad (`SpaceStation::SetDocked`). Six ships in one bay of Johnston Depot: before, the last one stood 1 km off and needed 109 seconds to get out. Now all need 11 to 13 seconds. Tested by `closed-exit`. [issue 449](https://github.com/mrchriswanderson/pioneer/issues/449).

### Out of a station (B-349)

The bays of the largest stations in orbit lead out through the middle of the station. The autopilot takes a station for a solid ball: inside it, it wants to fly away from the middle, which is back towards the bay. In r3.1 the engines
waited while the ship turned (B-298), so the ship had passed the middle before it was done, and flew out on the other side. With cs53 it braked while it turned, stopped inside, and flew into the wall: Chris's ship lost half its hull
at Clarke's Station. **Now** a ship that has just come out of its bay (`JustLeftBay`, 120 seconds) flies straight on with the main engine until it is out of the station.

**Straight on is where the bay points,** in the axes of the station (`GetWayOut`), and not where the ship drifts. At first it was the direction of its speed. When the order comes a few seconds after the bay, the ship has only the
sideways speed of the turning station, about 5 m/s.

**The same for all orders (B-368, [issue 365](https://github.com/mrchriswanderson/pioneer/issues/365)).** At first this was a part of "fly to" only. An order for a high orbit around Europa steers by itself at once, because Clarke's Station is lower than that orbit, so the ship turned
inside the station and hit it. Now `FlyOutOfStation` is asked in one place, `Ship::AITimeStep`, before any order, for all ships. An order that must not wait for it says so with `LeavesStationFirst` (holding the position). And on the way into an orbit the autopilot looks out for a station that is near.

**It ends when the ship is not on that way (B-376, [issue 382](https://github.com/mrchriswanderson/pioneer/issues/382)).** A large station has a second way out, behind the bay, and the slow move "go to the exit" can take it. For 120 seconds after the launch every order still flew the ship to where its bay points. From the other side that is straight back through the station, at full thrust, and a ship was lost. Now the ship also knows where its bay released it (`GetWayOutFrom`). When it is more than 20 m behind that point, flies back at more than 5 m/s (`OnTheWayOut`), or is out, the rule ends for this launch. A game that was saved by an older test copy within those 120 seconds loads without the rule.

- **The player's own hands always win:** without an autopilot order nothing of this runs. Stopping the autopilot ends it too.
- **Stations on the ground** are left as before.
- **A launch by hand** is not covered (B-370, [issue 371](https://github.com/mrchriswanderson/pioneer/issues/371)): that ship is still on its pad, where the way straight on is blocked. With an order at that moment it scrapes along the bay, as before.
- **What it does not do:** it does not look out for other ships at the exit (B-345). A formation or a fight with a ship on the other side of the station does not fly around the station.

## 3. Time slows down by itself (Chris, 2026-12-30)

"We should have it slow down but it will restart the warp to the level it was."

While the autopilot flies, each frame looks for the body that the ship would reach first, by its speed and distance. Planets, moons and stations count, which are on every map.
The time left is counted in seconds of game time, for a ship that brakes evenly:

| Time may run at | When at least this is left |
| --- | --- |
| 10,000x | 1 hour |
| 1,000x | 10 minutes |
| 100x | 2 minutes |
| 10x | 30 seconds |

These are the second numbers of 2026-12-31 (Chris), to try out. Before, they were 10 hours, 1 hour, 5 minutes and 2 minutes, and for some hours 6 hours, 30 minutes, 4 minutes and 1 minute. An even braking from 10,000x takes about 47 seconds on the clock in place of 2 minutes: 3 s at 1,000x, 5 s at 100x, 9 s at 10x, and 30 s at 1x.

- **The goal of the autopilot always counts,** also when the ship flies a little sideways or around a moon, and also on the way into an orbit (B-296: there time went back to 1,000x too early). Other bodies count when they are near the ship's path.
- **A ship that hardly moves counts too.** At 10,000x it gains about 2 km/s in one step of the physics, so beside a station it would be there at once. The time left is therefore the fewest seconds in
  which the ship can speed up and stop again. Below 30 seconds only the present speed counts, so a slow ship goes on docking at 10x. A body also counts when it is between the ship and its goal, even before the ship flies that way. This is one way to get the crash into station rings
  at 10,000x that the original project has as issue 6169. That crash was not repeated here.
- **What it does not do:** the autopilot does not steer around a station that is not its goal. Slow time gives the AI and the player the chance to act, no more. And with Ctrl, or when the AI overrules it
  for that body, nothing slows time for it.
- **The numbers are in one place,** `SECONDS_FOR` in `src/AutopilotArrival.h`. Chris agreed to the steps on 2026-12-30, after the first, longer limits kept time at 1x for too long. After a flight he changed the last one from 30 seconds to 2 minutes,
  so that the AI and the player have more time to look and act. On 2026-12-31 he chose the present ones. A setting for the player is planned for r8 (B-361).
- **The chosen speed comes back** when the way is clear, with a margin of 25%, so that time does not jump up and down.
- **Another speed that is chosen during the flight** is the one that comes back.
- **After shots or a missile** time stays at 1x until the player or the AI asks for more (Proposed).
- **It is planned ahead,** in the game itself and in each frame, from the map. It does not wait until a body is near, and no script is in between.
- **Other ships:** as before, time runs at 10x at most when one is within 100 km. **At high speed this comes too late:** at 1,000x it helps only when the two come together at less than
  about 1.5 km/s (calculated, not measured). A slowdown for a ship gives no message of its own.
- **The watch for unknown ships (B-092)** goes to 1x while an AI listens, and it remembers the speed that was asked for, not the slowed one. So both go back to the same speed.
- **`SlowDownFor`** in `src/Game.cpp` is the one place that slows time for a thing: a limit and the thing. The programs of the ship computer (B-236, r4) can use it too.
- **The player can force a speed** with Ctrl, as before. A flight by hand has the old limits only.

- **No jumping up and down (B-341, [issue 318](https://github.com/mrchriswanderson/pioneer/issues/318)).** When time goes down, the game takes back the last step of thrust (`Ship::TimeAccelAdjust`, upstream, against overshooting). Beside Amalthea time jumped between 100x and 10x
  in nearly every frame, so a ship at full thrust kept 66 m/s, sank and burned its fuel. Now time stays slow for at least 3 real seconds after each step down (`HOLD_SECONDS`).
- **The hold counts only at the speed time went down to (B-428, [issue 480](https://github.com/mrchriswanderson/pioneer/issues/480)).** It is kept as game time: 3,000 seconds after a step down to 1,000x. When time then went to 1x for another
  reason, those 3,000 seconds lasted 50 minutes, whatever speed was asked for. `AutopilotArrival::Hold` now also keeps the speed. The unit test has the rule, and the test `time-back` flies it. With r3.2 time
  still runs at 1x after 2 seconds, with the correction it runs at 1,000x.
- **The name is that of the body that counts.** Upstream's older limit, by distance only, can be slower than the one for the goal. Then its body is named, with its distance and no seconds.
- **For the goal itself** the message says that time stays slow until the ship is there, not that it goes back to 10,000x when the way is clear.
- **The same step for the same body** is told at most once a minute, and a step up is not told until time runs as asked (B-340).

## 4. The AI knows, and may overrule it

- The AI and the player are told what is in the way, how far it is, the old and the new speed, and which speed comes back. The first step down, the step to 1x and the way back end the AI's wait.
- The AI may overrule a slowdown (Chris: "I am also good to have the AI Overwrite the warp change for that event/object"): `pioneer_time` with `ignore_slowdown` and a short reason. It counts for
  that one body, until the ship has passed it. **The goal itself cannot be overruled in the last 5 minutes,** and the AI is told so (Proposed): at 10,000x the ship would fly through the station.
  This limit (`LAST_SECONDS`) stays at 5 minutes, because one step of the physics at 10,000x is 167 seconds.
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

- **Turning at 1x and orbits** (2026-12-30), all with the hull at 100%:

  | Flight | Old turning | New turning |
  | --- | --- | --- |
  | From rest 462 km from an orbital station, 71 t | Coasted past it at 455 m/s, away from it at up to 397 m/s, not docked after 8 minutes of game time | Docked |
  | To the port of Thebe, 81 t, 1,000x asked | Docked, 125 s for the last 20 km | Docked, 115 s |
  | The same, held at 10x on the way down, then 1x | At 11, 7 and 4 km: docked each time | At 7 km: docked |
  | Hover over Amalthea, then dock at Thebe, 81 t | Docked | Docked |
  | High orbit, Thebe to Amalthea, 1,000x asked | Not flown | In orbit, 199 km up. Time stayed at 100x and 10x |

- **Turning fuel** (2026-12-30), at 1x, hull at 100% in all:

  | Flight | Before | With the slower aim |
  | --- | --- | --- |
  | Fly to Thebe, 67 t, two minutes of flying and braking: fuel at the end | 80.9% | 84.8%, at the same place within 0.3 km |
  | Amalthea to the port of Thebe, 67 t: fuel after docking | 73.1% | 76.7% |
  | Mars to Torvalds Platform near Earth, 11 t (B-300) | Stuck beside Earth: 3 flights of 4, and 1 of 1 with r3.1 | Docked, 23.3% left. One flight |
  | The same, from a save in the middle of the stuck part, 20% left | Stuck | Docked, 17% left |
  | Docking at Torvalds Platform, 11 t: fuel for the last 2 km | 22.9% to 20.5% | 22.9% to 22.7% |
  | High orbit of Thebe, and of Jupiter, ordered while flying away from Thebe | Not flown to the end | Both end in a round orbit |

- **From an orbit of Amalthea to the port of Thebe** (2026-12-30, B-341), 67 t, 10,000x asked:

  | | Fuel while leaving Amalthea | Docked |
  | --- | --- | --- |
  | Before | 90% to 60%, sank to 48 km, still there after 2,000 s | No |
  | Time no longer jumps | 90.2% to 84.3%, down to the height of the highest mountains | Yes, 77.7% left, hull 100% |
  | And it flies around the moon first | 90.2% to 89.6% | Yes, about 83% left, hull 100% |
  | The same from another point of the orbit | 78.6% to 78.2% | Yes, about 72% left, hull 100% |

  10,000x past a planet near the path has not been flown. The second and third flight and those to Amalthea and from Mercury were flown before a ship that hardly moves counted, and before the faster docking.

- **The test `autopilot-arrival`** flies a similar trip with a ship of 81 t. With the old braking it fails: 6.0 km/s at 200 km from Thebe, now 1.2. It also checks that the old speed comes back, that the AI hears both, and that the AI can overrule the slowdown for one body.

## 6. Later

- **B-297:** dock without the stop 15 km from the station ([issue 248](https://github.com/mrchriswanderson/pioneer/issues/248)).
- **B-234:** the autopilot also speeds time up by itself. **B-235:** a window with options for all this.
