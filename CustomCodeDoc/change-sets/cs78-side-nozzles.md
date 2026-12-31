---
name: cs78-side-nozzles
description: Change set cs78 -- eight ships that turned too slowly since r3 get larger side nozzles in their models, with the sizes, the calculated times and what is still to measure. Read it before you change the nozzles of these ships, or fights that they are in.
metadata:
  status: for r4 -- calculated, not flown
  owner: Chris
  written: 2026-12-30
---

# cs78: larger side nozzles for the slow ships

| | |
| --- | --- |
| **Change set** | cs78 |
| **Work item** | B-111, [issue 308](https://github.com/mrchriswanderson/pioneer/issues/308) |
| **Status** | `COMMITTED`, for r4. Not flown yet |
| **Touches** | `CustomCodeBuildScripts/verify-fork.sh`, `data/models/ships/ac33/ac33.dae`, `data/models/ships/bluenose/bluenose_hi.dae`, `data/models/ships/bowfin/bowfin_hi.dae`, `data/models/ships/dsminer/dsminer_hi.dae`, `data/models/ships/molamola/molamola_1hi.dae`, `data/models/ships/pumpkinseed/pumpkinseed_1hi.dae`, `data/models/ships/venturestar/venturestar.dae` |
| **Builds on** | [cs23](cs23-thruster-placement.md): the size of the nozzles in the model decides the turning |

## 1. Why

Since r3 a ship turns by the place and size of its nozzles. The original models drew them only for the flames, so some big ships got tiny ones. Chris chose on 2026-12-30 (form Mac-1230-97bb): all of the ships below, in r4. The proposal: [ship ratings](../2026-12-30-ship-ratings.md) sec. 4.

## 2. What changed

Only the size of the nozzle points that push up, down and sideways. Their places, the shapes of the ships and the ship files stay. A flame grows with its point.

| Ship | Times as large | Turn by 180 degrees, full load | Tank for one turn | Grade |
| --- | --- | --- | --- | --- |
| `ac33` | 2.4, and the two main nozzle points 0.5, as in `venturestar` | 52.3 to 13.0 s | 0.09 to 0.45% | D to A |
| `venturestar` | 2.5 | 30.2 to 14.9 s | 0.20 to 0.50% | D to A |
| `bluenose` | 2.15 | 30.6 to 15.0 s | 0.10 to 0.22% | D to B |
| `dsminer` | 2.05 | 51.7 to 30.0 s | 0.10 to 0.22% | E to D |
| `bowfin` | 2.05 | 10.9 to 7.0 s | 0.11 to 0.17% | B to A |
| `pumpkinseed` | 2.2 | 12.1 to 6.9 s | 0.11 to 0.16% | B to A |
| `pumpkinseed_police` | The same model file | 12.7 to 7.1 s | 0.10 to 0.15% | B to A |
| `molamola` | 1.8 | 12.8 to 8.0 s | 0.14 to 0.21% | B to A |

**Trap:** in `bluenose_hi.dae` two nozzles share a name, four times over. Find a nozzle by its place in the file, not by its name.

## 3. Tests

| Check | Result |
| --- | --- |
| Calculated with `ship-rate.ts` | The table above. No other ship changed |
| The game's loader reads all eight models (`load-check.ts`) | Yes |

**Not checked yet:** the turning in the game, how the flames look, docking and landing with these ships, and the fights. Pirates fly some of them, so run `measure-fights.sh` before and after.

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version. |
