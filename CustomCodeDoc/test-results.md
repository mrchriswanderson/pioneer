---
name: test-results
description: The result of the full test run of each release -- which tests passed, how long they took, what was repeated, and what was not tested.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-31
---

# Test results of the releases

**What this is.** One section for each release, from r3.2 on, with the result of its full run. What the tests check, and how the full run goes: [testing.md](testing.md).
**What this is not:** the results of the single changes. Those are in their pull requests.

## r3.2.1

**The code of the release:** r3.2 with one repair, for time that stayed at 1x (B-428, [issue 480](https://github.com/mrchriswanderson/pioneer/issues/480)). Tested on 2027-01-01 on a Mac with Apple silicon, in hidden windows.

**In short:** what the repair touches passed. The other tests did not run again. Their last results are those of r3.2, below.

| Test | Result |
| --- | --- |
| `unit` | Passed, 28 of 28 |
| `time-back` | Passed. 1,000x runs 17 ms after it is asked for. With r3.2 time is still at 1x after 2 seconds |
| `autopilot-arrival` | Passed. Docked at Thebe with 100% hull |
| The packed app | It starts, opens a new game, and opens two games saved with r3.1 and three saved with r3.2. In each, time ran for 30 seconds of game time, and the game could be saved again. The published download did the same with two games of each. The fifth, an autosave of r3.2, was tried only with the build before the tag |

## r3.2

**The code of the release:** `5ae5f3145` (2027-01-01). Tested on a Mac with Apple silicon, one test after the other, all in hidden windows.

**In short:** all 42 tests passed in the end, but not all on this last commit. The full run on `f30f9643b` found two faults in the docks of the stations. After each correction only the tests of what it touches ran again.

### What ran where

- **On the code of the release, 11 tests, all passed:** `autosave`, `closed-exit`, `distress-call`, `dock-large-station`, `escape-pod`, `gone-ships`, `leave-and-load`, `leave-by-back`, `leave-station`, `slow-moves`, `unit`.
- **Not on the code of the release, 31 tests:**
  - The last run was on `488ac2ef1`, 11 tests: `arrow-keys`, `automatic-run`, `autopilot-arrival`, `beam-saves`, `fork`, `game`, `land-from-above`, `loose-ore`, `mining`, `quit-in-jump`, `start-options`.
  - The last run was on `f30f9643b`, 20 tests: `age`, `ai-pictures`, `ai-radar`, `ai-radio`, `ai-rocks`, `copilot-copy`, `destination`, `find-my-ship`, `flight-recorder`, `gone-cloud`, `lua-names`, `mined-rocks`, `mining-height`, `real-rocks`, `renderer`, `rock-names`, `rubbish`, `ship-parts`, `show-in-system-map`, `time-speed`.

Between these commits the game changed only in `src/SpaceStation.cpp` and `src/SpaceStation.h`. The rest are tests and documents.

| Test | `f30f9643b` | `488ac2ef1` | `5ae5f3145` |
| --- | --- | --- | --- |
| `age` | passed, 23 s | - | - |
| `ai-pictures` | passed, 39 s | - | - |
| `ai-radar` | passed, 30 s | - | - |
| `ai-radio` | passed, 19 s | - | - |
| `ai-rocks` | passed, 128 s | - | - |
| `arrow-keys` | **failed**, 163 s | **failed**, 164 s | - |
| `automatic-run` | passed, 25 s | passed, 20 s | - |
| `autopilot-arrival` | passed, 123 s | passed, 186 s | - |
| `autosave` | passed, 35 s | passed, 34 s | passed, 35 s |
| `beam-saves` | passed, 20 s | passed, 17 s | - |
| `closed-exit` | - | passed, 15 s | passed, 18 s |
| `copilot-copy` | passed, 6 s | - | - |
| `destination` | passed, 52 s | - | - |
| `distress-call` | passed, 79 s | passed, 52 s | passed, 58 s |
| `dock-large-station` | passed, 538 s | passed, 558 s | passed, 538 s |
| `escape-pod` | passed, 202 s | passed, 206 s | passed, 216 s |
| `find-my-ship` | passed, 31 s | - | - |
| `flight-recorder` | passed, 47 s | - | - |
| `fork` | **failed**, 3 s | passed, 2 s | - |
| `game` | passed, 14 s | passed, 13 s | - |
| `gone-cloud` | passed, 46 s | - | - |
| `gone-ships` | passed, 19 s | passed, 20 s | passed, 20 s |
| `land-from-above` | passed, 646 s | passed, 619 s | - |
| `leave-and-load` | passed, 85 s | passed, 84 s | passed, 80 s |
| `leave-by-back` | passed, 470 s | passed, 252 s | passed, 218 s |
| `leave-station` | passed, 404 s | **failed**, 398 s | passed, 206 s |
| `loose-ore` | passed, 235 s | passed, 225 s | - |
| `lua-names` | passed, 2 s | - | - |
| `mined-rocks` | passed, 90 s | - | - |
| `mining` | passed, 103 s | passed, 115 s | - |
| `mining-height` | passed, 240 s | - | - |
| `quit-in-jump` | passed, 7 s | passed, 7 s | - |
| `real-rocks` | passed, 169 s | - | - |
| `renderer` | passed, 1 s | - | - |
| `rock-names` | passed, 103 s | - | - |
| `rubbish` | passed, 187 s | - | - |
| `ship-parts` | passed, 1 s | - | - |
| `show-in-system-map` | passed, 22 s | - | - |
| `slow-moves` | passed, 390 s | passed, 393 s | passed, 392 s |
| `start-options` | passed, 30 s | passed, 27 s | - |
| `time-speed` | passed, 44 s | - | - |
| `unit` | passed, 79 s | - | passed, 79 s |

`leave-by-back` ran three times on each of the first two commits: one passed and two hung on `f30f9643b`, all three passed on `488ac2ef1`.

### What failed, and why

| Test | Cause | Now |
| --- | --- | --- |
| `leave-by-back` hung | The test. After a slow move the ship holds itself still, as it should, and the test waited for it to drift out (B-380) | Corrected. 7 of 7 passes |
| `arrow-keys` on `f30f9643b` | The test. It turned the sector map to its limit first, where it cannot turn | Corrected. 3 of 3 passes |
| `arrow-keys` on `488ac2ef1` | The test. The Mac was busy, and the map turned the right way, but only by two pictures | Corrected. 2 of 2 passes, alone, on `488ac2ef1` |
| `fork` | The commit had no branch name in the clone | Passes on a branch |
| `leave-station` on `488ac2ef1` | Very likely the game: a ship that appears in a used bay stood far from its pad (B-410). The test puts its ships into used bays, and one lost 2% of its hull | Corrected in the game. 3 of 3 passes, in half the time |

**Found with the takeoffs below, not by a test:** a closed exit kept every ship behind it docked for good (B-409). It has a test now, `closed-exit`.

### Flights of the autopilot

Flown for the corrections of 2026-12-31 and 2027-01-01. Where nothing else is said, with the autopilot of the release. They are not lasting tests, because most take long or start from a private saved game.

| Flight | Result |
| --- | --- |
| To Metzger Orbiter behind Haas Settlement, three weights | 3 of 3 docked, never below 9,400 km. The test copies before sank to between 133 and 242 km |
| 35 dockings at the seven stations of Altair, five kinds of ships, 1x, one ship at a time | 35 docked, no loss of hull. Flown with the correction for large stations (B-402), before the two for the braking (B-400), which do nothing so near a station |
| 140 dockings there, ten kinds of ships, 10x, two ships at a time | 117 docked, 23 touched the edge of their bay, mostly with 0 to 3% loss of hull, at worst 36% (B-405). None struck a station from outside. Also flown before B-400 was final |
| A loaded Kanara from Mars to Torvalds Platform, the station at eight different places | 6 docked, 2 did not (B-403). r3.1: 5 of the same 8 |
| A full Xylophis from Jupiter to Earth, 15 days | It arrived, and was still closing in on the station, 450 km up, when the test's time ended. r3.1 lost this ship |
| A full Xylophis from Amalthea to Triton, 83 days | It arrived, and crept the last 190 km (B-408). Stopped before it docked |
| **A full DSMiner from Jupiter to Earth** | **Lost**, as with r3.1 (B-403) |
| 161 takeoffs of 23 kinds of ships from the seven stations of Altair, on the code of the release | All 161 got out, and none struck anything. On an earlier state of 2026-12-31, 22 did not get out within 200 seconds (B-409, B-410) |
| The escape pod, after a takeoff by autopilot, at Ashworth Orbital | The new ship stands on its pad and is out after 11 seconds. Before, 28 seconds (B-410) |
| The saved cases of B-300, and Amalthea to Thebe | All docked |

**The first landing of an AI captain on the ground** (B-391), in test copy 12, from the record of that flight: Kwong Drilling Station 21, a port on the moon Masuda, with 100% hull. The lowest reserve for braking was 19%, at a height of 45 km and 1,235 m/s. The ship came to a full stop at 15 km and again 577 m above the ground. The last measurement was 33 m/s at 110 m, still braking with 16.7 m/s2.

### Known faults in r3.2

- **A full DSMiner can be lost on autopilot** to a station in a low orbit at a planet like Earth, because it is too weak to hold itself there (B-403, [issue 436](https://github.com/mrchriswanderson/pioneer/issues/436)). Fly the last part by hand, or go to another station. r3.1 has it too.
- Other heavy ships can need a lot of fuel to catch a station behind its planet (B-403).
- **At 10x a ship can touch the edge of its bay**, and one of 60 was lost there (B-405, [issue 437](https://github.com/mrchriswanderson/pioneer/issues/437)).
- With less than 25% fuel the autopilot creeps the last way (B-408, [issue 445](https://github.com/mrchriswanderson/pioneer/issues/445)).

### Not tested

- The 31 tests above, on the last commit.
- A clearance for docking that runs out on the way.
- A real AI at work with the changes of PR 385 and PR 394.
- A heavy ship at every place of a station's orbit, other than the eight above.
- Other Macs, and other systems than macOS.
