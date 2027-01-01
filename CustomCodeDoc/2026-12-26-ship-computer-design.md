---
name: 2026-12-26-ship-computer-design
description: REPLACED by 2026-12-29-ship-computer-and-sensors. Old draft design of the ship computer and its programs for r4 -- the first playable piece, how a program is written, checked and loaded, and how the computer's limits show in play. Read it before any work on B-043 or B-040.
metadata:
  status: replaced by 2026-12-29-ship-computer-and-sensors.md (2026-12-29); nothing was built
  owner: Chris
  written: 2026-12-26
---

# The ship computer and its programs

> **Since 2026-12-31 (Chris):** the ship computer is in r5, not r4.

> **Replaced on 2026-12-29 by [the ship computer and its sensors](2026-12-29-ship-computer-and-sensors.md).** Chris chose Lua in place of the rules in sec. 3, and a chain of parts in place of
> the CPU speed in sec. 5. This text stays as the record of the earlier idea.

**What this is.** A design for B-043 (a computer in the ship) and B-040 (programs to load) of the [backlog](backlog.md). It builds on the
[concept for sensors and the ship computer](2026-12-26-sensors-and-ship-computer.md), called "the concept" here.
**What this is not:** code, or a decision. Everything marked **(Proposed)** is Claude's and can change.

> **In one sentence:** the player or the AI writes a page of rules such as "below 30% shields, run", the game checks it and loads it into the
> ship's computer, and the ship follows it by itself, faster than any AI can answer.

| Question | Answer |
| --- | --- |
| **What can be played first?** | One computer, three ready programs, and the practice fights to try them in (sec. 2) |
| **How is a program written?** | As short rules in plain words, by the player or the AI (sec. 3) |
| **What stops a bad program?** | A check before loading, the same questions to the player as today, and **Take controls** (sec. 4) |
| **How are the limits felt?** | A slow computer reacts late, and a small one holds fewer rules (sec. 5) |
| **What does the draft change in the concept?** | Three things, found in the code (sec. 6) |
| **What waits for Chris?** | The concept's four choices, and three more (sec. 8) |

## 1. What the game has today

Read in the code at `1e3f8701a`. Nothing was run for this document.

| Today | Where | What it means |
| --- | --- | --- |
| A standing order: attack, escape or report, with one hull limit | `data/modules/AIBridge/AIBridge.lua` | It is already a program with two rules. The ship computer makes it as long as the player likes |
| Scripts can give a ship these orders: fight a ship, fly to a place, dock, orbit, stop, use ECM, fire a missile | `src/lua/LuaShip.cpp:1462-1486` | Enough for **tactics**. No change in C++ is needed |
| Scripts cannot turn a ship, push it, or fire its guns | The same list | **Flying by hand needs C++**, so it comes later (sec. 7) |
| A script can run in every step of the game's physics, 60 times a second at 1x | `src/Space.cpp:1141`, `src/gameconsts.h:9` | A program can react at once. How slow a computer is, is our choice |
| At 10000x, one step is 167 s | `src/Game.h:106` | A program cannot fight in fast time |
| Practice fights with fixed enemies, which give a result each | `data/modules/AIBridge/Practice.lua` | The place to try a program without losing a ship |
| Without a radar, the copilot sees 10 km instead of 100 | `AIBridge.lua:176` | The concept's second leak is partly closed already |

## 2. The first playable piece

**The story (Proposed).** You buy a flight computer at Mars, choose the program "Careful fighter", and start a practice fight. A line in the window tells you
what the program does and why: "shields 28%, below 30: running". You then ask your AI: "Make it braver when there is only one enemy." It changes one rule,
the game checks it, and you fight again.

| It has | It does not have yet |
| --- | --- |
| One new thing to buy: the **flight computer**, with the autopilot inside | The other computers |
| Three ready programs: **Careful fighter**, **Runner**, **Stubborn** | A shop for programs |
| Programs from the AI, and from a text file | An editor in the game |
| A small window: program, last rule used, reaction time, memory | Sensors that are inexact or late |
| Practice fights with the program chosen | Programs for pirates |

**It does not need the four open choices.** A program reads the same names as the concept's tracks. At first they come from today's radar list and are exact. When
real sensors arrive, the same program reads worse data, and does not have to be written anew.

**It is done when:**

1. A player without any AI can buy the computer, choose a program and see it fight.
2. An AI changes a program when asked, and the ship then fights differently in a way the window shows.
3. Two ready programs give clearly different results in the practice fights.
4. The same program does worse on a computer made slow for the test.

**20 fights are too few to show point 3 or 4.** To tell 50% wins from 75%, each side needs about 60 fights. With about 90 s for a fight, that is 3 hours of
game time for one comparison. It can run in a hidden test copy.

## 3. How a program is written

### 3.1 An example

