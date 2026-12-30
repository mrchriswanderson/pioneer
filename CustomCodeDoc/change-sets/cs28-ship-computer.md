---
name: cs28-ship-computer
description: Change set cs28 -- the first piece of the ship computer. In combat practice, a Lua program in a closed room flies the ship, and a chain of radar, port, CPU and port decides how late it reacts. Read it before you change the computer, its delays, or what a program can reach.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs28: the ship computer, first piece

| | |
| --- | --- |
| **Change set** | cs28 |
| **Work item** | B-120 |
| **Status** | `COMMITTED`. Flown by a script in hidden test copies, not by a person yet |
| **Touches** | `CMakeLists.txt`, `src/Pi.cpp` |
| **Files of ours** | `src/shipcomputer/ProgramRoom.h`, `src/shipcomputer/ProgramRoom.cpp`, `src/shipcomputer/LuaShipComputer.h`, `src/shipcomputer/LuaShipComputer.cpp`, `src/test/TestProgramRoom.cpp`, `data/modules/ShipComputer/ShipComputer.lua`, `data/programs/careful-fighter.lua`, `data/modules/AIBridge/AIBridge.lua`, `data/modules/AIBridge/Practice.lua`, `CustomCodeBuildScripts/tests/ship-computer.sh`, `CustomCodeBuildScripts/measure/FlyShipComputer.lua`, `CustomCodeBuildScripts/measure/MeasurePrograms.lua` |
| **Design** | [The ship computer and its sensors](../2026-12-29-ship-computer-and-sensors.md), step 1 of sec. 9 |

## 1. What it is for

One question: **does the reaction of the first computer feel right?** So this piece has no shop, no programs by an AI and no saving, and it works only in combat practice.

## 2. How to fly it

1. Main menu, **Combat practice**.
2. In the window **Ship computer**, press **Let the computer fly**.
3. In the window **AI copilot**, choose a fight. The computer stays on for the next fights too.
4. **Take controls** gives you the ship at once, at any moment. So does switching off the autopilot. Then the program stays off until you press the button again.

| The window shows | |
| --- | --- |
| **Four bars** | The delay of each part. The slowest one is marked |
| **It is deciding on / True right now** | What the program knows, how old that is, and what is true at this moment |
| **It does now** | The order that it follows |
| **The last four decisions** | Each with its reason, how late it came, and what the shields had become by then |

A lost fight ends the game at once. The main menu then shows the last decisions of that fight.

## 3. The chain

Everything is in `ShipComputer.lua`. **The numbers to change are in `M.parts`.**

| Part | Speed | Delay in the test fights |
| --- | --- | --- |
| Radar | A look each second | Up to 1.0 s |
| Port in | 100 words in a second. The own ship is 8 words, each track 8 | 0.2 to 0.3 s |
| CPU | 200 steps in a second. A step is one instruction of Lua | 0.2 to 0.4 s |
| Port out | 20 words in a second. An order is 4 | 0.2 s |

- The parts work at the same time. When a part is busy, only the newest look waits for it.
- **The program sees only the readings of the look.** The window alone also reads the true values.
- **The game does nothing for the program.** The copilot's quick reflex against missiles and its limit for the hull are off while the computer flies. In practice nothing is at stake, and they would hide the delay.
- The autopilot still flies and aims with perfect eyes, as the pirates do. That is step 4 of the design.

**Different from the design:** an order may carry a reason, such as `order.escape('shields 28%, below 30%')`. The window shows it. It costs no time on the port. With the reasons, and one change that allows for a
ship without shields, **Careful fighter** needs 3.6 KB and at most 64, 84 and 154 steps with one, three and ten ships. The design measured 2.1 KB and 45, 57 and 96.
So the first computer reacts within 1.9 s with three ships around, not 1.8 s.

**Not in this piece:** the orders `dock` and `jump_away`, `ship.gun_heat`, more than one program, and changing a program in flight. The AI can do the last one since [cs43](cs43-ai-programs.md).

## 4. The closed room

`src/shipcomputer/ProgramRoom.cpp`. Each program has a Lua of its own, with only the words of the design. A test lists every name that a program can reach, so a new one cannot come in unseen.

