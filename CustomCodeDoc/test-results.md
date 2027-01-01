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

## r3.2

**State:** `f30f9643b` (2026-12-31), on a Mac with Apple silicon, one test after the other, all in hidden windows.

@@TABLE@@

### Flights of the autopilot

Flown for the corrections of 2026-12-31, with the code of this state. They are not lasting tests, because most take long or start from a private saved game.

| Flight | Result |
| --- | --- |
| To Metzger Orbiter behind Haas Settlement, three weights | 3 of 3 docked, never below 9,400 km. The test copies before sank to between 133 and 242 km |
| 35 dockings at the seven stations of Altair, five kinds of ships, 1x, one ship at a time | 35 docked, no loss of hull. Flown with the correction for large stations (B-402), before the two for the braking (B-400), which do nothing so near a station |
| 140 dockings there, ten kinds of ships, 10x, two ships at a time | 117 docked, 23 touched the edge of their bay, mostly with 0 to 3% loss of hull, at worst 36% (B-405). None struck a station from outside. Also flown before B-400 was final |
| A loaded Kanara from Mars to Torvalds Platform, the station at eight different places | 6 docked, 2 did not (B-403). r3.1: 5 of the same 8 |
| A full Xylophis from Jupiter to Earth, 15 days | It arrived, and was still closing in on the station, 450 km up, when the test's time ended. r3.1 lost this ship |
| A full Xylophis from Amalthea to Triton, 83 days | It arrived, and crept the last 190 km (B-408). Stopped before it docked |
| **A full DSMiner from Jupiter to Earth** | **Lost**, as with r3.1 (B-403) |
| 139 takeoffs of 23 kinds of ships from seven stations | None struck anything. 22 more did not leave their dock within 200 seconds: @@STUCK@@. Flown before the corrections of this evening |
| The saved cases of B-300, and Amalthea to Thebe | All docked |

An AI captain also landed a ship at Kwong Drilling Station 21, a port on a moon, in test copy 12, with 100% hull.

### Not tested

- A clearance for docking that runs out on the way.
- A real AI at work with the changes of PR 385 and PR 394.
- A heavy ship at every place of a station's orbit, other than the eight above.
- Other Macs, and other systems than macOS.