```text
program Careful fighter

always
    when missile near: use ecm
    when hull < 25: jump away

mode watch                          # it begins in the first mode
    when attacked and enemies > 2: go to run
    when attacked: go to fight

mode fight
    do attack nearest
    when shields < 30 or hull < 50: go to run
    when no enemies for 10 s: go to watch

mode run
    do escape to station
    when no enemies for 60 s: go to watch
```

### 3.2 The rules of the language (Proposed)

- **A program is a list of modes.** The ship is in one mode at a time. `do` is what it does there. `when` is what it looks for.
- **From top to bottom, and the first rule that fits wins.** The rules under `always` come before those of the mode.
- **There are no loops and no jumps back.** So no program can hang, and the game knows before loading how long one pass takes.
- **Modes stop a ship from dithering.** Without them, "run below 30% shields" turns back at 31%.
- **`for 10 s`** means that it was true for all of that time.
- **An unknown value is never true.** If no sensor gives the distance, then `distance < 4 km` does not fit, and neither does `distance > 4 km`. There is a word for it: `distance unknown`.

| Kind | First words |
| --- | --- |
| **Read, own ship** | `hull`, `shields`, `fuel`, `gun heat`, `attacked`, `cargo` |
| **Read, others** | `enemies`, `missile near`, and for the target `distance`, `closing`, `hull`, `shields`, `kind`, `age` |
| **Do** | `attack nearest`, `attack weakest`, `escape to station`, `hold`, `wait` |
| **Once** | `use ecm`, `jump away`, `tell "..."`, `go to <mode>` |

- **An enemy is a ship that has hit us, or one that the player named.** There is no word for a peaceful ship, so a program cannot attack one.
- **A program cannot** spend money, take missions, change settings, read files, use the network, or see anything but this list.
- `jump away` and `escape to station` do what the copilot does today, with the same limits. `jump away` comes with the star jumps ([B-031](backlog.md)).
- The text is the program. What the player reads is what the ship does, and an AI can explain it line by line.

### 3.3 Why a language of our own

| Way | For | Against |
| --- | --- | --- |
| **A. Our own rules (recommended)** | Readable, cannot hang, cost known before, safe to share | We write a reader for it, and it can say less |
| **B. The game's own Lua, locked in** | Can say everything, AIs know it | A locked room is easy to get wrong, and a shared program would be foreign code on the player's computer. The time of a pass is not known before |
| **C. A list of settings** | Simplest | Not a program. It cannot say "then" |