| Limit | Value |
| --- | --- |
| Steps in one look | 2,000 |
| Memory of the ship's computer, for the program and what it keeps | 4 KB |
| Real memory during a look | 128 KB |
| A single text | About 1,000 characters |
| Functions that call each other | 50 deep |
| Orders in one look | 4 |
| Real time for a look, as a last net | 20 ms of work |

After three failed looks in a row the program is switched off, and the window says why.

**The three rules that the design had not tested** now have tests:

| Rule | Result |
| --- | --- |
| `table.insert` and `table.remove` cost a step for each value that moves | Yes, exact |
| Functions that call themselves are stopped | Yes, in under 0.1 ms. The design had measured 7.5 ms without this limit |
| `pairs` goes in a fixed order: numbers, texts, `false`, `true` | Yes, the same in 21 new rooms |

**30 bad programs** were all stopped, each within about 3 ms, with ten times the steps that the game allows. Two dangers were found on the way that the design does not name: joining or comparing very long texts is a single
step each, and so is a full clear-up when the memory is nearly used up. The limits for a text and for real memory are there because of them.

**Still open, before programs of other people are run:** the known mistakes in Lua 5.2.2 (design, sec. 6.2). And `#t` of a list with gaps may still differ from start to start.

## 5. Tests

**Hidden test fights**, flown by `FlyShipComputer.lua`. Only a few of each, and the pilots of the pirates differ, so they show no win rate.

| Fight | Result with the first computer |
| --- | --- |
| One weak pirate | Won, 2 of 2, after 24 and 25 s, hull 100% |
| One strong pirate | Lost, 4 of 5, after 19 to 34 s. One was still open after 60 s, with 57% hull. In the lost ones it began to run with shields at 2%, 7%, 21% and 21% |
| Group | Won after 56 s, 3 of 3 destroyed |
| Missiles | Won after 23 s. It used its ECM twice |
| Raiders | Driven off after 59 s, 2 of 3 destroyed |
| Scavenger | Open after 100 s. The pirate only follows, so the computer only watches |

The first attack came 0.61 to 1.69 s after the first hit.

These fights were flown with the first version of **Careful fighter**, which ran at shields below 30%.

**When should it run?** `measure-fights.sh --programs` flies many fights at once with a copy of each rule, as late as the first computer. With 100 fights for each rule against the strong pirate, and 40 against three weak ones:

| The ship runs | Strong pirate: won | lost | Three weak: won | lost |
| --- | --- | --- | --- | --- |
| At shields below 30% (first version) | 0% | 90% | 35% | 23% |
| At shields below 60% | 1% | 80% | 45% | 38% |
| Never | 18% | 82% | 58% | 8% |
| At hull below 70%, and 30 points behind (now) | 17% | 81% | 45% | 8% |

The rest got away, or was still open after 120 seconds.

- **Running earlier does not help.** The strong pirate is as fast as we are and has twice the gun. A ship that turns away stops shooting.
- **So Careful fighter now runs only when its hull is below 70% and it is worse off than the enemy.** Against the strong pirate, most fights are still lost. That is the gun, not the program.
- In real practice fights the new one won 2 of 4 against the strong pirate, lost one and was still alive after 90 s in the last one. It won 2 of 2 against three weak ones.
- **An earlier test with almost no delay** also lost 2 of 3 with the old rule. So the program mattered more than the speed.

**Taking the controls**, each flown once by the script:

| What happens | Result |
| --- | --- |
| **Take controls** | The program and the autopilot are off at once |
| The autopilot is switched off | The program is off too, and stays off |
| A program that fails | Off after three failed looks, with its problem and line |

**Automatic tests:** `ship-computer` (a real fight, about 25 s), `TestProgramRoom.cpp` (8 cases) and four checks in `verify-fork.sh`.

**Not tested:** a person at the controls, and other computers than this Mac.

## History

| When | What |
| --- | --- |
| 2026-12-29 | Careful fighter runs only when it is losing, after 820 measured fights. |
| 2026-12-29 | First version. |
