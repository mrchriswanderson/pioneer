---
name: cs77-mining-ship
description: Change set cs77 -- the Heterodon, a small ship of our own made for mining, its numbers, its model made by a script, and what was flown. Read it before you change that ship, its price, or the scripts that make ships.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2027-01-01
---

# cs77: the mining ship Heterodon

| | |
| --- | --- |
| **Change set** | cs77 |
| **Work item** | B-336, [issue 305](https://github.com/mrchriswanderson/pioneer/issues/305) |
| **Status** | `LIVE-VERIFIED` in hidden games, for r4. Shape and name are decided (Chris, 2026-12-30). The numbers are a proposal |
| **Touches** | `data/lang/ships/en.json`: three texts |
| **Files of ours** | `data/ships/heterodon.json`, `data/models/ships/heterodon/`, `CustomCodeBuildScripts/ships/`, `CustomCodeBuildScripts/dds.mjs`, `CustomCodeBuildScripts/tests/mining-ship.sh` |
| **Related** | [cs32](cs32-ai-mining.md), mining by the AI, and [cs76](cs76-ship-view.md), which shows the ship and the door of its mouth |

## 1. The ship

A small freighter for one job. Until now, a pilot who mines used a courier or a freighter that was made for something else.

| | Heterodon | Molamola | Skipjack |
| --- | --- | --- | --- |
| Price | $118,500 | $60,279 | $175,779 |
| Hold | 60 t | 72 t | 78 t |
| Seats | 2 | 1 | 2 |
| Mining cannon | up to 17 MW, on a mount of its own | none fits | 5 MW |
| Full load, thrust ahead / up | 2.5 g / 1.9 g | 2.3 g / 1.8 g | 3.2 g / 2.6 g |
| Size | 13 x 8 x 25 m | 12 x 9 x 14 m | 19 x 7 x 33 m |

- **What it pays for the large cannon:** one small weapon slot for a fight, and less range than the Skipjack.
- **Where it is sold:** as every ship with a price, in any shipyard, on the ground and in orbit, by chance. The price is without parts. Other traders fly it too.
- **The door of the scoop mouth** opens only in "Ships and parts". In flight, any part of the hull still catches a piece, as with all ships (B-335).

## 2. How it is made

`node CustomCodeBuildScripts/ships/export.mjs` writes the model and the textures from `heterodon.mjs`, without Blender. Do not edit the files in `data/models/ships/heterodon/` by hand. The README there has the source and the license (CC BY-SA 3.0).

To change the price or other numbers, edit `data/ships/heterodon.json`. Ships that are in a saved game take the new numbers too.

**A saved game with a Heterodon needs this ship file.** Never delete or rename it.

## 3. Tests

In hidden games on 2027-01-01, on a Mac:

- **Mining:** the test `mining-ship` puts the 17 MW cannon on its mount, mines 10 t of ore on Adrastea and stops above the ground with its hull at 100%. The cannon does not fit the small gun slot.
- **Open ground:** it landed beside a port on the Moon, with its hull at 100%.
- **Flights by autopilot, with a full load of 162 t:** a trip of 100 km in 142 s, docking at a station in orbit, a landing on a pad on Mars from orbit, and both takeoffs. At the takeoff from Mars, three test ships started at the same moment and touched, which cost it 0.1% of the hull.
- **Too much pressure:** it is made for 3 atm, as the Coronatrix. On Titan, with 3.6 atm, both lose hull all the time.
- **"Ships and parts"** draws it with all slots, flames, gear and the door of the mouth.

**Not tested:** buying one in a shipyard by hand, a fight, a trader who flies it, and the sound.

## History

| When | What |
| --- | --- |
| 2027-01-01 | First version of this page. The ship is for r4 (Chris). |
