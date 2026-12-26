---
name: backlog
description: The backlog of this fork and the checklist of each release -- what is done, what is being built for r2, what comes later and what is only an idea. Read it to see where the project stands, and update it when a piece of work moves.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-26
---

# Backlog and release checklists

**What this is.** Everything we want to build in this fork, with one checklist per release. **What this is not:** a promise or a
date. It is also not upstream's roadmap: this is an unofficial fork, and the Pioneer developers have no part in it.

**The goal.** An open space game in which AIs travel and discover the universe, together with players. The first step is an AI
copilot that talks with the player and flies the ship.

| Release | What it is | State |
| --- | --- | --- |
| [mac-20260907-1](https://github.com/mrchriswanderson/pioneer/releases/tag/mac-20260907-1) | The game on a Mac, without the copilot | Published 2026-12-26 |
| [r1](https://github.com/mrchriswanderson/pioneer/releases/tag/r1) | The Mac game with the AI copilot: it flew to Los Angeles and docked | Published 2026-12-26. B-012 and B-014 are still open |
| **r2** | The copilot at the station: prices, missions, jobs by prompt. Then combat | **Being built now** |
| After r2 | Wanted or planned, no release chosen | Sec. 4 |
| Around r10 | Multiplayer, if we do it (Chris, 2026-12-26) | Sec. 5.2 |
| Ideas | Not decided | Sec. 5 |

## 1. How to read and update this list

- `[x]` is done. `[ ]` is not done. A feature is done when it was **seen working in the running game**, not when its tests are green.
- **Each item keeps its number**, also when it moves to another release. New items take the next free number, now **B-061**.
- **When work moves, change this file in the same pull request.** When a release is published, add its link above.
- An idea becomes work only when Chris says so. It then moves from sec. 5 to sec. 4 or to a release.

## 2. Release r1: the first flight

**In the game**

- [x] **B-001** The game compiles and runs on a Mac with Apple Silicon ([cs01](change-sets/cs01-mac-build.md), [cs02](change-sets/cs02-mac-opengl41.md))
- [x] **B-002** One command builds the game and runs all tests ([testing.md](testing.md))
- [x] **B-003** A local API in the game. Only programs on the same computer can reach it, and they need a token
- [x] **B-004** An MCP server, so that an AI app can connect
- [x] **B-005** A chat window in the game
- [x] **B-006** The AI reads the ship and the star system, and sets a target
- [x] **B-007** The AI flies to a place, orbits and docks, with the game's own autopilot
- [x] **B-008** The player allows the flight with **Let the AI fly**, and ends it with **Take controls**
- [x] **B-009** The first flight with a real AI: to Los Angeles, and docked (2026-12-26)

**To publish it**

- [x] **B-010** The copilot's code is in this repository, under GPL-3.0 ([cs03](change-sets/cs03-ai-bridge.md))
- [x] **B-011** A branch and a tag for r1
- [ ] **B-012** The Mac app with the copilot built in, as a download that was opened from a fresh download
- [x] **B-013** The copilot as a zip file of its own, with a short install
- [ ] **B-014** A setup prompt to paste into Claude Code or Codex, tried from start to end in both
- [x] **B-015** The release page

## 3. Release r2: missions, trade and combat

Chris asked for these on 2026-12-26. The order is a suggestion.

**At the station**

- [ ] **B-016** The AI reads the trade prices of the station where the ship is docked
- [ ] **B-017** The AI reads the Bulletin Board
- [ ] **B-018** The AI reads the details of a mission, such as destination, pay and deadline
- [ ] **B-019** The AI suggests a mission, and the player says yes before it is accepted

**Everyday jobs by prompt**

- [ ] **B-020** Refuel and repair
- [ ] **B-021** Buy and sell goods. The player says yes before money is spent
- [ ] **B-022** Fly a mission from accepting it to being paid, from one prompt

**Combat, with the game's own combat autopilot that its pirates use**

- [ ] **B-023** A warning when the ship is attacked
- [ ] **B-024** Escape
- [ ] **B-025** Fight back. The AI asks before it attacks anyone first
- [ ] **B-026** A test of how well that autopilot fights in the player's ship

**To publish it**

- [ ] **B-027** All tests pass, and each feature above was seen working in the game
- [ ] **B-028** A branch, a tag, the downloads and the release page

## 4. After r2: wanted or planned

These have no release yet.

- [ ] **B-029** **Models on your own computer**, through Ollama or a similar program, as KSP AI Bridge does (Chris, 2026-12-26). Best after
  B-030, because small models do better with one checked plan than with many single steps
- [ ] **B-030** **Flight plans:** the AI writes a list of steps, the game checks it and flies it alone, with a safe stop when a step fails
- [ ] **B-031** **Jumps to other stars**, with the route, the range and the reason when a jump is not possible
- [ ] **B-032** More about the ship: shields, cargo, equipment, jump range
- [ ] **B-033** **Pause AI**, a button that refuses every new command
- [ ] **B-034** The game can wait while the AI thinks
- [ ] **B-035** A log of the flight that the AI can look back at
- [ ] **B-036** **AI captains** with ships of their own, first one and then three
- [ ] **B-037** **An AI explorer** that travels from system to system by itself and keeps a logbook
- [ ] **B-038** The copilot on Windows. The game's side of the link is not written for it yet
- [ ] **B-039** The renderer in the long term: [open-points.md](open-points.md) sec. 1

## 5. Ideas

> **Nothing here is decided.** "Chris" means that the idea is Chris's, and the details may be Claude's. "Claude" means that Claude
> suggested it.

### 5.1 How AIs fight, sense and remember

The thought behind them: a language model needs seconds to think, which is too slow for a fight. So it writes programs before the
fight, and they run in the game at full speed. What a program knows depends on the ship's sensors.

| # | Idea | From |
| --- | --- | --- |
| **B-040** | **Programs to upload:** the AI writes rules, such as "below 30% shields, turn away and run", and the ship follows them | Chris |
| **B-041** | **Sensors as limits:** delay, range and accuracy decide what a program knows, and better sensors improve them | Chris |
| **B-042** | The same sensor limits for the player's ship and the AI ships | Claude |
| **B-043** | **Ship computers:** a better one holds bigger programs and reacts faster | Claude |
| **B-044** | **Machine learning modules**, trained on simulated fights and installed like a program | Chris |
| **B-045** | **Memory:** a ship's log, saved with the game, that a new session or another model can read | Chris |
| **B-046** | **The context window as part of the game:** a gauge shows how full it is. The game can only estimate it, from what it sends and receives | Chris |
| **B-047** | **Different models as captains**, with their results recorded: missions, money, fights | Chris |
| **B-048** | **AI against AI**, with rankings | Chris |

### 5.2 Several captains or players

Pioneer is a game for one player. Its wiki says that ["actual multiplayer won't ever be in the game"](../wiki/network-features.md).

| # | Idea | From |
| --- | --- | --- |
| **B-049** | Several AI captains from different AI apps in one game | Claude |
| **B-050** | A shared market, messages and rankings between separate games | Claude |
| **B-051** | Fights between two players in real time. By far the most work of these three | Claude |
| **B-055** | **Multiplayer**, most likely around r10. Time warp has to be worked out between the players, as LunaMultiplayer does for Kerbal Space Program | Chris |
| **B-056** | **Warping distance in place of time:** ships cross a star system with a fast drive, so that nobody has to speed up the clock that all players share. This is Claude's reading of Chris's words "warp distance travel over time warp" | Chris |

### 5.3 The copilot and the project

| # | Idea | From |
| --- | --- | --- |
| **B-052** | More facts about planets and star systems, and screenshots, for the AI | Claude |
| **B-057** | The AI knows the law, its fines and its reputation, and hears the messages of stations | Claude |
| **B-058** | The AI buys equipment and ships, after the player's yes | Claude |
| **B-059** | The AI hires and manages a crew, after the player's yes | Claude |
| **B-060** | Mapping, fuel scooping, mining and rescue. The game has no autopilot for these, so each needs a new one | Claude |
| **B-053** | Easier installs: a one-click extension for the Claude desktop app, and a signed Mac app | Claude |
| **B-054** | A name and a look of our own for the project | Claude |

## History

| When | What |
| --- | --- |
| 2026-12-26 | r1 is published: B-010, B-011, B-013 and B-015 are done. |
| 2026-12-26 | First version (Chris: "All of this is written up in the backlog and let us make a check list that we publish, and track for the different releases"). |
