---
name: cs46-pirate-sensors
description: Change set cs46 -- pirates get the same sensor limits as the player. An autopilot aims at what its radar last saw, a pirate loses the player behind a planet, searches and gives up. Read it before you send a ship after the player, or change how an autopilot aims.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs46: the same sensor limits for pirates

| | |
| --- | --- |
| **Change set** | cs46 |
| **Work item** | B-042 |
| **Status** | `LIVE-VERIFIED` in hidden games. No person has flown it yet |
| **Touches (upstream)** | `src/ShipAICmd.h`, `src/ShipAICmd.cpp`, `src/ship/Propulsion.h`, `src/ship/Propulsion.cpp`, `data/modules/Pirates.lua`, `data/pigui/modules/radar.lua` |
| **Files of ours** | `src/ship/RadarTrack.h`, `src/test/TestRadarTrack.cpp`, `data/modules/Sensors/Chase.lua`, `CustomCodeBuildScripts/tests/pirate-chase.sh` and `.lua`, `CustomCodeBuildScripts/tests/pirate-sensors.sh`; changed: `data/modules/Sensors/Tracks.lua`, `data/modules/TollTakers/TollTakers.lua`, `data/modules/PirateTypes/PirateTypes.lua`, `data/modules/AIBridge/AIBridge.lua`, `data/lang/module-sensors/en.json`, `copilot/src/server.ts`, `CustomCodeBuildScripts/measure-fights.sh` |
| **Design** | [Ship computer and sensors](../2026-12-29-ship-computer-and-sensors.md), sec. 8 and step 4 of sec. 9 |

## 1. What it is for

Pirates always knew where you were, and their autopilot aimed without error, 60 times a second. Chris decided on 2026-12-29 that they get the same limits as you.

| | Before | Now |
| --- | --- | --- |
| **Aiming**, every ship, yours too | At where the target is | At where it should be, by the last look of the radar: once a second, and twice a second inside gun range (4 km). Your fast radar looks twice as often as that, your combat radar four times |
| **A pirate finds you** | Always | By radar (100 km), by eye (10 km), or because your transponder says where you are. Only without a planet, moon or star between you |
| **You find a pirate** | Through a planet too | Also only without one between you |
| **A pirate loses you** | Never | After 10 s. It flies around the planet and searches for 3 minutes. Then it gives up |

Raiders of one party tell each other where you are. A toll taker or a lone pirate has only its own sensors.

**The transponder has a switch** (Chris, 2026-12-29: only this switch in r4, the rest of quiet running stays in r5). It is the radio signal that says where your ship is.

- **On,** as at the start of a game: everybody knows where you are, pirates too.
- **Off:** they know it only within 100 km, by their own radar, or within 10 km by eye.
- **The button** is in the corner of the radar screen. While the transponder is off, **Transponder off** stands there in yellow. The AI has the same switch: `pioneer_fight` with `transponder`. It tells the player, and does not ask.
- It is saved with the game.

## 2. How it works

- **Aiming:** `RadarTrack` keeps the last position, speed and acceleration. Between two looks the autopilot assumes that the target goes on like that. It believes a thrust only when two looks in a row show it, so a short dodge fools it and a steady burn does not. A ship that flies straight is hit as before, and a ship that dodges less often.
- **The property `radar_every`** says how often a ship's radar looks. A ship without it looks once a second. Inside 4 km the time is halved.
- **The search:** `Chase.lua`. The scripts of the pirates send their ships through it, **never with `AIKill` or `AIFlyTo` at the player**. When a pirate has lost the player, its autopilot has no target, so it cannot follow by accident.
- **Behind a planet:** `Tracks.between(a, b)`.

## 3. Open, or left out

- **Nobody minds a ship without a transponder yet.** The design wants a law for it near stations ([sensor parts](../2026-12-29-sensor-parts.md), sec. 6).
- **Without a radar** the ship has no radar screen, so the button is missing too. The AI can still switch.
- **There is no key for the switch.**
- **Traders behind a planet** stay on your screen: stations pass on where honest ships are. Pirates do not get that service.
- **Enemies of missions** (Combat, cargo runs, taxi and others) still know where you are, but their autopilot aims by radar too.
- **On its way to you** (farther than 16 km) an attacker flies to where you really are, as long as it knows of you.
- **Pirates have the plain radar only.** Fast ones for strong pirates have to be measured first.
- **A pirate that already attacks in an old saved game** keeps the old knowledge until it gets a new order.
- **Not in it:** an error of the radar itself, light delay, and arrays of stations and bands.
- **The estimate of the chance to win** was not changed. It is wrong by about as much as before.
- **Two equal ships can fight for a long time:** with the smallest gun against a strong pirate, about half of the fights are open after 5 minutes.

## 4. Tests

**2026-12-29:** `unit` checks the track. `pirate-chase` checks what a pirate knows and how it searches, with stand-ins for ships and a moon. `pirate-sensors` does the same in a real game, with the switch, and loads a saved chase. The button was looked at in pictures, on and off.

All tests of the suite pass with it. `measure-fights.sh` let the autopilot fly 27 kinds of fights, 10 times each, for at most 5 minutes:

| Aim | Won | Lost | Not over |
| --- | --- | --- | --- |
| Old: exact, 60 times a second | 71% | 27% | 1% |
| A look every second, and every thrust is expected to go on | 59% | 16% | 25% |
| A look every second, and only a thrust that two looks show | 58% | 14% | 28% |
| **The same, with a look every half second** | 72% | 20% | 8% |

The last row was chosen for gun range. Winning takes about as long as with the old aim. Ten fights are a small sample: a single line may be off by 30 points.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version. |
