---
name: cs88-pioneer-repairs
description: Change set cs88 -- five repairs from Pioneer, for spinning and landing by autopilot, the entrance of a station, guns that fire by themselves, and the fuel scoop. Read it before you merge upstream, or change the same places.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2027-01-01
---

# cs88: five repairs from Pioneer

| | |
| --- | --- |
| **Change set** | cs88 |
| **Work items** | B-275, [issue 201](https://github.com/mrchriswanderson/pioneer/issues/201), and B-271, [issue 187](https://github.com/mrchriswanderson/pioneer/issues/187). For r4 |
| **Status** | `LIVE-VERIFIED` in hidden games, 2027-01-01 |
| **Touches** | `src/ship/Propulsion.cpp`, `src/SpaceStation.cpp`, `src/Input.cpp`, `src/Input.h`, `src/core/GuiApplication.cpp`, `src/Ship.cpp`, `src/Ship.h`, `src/LangStrings.inc.h`, `data/libs/Ship.lua`, `data/libs/Event.lua`, `data/modules/FuelScoop.lua`, `data/lang/core/en.json` |
| **Files of ours** | `CustomCodeBuildScripts/tests/pioneer-repairs.sh` |
| **Related** | [cs16](cs16-ship-turning.md), [cs23](cs23-thruster-placement.md), [cs53](cs53-autopilot-arrival.md), [cs79](cs79-slow-moves.md) |

Chris chose them on 2026-12-30 as the first work of r4. The original Pioneer has a proposal for each one, all open on 2027-01-01.

## 1. Where they come from

The author of all the code is Sam Hopkins, and our commits carry that name. The code is under the GPL 3, the same license as the game. The numbers are Pioneer's, without a link on purpose.

| | The fault | Report | Repair, version read | Taken |
| --- | --- | --- | --- | --- |
| 1 | The ship rolls without end | 6485 | 6486, `50c6778a1f` | Yes, with our turning for each axis |
| 2 | It hangs above its pad | 6478, 6475 | 6480, `5ac3c74a36` | Yes |
| 3 | An invisible wall at a station | 6477 | 6479, `941aaf6623`, and the models of 6481 | The first half: sec. 2 |
| 4 | The guns fire while the ship only turns | 6424 | 6487, `4a4dd7da1a` | Yes |
| 5 | The tank does not fill to 100% by scooping | 5447 | 6489, `93cd55908c` | Yes, with one addition |

## 2. Each one in our game

1. **Rolling.** In flights and dockings it should not happen any more: since cs53 they turn all axes at once (B-298). It was left where a ship still turns one axis after the other, at 1x: on the long way to an enemy, in a formation, and for missiles. While such a ship turned, nothing stopped its roll. In our flights it ended after 12 to 16 seconds, not never.
2. **Hanging above the pad.** The same code was still here. On the way down, the autopilot took gravity off its thrust instead of adding it. When both were about equal, it seemed to have no thrust left. It depends on the ship and on gravity: a Coronatrix and a Sinonatrix landed well without the repair, but ships whose thrusters are as strong as the gravity of Earth hung some hundred meters above London and sank slowly.
3. **The invisible wall.** The entrance is a surface that starts the docking. For a ship on autopilot without a bay it was a wall. Our autopilot leaves on the other side (B-349), so it rarely meets it. A ship that turns around inside still did.
   - **We did not take the second half,** which carries a ship at 25 m/s until 500 m behind the exit, and the two station models that it needs. Our ships fly out by themselves, in 11 to 13 seconds. The ride takes about 54 seconds from the front bays of the large stations (calculated), and the exit is closed for the others meanwhile.
   - **One difference:** the entrance stays shut for a ship that waits to dock while another one takes off, as before. In the original repair it could fly in, where nothing may start its docking.
4. **The guns.** The game did not hear when a button or key was let go over a window. Left and right button together fire, so the next turn with the right button fired. Keys that are held while a menu opens now count as let go too.
5. **The scoop.** It put only whole tons into the hold, and from there only whole tons go into the tank. Now it fills the main tank first, in any amount, and then the hold. Three new messages say what it does. **Our addition:** the last bit sets the tank to exactly 100%, or rounding could make the messages change to and fro.

## 3. Tests

`CustomCodeBuildScripts/tests/pioneer-repairs.sh` has a part for each fault: `spin`, `door`, `guns`, `scoop` and `land`. `REPAIR_PARTS` chooses, and `REPAIR_ROOT` takes another built game, such as r3.2, to see the fault before its repair.

Seen in the game of r3.2 and then with the repairs, 2027-01-01:

| Part | r3.2 | With cs88 |
| --- | --- | --- |
| `spin`: four ships with a roll are told to attack at 40 to 60 km | The roll ends after 12.3 to 16.3 s | After 1.5 s |
| `door`: out of the largest station in orbit and back through its entrance, four times | Three hit the entrance, hull at 91% | None, hull at 100% |
| `guns`: a button let go over a window, a key let go in a text field and in a menu | The guns fire in all three | Silent in all three |
| `scoop`: tank at 95%, 2 t of room in the hold | The hold is full and the tank at 94.8% | The tank at 100%, then the hold, no message more than twice |
| `land`: Xylophis at London, about 1 g | Docked after 289 s | After 109 s |
| `land`: Bluenose at London | After 301 s | After 116 s |
| `land`: Bluenose at Cydonia on Mars | Not flown | After 95 s |

The endless climbing and sinking of the original report did not appear here. Formations and missiles were not flown.

## 4. At the next merge from Pioneer

When Pioneer takes these proposals, the merge meets the same places. Take theirs for 1, 2, 4 and 5, and keep our turning for each axis (cs16) and the exact 100%. For 3, look at the second half again: it changes how ships leave, which cs53 does here.

## History

| When | What |
| --- | --- |
| 2027-01-01 | First version. |