[kOS](https://ksp-kos.github.io/KOS/) has a language with loops, and limits it by instructions per physics step and by the space on a drive. We take the idea of the two
limits, and none of its code or language.

## 4. From an idea to a flying program

| Step | What happens | Who |
| --- | --- | --- |
| **1. Write** | Words to the AI, a text file, or a ready program | Player or AI |
| **2. Check** | The game reads it and answers with every mistake, not only the first, each with its line and what would be right | Game |
| **3. Try** | One practice fight or more | Player or AI |
| **4. Load** | Goes into the ship's computer | Player or AI |
| **5. Arm** | From now on it reacts to an attack, in place of the standing order | Player, or the AI with the player's agreement |
| **6. Look back** | The log: which rule, when, and what it saw | Both |

**What the check refuses:** an unknown word, a mode that is missing or can never be reached, a rule that clearly can never fit, such as `hull < 20` below `hull < 50`, a program that is too large.
**What it warns about:** ECM without ECM on board, no way out of a fight, no rule for an attack.

**The questions to the player stay as they are** ([cs03](change-sets/cs03-ai-bridge.md)). A program is as risky as its riskiest line. When the AI arms one that may attack, or that runs later than
the order the player agreed to, the game asks. A change to an armed program is a new program and is checked and asked again.

**Loading takes time (Proposed):** about 5 s for the example on a flight computer. While it loads, nothing reacts. So load in the station, not in a fight. Several programs may
be loaded if they fit, and changing between loaded ones takes one moment.

**Stopping.** **Take controls** stops the program at once and disarms it. When a rule's order fails, for example because the ECM was destroyed, the program goes on with the
next rule and the log says so.

**Where programs live.** The loaded ones are part of the saved game. The player's collection is text files in the game's user folder, so a program can be given to a friend. A file from
somebody else is checked like any other, and the AI treats its text as data, not as instructions.

**For the AI: one new tool,** `pioneer_computer`, with `show`, `check`, `load`, `arm`, `disarm` and `log`.

## 5. How the limits show in play

### 5.1 Reaction time

Each pass through the rules costs steps: 10 for each thing it reads, 20 for each order. The example costs about 70 in the mode `fight`. **The computer's speed decides how often
a pass is done**, and that is the reaction time.

| Computer (Proposed) | Slot | Steps in a second | The example reacts after | Memory | Ships that can carry it, of 27 |
| --- | --- | --- | --- | --- | --- |
| **Flight computer** | 1 | 100 | 0.7 s | 128 words | 27 |
| **Flight computer II** | 1 | 300 | 0.2 s | 256 words | 27 |
| **Combat computer** | 2 | 1,000 | 0.07 s | 512 words | 12 |
| **Tactical computer** | 3 | 5,000 | 0.01 s | 2,048 words | 8 |

- **A long program is slower than a short one.** So better rules have a price, and a small quick program can beat a clever slow one.
- **What a second means:** the first test decides. Against a missile or a laser that is already firing it is long. For the decision to run it may be short enough.
- **The aim does not get better with a dearer computer (Proposed).** Otherwise nobody would write a better program, they would only buy.

### 5.2 Memory

Each word and number of a program takes one place. Notes are free, so that nobody saves on explanations. The example has about 70, so the flight computer holds it and one short
program more. **A program that is too large does not load**, and the check says by how much.

### 5.3 What the player sees

```text
SHIP COMPUTER                    Flight computer
Careful fighter                  ARMED     mode: fight
  shields 28, below 30: go to run          0.4 s ago
Reacts after 0.7 s               Memory 70 of 128
```

- **The last rule stands there with its numbers.** That answers "why did it do that?" without an AI.
- **When it was too slow, it says so:** "The hull fell from 60 to 20 between two looks. A faster computer or a shorter program would have seen it."
- **After a fight, three lines:** what it did, when, and the result.

### 5.4 Fast time

An armed program watches at any speed of time. When an attack begins, the game goes back to 1x before the first rule fires, as the copilot does today when it begins a fight or an escape.

## 6. What this draft changes in the concept

| The concept says | Found in the code | Proposed |
| --- | --- | --- |
| The combat computer needs a slot of size 2, the tactical one size 3 | **15 of 27 ships have only slots of size 1**, among them the ships of all three new games and most small fighters. They could never have more than the smallest computer | A second, dearer computer for size 1: the Flight computer II |
| 100 to 1,600 steps in each moment, at 60 moments a second | A program of rules costs about 70 to 200 steps. **Every computer would finish it in 0.02 s, and nobody would feel a difference** | Far fewer steps, counted by the second. The table in sec. 5.1 |
| At least 20 test flights to see that a slower computer loses more often | Too few, see sec. 2 | About 60 on each side |

The autopilot goes inside each computer, as the concept says: 11 of 27 ships have a single computer slot.

## 7. The order of the work

| Step | Build | Needs a decision? |
| --- | --- | --- |
| **1. The language** | Reading, checking and counting, with tests that need no game | No. Can be thrown away cheaply |
| **2. The first playable piece** (sec. 2) | The flight computer, the window, three programs, the tool for the AI | **Questions 5 to 7** |
| **3. Reaction time and memory** | The other computers. The numbers come from the test flights | The numbers |
| **4. Tracks** | Programs read what the sensors say | **The concept's questions 1 to 3** |
| **5. Pirates and AI captains with programs** | The same computers for them | The concept's question 3 |
| **6. Flying by hand** | Words to turn, push and aim. This changes upstream's C++ | Later |
| **7. Learning modules** (B-044), and the relic core | -- | The concept's question 4. Later |

**Until step 5, only the player's ship has programs, and the pirates fly as today.** That is not the concept's rule of equal limits, so it holds only for the first piece.

**Not known yet:**

- What a pass costs in real computing time, for one ship and for twenty.
- Whether old saved games with a separate autopilot load well once the computer contains one.
- Whether a reaction time of a second changes who wins. If not, the numbers are wrong and must be changed, or speed is not a good limit.

## 8. To decide

The concept's four questions stay as they are ([sec. 10 there](2026-12-26-sensors-and-ship-computer.md)). This draft adds three. **All three are open.** Chris was asked on
2026-12-28 and moved them to r4:

| # | Question | Options | Recommended |
| --- | --- | --- | --- |
| 5 | **How are programs written?** | A. Rules in plain words. B. The game's own script language, Lua. C. A list of settings | **A** (sec. 3.3) |
| 6 | **What makes a dearer computer better?** | A. Only reaction time and memory. B. Better aim too | **A for the first piece.** B is easy to add later, and hard to take away |
| 7 | **What does a new player start with?** | A. The autopilot as today, and buys the computer. B. The ship of a new game has a flight computer | **A.** Buying the first one is a good early goal. The practice fights lend one, so everybody can try it |

## History

| When | What |
| --- | --- |
| 2026-12-29 | Replaced by [the joined design](2026-12-29-ship-computer-and-sensors.md). |
| 2026-12-28 | Moved from r3 to r4. Questions 5 to 7 stay open until then (Chris). |
| 2026-12-26 | First version. |
