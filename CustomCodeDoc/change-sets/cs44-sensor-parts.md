---
name: cs44-sensor-parts
description: Change set cs44 -- the first sensor parts. The radar screen, the map, the AI and the ship computer show only the ships that our sensors pick up or that say by radio where they are. Fast radar, combat radar and amplifier. Read it before you change who sees which ship.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs44: the first sensor parts

| | |
| --- | --- |
| **Change set** | cs44 |
| **Work item** | The first part of B-168 |
| **Status** | `LIVE-VERIFIED` in hidden games. Not yet flown by a person |
| **Touches (upstream)** | `src/Sensors.h`, `src/Sensors.cpp`, `src/SystemView.cpp`, `src/lua/LuaPiGui.cpp`, `src/ship/PlayerShipController.cpp`, `data/pigui/modules/radar.lua` |
| **Files of ours** | `data/modules/Sensors/Tracks.lua`, `data/lang/module-sensors/en.json`, `CustomCodeBuildScripts/tests/sensor-parts.sh`; changed: `data/modules/AIBridge/AIBridge.lua`, `data/modules/AIBridge/Sensors.lua`, `data/modules/AIBridge/Practice.lua`, `data/modules/ShipComputer/ShipComputer.lua` |
| **Design** | [Sensor parts](../2026-12-29-sensor-parts.md), sec. 2.1, 3, 4.2 and 5.1 |

## 1. What it is for

**Pirates can hide now.** Until r3.1 the radar screen showed every ship up to 1,000,000 km away, and the map showed all of them. Chris decided on 2026-12-29 that honest ships say by radio where they are, and pirates stay silent. So:

| Ship | You see it |
| --- | --- |
| **Traders, police and all others** | As before, from far away: they say where they are |
| **Pirates** | Only within the range of your radar: 100 km, or 140 km with an amplifier. Without a radar, 10 km |
| **A pirate that is your friend** | From far away: it tells you alone |

A pirate that leaves the range stays on the screen for 10 more seconds. Then it is gone, and it is no longer your target.

## 2. What you can buy

| Part | Goes into | What it does | Price | Tech level |
| --- | --- | --- | --- | --- |
| **Fast Radar** | The place of the radar | Looks twice a second | 2,400 | 6 |
| **Combat Radar** | The place of the radar | Looks four times a second | 9,500 | 10 |
| **Radar Amplifier** | The socket that every radar now has | 140 km, not 100 km | 1,500 | 5 |

- **How often a radar looks** counts for the ship computer: it reacts that much sooner.
- **In combat practice** a button changes the radar of your ship for free, to try them.
- **The radar screen** has a ring where your radar ends, and says **Radar 100 km**. The name of a ship that keeps silent gets "(no transponder)" when the mouse is on it.

## 3. How it works

- **One place decides:** `Tracks.lua`. It marks a ship that is not known with the property `not_seen`. The engine leaves such a ship out of the radar screen, the marks in space, the map and the choice of a target.
  The AI and the ship computer ask the same file.
- **Who is silent:** every ship made from one of the game's three pirate templates. The enemies of a **Combat** mission come from a changed copy, so you can still find them.
- **The reach of the AI** for scans, warnings and fights is now the range of the radar, not a fixed 100 km.

## 4. Different from the design, or left out

- **Pirates do not have these limits yet** (B-042). They still know where you are. The design wants both in the same step, so this must come next, before a release.
- **A combat radar has one socket, not two,** because there is only one module.
- **Range on a lost ship:** in its last 10 seconds it is shown where it really is, without a growing circle.
- **The map shows honest ships in the whole system,** not only up to 1,000,000 km.
- **Loose cargo, missiles and hyperspace clouds** are shown as before.
- **Without a radar** there is still no radar screen.
- **The amplifier has no drawback yet:** nobody can hear a radar.
- Not in it: the error of a radar, light delay, the larger radars, the other modules, infrared and the warning receiver.

**An old saved game** works. Its radar gets the socket. Pirates that were already in the system when it was saved are still visible.

## 5. Tests

**2026-12-29:** `sensor-parts` puts pirates 50, 120 and 200 km away and a trader 200 km away, in a hidden window. It compares the radar screen, the map, the AI and the ship computer, with each radar, with the amplifier and without a radar.
It loads two saved games. A third one, really made before this change, was loaded by hand. The marks in space and the key that chooses a target use the same rule in the engine, but were not tested.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version. |
