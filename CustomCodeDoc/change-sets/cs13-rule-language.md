---
name: cs13-rule-language
description: Change set cs13 -- the language for programs of the ship computer. It is read, checked, counted and followed here, and nothing in the game uses it yet. Read it before you change Program.lua.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-28
---

# cs13: the language of the ship computer

| | |
| --- | --- |
| **Change set** | cs13 |
| **Work items** | Step 1 of B-043 and B-040 |
| **Release** | r3. It stays on the branch `cs/r3-ship-computer` until r2 is published |
| **Status** | `COMMITTED`, on that branch only |
| **Touches** | Only new files of ours: `data/modules/ShipComputer/Program.lua`, `src/test/TestShipComputer.cpp` |
| **Related** | [The design](../2026-12-26-ship-computer-design.md), sec. 3 to 5 and 7 |

## 1. What it is

A player or an AI writes a page of rules. This change set reads such a page, names every mistake, counts what the program costs, and says which rule fits. **The game
does not use it yet.** The computer to buy, the window and the AI's tool are step 2, which waits for Chris.

That programs are rules in plain words is the design's recommendation (question 5), not yet a decision. If Chris chooses another way, these two files are thrown away.

## 2. What it offers to step 2

| Function | Does |
| --- | --- |
| `check(text, ship)` | All mistakes and warnings, each with its line. Words, steps and seconds of a pass. The program, only when there is no mistake |
| `start(program)` | Where a new program is: plain values that can be saved |
| `pass(program, state, see, try, now)` | One look at the rules. Returns the order of the mode and the rule that was used |

`see` holds what the sensors know, by the names in the language. A name that is missing is unknown.

## 3. What the design left open, and how it is now

| Question | Now |
| --- | --- |
| `hull` of the own ship or of the target? | `hull` is ours. The target's are `target hull` and `target shields` |
| `and` with `or` in one rule | Refused, because it can be read in two ways. No brackets either. Write two rules |
| Units | A distance, speed, time or weight needs one: `4 km`, `50 m/s`, `10 s`, `5 t`. So `distance < 4` is a mistake, not 4 m |
| When does a rule hide a later one? | Only a `go to`. `use ecm` and `jump away` can fail, and then the next rule gets its turn |
| `tell` | Once, until its condition has been false again. Otherwise it would block all rules below it |
| `go to` the mode that the ship is in | Does nothing. So `always` can say `when hull < 50: go to run` |
| `for 10 s` | The time runs also while another rule is used. It begins anew in a new mode |
| A mode without `do` | Waits |

**The cost:** 10 steps for each thing that a pass reads, and 20 for its order. The design's example has 67 words, and its slowest mode needs 70 steps: 0.7 s on
a flight computer.

**A program is never run as Lua**, and there is no order outside the lists in the file. The text has at most 16,000 characters. The words of `tell` can come from a stranger: step 2 must
show them to an AI as data, as adverts are today (B-087).

## 4. Tests

`src/test/TestShipComputer.cpp`, in the unit tests, without the game: the example, about 45 kinds of mistakes, rules that can never fit, warnings, two programs followed step by step,
3,000 random texts that must all get an answer, and a program of the largest size.

**Not tested:** anything in the game. What a pass costs in real computing time is not measured.

## History

| When | What |
| --- | --- |
| 2026-12-28 | First version. |
