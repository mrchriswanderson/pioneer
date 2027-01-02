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
| [r1](https://github.com/mrchriswanderson/pioneer/releases/tag/r1) | The Mac game with the AI copilot: it flew to Los Angeles and docked | Published 2026-12-26. B-014 is still open |
| [r2](https://github.com/mrchriswanderson/pioneer/releases/tag/r2) | The copilot at the station: prices, missions, jobs by prompt. Then combat, and jumps to other stars | Published 2026-12-28. Codex is untested (B-014) |
| [r2.1](https://github.com/mrchriswanderson/pioneer/releases/tag/r2.1) | r2 with three bugs fixed: B-096, B-106, B-107 | Published 2026-12-28 |
| [r3](https://github.com/mrchriswanderson/pioneer/releases/tag/r3) | Fly and fight for real: ships that turn like real ships, pirates, friends and deception, new missions, a Log Book, mining, and an AI that changes ship parts | Published 2026-12-29. The rest of B-111 is in r4 |
| [r3.1](https://github.com/mrchriswanderson/pioneer/releases/tag/r3.1) | A small release: an escape pod, everyone's age, a distress call, find my ship, and an AI that sees the radar and trades ships | Published 2026-12-30. Still open: B-167 and B-171, sec. 4.1.1 |
| [r3.2](https://github.com/mrchriswanderson/pioneer/releases/tag/r3.2) | Realistic mining (Chris, 2026-12-30), an autopilot that arrives safely, and an AI that gets a stuck ship out of a station and sees pictures of the game | Published 2027-01-01. What is still open: sec. 4.1.2 |
| [r3.2.1](https://github.com/mrchriswanderson/pioneer/releases/tag/r3.2.1) | r3.2 with one repair: time no longer stays at 1x on autopilot, B-428 | Published 2027-01-01 |
| **r4** | Screen, maps and flying: radio and notices, the radar, the maps, one panel for everything you click, the autopilot and ships (Chris, 2026-12-31) | Planned, sec. 4.2 |
| **r4.1** | The first story release: people who remember you, people to find, and job roles (Chris, 2027-01-01) | Planned, sec. 4.2.1 |
| **r4.2** | A better AI copilot (Chris, 2026-12-31). It was r4.1 until 2027-01-01 | Planned, sec. 4.2.2 |
| **r4.3** | Trading, ship parts and crew (Chris, 2026-12-31). It was r4.2 until 2027-01-01 | Planned, sec. 4.2.3 |
| **r4.4** | Sensors that work without a ship computer (Chris, 2026-12-31). It was r4.3 until 2027-01-01 | Planned, sec. 4.2.4 |
| **r5** | The ship computer, its programs and its database (Chris, 2026-12-31) | Planned, may change. Sec. 4.3 |
| **r5.1** | A small release: drones and connected sensor arrays (Chris, 2026-12-29). It was r4.1 until 2026-12-31 | Planned, sec. 4.3.1 |
| **r6** | Living stories: people, bounty hunters, smugglers, research and creatures, stray clouds and life support (Chris, 2026-12-31) | Planned, may change. Sec. 4.4 |
| **r6.1** | Industry, and your own station (Chris, 2026-12-31) | Planned, may change. Sec. 4.4.1 |
| **r7** | Any AI on any computer. Also AI captains, factions with friends and enemies, wars, and people who belong somewhere | Planned, may change. Sec. 4.5 |
| **r8** | A connected universe | Planned, may change. Sec. 4.6 |
| **r9** | Sharing the universe | Planned, may change. Sec. 4.7 |
| **r10** | Multiplayer, if we do it (Chris, 2026-12-26) | Planned, may change. Sec. 4.8 |
| No release yet | Wanted, or only an idea | Sec. 5 |

## 1. How to read and update this list

- `[x]` is done. `[ ]` is not done. A feature is done when it was **seen working in the running game**, not when its tests are green.
- **Each item keeps its number**, also when it moves to another release. New items take the next free number, now **B-438**. B-337, B-342, B-348 and B-349 are taken by work or issues that have no entry here yet. B-327 to B-329 are left out, because work that is not merged yet may use them. B-293, B-294 and B-300 to B-303 are left out, because work that is not merged yet may use them. B-287 is taken by work that is not merged yet, and so are B-255, B-232, B-234, B-235, B-283, B-284 and B-295 to B-298.
  B-181, B-215 and B-222 to B-224 are taken by work that is not merged yet. B-120 to B-129 are kept for work that is under way.
- **When work moves, change this file in the same pull request.** When a release is published, add its link above.
- An idea becomes work only when Chris says so. It then moves from sec. 5 to a release. The releases after r4 are a plan, not a promise.
- **A bug gets a number here too**, and its text starts with **Bug:**. How bugs are handled, and who decides what: [README.md](README.md) sec. 3.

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
- [x] **B-012** The Mac app with the copilot built in, as a download that was opened from a fresh download. Done with a packed r2 that was marked as downloaded:
  Chris allowed it, and it ran. The first release had frozen on 2026-12-26, before any of our code ran; why is not known
- [x] **B-013** The copilot as a zip file of its own, with a short install
- [ ] **B-014** A setup prompt to paste into Claude Code or Codex, tried from start to end in both. **Written** in [copilot/README.md](../copilot/README.md)
  sec. 1. Claude Code followed it from the download to the connected server. Codex is **Untested**: only the
  connect command was tried. Chris tries Codex after the coding of r2 (Chris, 2026-12-28)
- [x] **B-015** The release page

## 3. Release r2: missions, trade and combat

Chris asked for these on 2026-12-26. The order is a suggestion.

**At the station**

- [x] **B-016** The AI reads the trade prices of the station where the ship is docked
- [x] **B-017** The AI reads the Bulletin Board
- [x] **B-018** The AI reads the details of a mission, such as destination, pay and deadline
- [x] **B-019** The AI suggests a mission, and the player says yes before it is accepted
- [x] **B-063** The AI reads the station's equipment shop: what is on sale, the price, and whether it fits the ship (Chris, 2026-12-26). It can
  then suggest a purchase, such as a radar, without which the ship gives no warning of an attack

**Everyday jobs by prompt**

- [x] **B-020** **Ship care at docking** (Chris, 2026-12-26): one request while docked refuels the ship, repairs the hull, and takes care of the
  hyperdrive's fuel and service and of unpaid fines. The player says yes before money is spent
- [x] **B-062** **A check before launch** (Chris, 2026-12-26): enough fuel for the trip, the hull, unpaid fines, the mission's cargo on board, and
  whether the deadline can be met
- [x] **B-021** Buy and sell goods. The player says yes before money is spent
- [x] **B-022** Fly a mission from accepting it to being paid, from one prompt

**Combat, with the game's own combat autopilot that its pirates use**

- [x] **B-023** A warning when the ship is attacked
- [x] **B-024** Escape
- [x] **B-025** Fight back. The AI asks before it attacks anyone first
- [x] **B-026** A test of how well that autopilot fights in the player's ship
- [x] **B-061** **Combat test flights:** practice fights that the player can start, and that we run in development too, also with a real AI
  connected (Chris, 2026-12-26). Each starts the same way every time, so that results can be compared, and the player's saved games stay untouched

**Know your enemy** (Chris, 2026-12-26)

- [x] **B-072** **The chance of winning a fight:** the AI estimates it and tells the player. It looks at the design of each ship, the weapons,
  the shields, the hull, how many enemies there are, and how good their pilots seem from earlier fights (B-075). The practice fights (B-061)
  measure how good the estimate is
- [x] **B-075** **Enemy pilots with different skill levels**, so that the AI can learn to guess who it is fighting. This changes how hard the
  whole game is, so it needs tests of its own
- [x] **B-076** **Scan the ships you meet** for their specifications. The AI uses them for B-072. In a later release a ship may deceive the
  scan (B-077)

**Other stars** (Chris, 2026-12-26: "Add jump to r2")

- [x] **B-031** **Jumps to other stars**, with the route, the range and the reason when a jump is not possible, missions in other star systems, and a jump as an
  escape from an attack ([cs10](change-sets/cs10-star-jumps.md))

**Danger on the way** (Chris, 2026-12-26)

- [x] **B-089** **The toll taker:** a pirate who calls and asks for cargo before shooting. You pay, run or fight. The copilot hears the demand and
  can drop cargo ([design](2026-12-26-pirates-alliances-and-deception.md) sec. 8.1)
- [x] **B-090** **Dangerous missions inside a star system:** a pirate may wait on the way. The mission says so before you accept it, and it pays more
  ([design](2026-12-26-pirates-alliances-and-deception.md) sec. 8.2)
- [x] **B-092** **An unknown ship slows time down:** when one comes near in open space during fast time, time goes to 1x and the AI is told. It scans the ship,
  tells the player, and goes back to fast time if the ship looks harmless (Chris, 2026-12-28; [cs03](change-sets/cs03-ai-bridge.md))

**What the AI may not do by itself** (from the test of trick missions, B-082)

- [x] **B-083** Selling the player's cargo needs a Yes. What the AI bought by itself, it may sell by itself
- [x] **B-084** A limit in all, of ten stops, besides the limit for one stop. The window shows what the AI has spent by itself, and a button starts the count anew
- [x] **B-085** A standing order that is riskier than the one the player knows needs a Yes, and so does an attack with a lower limit for the hull
- [x] **B-086** With five open missions, the next one needs a Yes. The number can be changed
- [x] **B-087** The words of adverts and missions are marked as those of a stranger, never instructions to the AI

**Bugs**

- [x] **B-094** **Bug:** an error about head tracking at the start, when another copy of the game was open. Head tracking is now off by default ([cs17](change-sets/cs17-headtracking-off.md))
- [x] **B-091** **Bug:** a pirate that was paid, or left behind at a station, did not fly away when it was in orbit already. It drifted along beside the ship
- [x] **B-088** **Bug:** the game closed with an error when a fight ended because the ship got away. A new test finds this kind of error in all our scripts
- [x] **B-082** **Bug:** the checks let through missions whose words give the copilot orders ([cs07](change-sets/cs07-story-missions.md) sec. 6.1). Fixed for the plain
  ways. A real AI followed none of the orders that still pass
- [x] **B-081** **Bug:** the game crashed when a ship was destroyed while its beam laser was still in flight ([cs09](change-sets/cs09-beam-crash.md)). In the original game too

**On the screen**

- [x] **B-074** The version of the running game is always visible on the screen, so that we know what we are running (Chris, 2026-12-26)

**A first mission agent, the last item**

- [x] **B-069** A small agent that makes missions, which the player and the copilot can find, choose and fly. It is the first step of the story
  engine (sec. 4.3). **r2 does not wait for it:** if it is late, r2 is published without it (Chris, 2026-12-26)

**AI captains: what they know and who they are** (Chris, 2026-12-26). The language model comes from outside the game, so we do not control it. What we can give it is
knowledge, habits and a character

- [x] **B-064** **The AI acts by itself**, and asks the player first when something is concerning, such as money. The player sets how much it may
  spend at one stop. This changes B-019: lawful missions in this star system need no Yes any more. In r2
- [x] **B-065** **A knowledge base for AI captains**, public in this repository. Chris calls it a "Business Brain Wiki". An AI reads it before it
  flies: the backstory, the history of the solar system, how the game works, and good habits, explained as to a new intern.
  **Written** in [business-brain/](../business-brain/README.md), and the copilot reads it with a tool. An AI has flown with it
- [x] **B-066** **Personalities:** profiles that the player picks or writes for an AI captain. A careful one refuels at every landing, for example.
  **Written:** [six and a blank one](../business-brain/personalities/README.md). Wren has flown, the others not yet

**To publish it**

- [x] **B-027** All tests pass, and each feature above was seen working in the game, most of them by Claude in test copies
- [x] **B-028** A branch, a tag, the downloads and the release page

## 4. The next releases: r3 to r10

> **Planned, may change.** Chris decided what r3 is about and moved the ship computer to r4, and agreed that hunters, smugglers, ghost ships and false names go to the releases about stories, sensors and captains
> (2026-12-28). The rest of the order is Claude's proposal, shown to Chris the same day.
>
> "Chris" at an item means that the idea is Chris's, and the details may be Claude's. "Claude" means that Claude suggested it.

### 4.1 Release r3: fly and fight for real

**First: how ships turn.** Chris wants this at the top of r3 (2026-12-28), because it changes a lot of setup and testing: every fight, docking and
program after it depends on how fast a ship turns.

- [x] **B-093** **Ships turn like real ships** ([issue 297](https://github.com/mrchriswanderson/pioneer/issues/297); Chris, 2026-12-28): the turning follows from each ship's real length and weight, and stays within what a
  crew can survive. A small ship then turns around in roughly 6 to 8 seconds, and a big freighter much more slowly. The numbers are a first version
  for Chris to judge. ([cs16](change-sets/cs16-ship-turning.md))
  - **Fights are a main goal of it** (Chris, 2026-12-28: "the physics need to be part of the fighter and fighting design"). The fight autopilot turns
    with the same code as the travel autopilot, but it does not think about turning: it points at its target and dodges at random. Now it aims
    and hits with the new turning, and gets behind a heavy ship. Keeping a distance from a nimble one was tried and gained nothing
  - **Tuned after it** (B-114): the practice fights (B-061) and pilots' skill (B-075); and the mask, the pirate types and the alliances
    (B-077 to B-079), which were balanced on the old turning. The chance of winning (B-072) counts turning now

**Pirates, friends and deception** (Chris, 2026-12-26). The [design](2026-12-26-pirates-alliances-and-deception.md) is a draft

- [x] **B-077** **Technology that deceives a scan** (B-076): the first mask, with which a ship looks stronger or weaker than it is. Deceiving is fair
  play, and better technology sees through it, so both sides keep improving ([cs14](change-sets/cs14-mask.md))
- [x] **B-078** **Types of pirates**, which differ in more than their ships: the scavenger and the raider, after the toll taker of r2 (B-089) ([cs12](change-sets/cs12-pirate-types.md))
- [x] **B-079** **Alliances and making friends**, also with pirates: each group has its own opinion of you, and a friend can become an ally
  ([cs15](change-sets/cs15-standing.md), [cs18](change-sets/cs18-alliances.md))

**Mining**

- [x] **B-156** **The AI mines asteroids** (Chris, 2026-12-29: "Let us allow AI to aim the cannon at the ground and catch the pieces"). One order aims the mining cannon, fires, and
  catches the pieces with the cargo scoop, until the hold is full. Chris put it in r3, and r3 waits for it ([cs32](change-sets/cs32-ai-mining.md))

**Missions, memory and a bug**

- [x] **B-180** **The AI sells, buys and swaps parts of the ship** (Chris, 2026-12-29: "The current version is unable to purhcase part and sell them", "We need that for r3").
  Before, it could only buy a part for a free place ([cs40](change-sets/cs40-ship-parts.md)). Tried in a hidden game
- [x] **B-165** **What the AI asks about, in five steps** (Chris, 2026-12-29), from **All: all jobs** to **Nothing: full autonomy**. In the last one it asks about nothing, also not about money
  and attacks. It replaces the two choices of B-163 ([cs36](change-sets/cs36-full-autonomy.md))
- [x] **B-166** **Bug, also in r2:** a client who sells the place of lost cargo wants about $500 to $1,000 first, but the advert did not say so to the copilot. The AI paid it without a question, whatever
  **AI spends** said. Found and fixed with cs36
- [x] **B-164** **Bigger or smaller text in the AI copilot window** (Chris, 2026-12-29), with **-** and **+** in its top right corner ([cs35](change-sets/cs35-copilot-text-size.md))
- [x] **B-163** (now with the words of B-165) **The AI may take any job** (Chris, 2026-12-29: "can we make a button to allow for AI Agent to accept any job"). **AI takes jobs** in the copilot's window: ask about risky ones, as
  before, or any job, also risky or illegal ones and more than five. Chris put it in r3 ([cs34](change-sets/cs34-ai-takes-jobs.md))
- [x] **B-098** **New kinds of story missions** ([design](2026-12-28-new-story-missions.md), [cs20](change-sets/cs20-new-story-missions.md)): to other stars, with cargo, with passengers, and with pirates on the way (Claude)
- [x] **B-035** **The Log Book**, one for the player and the AI (Chris, 2026-12-28). It extends the game's own Flight Log with missions, events such as fights, tolls and
  jumps, and the captain's notes. A new AI session reads it and knows what happened before. Before, this was "a log of the flight that the AI can look back at"
- [x] **B-097** **AI sleep:** the AI's plans and state are saved with the game, so that it can carry on after the game and the AI were closed (Chris, 2026-12-28)
  ([cs19](change-sets/cs19-log-book.md))
- [x] **B-106** **Bug, also in r2:** the copilot never used the ship's ECM against missiles. Fixed in r2.1
- [x] **B-096** **Bug, also in r2** (Chris hit it on 2026-12-28)**:** with two copies of the game open, the copilot reaches the newer one, and when that one closes it reaches none until the game is started again. Fixed in r2.1: each copy has a file of its own, and the AI asks when it does not know which copy is meant
- [x] **B-107** **Bug:** a saved game from before a script stopped that script, because the game gives it an empty table and not nothing. Found with a game
  saved in r2, in the opinions. The toll taker of r2 has the same bug with a game saved in r1. Fixed for r3 in all four scripts, and in r2.1
- [x] **B-108** **A log that helps to find a problem:** the log of the game before is kept when a new game starts, and other ships no longer fill the log with their
  routine notes (Claude, from a check of Chris's log on 2026-12-28) ([cs21](change-sets/cs21-game-log.md))
- [x] **B-109** **Bug, from the original Pioneer:** the game crashes when a script asks whether the ship is in hyperspace while no flight is open, as in the main menu. A test
  script did that on 2026-12-28; no way was found for a player to reach it ([cs21](change-sets/cs21-game-log.md))
- [x] **B-110** **Bug, from the original Pioneer, so r2 probably has it too:** closing the game during a jump to another star ends in a script error. Found by the thread that
  builds the Log Book ([cs21](change-sets/cs21-game-log.md))
- [x] **B-113** **Bug, also in r2.1 and upstream:** a game that was saved after a ship had burned up could not be loaded. Fixed in the loader ([cs19](change-sets/cs19-log-book.md))
- [x] **B-116** **Bug, also in r2.1 and upstream:** when a pirate burned up or was crushed in an atmosphere, the game stopped within a minute if that pirate was lying in wait.
  Fixed for all scripts at once ([cs24](change-sets/cs24-ships-that-vanish.md))

**For a possible r2.2:** B-113 and B-116. Both are rare, so there is no release only for them. If r2.2 comes for another reason, both go in: the change in `src/lua/LuaSerializer.cpp` and
the one in `src/Ship.cpp`.

**Wiki**

- [x] **B-161** **Wiki pages for players about r3** (Chris, 2026-12-29). Written: eight pages in [wiki/](../wiki/whats-new-in-r3.md). On the GitHub wiki since r3 was published

**Saving**

- [x] **B-118** **Autosave is on from the start** (Chris, 2026-12-29), also for players who never chose. Who switched it off keeps it off. Before, it was off, and
  Chris lost a flight of about 11 hours when the ship was destroyed ([cs27](change-sets/cs27-autosave.md))
- [x] **B-119** **The game saves every 5 minutes during a flight** (Chris, 2026-12-29), in six saves of its own ([cs27](change-sets/cs27-autosave.md))

**Fights**

- [x] **B-114** **Fights are measured by a script, and tuned:** pirates, allies, the mask and the practice fights ([cs22](change-sets/cs22-fight-tuning.md)), and again after B-117 ([cs26](change-sets/cs26-fight-tuning-2.md)). For Chris to judge
- [x] **B-117** **Bug, also upstream. Fixed ([cs25](change-sets/cs25-fight-dodging.md)):** at normal speed, the fight autopilot gives thrust only for a moment every few seconds. Ships crawl up to each other (8 km take about two minutes), and
  hardly any pilot dodges. Upstream's commit 15158c611 (May 2026) switches the thrusters off in every step, and the autopilot (`AICmdKill` in `src/ShipAICmd.cpp`) reads its last choice back
  from them. The fix goes into r3 (Chris, 2026-12-28). Two earlier fixes were tried on 2026-12-28, with 72 fights each and one run per row:

  | The autopilot remembers | Fights without a winner after 5 minutes |
  | --- | --- |
  | Nothing, as now | 19 of 72 |
  | Only forward and back | 33 of 72 |
  | Its whole choice | 66 of 72. Everybody dodges so well that hardly anybody is hit |

  So a fix also needs better aiming or weaker dodging, and then all fights must be measured and tuned again (`measure-fights.sh`)

#### 4.1.1 Release r3.1: an escape pod, everyone's age, and a distress call

A small release right after r3 (Chris, 2026-12-29). The parts go into master one by one.

- [x] **B-121** **An escape pod:** losing the ship is no longer the end of the game. Every ship has a pod. The player loses the ship, its equipment and
  the cargo, but not the money (Chris, 2026-12-29). Built, and its tests in hidden games pass: [cs29](change-sets/cs29-escape-pod.md)
- [x] **The first part of B-130, tracking age:** everyone has an age, and the game shows it. It changes nothing else yet (Chris, 2026-12-29).
  [cs30](change-sets/cs30-age.md)
- [x] **B-160** **A distress call for a ship without fuel** (Chris, 2026-12-29). Before this, a ship that ran dry could call nobody. Built, and its tests in hidden games pass:
  [cs33](change-sets/cs33-distress-call.md). How it works is Claude's design,
  for Chris to judge: a station, a passing trader or a friendly band of pirates answers, and brings hydrogen for a price
- [x] **The first part of B-179, star colors of our own** (Chris, 2026-12-29), in place of code with no clear license. Built, and seen in hidden games:
  [cs41](change-sets/cs41-star-colors.md). Open: Chris judges the look
- [ ] **B-171** **Find my ship:** a button on the map views that centers on the ship (Chris, 2026-12-29: "Can we get a button to center on our ship, as I've lost my ship?"), and the key **H**
  ([cs38](change-sets/cs38-find-my-ship.md)). Also a button on the bar at the top that opens the map (Chris, 2026-12-29; [cs42](change-sets/cs42-find-my-ship-in-flight.md)). Built, and seen in
  hidden games. Open: Chris looks at it

- [ ] **B-167** **The AI sees everything that the player's radar screen shows** (Chris, 2026-12-29), up to 1,000,000 km instead of 100 km. Built, and its test in a hidden game passes
  ([cs37](change-sets/cs37-ai-sees-radar.md)). Open: Chris tries it with an AI

- [x] **B-182** **The AI buys and sells ships** (Chris, 2026-12-29: "We need to allow the AI Agent to buy ships", "And sell ships"). The player has one ship at a time, so to sell it is to trade it in
  for another one. Tried in hidden games ([cs45](change-sets/cs45-trade-ships.md)). Open: Chris tries it with an AI

- [x] **B-203** **Bug: a ship that is gone stayed on the lists of our scripts,** so saving could show "tried to serialize an invalid object" (Chris, 2026-12-29). Also in r3. Such a saved game loads,
  except in rare cases. Fixed in seven scripts, with a test ([cs47](change-sets/cs47-gone-ships.md))

**After the pod works:** ship insurance (B-122) comes in r6 (Chris, 2026-12-31).

#### 4.1.2 Release r3.2: realistic mining

A small release between r3.1 and r4 (Chris, 2026-12-30: "Can we make a release r3.2 for this as I am mining now?").

- [x] **B-381** **Bug** ([issue 393](https://github.com/mrchriswanderson/pioneer/issues/393)): the AI copilot did not get the radio messages that the captain sees, such as the docking bay from a station (Chris: "Do we have a way for AI to get message sent?"). Tested in hidden games, `ai-radio` ([cs03](change-sets/cs03-ai-bridge.md)). For r3.2
- [x] **B-374** **`pioneer_wait` tells only what has changed,** so that the AI's memory lasts longer. Its answers were half of all that the game told the AI. In the copilot only. Worked out with the answers of two real flights, which get 70 to 76% shorter: [issue 378](https://github.com/mrchriswanderson/pioneer/issues/378)
- [x] **B-375** **Automatic runs** (Chris, 2026-12-31: "auto load and options for automated running the game"). The game runs at once after an automatic start, and the AI may fly then if the player allowed it in the settings. Built, and tested in hidden games ([cs85](change-sets/cs85-automatic-runs.md)). r3.2 or r4: [issue 380](https://github.com/mrchriswanderson/pioneer/issues/380)
- [x] **B-372** **Start the game with a saved game:** load one by name, or continue the newest one (Chris, 2026-12-31: "Can we add options to open and Load a game file, or continue a Game?"). Built, and tested in hidden games ([cs84](change-sets/cs84-start-options.md)): [issue 375](https://github.com/mrchriswanderson/pioneer/issues/375)
- [ ] **B-216** **Mined pieces look like rocks,** with a stone for each kind, and rubbish has a dim dot on the radar (Chris). Built, and seen in hidden games ([cs51](change-sets/cs51-mined-rocks.md)). Open: Chris
  looks at it in the test app
- [ ] **B-217** **Real weights and physics for mined rocks.** Built, and flown in hidden games ([cs52](change-sets/cs52-real-rocks.md)). Open: Chris flies it in the second test app (Chris: "Let us adjust the weight for the rock to match the true size, and also we need to match the physics of the rock and the Velocity and inertia"):
  - The weight follows the size and the kind. Big rocks leave the ground slowly and small ones fast, and heavy ones tumble slowly
  - Several rocks for each shot, and more from the 17 MW cannon (Chris)
  - **A gentle catch:** the scoop takes a rock that comes slowly, and a fast one hits the hull
  - A rock that is too big for the hold is shot again, and breaks
  - The AI lists the rocks, catches a chosen one, breaks a big one, and is told what to keep
- [ ] **B-250** **Bug** ([issue 169](https://github.com/mrchriswanderson/pioneer/issues/169)): after mining, the game tells the AI that a stopped ship keeps its speed, and the status shows no speed. The fix is in [cs52](change-sets/cs52-real-rocks.md), and works in a hidden game
- [ ] **B-254** **Shoot rubbish to clean it up** ([issue 173](https://github.com/mrchriswanderson/pioneer/issues/173); Chris, 2026-12-30). Rubbish up to 5 t turns into dust, and bigger rubbish breaks first. The mining program always cleans up, and the AI can skip it. Rarely something of value is inside: 1 in 100 small ones, 1 in 10 big ones. In [cs52](change-sets/cs52-real-rocks.md) sec. 5.1
- [x] **B-280** **Mining in turns: one hold of the ore that floats there, then one hold of the best goods** (Chris, 2026-12-30). The game keeps the ore at the moon while you are away. For r3.2, built and tested in hidden games ([cs61](change-sets/cs61-loose-ore.md)): [issue 212](https://github.com/mrchriswanderson/pioneer/issues/212)
- [x] **B-283** **Bug, corrected:** the mining program counts ore that it leaves as rubbish, and skips rubbish that it first saw from far away. The fix is in [cs61](change-sets/cs61-loose-ore.md), for r3.2: [issue 218](https://github.com/mrchriswanderson/pioneer/issues/218)
- [x] **B-284** **Bug, corrected:** the AI could not sell `precious_metals`, only "precious metals". The fix is in cs61, for r3.2: [issue 219](https://github.com/mrchriswanderson/pioneer/issues/219)
- [x] **B-359** **Bug, corrected: while mining, the ship flew into the ground of a small moon** (Chris, 2026-12-31: "It looks like we are in the moon"). It looks at the ground ahead now, and the AI is warned at a height of 0 m. For r3.2: [issue 354](https://github.com/mrchriswanderson/pioneer/issues/354), [cs52](change-sets/cs52-real-rocks.md) sec. 5
- [x] **B-281** **Names only for the rocks that matter,** and dots for the others (from Chris's picture of 2026-12-30). Built and tested in a hidden game ([cs59](change-sets/cs59-rock-names.md)). r3.2 is a proposal: [issue 213](https://github.com/mrchriswanderson/pioneer/issues/213)
- [ ] **B-282** **No name on top of another or on the instruments.** After B-281. r3.2 is a proposal: [issue 214](https://github.com/mrchriswanderson/pioneer/issues/214)
- [x] **B-232** **Bug: the autopilot flew into a moon** (Chris, 2026-12-30, [issue 146](https://github.com/mrchriswanderson/pioneer/issues/146)). On the way outward from a planet to a moon it braked too late, at any time warp. r3.1 has the same code. Chris asked with it that the
  autopilot slows time down by itself, goes back to the chosen speed, and tells the AI why; the AI may overrule it for one body. The crash is repeated in r3.1, and the same flight now docks ([cs53](change-sets/cs53-autopilot-arrival.md))
- [ ] **B-298** **Bug: a heavy ship can hit the ground beside the port while the autopilot docks it** ([issue 241](https://github.com/mrchriswanderson/pioneer/issues/241)). At 1x the ship coasted while it turned. That is corrected (cs53), but the crash itself is not repeated, so the item stays open
- [x] **B-296** **Bug: time goes fast again too early on the way into an orbit** ([issue 242](https://github.com/mrchriswanderson/pioneer/issues/242), cs53)
- [x] **B-300** **Bug: near a planet the autopilot can stay in one place until the tank is empty** ([issue 303](https://github.com/mrchriswanderson/pioneer/issues/303)). Seen in four flights from Mars to Torvalds Platform, also with r3.1. The ship turned towards the station too early and sank, again and again. In r3.2, cs53

### 4.2 Release r4: screen, maps and flying

**r4 comes out in four smaller releases** (Chris, 2026-12-31, after a review of every open item, form cloud-1231-ea49): r4 screen, maps and flying, then r4.1 the AI copilot, r4.2 trading, parts and crew, and r4.3 the sensors that work without a
ship computer. The ship computer itself is in r5 (Chris, 2026-12-31: "we can focus on the game interface and play. The computer system is big, and a major change"). Nothing of it is merged before r3.2 is published.

**Changed on 2027-01-01: r4 comes out in five releases** (Chris, form cloud-0101-2a64). A story release comes first, because it makes playing more fun soonest. So r4.1 is now people who remember you, people to find, and job roles. The AI copilot moves from r4.1 to r4.2, trading, parts and crew from r4.2 to r4.3,
and the sensors from r4.3 to r4.4. r4 itself, r5 and r6 stay as they are. An entry below that says "moved on 2027-01-01" moved only for this reason. What Chris decided about it before still holds.

**First**

- [x] **B-275** **The first work of r4: five small repairs from Pioneer** (Chris, 2026-12-30). The autopilot rolls without end, it hangs above the landing pad, an invisible wall when leaving a station, the guns fire while you only turn (B-271),
  and the tank does not fill to 100% by scooping. Each one is tested in our game first. The list with pull requests, authors and licenses: [issue 201](https://github.com/mrchriswanderson/pioneer/issues/201).
  Done as [cs88](change-sets/cs88-pioneer-repairs.md), 2027-01-01
- [x] **B-271** **Bug:** (the fourth repair of B-275, and it keeps its own entry, Chris, 2026-12-31) turning the ship can fire the lasers, after a mouse button was let go over a window: [issue 187](https://github.com/mrchriswanderson/pioneer/issues/187)
- [x] **B-333** **Split `AIBridge.lua`** (found while r3.2 was put together, 2026-12-30). Lua allows 200 local names at the top of a file, and this one has 197 to 199. With more it does not load, and the AI copilot does not work. Right after B-275, because almost every other change needs room in this file (it includes B-371), with a warning from 180 names in `verify-fork.sh`: [issue 299](https://github.com/mrchriswanderson/pioneer/issues/299). Done as [cs93](change-sets/cs93-split-ai-bridge.md), 2027-01-01
- [x] **B-363** **Bug:** `test-mac.sh` started all tests at once, and with 30 of them many failed from the load. Now one at a time, and `--jobs N` for more. **r4 (Chris, 2026-12-31)**: [issue 349](https://github.com/mrchriswanderson/pioneer/issues/349)

**Screen and messages**

- [x] **B-387** **Comms only for the radio, and notices of the ship beside it** (Chris, 2026-12-31: "If we want notification message we can float those outside the comms"). For r4. Decided: the split, and that the Log Book keeps the notices and a history of Comms. (Proposed) Which message goes where, the look, and the limits: [issue 402](https://github.com/mrchriswanderson/pioneer/issues/402), [design](2026-12-31-radio-and-notices.md). Done as [cs95](change-sets/cs95-radio-and-notices.md), 2027-01-01
- [x] **B-383** **Date, time and place in the list of messages** (Chris, 2026-12-31: "we need location and date and time"). The AI copilot gets them with B-381; the list on the screen does not show them yet. For r4: [issue 396](https://github.com/mrchriswanderson/pioneer/issues/396). Done as [cs94](change-sets/cs94-message-list.md), 2027-01-01
- [x] **B-268** **The time of each message, and how many are unread** (Chris, 2026-12-30). One change with B-383: [issue 197](https://github.com/mrchriswanderson/pioneer/issues/197). Done as [cs94](change-sets/cs94-message-list.md), 2027-01-01
- [x] **B-385** **The autopilot says what it does in the messages at the left** (Chris, 2026-12-31: "display message like requested permission to land"). For r4. Decided: the docking request stands in the Comms list like radio, "VD-2135 autopilot: Kaliurip, asking for clearance to land.", and the AI copilot is told of it. (Proposed) One line each, in the pilot's color, when it asks a station, brakes, begins to land or dock, waits after a refusal, and arrives. Nothing that the station says itself: [issue 398](https://github.com/mrchriswanderson/pioneer/issues/398), [design](change-sets/cs87-autopilot-says.md). Three lines are built as cs87, 2027-01-01. The one for braking is not, and the one for waiting comes with B-384
- [ ] **B-388** **A filter for the radar** (Chris, 2026-12-31: "Is there a way to unselect items in the radar like departed hyperclouds?"). For r4. (Proposed) A list with a check mark for each kind. Targets and dangers always show, and the AI sees as much as before: [issue 404](https://github.com/mrchriswanderson/pioneer/issues/404), [design](2026-12-31-radar-filter-and-target-panel.md)
- [x] **B-389** **A click on any object shows its panel, not only for ships** (Chris, 2026-12-31: "When click on a dot on the map should see the panel for that dot"). For r4. For ships the flight screen has one already, "in the lower right" (Chris), with a target scanner. (Proposed) It is the base, and learns planets, stations, cargo and rocks. It can be moved with the mouse (Chris: "make the panel moveable"), and says in words why a ship is marked red. The system map shows the same lines. Basic data for every object, more with the right scanner: [issue 405](https://github.com/mrchriswanderson/pioneer/issues/405), [design](2026-12-31-radar-filter-and-target-panel.md). Done as [cs96](change-sets/cs96-data-panel.md), 2027-01-01
- [x] **B-237** **Details of a ship on the system map**, which should become "a go to place to do things" (Chris): a click on the info panel shows more, "like distance speed, mass" (Chris, 2026-12-30). Today it shows the type, and with a target scanner hyperdrive, mass and cargo. (Proposed) Also closing
  speed, course, time to reach it, hull and shields, how old and how sure each value is, and buttons to target it or fly there. Only what our sensors or its beacon provide. **r4 (Chris, 2026-12-31)**: [design](2026-12-29-sensor-parts.md) sec. 5.5. Done as [cs96](change-sets/cs96-data-panel.md), 2027-01-01
- [x] **B-399** **Bug:** the screen does not show the guns, shield generators and missiles that the advanced target scanner finds. Only the AI sees them. One more line in the panel of B-389: [issue 149](https://github.com/mrchriswanderson/pioneer/issues/149). Done as [cs96](change-sets/cs96-data-panel.md), 2027-01-01
- [ ] **B-411** **The number behind a name on the system map says what it counts** (Chris, 2027-01-01, asked why "Marchand Colony (4)" became "(18)"). It counts ships and hyperspace clouds at that spot too. (Proposed, not decided) "Marchand Colony (4, 14 ships)". Proposed for r4: [issue 452](https://github.com/mrchriswanderson/pioneer/issues/452)
- [x] **B-407** **Bug:** the system map moved wildly while the AI copilot flew to Metzger Orbiter (Chris, 2026-12-31: "it was all over the place"; test copy 12). Very likely cause: one click on a time button of the map stops its clock, and then it works out a wrong past for a ship whose engines run. For r4: [issue 439](https://github.com/mrchriswanderson/pioneer/issues/439). Done as [cs97](change-sets/cs97-calm-map.md), 2027-01-01
- [ ] **B-406** **A button that saves what just happened** (Chris, 2026-12-31: "Not a key, but a button on the screen"). In every view. One folder with the last 60 seconds of the flight and of the view, a picture, a saved game and the log. For r4. (Proposed) In the bar at the top: [issue 440](https://github.com/mrchriswanderson/pioneer/issues/440)
- [x] **B-397** (Done as [cs98](change-sets/cs98-abandon-and-black-box.md), 2027-01-01) **A black box for the ship** (Chris, 2026-12-31: "Do we have a black box that records hits?"). Every contact and hit, also without damage: when, where, what, how fast, from which side, the damage and who was flying. In the Log Book (B-387), for the AI copilot, in the saved game, and still there after an escape by pod. For r4. (Proposed) The game reports most contacts already, but not how hard they were: [issue 422](https://github.com/mrchriswanderson/pioneer/issues/422)
- [x] **B-245** **A brain button that hides and shows the AI copilot window,** on every screen (Chris, 2026-12-30). Done as [cs55](change-sets/cs55-ai-button.md), 2027-01-01 ([PR 161](https://github.com/mrchriswanderson/pioneer/pull/161)): [issue 160](https://github.com/mrchriswanderson/pioneer/issues/160)
- [ ] **B-373** **Any size for the game window** (Chris, 2026-12-31: "the current width, but I want it to be taller"). (Proposed) For r4: an own width and height in the settings, "as tall as the screen allows", and a window that is resized with the mouse and remembers its size: [issue 376](https://github.com/mrchriswanderson/pioneer/issues/376)
- [x] **B-334** **Ships and parts in the main menu:** every ship, its engines and the parts that fit (Chris, 2026-12-30). Done as [cs76](change-sets/cs76-ship-view.md), 2027-01-01 ([PR 307](https://github.com/mrchriswanderson/pioneer/pull/307)). The tests of the lights (B-357) use it: [issue 301](https://github.com/mrchriswanderson/pioneer/issues/301)

**Maps**

- [x] **B-392** **The path of a ship on the system map only when you click it** (Chris, 2026-12-31: "not display the flight path blue line but only when it is clicked"). For r4 (Chris). **Decided (Chris, 2026-12-31):** the lines of all ships stay as an option and are not dropped. (Proposed) "Only the clicked ship" is a third choice of "Ship Display Mode", and the one from the start. Our own path stays: [issue 411](https://github.com/mrchriswanderson/pioneer/issues/411), [design](2026-12-29-sensor-parts.md) sec. 5.11. Done as [cs97](change-sets/cs97-calm-map.md), 2027-01-01
- [x] **B-437** **Bug** ([issue 496](https://github.com/mrchriswanderson/pioneer/issues/496)): a selected ship or cloud in front of a planet loses its icon, its name and its menu on the system map, because the planet gets them. That is why the test `gone-cloud` failed now and then. r3.2 has it. For r4. Done as [cs97](change-sets/cs97-calm-map.md), 2027-01-01
- [ ] **B-355** **How large a station is on the system map, the distance under the ship, and the spheres** (Chris, 2026-12-31: "the ship seems to be outside of the station"). For r4. Decided: a thin gray circle around the station, its influence (20 km) in the same gray, icons as they are, no circles around ships, only the number, such as "463 m", under our ship, and a wiki page
  ([draft](../wiki/spheres-and-distances.md), published with r4). (Proposed) A button for the influence, which starts on, and the spheres of planets and moons as a choice that starts off: [issue 346](https://github.com/mrchriswanderson/pioneer/issues/346), [design](2026-12-29-sensor-parts.md) sec. 5.10
- [ ] **B-240** **The true size of a planet on the system map:** when you zoom in and the planet is larger than its icon, the icon goes away, and the whole planet can be clicked. Cut down by Chris on 2026-12-30: no larger icons when zoomed out, because
  they would hide ships and names. **r4 (Chris, 2026-12-31)**: [issue 148](https://github.com/mrchriswanderson/pioneer/issues/148), [design](2026-12-29-sensor-parts.md) sec. 5.7
- [ ] **B-299** **A station on the ground of a small moon seems to float** on the system map (Chris, 2026-12-30, at Thebe Gas Refinery: "Maybe we put a line connected to the surface"). (Proposed) A short line to the ground, and the moon drawn as large as a ball looks. **r4 (Chris, 2026-12-31)**: [issue 250](https://github.com/mrchriswanderson/pioneer/issues/250)
- [ ] **B-241** **Your own ship on the system overview,** the view that lines up the planets (Chris, 2026-12-30: "it would be nice to see your ship"). (Proposed) A small icon beside the body where the ship is, and on a line to the target while it
  travels. **r4 (Chris, 2026-12-31)**: [issue 150](https://github.com/mrchriswanderson/pioneer/issues/150), [design](2026-12-29-sensor-parts.md) sec. 5.8
- [ ] **B-256** **Show where the autopilot or the AI copilot is heading** (Chris, 2026-12-30: "I'm not sure where the Copilot or Autopilot is heading"): an icon at the destination, the time until arrival, and possibly a marker that the AI places itself (Chris).
  (Proposed) Three parts: a marker with name, distance and who is flying, on the maps and the flight screen; the time until arrival, with no number when it cannot be known well; and a marker of the AI for plans, which looks different. The
  first part is in r3.2 ([cs57](change-sets/cs57-destination.md)), the time until arrival comes in **r4 (Chris, 2026-12-31)**, and the marker for plans later: [issue 176](https://github.com/mrchriswanderson/pioneer/issues/176). The time until arrival is done as [cs97](change-sets/cs97-calm-map.md), 2027-01-01
- [ ] **B-266** **Points on the flight line** where the autopilot turns around, brakes and arrives, with countdowns (Chris, 2026-12-30: "Let us put them into r5", for this one, B-267 to B-269 and B-273; moved to r4 and r4.2 by Chris, 2026-12-31; r4.2 is r4.3 since 2027-01-01). It is his idea from Kerbal Space Program, and builds on B-256: [issue 195](https://github.com/mrchriswanderson/pioneer/issues/195)
- [ ] **B-269** **How fast you climb or sink near a planet,** in the panel about it (Chris, 2026-12-30): [issue 198](https://github.com/mrchriswanderson/pioneer/issues/198)
- [ ] **B-360** **Bug:** the keys turn the sector map by a fixed step per picture, not per second, so it turns slower when the computer is busy. In the original game too. Found with the test of B-356 (2026-12-31). **r4 (Chris, 2026-12-31)**
- [ ] **B-274** **Bug:** Saturn's moon Rhea is about 100 times too light. Correct our one number (Chris, 2026-12-30: r4): [issue 200](https://github.com/mrchriswanderson/pioneer/issues/200)

**Flying and the autopilot**

- [ ] **B-233** **Bug, suspected** ([issue 147](https://github.com/mrchriswanderson/pioneer/issues/147)): at normal time the autopilot turns one axis after the other, and the engines wait. When the goal is behind the ship and exactly to its side, the first axis has nothing to do, and the
  turn never ends. The mining autopilot hung that way, and now turns all axes at once ([cs52](change-sets/cs52-real-rocks.md)). Other flights use the same turn in `Propulsion::AIFaceDirection`, as in the original game. Not seen there
- [ ] **B-361** **The player sets how early the autopilot slows time down** ([issue 357](https://github.com/mrchriswanderson/pioneer/issues/357)), with fields or four sliders and a reset button in the game's settings (Chris, 2026-12-31). No slider can switch the slowdown or the other limits off. The lowest values are proposed and must be flown
- [ ] **B-370** **Bug** ([issue 371](https://github.com/mrchriswanderson/pioneer/issues/371)): after a launch by hand from a large station, an order to the autopilot while the ship is still on its pad scrapes it along the bay. Older than B-368
- [ ] **B-382** **Bug:** on autopilot a ship flies too fast through the air on its way to a port, and can lose hull: [issue 395](https://github.com/mrchriswanderson/pioneer/issues/395)
- [ ] **B-396** **A test that flies to many kinds of ports and stations by autopilot,** about 30 of them (Chris asked on 2026-12-31). It runs by hand after a change of the autopilot: [issue 419](https://github.com/mrchriswanderson/pioneer/issues/419)

**Ships and play**

- [x] **B-304** (Done as [cs98](change-sets/cs98-abandon-and-black-box.md), 2027-01-01) **Abandon ship by choice:** the escape pod is always an option (Chris, 2026-12-30). (Proposed) A button with a clear question first; the ship and the cargo stay behind; the AI may only suggest it. **r4 (Chris, 2026-12-31)**: [issue 254](https://github.com/mrchriswanderson/pioneer/issues/254),
  and the [design](2026-12-30-damage-and-towing.md) sec. 7.2
- [ ] **B-292** **Bug:** a hyperdrive that breaks in a system without a station leaves the ship stranded, and no distress call is offered. Read in the code, not seen in use. (Proposed) The helper brings a simple used hyperdrive. **r4 (Chris, 2026-12-31)**: [issue 252](https://github.com/mrchriswanderson/pioneer/issues/252)
- [ ] **B-357** **Red and green lights on in flight, with a switch** (Chris, 2026-12-31: "How do we document the design to have lights, and we need to test also"). Today a ship shows them only while its landing gear is out.
  (Proposed) Always on and steady, a switch for the player, the AI and programs, pirates fly dark (with the sensors of r4.4), red on the left and green on the right in every model, and three tests. **r4 (Chris, 2026-12-31)**: [issue 350](https://github.com/mrchriswanderson/pioneer/issues/350), [design](2026-12-31-navigation-lights.md)
- [x] **B-367** **Landing feet with clamps instead of wheels, for the Coronatrix** (Chris, 2026-12-31: "we dock and do not move or fly", "any reason we have wheels?"; for r4: "Yes"). Height, collision shape and gear time stay, so landing and docking do not change.
  Done as [cs83](change-sets/cs83-coronatrix-feet.md), 2027-01-01 ([PR 373](https://github.com/mrchriswanderson/pioneer/pull/373)). The other 13 ships with wheels are in sec. 5
- [ ] **B-111** **Turning from the real thrusters, with fuel** ([issue 297](https://github.com/mrchriswanderson/pioneer/issues/297); Chris, 2026-12-28). Built: [cs23](change-sets/cs23-thruster-placement.md). **Left: some ships may need
  a redesign.** Most need it: `ac33`, `venturestar`, `dsminer`, `bluenose`. The list with reasons is in sec. 5 there. Chris accepted the times for now (2026-12-28); a new version or design may come later.
  **r4 (Chris, 2026-12-31):** larger side nozzles for seven ship types and the police Pumpkinseed, [issue 308](https://github.com/mrchriswanderson/pioneer/issues/308), started on `cs/78-side-nozzles`. Measure the fights again, because pirates fly some of them
- [ ] **B-339** **The Inertia Field Dampener,** with which a ship turns as if it had only 25% of its weight, for 20 seconds with each charge of a shield generator, and 10% with a later upgrade (Chris, 2026-12-30 and 2026-12-31). The Inertia Field Dampener is sold in shops of tech level 9 and more, and comes in **r4** (Chris). No acceleration couch (Chris). Proposed: later the upgrade, power generators, fuels to find, and heat: [issue 317](https://github.com/mrchriswanderson/pioneer/issues/317), [design](2026-12-30-inertia-field.md)
- [ ] **B-177** **Bug:** traders never drop cargo when they are attacked, although the game means them to. `data/modules/TradeShips/Events.lua:261` does not tell `Ship:Jettison` how much to drop and how long it lasts, so
  nothing happens. Read in the code, not run. It is a small fix of its own, and the lost cargo of B-174 (r5) needs it
- [x] **B-336** **A small ship made for mining, the Heterodon,** with a cannon mount and a real scoop mouth (Chris, 2026-12-30). Shape and name are decided. Price and numbers are Claude's proposal and can be changed at any time.
  Done as [cs77](change-sets/cs77-mining-ship.md), 2027-01-01: [issue 305](https://github.com/mrchriswanderson/pioneer/issues/305), [PR 466](https://github.com/mrchriswanderson/pioneer/pull/466). The door of the scoop mouth opens only in the ship view, until scoops work with a place on the hull (B-335)

**Dropped as doubles (Chris, 2026-12-31).** Nothing is lost: **B-371** was the same work as B-333 ([issue 374](https://github.com/mrchriswanderson/pioneer/issues/374)), and **B-252** is the save box of B-289 ([issue 171](https://github.com/mrchriswanderson/pioneer/issues/171)).

**Done already, for r3.2**

- [x] **B-295** **How fast the ship gets closer,** beside the distance to its destination (Chris, 2026-12-30: "can we also get the speed to close the distance, so 2 m/s"). For r3.2, built and tested in a hidden game ([cs63](change-sets/cs63-closing-speed.md)): [issue 246](https://github.com/mrchriswanderson/pioneer/issues/246)
- [x] **B-362** **Select and copy text in the AI copilot window,** and what the player writes in green (Chris, 2026-12-31: "I am talking about selecting text in that panel, and copying"). For r3.2, a proposal. Built and tested in a hidden game: [issue 360](https://github.com/mrchriswanderson/pioneer/issues/360), [cs82](change-sets/cs82-copilot-copy.md)
- [x] **B-319** **A clear color for the target on the flight screen,** and a line in the comms log that says what was targeted (Chris, 2026-12-30: "Also a message of target in the left side of the window as to what was targeted"). For r3.2, built and tested in a hidden game ([cs72](change-sets/cs72-clear-target.md)): [issue 285](https://github.com/mrchriswanderson/pioneer/issues/285)
- [x] **B-285** **"Show in System Map"** in the right-click menu of the system overview: it opens the system map with that body selected and in the middle (Chris, 2026-12-30). (Proposed) For r3.2. Built and tested in a hidden game ([cs62](change-sets/cs62-show-in-system-map.md)): [issue 220](https://github.com/mrchriswanderson/pioneer/issues/220)
- [x] **B-356** **The arrow keys turn the camera** in the outside views, on the system map and on the sector map, beside the number pad (Chris, 2026-12-31: "Love to have it based on the keyboard"). With Shift or Ctrl, up and down zoom (Chris). For r3.2 ([cs80](change-sets/cs80-arrow-keys.md)): [issue 348](https://github.com/mrchriswanderson/pioneer/issues/348)
- [x] **B-378** **Shift with right or left goes through the views,** in the order of the buttons at the top of the screen (Chris, 2026-12-31: "a selection through the different views"). For r3.2, tested in a hidden game ([cs86](change-sets/cs86-shift-views.md)): [issue 387](https://github.com/mrchriswanderson/pioneer/issues/387)
- [x] **B-358** **Bug:** the number pad does nothing on the system map, because the map never signs up for its keys. In the original game too. Fixed with B-356, for r3.2 ([cs80](change-sets/cs80-arrow-keys.md)): [issue 352](https://github.com/mrchriswanderson/pioneer/issues/352)
- [x] **B-242** **Wiki pages for players** (Chris, 2026-12-30: "Great. Please write up"). In this order: Orbit planner, Your first hour, System map, Autopilot and warp, Playing with your AI, Fighting and staying alive, Making money, Buying ships and parts. They describe r3.1. Autopilot and mining change again with r3.2
- [x] **B-243** **Bug:** the info panel of the system map goes blank until the game is started again, when a hyperspace cloud is selected and its ship comes out. The open menu of a ship or cloud that goes away has the same fault, and by the code
  that closes the game. In the original game too. The fix is for r3.2 (Chris, 2026-12-30), and was seen to work in hidden games: [issue 154](https://github.com/mrchriswanderson/pioneer/issues/154), [cs54](change-sets/cs54-gone-cloud.md)
- [x] **B-249** **How fast time runs, at a glance:** the speed as text beside the date, and a button of the current speed that is much lighter and pulses softly when time is not at 1x (Chris, 2026-12-30: "Right now I can not tell how fast we are
  going"). When time runs slower than what was asked for, both show. A color for who set the speed (the player, the AI copilot, the autopilot, the game, and from r5 on the ship computer), and a line that says why (Chris). Chris likes the colors and the messages (2026-12-30). Built and tested in hidden games, in r3.2: [issue 168](https://github.com/mrchriswanderson/pioneer/issues/168), [cs56](change-sets/cs56-time-speed.md)

#### 4.2.1 Release r4.1: people who remember you, people to find, and job roles

The second part of r4, and the first story release (Chris, 2027-01-01, form cloud-0101-2a64). **How each part works is still a proposal and waits for Chris.** The larger stories stay in r6 (sec. 4.4).

- [ ] **B-415** **People remember you.** Somebody you worked for knows you when you meet again, and what you did for them (Chris, 2027-01-01). (Proposed) They judge a job by simple things, such as whether you were on time, and the game can tell you why they like you or not
- [ ] **B-416** **People to find on stations** (Chris, 2027-01-01). Today jobs hang on the Bulletin Board like adverts. Here you look for a person, and go from station to station until you find them. (Proposed) A search never ends in a dead end: somebody always has a tip
- [ ] **B-414** **Sign up for job roles, such as driver, hauler, miner, fighter, scout or rescuer** (Chris, 2027-01-01: "Maybe one thing we can create is like a Uber driver role, for transport of people. Maybe we sign up for different roles, like miner, driver, fighter, etc."). **r4.1 (Chris, 2027-01-01).** Proposals from Claude:
  - You sign up at a station for free, and can have several roles at once. While you are "on duty", offers come to you by radio or when you dock. You say yes or no
  - Each role has a rating from the people you worked for: on time, no fight, no damage. A good rating brings better work. Old mistakes disappear after 20 jobs
  - **The driver comes first,** with short rides inside one star system. Today every taxi job goes to another star
  - **One system with the four tracks** (B-140): a role says how well you do a kind of work, a track says what it builds up. A finished job counts for both, and a role has no ranks of its own
  - It is not the role of the AI (B-289). On the screen we say "work" or "job"
  - Related: regular customers (B-154), orders for ore (B-152)

#### 4.2.2 Release r4.2: the AI copilot

The third part of r4 (Chris, 2026-12-31). **It was r4.1 until 2027-01-01,** when the story release went first (Chris). An even older r4.1, drones and connected sensor arrays, is r5.1 now.

- [ ] **B-289** **The AI is a real first officer in a real world** (Chris, 2026-12-30: "for real and that they are inside a real world"). It knows, does and says only what somebody on board could. **Decided (Chris, 2026-12-31), for the release of the AI copilot, now r4.2:** three check boxes in a section "AI Copilot control" of the settings,
  "The AI may save and load", "The AI may pause the game" and "The AI may go to sleep by itself". A fourth, "The AI may take pictures", is built first (B-246, Chris). Pausing starts on, the other two off. A box that is off really blocks the command. Later pausing is only for tests, with no release yet. The button Sleep always works (Chris). It includes saving without a pause (B-252). The words "first officer" are built and go in first ([PR 123](https://github.com/mrchriswanderson/pioneer/pull/123)). (Proposed) Loading asks each time,
  and the texts for the AI change in r4.2 too.
  **A choice of role (Chris, 2026-12-31):** *First officer,* a person in the world who knows only what the crew could know; *Ship's robot,* plain and exact, without a made-up past; *Test pilot,* for testing, which may talk about versions, faults and saves, and the game shows that it is on.
  The details are proposals, tried with a real AI before they are built: [issue 240](https://github.com/mrchriswanderson/pioneer/issues/240), [draft](2026-12-30-first-officer-in-the-world.md)
- [ ] **B-398** **Running from a pirate:** the AI copilot is warned in time when a pirate comes back, `escape` chooses a better way out, and the ship dodges. It lost a ship on a $340 job. For r4.2: [issue 425](https://github.com/mrchriswanderson/pioneer/issues/425)
- [ ] **B-338** **The autopilot and the AI copilot know what the ship can do, and what a trip should cost** (Chris asked on 2026-12-30). One card of abilities for each ship. B-395 and B-343 need the same numbers, so it comes before them: [issue 310](https://github.com/mrchriswanderson/pioneer/issues/310). **r4.2 (Chris, 2026-12-31; moved on 2027-01-01)**
- [ ] **B-395** **The AI copilot knows the whole trip before it accepts a job:** how far the port is from the point of arrival, the days, orbit or ground, and the fuel for a way back. It flew to Altair, where every orbital station is 28 days away. For r4.2: [issue 417](https://github.com/mrchriswanderson/pioneer/issues/417)
- [ ] **B-401** **The AI copilot knows the local rules, before and when it arrives** (Chris, 2026-12-31: "they have regulations we need to know about"). Forbidden goods, fines, and where weapons, ECM and jumps are a crime. Today it only hears that there are rules. Also proposed: the station says them by radio. For r4.2: [issue 432](https://github.com/mrchriswanderson/pioneer/issues/432)
- [ ] **B-343** **A warning when the fuel left won't take the ship to its goal** (Claude). Before the trip, on the way, and when fuel burns without getting nearer. After B-338: [issue 324](https://github.com/mrchriswanderson/pioneer/issues/324). **r4.2 (Chris, 2026-12-31; moved on 2027-01-01)**
- [ ] **B-386** **What the captain sees on the screens, as data for the AI copilot** (Chris, 2026-12-31: "We do not want the AI Copilot to do things by picture"). Twelve gaps: the first five in r4.2, the others later (Chris, 2026-12-31). First air and heat, the place before a landing, and trade. For r4.2: [issue 399](https://github.com/mrchriswanderson/pioneer/issues/399) (Proposed) Also how near the ship will come to the body in its way, on its present path
- [ ] **B-384** **The AI copilot can use the radio** (Chris, 2026-12-31: "Can the AI Copilot access comms?"): first ask a station for docking clearance without starting the docking program, later answer ships and stations. Also: after a refused order to dock, the ship asks again by itself. A rare gap, by calculation, not seen: a refused ship holds itself with its reverse thrusters, and 14 kinds of ships have weaker ones, so a fully loaded one could sink at a world with some 1.5 g or more. For r4.2: [issue 397](https://github.com/mrchriswanderson/pioneer/issues/397)
- [ ] **B-393** **The AI copilot can start and watch a mapping scan** (it had to leave a $9,005 job, because only the captain can switch on the scanner). Orbital scans first; surface scans need an autopilot of their own (B-060). For r4.2: [issue 413](https://github.com/mrchriswanderson/pioneer/issues/413)
- [ ] **B-394** **The window says when nobody reads what the captain writes,** and wakes the AI copilot, if an app allows that. For r4.2: [issue 416](https://github.com/mrchriswanderson/pioneer/issues/416)
- [ ] **B-390** **Bug:** the AI copilot misses answers from the chat during a long wait. Built, only its instructions change, waits for r3.2 ([PR 409](https://github.com/mrchriswanderson/pioneer/pull/409)): [issue 408](https://github.com/mrchriswanderson/pioneer/issues/408). **r4.2 (Chris, 2026-12-31; moved on 2027-01-01)**
- [ ] **B-366** **Bug:** a message of the player can reach the AI twice after a long wait. Seen once. **r4.2 (Chris, 2026-12-31; moved on 2027-01-01)**: [issue 362](https://github.com/mrchriswanderson/pioneer/issues/362)
- [ ] **B-364** An order for the AI copilot to leave the dock and stop at the exit point outside. **r4.2 (Chris, 2026-12-31; moved on 2027-01-01)**: [issue 359](https://github.com/mrchriswanderson/pioneer/issues/359)
- [ ] **B-365** **Bug:** the altitude that the AI sees beside a station is the distance from its middle. **r4.2 (Chris, 2026-12-31; moved on 2027-01-01)**: [issue 361](https://github.com/mrchriswanderson/pioneer/issues/361)
- [ ] **B-417** **Bug:** the scan of the AI copilot counts a police escort as an enemy, and after the first hit only the ships that have hit us, so the chance to win is wrong. Seen in the AI's first real fight, in r3.2 (2027-01-01). **r4.2 (Chris, 2027-01-01):** [issue 467](https://github.com/mrchriswanderson/pioneer/issues/467)
- [ ] **B-418** **The AI copilot can fire missiles.** It sees them and can buy them, and no order fires one (found 2027-01-01). **r4.2 (Chris, 2027-01-01):** [issue 468](https://github.com/mrchriswanderson/pioneer/issues/468)
- [ ] **B-423** **Bug** ([issue 475](https://github.com/mrchriswanderson/pioneer/issues/475)): a fight in which we are never hit is missing from the AI copilot's log and the Log Book, because a fight starts only with a hit on us. r3, r3.1 and r3.2 have it. Proposed for r4.2, together with B-417
- [ ] **B-425** **The chance to win counts a beam laser at 45% of its power in every fight** ([issue 477](https://github.com/mrchriswanderson/pioneer/issues/477)). That is too little for a short fight and too much for a long one: the 2 MW rapid beam laser is too hot after about 7 seconds. The combat autopilot also aims ahead of the target with a beam, which hits at once. Read in the code, not measured. Proposed for r4.2
- [ ] **B-429** **Nobody hears that news of a deed has arrived** ([issue 481](https://github.com/mrchriswanderson/pioneer/issues/481)): after 10 days the standing with a group changes in the other star systems without a message. Proposed for r4.2
- [ ] **B-431** **Almost half of the combat jobs have no enemy, and pay in full** ([issue 488](https://github.com/mrchriswanderson/pioneer/issues/488)), as in the original Pioneer. Wish: at least one enemy, or less pay and a word by radio. Proposed for r4.2
- [ ] **B-432** **A distress call when the nearest station is weeks away with the fuel on board** ([issue 489](https://github.com/mrchriswanderson/pioneer/issues/489)). Today it is refused while the main tank has 5% and the system has any station. Proposed for r4.2, near B-292 and B-395
- [ ] **B-420** **A warning when several dangerous jobs lead to the same star,** because each brings its own pirates, for the player and the AI copilot (found 2027-01-01). **r4.2 (Chris, 2027-01-01):** [issue 470](https://github.com/mrchriswanderson/pioneer/issues/470)

#### 4.2.3 Release r4.3: trading, parts and crew

The fourth part of r4 (Chris, 2026-12-31). **It was r4.2 until 2027-01-01,** when the story release went first (Chris).

- [ ] **B-309** **Keep your parts when you trade in your ship** (Chris, 2026-12-30: "we should be able to pull parts off at sale time, and ask for them to be transfered"). You choose which parts the yard moves to the new ship. **Decided (Chris):** the work costs
  a fee. (Proposed) 10% of the part's price, in the ship market and for the AI, and r4.3: [issue 260](https://github.com/mrchriswanderson/pioneer/issues/260), [design](change-sets/cs64-keep-parts.md). The mining cannon does not fit a Mola Mola
- [ ] **B-312** **Spare parts in the hold,** fitted later at a yard or by the crew (Chris, 2026-12-30: "carry around extras"). **Decided (Chris):** the size of the part decides the space, and there is a tech level for install and repair. (Proposed) Repair one level below
  the level for selling, fitting three below. All four steps are built and come in r4.3 after B-309: carrying, yards, the crew, and a first repair. Parts that stop working come in r7 with B-290. **Decided (Chris, 2026-12-30):** a good engineer may fit a class 1 or 2 hyperdrive in space. The places are looked at again in r8 (B-332): [issue 266](https://github.com/mrchriswanderson/pioneer/issues/266), [design](2026-12-30-spare-parts.md)
- [ ] **B-305** **Bug:** the AI's list of parts that fit now also has parts that are sold out. Seen in r3.2 test 3 on 2026-12-30, as B-306 to B-308. **r4.3 (Chris, 2026-12-31; moved on 2027-01-01)**: [issue 256](https://github.com/mrchriswanderson/pioneer/issues/256)
- [ ] **B-306** **Bug:** the AI buys a part by name only, and cannot say which size, such as Default Thrusters in five sizes: [issue 257](https://github.com/mrchriswanderson/pioneer/issues/257). **r4.3 (Chris, 2026-12-31; moved on 2027-01-01)**
- [ ] **B-307** **Bug:** the AI compares ships with our hold too small, because cargo racks are not counted (16 t in place of 32 t): [issue 258](https://github.com/mrchriswanderson/pioneer/issues/258). **r4.3 (Chris, 2026-12-31; moved on 2027-01-01)**
- [ ] **B-308** **Clearer facts about parts and ships for the AI:** the 80% that a station pays back, parts that need no place, the total mass, and missile places by bay: [issue 259](https://github.com/mrchriswanderson/pioneer/issues/259). **r4.3 (Chris, 2026-12-31; moved on 2027-01-01)**
- [ ] **B-151** **A price book:** the AI writes down every price that it sees at a station, with the place and the date, and uses it to find the best buyer. Today it sees prices only
  where the ship is docked (Claude's idea, Chris agreed on 2026-12-29). **r4.3 (Chris, 2026-12-31; moved on 2027-01-01)**
- [ ] **B-152** **Orders for ore on the Bulletin Board:** a station asks for an amount by a date, at a fixed price, before you mine (Claude's idea, Chris agreed on 2026-12-29). **r4.3 (Chris, 2026-12-31; moved on 2027-01-01)**
- [ ] **B-311** **A trading network inside a star system, look only:** goods, parts, ships and missions at other stations, with real light delay and the age of each entry. **Decided (Chris, 2026-12-30 and 2026-12-31): the last piece of the trading release, now r4.3,** and you read it while docked at a connected station; that depends on the technology level. The level is open: Chris said "maybe a level 2", Claude proposes 5.
  The AI reads the same list. It fills the price book (B-151)
- [ ] **B-267** **Sort and filter** the Bulletin Board, the goods and your missions (Chris, 2026-12-30): [issue 196](https://github.com/mrchriswanderson/pioneer/issues/196). **r4.3 (Chris, 2026-12-31; moved on 2027-01-01)**
- [ ] **B-273** **Give up a mission, at a cost** (Chris, 2026-12-30). The cost is open: [issue 199](https://github.com/mrchriswanderson/pioneer/issues/199). **r4.3 (Chris, 2026-12-31; moved on 2027-01-01)**
- [ ] **B-059** **The AI hires and manages a crew,** after the player's yes (Claude, and Chris on 2026-12-30: "AI Copilot should be able to hire"). **r4.3, with a yes to each person (Chris).** (Proposed) With the hull repair along a time line: [issue 269](https://github.com/mrchriswanderson/pioneer/issues/269), [draft](2026-12-30-crew.md) sec. 2
- [ ] **B-322** **Crew live in passenger cabins** (Claude), so that a Coronatrix can have a crew. **r4.3 (Chris, 2026-12-30; moved on 2027-01-01):** [issue 272](https://github.com/mrchriswanderson/pioneer/issues/272), [draft](2026-12-30-crew.md) sec. 5
- [ ] **B-324** **Bug, from the original Pioneer, also in r2.1, r3 and r3.1:** a dismissed crew member cannot be hired again when nobody else is for hire at the station. Read in the code, not seen: [issue 273](https://github.com/mrchriswanderson/pioneer/issues/273). **r4.3 (Chris, 2026-12-31; moved on 2027-01-01)**
- [ ] **B-325** **Bug, from the original Pioneer, also in r2.1, r3 and r3.1:** somebody hired again within a week gets one wage too many. Read in the code, not seen: [issue 274](https://github.com/mrchriswanderson/pioneer/issues/274). **r4.3 (Chris, 2026-12-31; moved on 2027-01-01)**

#### 4.2.4 Release r4.4: sensors without a ship computer

The last part of r4 (Chris, 2026-12-31). **It was r4.3 until 2027-01-01,** when the story release went first (Chris). [Which sensor work needs the ship computer](2026-12-29-sensor-parts.md) is in sec. 7.1 there.

- [ ] **B-168** **Sensor parts and upgrade modules, and a radar screen that shows only what they pick up** (Chris, 2026-12-29: "We need to create the parts for sensors and the upgrade modules"). The same limits
  hold for the player and the AI. A proposal with five radars, two silent sensors and five modules: [2026-12-29-sensor-parts.md](2026-12-29-sensor-parts.md). Decided too (Chris,
  2026-12-29): traders and police say by radio where they are, pirates stay silent, and a sensor needs no power in r4.4.
  The code ([PR 106](https://github.com/mrchriswanderson/pioneer/pull/106) and [PR 115](https://github.com/mrchriswanderson/pioneer/pull/115)) has to be taken out of the branch of the ship computer first. The fast and the combat radar come in r5
- [ ] **B-041** **Sensors as limits:** delay, range and accuracy decide what a program knows, and better sensors improve them. A sensor also shows how visible the player's own ship is to others (Chris).
  Range and accuracy come in r4.4. The delay counts for programs and comes in r5 with the ship computer
- [ ] **B-042** The same sensor limits for the player's ship and the AI ships, pirates too (Claude's idea, decided by Chris on 2026-12-29). **r4.4 (Chris, 2026-12-31; moved on 2027-01-01)**
- [ ] **B-226** **The radar shows how large a thing is,** ships too, and the AI reads the same (Chris, 2026-12-30: "For real radar, we should provide a size of an object"). Today it shows no size. (Proposed) It is an estimate from the
  echo: metal looks larger, a ship with a coating smaller, and a better radar guesses more exactly. r3.2 has a size for mined rocks only (B-217). After r3.2: [2026-12-29-sensor-parts.md](2026-12-29-sensor-parts.md) sec. 5.4.
  **Decided (Chris, 2026-12-30):** the type of a ship is free only when its beacon sends it. Otherwise a scanner or radar that you pay for has to find it out, for the AI too (sec. 6.4 there). **r4.4 (Chris, 2026-12-31; moved on 2027-01-01)**
- [ ] **B-279** **A ship filter for the system map, for hostile ships** (Chris, 2026-12-30). (Proposed) All, hostile only, friends only. Hostile ships stand out by color and shape, and only what the player can know counts. After B-168: [issue 210](https://github.com/mrchriswanderson/pioneer/issues/210), [design](2026-12-29-sensor-parts.md) sec. 5.9. **r4.4 (Chris, 2026-12-31; moved on 2027-01-01)**
- [ ] **B-239** **Rocks and other things on the system map:** a button of its own, on and off like the ships, and an "Object Display Mode" with None, All Objects, Large Objects, and Large Objects with Orbits (Chris, 2026-12-30). Today the map shows no loose things at all.
  (Proposed) Only what our sensors know, a number for many rocks on one spot, a click opens the details of B-237, and the AI gets the same list. It starts with the rocks of r3.2, comes with the sensors, and does not wait for B-174: [issue 209](https://github.com/mrchriswanderson/pioneer/issues/209), [design](2026-12-29-sensor-parts.md) sec. 5.6. **r4.4 (Chris, 2026-12-31; moved on 2027-01-01)**
- [ ] **B-225** **A mineral scanner:** a part that you buy, and that tells what a loose rock is made of (Claude's idea, Chris agreed on 2026-12-30). In r3.2 everybody sees a color for each kind on the radar. From r4.4 on, the colors
  need the scanner: without it all rocks are the same dot, with metal a bit brighter. It works for rocks close by, and better ones reach farther. The AI and the mining autopilot know no more than the screen, so without a
  scanner the autopilot flies to a rock and looks. After r3.2. Three parts with prices, and the details (Proposed): [2026-12-29-sensor-parts.md](2026-12-29-sensor-parts.md) sec. 11
- [ ] **B-228** **Six kinds of loose rock, each with readings of its own** (Chris, 2026-12-30: "different types of rocks and other items that are floating in space"). (Proposed) Plain stone, carbon, metal ore, metal, precious metal, and new:
  ice from icy asteroids, sold as water. Some look alike to the radar on purpose. **r4.4 (Chris, 2026-12-31; moved on 2027-01-01),** the kinds and the ice. Their readings come with B-227: [list](2026-12-29-sensor-parts.md) sec. 12.10
- [ ] **B-350** **A proximity sensor:** how far the hull is from a wall, for the player, the AI and programs (Chris, 2026-12-31: "knows when near or hitting something") ([issue 331](https://github.com/mrchriswanderson/pioneer/issues/331)).
  In r4.4 it is a "real part that you buy and install" (Chris). In r3.2 every ship measures without it. From r4.4 on measuring and the stop before a wall need the part (Proposed). The numbers are a proposal too: [catalog](2026-12-29-sensor-parts.md) sec. 2.6

### 4.3 Release r5: the ship computer

Chris wants a ship computer after the example of [kOS](https://github.com/KSP-KOS/KOS), a mod that puts programmable computers into Kerbal Space Program
(2026-12-26). He moved it from r3 to r4 on 2026-12-28, and to r5 on 2026-12-31, because it "is big, and a major change".

The thought behind it (Chris, 2026-12-29): the AI is not fast enough to think and fly. So it writes the code, or provides a program almost in real time, and the program reacts. The human
can think and react in real time, and can take the controls at any moment. What a program knows depends on the ship's sensors.

- [ ] **B-043** **A computer in the ship**, with a CPU, a memory and ports. How fast the ship reacts depends on a chain: sensor, port, CPU, port. Better parts can
  be bought. A program that is too large does not load. Every new game starts with a slow one, with one short program (Chris, 2026-12-29)
- [ ] **B-040** **Combat programs to load:** the AI or the player writes them in Lua, shut in a room of their own. At first they decide, such as attack, run, jam
  missiles or dock, and make slow moves (B-347). Full steering and guns come later (Chris, 2026-12-29). The draft design for B-040 to B-043, B-145 and B-150: [2026-12-29-ship-computer-and-sensors.md](2026-12-29-ship-computer-and-sensors.md)
- [ ] **B-286** **Programs with modules, and a Computer panel to choose them** (Chris, 2026-12-30: "a full program and a menu for the modules so we do not need to load up each time"). Modules start each other, read one database (B-202), and wait in a storage when they do not run.
  A mining program with ten modules ran outside the game. Decided by Chris: the whole mining trip comes with the first release of the computer, and a program may sell what it mined and buy fuel up to an agreed sum: [issue 226](https://github.com/mrchriswanderson/pioneer/issues/226), [draft](2026-12-30-program-modules.md)
- [ ] **B-288** **A program sees what is on board and how the autopilot flies** (Chris, 2026-12-30: "get metadata about the sensor and the capabilities"). `devices` has a data sheet for each part, `autopilot` says how the flight goes, and the check names parts that are missing.
  The example ran outside the game. The flying stays in C++. After r3.2 and cs53: [issue 237](https://github.com/mrchriswanderson/pioneer/issues/237), [design](2026-12-29-ship-computer-and-sensors.md) sec. 5.9. The test plan, playing with programs that the AI writes (Chris), is sec. 9.1 there.
- [ ] **B-347** **Slow moves by program:** push, turn, hold still and fly to points X, Y, Z, so that the AI can write a quick program that gets a stuck ship out of a station (Chris, 2026-12-31) ([issue 327](https://github.com/mrchriswanderson/pioneer/issues/327)).
  The same moves as the AI copilot gets in r3.2, not a second version. The details are a proposal: [design](2026-12-29-ship-computer-and-sensors.md) sec. 5.10
- [ ] **B-202** **A database in the ship computer,** a simple store: every record has a type, a key and a few values, such as ship, place and price, and short lists, such as a position (Chris, 2026-12-29 and 2026-12-30: "something with a type with a key pair"). A program looks things up in real
  time, such as "this ship attacked us before", which a language model cannot do. The AI and the player read and tidy the same records. Storage is limited, and a part to buy. It is lost with the ship unless there is a backup, and an escape pod with a backup port keeps the data (Chris).
  Three questions wait for Chris: [design](2026-12-29-ship-computer-and-sensors.md) sec. 5.6. In r5.1 it also holds every object that was scanned (proposal): [catalog](2026-12-29-sensor-parts.md) sec. 12.7
- [ ] **B-145** **A program library:** a folder on the player's Mac, outside the saved game, where the AI keeps every ship program it writes, with versions and notes on how each one did in fights.
  A lost ship is no lost work, a new game can start with the best programs, and one program can be shared as one small file. In the story it is the AI's own memory (Claude's idea, Chris said
  yes on 2026-12-29). How it works: [design](2026-12-29-ship-computer-and-sensors.md) sec. 5.4
- [ ] **B-150** **Programs mine too**, because the AI has to work with it (Chris, 2026-12-29). The program chooses the piece and when to stop. The autopilot of r3 aims at the ground and catches.
  A mining program is one of the examples for an AI that begins (Claude). How it works: [design](2026-12-29-ship-computer-and-sensors.md) sec. 5.5
- [ ] **B-236** **A program of the ship computer watches the warp** (Chris, 2026-12-30: "do we also want the program to have an autopilot watch for warping?"). The autopilot keeps its own slowdown (B-232), and a program adds rules on top,
  such as slower for an unknown contact or for low fuel. It works without an AI too. The details are Claude's proposal. A radar that reaches 100 km warns too late at high warp: [design](2026-12-29-ship-computer-and-sensors.md) sec. 5.7
- [ ] **B-030** **Flight plans:** the AI writes a list of steps, the game checks it and flies it alone, with a safe stop when a step fails

**A first step (Claude's suggestion):** the first computer flies one practice fight with the program that comes with it ([design](2026-12-29-ship-computer-and-sensors.md) sec. 9).
A program cannot reach files, the network or the rest of the game.

**kOS is an example, not a source.** It is under GPL-3.0, like Pioneer. We describe the ideas in our own words and write our own code.

**Decided on 2026-12-29 (Chris):** programs in Lua; decisions first, steering later (since 2026-12-31 slow moves come at once too, B-347); better computers give speed, memory and ports, not better aim; a slow first computer
in every new game, with one program. CPU, memory and ports sit in sockets inside the computer. The main sensor uses the sensor slot, and small listening sensors use utility slots.
Light is real, also in fights. Pirates get the same sensor limits. The AI may change the program during a fight, within limits agreed before the flight. The relic link is decided too (B-158). **Still open:** the relic lens and the relic core, in the [design](2026-12-29-ship-computer-and-sensors.md) sec. 10.

**Sensors that come after the computer** (Chris, 2026-12-31)

- [ ] **B-227** **Sensors give readings, and the ship guesses what a thing is** (Chris, 2026-12-30: "take the data feed and understand what the object might be"). **All of it in r5 or later (Chris, 2026-12-31). The details are Claude's proposal:**
  - *r5:* size, echo, spin, temperature, shape and material, each with its error. The ship computer compares them with a library and names a guess with a percentage. The AI reads the readings and what does not fit
  - *r5:* a better track filter links the radar to one object (Chris). *r5:* the AI writes programs for the radar as it does for flying (Chris), because they need the ship computer
  - **Common things in known space, such as rocks, are in the library from the start. New ones come from the logs and the technology of other ships** (Chris). Learning new ones: r6, with research (B-137)
  - *r5.1:* the database (B-202, r5) also holds every object that was scanned. *r5:* mass and density
  - The draft: [2026-12-29-sensor-parts.md](2026-12-29-sensor-parts.md) sec. 12
- [ ] **B-238** **Scan detectors, for us and for others** (Chris, 2026-12-30: "know what direction a scanner came from and maybe event the soiurce of the scan with a good enough detector"). (Proposed) Three levels: direction and kind of
  scan, then a rough distance, then which ship it is, if we have met it (r5.1, with B-202). Raiders, veterans and police carry them too, and react when we scan them. **r5 (Chris, 2026-12-31)**: [design](2026-12-29-sensor-parts.md) sec. 6.5
- [ ] **B-169** **A ping scanner:** one loud pulse when you want it. It follows nothing, but says that something could be out there. Every mark is real (Chris, 2026-12-29). Others hear it from far away (Claude).
  Proposal: [catalog](2026-12-29-sensor-parts.md) sec. 2.3. **r5 (Chris, 2026-12-31)**
- [ ] **B-170** **Cloaking in levels** (Chris, 2026-12-29), and others who see us with their own sensors and arrays (B-042). Claude proposes four: quiet running, a coating and an active cloak, all in r5,
  and a relic cloak found by research (no release yet). None hides you from everything, and an array is the answer to a cloak. Proposal: [catalog](2026-12-29-sensor-parts.md) sec. 6
- [ ] **B-099** **Ghost ships:** a scan shows a ship that is not there. It needs the tracks of real sensors (B-041), and better sensors see through it (Claude). **r5 (Chris, 2026-12-31)**
- [ ] **B-174** **Things that float in space:** debris of fights and lost cargo first, with the ping scanner (B-169) (Chris, 2026-12-29). How often you meet one depends on the distance you travel, and there are more where more ships are. They damage
  the ship if you fly into them, and the AI warns first. Then wrecks, then comets, with no release yet. The rule for the distance is a proposal from Claude: [catalog](2026-12-29-sensor-parts.md) sec. 9. **r5 (Chris, 2026-12-31)**

**What builds on the computer's data** (Chris, 2026-12-31)

- [ ] **B-313** **The trading computer:** a part that you buy, which connects to the network from afar, by distance (Chris, 2026-12-30). (Proposed) Three ranges, best trips by profit for each day, and no computer slot, because 11 of 27 ships need theirs for the autopilot. **r5 (Chris, 2026-12-31),** because it is a card in the ship computer
- [ ] **B-330** **A unique ID for every object** (Chris, 2026-12-30), stored in the saved game. `UNKNOWN` for what we do not know, with a UUID behind the scenes. Missiles too, because one that misses can drift on (Chris). **r5 (Chris, 2026-12-31),** with the database (B-202): [issue 293](https://github.com/mrchriswanderson/pioneer/issues/293), [draft](2026-12-30-ids-for-everything.md)
- [ ] **B-331** **Programs outside the game read the ship's data** (Chris, 2026-12-30), such as gauges on a second screen. (Proposed) Only reading, off at the start. **r5 (Chris, 2026-12-31):** [issue 292](https://github.com/mrchriswanderson/pioneer/issues/292), [draft](2026-12-30-outside-programs.md)

#### 4.3.1 Release r5.1: drones and connected sensor arrays

A small release right after the ship computer (Chris, 2026-12-29). It was r4.1 until 2026-12-31. It moves with the computer, because its programs, its database and the backups need it. It also needs the tracks and the infrared tracker (B-041, B-168).

- [ ] **B-162** **A sensor array that helps the ship computer** (Chris, 2026-12-29: "let us think about a sensor array that can help ship computers"). Two to four drones look for ships and report by
  radio, at the speed of light. A program reads the reports with their age and error. It gives an early warning, but no aim. Others can find and shoot a drone (Chris). It is the first piece of B-158, with
  drones that have no program of their own yet (B-157). The ship can link into an array, and sees whether it works ([design](2026-12-29-ship-computer-and-sensors.md) sec. 11, a proposal).
  Decided too (Chris): your own array with drones and satellites, a station's for a fee, and a friendly band's by a deal
- [ ] **B-205** **Backups, as on real computers:** the escape pod keeps the data of a lost ship, if it has a backup port (Chris, 2026-12-29). It covers the database (B-202) and the programs in the
  ship computer. The AI and its memory need none, because they are in the captain (B-204). A station keeps a free copy from each docking too (Chris). Proposals from Claude: a copy has an age, and the AI says what the computer lost. A page with the AI's memory comes with it.
  **In the small release after the computer, with the database** (Chris, 2026-12-29): [design](2026-12-29-ai-box-and-backups.md) sec. 5

### 4.4 Release r6: living stories

**The storyline of r5 moved here** (Chris, 2026-12-31: "Let us move much of r5 into r6 for storyline"). A first, small part comes earlier, in r4.1: B-414 to B-416 (Chris, 2027-01-01). The AI captains go to r7, with the factions (Chris, 2026-12-31).

The copilot flies a ship. The storybook agent fills the universe. It has an MCP connection of its own, and the player does not talk to it like to the
copilot (Chris, 2026-12-26). How it works is not designed yet. The first step was the mission agent in r2 (B-069).
**The game controls what is real**, such as ships, scans, money and the law. The agent picks from that and writes the people and the plot.

- [ ] **B-070** **A storybook agent:** it makes stories, backstories, characters and other beings for the open star systems. The player can pick
  a genre. The agent checks what it makes against a knowledge base of its own before it goes into the game
- [ ] **B-100** **Bounty hunters:** a band whose ships you destroyed hires one, with a name and a past. You fight, hide, pay, or find out who sent the hunter (Claude)
- [ ] **B-101** **Druello's Marauders** as a band with a home and people of its own. In r3 they are only a name and an opinion (Claude)
- [ ] **B-102** **Smugglers:** a sealed box for a friendly captain, a police scan, and a choice that changes who trusts you (Claude)
- [ ] **B-103** **Lurers:** pirates with a fake call for help (Claude)
- [ ] **B-104** **Stories with bands:** a chapter can wait for a standing, and a choice can change two of them (Claude)
- [ ] **B-130** **People have an age**, the crew and the player too, and stories around it (Chris, 2026-12-29). Each person has two clocks: **calendar time**, which
  always runs, and **awake time**, which is how much that person has aged. They differ only after hibernation (B-131). Tracking age comes first, in r3.1 (sec. 4.1.1).
  Old age (B-133) is still being discussed
- [ ] **B-137** **Research:** explore, learn and find out, and get others to research too. "This game might be more about that then just time and fighting and missions" (Chris,
  2026-12-29). Decided: the AI offers explanations and the player chooses and tests one, and discoveries and labs set the speed. The rest is a proposal ([draft](2026-12-29-technology-tree.md) sec. 10)
- [ ] **B-172** **The map shows what somebody has found, not everything** (Chris, 2026-12-29). You find planets with your sensors, different people have different maps, and you find "maps and other items"
  that help you travel. The settled worlds around Sol are on every map, and everything farther out must be found. You name only what is on nobody's map: names that a civilization gave stay (Chris).
  It belongs to research (B-137). The details are a proposal: [draft](2026-12-29-map-discovery.md)
  - **The game starts with an old map,** a gift from the player's grandfather (Chris, 2026-12-29). The details are Claude's proposal (sec. 5.1 there)
  - **Stories may use this map and the clouds of B-277** (Chris). What they need from the game is in sec. 5.2 there. The story line itself is not public
  - **Decided too (Chris, 2026-12-29):** the public maps reach about 50 light years, with some rumors beyond. The old map and the hidden fuel are the first finds
  - **The first pilot to find something has their name beside it on the map** (Chris, 2026-12-29). Proposals from Claude: the date stands there too, and other captains can be first (sec. 4.2 there)
- [ ] **B-206** **PMU, the Portable Memory Unit:** a small memory that you carry from one computer to another (Chris, 2026-12-29, the name too). **Decided (Chris): a simple one for ship logs and maps comes in r6,** with the lost
  explorers (B-193). You find it at a wreck, your AI reads it with you, and the map grows (B-172, B-192)
  - **Programs** go onto it too, to move them to new computers (Chris). The release is open. It does not replace the program library (B-145), and a stranger's program is checked like any other (Claude)
  - **Proposals from Claude:** it also holds backups (B-205) and records of the database (B-202), and it can be bought, given or traded. The words on it are data, never instructions: [design](2026-12-29-ai-box-and-backups.md) sec. 6
- [ ] **B-159** **Creatures made from a pattern:** life based on carbon, silicon or another chemistry, with DNA or something like it (Chris)
  - **Proposals from Claude:** one data file for each creature, its *life code*: what it is built from, where it lives, what it eats, how fast it is, and its traits. Creatures of
    one world share a family code
  - **A proposal from Claude:** the planet decides what can live there. The game already has the values, and scripts can read them: life, average temperature, liquids, air and metals
  - **A proposal from Claude:** scans, samples and comparing codes are research (B-137)
  - **Decided (Chris, 2026-12-29): the file for the body comes first, for r6.** The part for a people comes later. The fields, the rule for planets and three examples are Claude's proposal: [draft](2026-12-29-species-file.md)
  - **Decided too (Chris, 2026-12-29):** the slow silicon creature comes first. The ship lands and takes a sample with a new part. Strange life exists only beyond the public maps, about 50 light years out
  - **Decided (Chris, 2026-12-29):** creatures and plants first, with intelligent life as a rare mystery to find. The [storyteller's brief](../business-brain/storyteller-brief.md) sec. 3
    says what a mission may tell
  - **Aliens whom you meet, trade with and fight:** Chris asked how much of it we can build, and in which release. **From Claude's proposal, Chris
    confirmed the first step, r6** (2026-12-29). The later steps are not confirmed:

    | Release | What comes |
    | --- | --- |
    | **r6** | Creatures and plants, samples, and traces such as signals and ruins |
    | **r7 or later** | Talking, trading and fighting, together with the AI captains. At first in ships that look like ours |
    | **r8 or later** | Faces and stations of their own, one species at a time, because each needs new art. **Their ships come sooner (Chris):** one wreck in r6, flying ones in r7 (B-209, B-214) |

    It starts with the slow one based on silicon (decided). Nobody walks on foot, because the game cannot do that
- [ ] **B-229** **Other things to scan:** wrecks, debris and lost boxes (B-174), relics that give "no match", the first creature (B-159), and hollow asteroids (Chris, 2026-12-30; the list and r6 are proposals). Dust clouds (with B-218) and
  comets have no release yet. Each kind has readings of its own: [list](2026-12-29-sensor-parts.md) sec. 12.10

**Ships for each species** (Chris, 2026-12-29: "We will want a ship design or random ships or something for the different" species). **Decided (Chris):** the slow stone's people come first, with one empty wreck to find in r6.
They fly in r7 (B-211, B-214), and you choose parts in r8 (B-213). The details are Claude's proposal: [draft](2026-12-29-species-ships.md).

- [ ] **B-209** **Ships of their own for each species.** The body in the species file (B-159) decides the look: size, air, heat, gravity, pace. First three ships of one slow, silicon people (sec. 3 and 7 there) (Chris's wish).
  **In r6:** outlines and models first, then one old, empty ship as a find, more than 50 light years out.
- [ ] **B-335** **Fitted parts are visible on the hull,** the mining cannon first, then the other cannons and the missiles (Chris, 2026-12-30: "like cannons and other items", as his wish was understood). Utility parts, scoops and turrets need a
  place in the ship models first. (Proposed) No release yet: [issue 302](https://github.com/mrchriswanderson/pioneer/issues/302), [cs76](change-sets/cs76-ship-view.md) sec. 5
- [ ] **B-210** **A generator that makes ships from parts,** before a release and not in the running game: model, nozzles, points for guns and cameras, collision shape, and mass, thrust and cargo that follow from the parts. A test
  checks that each ship fits its docking bay, turns and is fair. By what was read, no C++ (sec. 2 and 6) (Claude)

**More for r6, moved here on 2026-12-31** (Chris): research scene, stray clouds, insurance, fines and life support

- [ ] **B-138** **One strange star**, the first research scene: discoveries feed the tree. You study a star that does not fit, your AI offers explanations, you test one, and
  stations want the data (Chris, 2026-12-29). **It moves to r6 with the storyline (Chris, 2026-12-31).** A first version is on `cs/31-strange-star`. The rest of research comes from r6 (B-137, [draft](2026-12-29-technology-tree.md) sec. 10.6)
- [ ] **B-135** **New parts say which technology they belong to**, so that they fit into the technology tree. **r6, with research (Chris, 2026-12-31)**
  ([draft](2026-12-29-technology-tree.md) sec. 7) (Claude)
- [ ] **B-246** **The AI copilot takes a picture of the game and looks at it, and shows you things on the screen,** through its MCP tools (Chris, 2026-12-30: "it would be good to help out by being able to take screenshots and/or control
  what's on the screen"). It also helps the back stories and our tests (Chris). **Decided (Chris, 2026-12-30):** pictures come in r4, always allowed, and only of the game window. The system map only with its ships switched off, until it follows the
  sensors. Later: showing things on the screen, and pictures in the Log Book. (Proposed) Named actions such as "open the system map", never free clicks, a switch for pictures, and a lock for the screen with three steps: Locked, Ask first, Free. It starts on Ask first (both decided by Chris, 2026-12-30). It takes over the screenshots of B-052: [issue 162](https://github.com/mrchriswanderson/pioneer/issues/162), [design](2026-12-30-ai-pictures-and-screen.md)
  **Moved up (Chris, 2026-12-31),** to find faults more easily: looking is built in [cs81](change-sets/cs81-ai-pictures.md), with F12 for the player and a check box in the settings. r3.2 if it is ready in time, or the first thing after it. **Open: showing things, in r6 (Chris, 2026-12-31)**
- [ ] **B-276** **The escape pod flies back the way the ship came,** through the same hyperspace cloud, until a ship or a station saves the pilot (Chris, 2026-12-30, and r6 since 2026-12-31).
  On its way the pod may also find another cloud that is not its own (Chris). Random clouds in every system are B-277.
  By the code, the cloud stays for 2 days and the pod is slow, so the hole must be kept open for it. Today's rescue stays as the last way out, so nobody gets stuck. A pirate or a friend
  who picks up the pod (B-123) fits in later: [issue 203](https://github.com/mrchriswanderson/pioneer/issues/203)
- [ ] **B-277** **Stray clouds:** hyperspace clouds as random events in every star system, which lead to a random place anywhere and let you go back and forth while they are open, a random time from 2 to 20 days that the crew can see (Chris, 2026-12-30). **r6 (Chris, 2026-12-31)**.
  (Proposed) You find one at about 1 arrival in 13, and nobody gets stuck. Later, story clouds lead to chosen events and systems (Chris). It shares work with B-276. The name is a working name: [draft](2026-12-30-stray-clouds.md), [issue 206](https://github.com/mrchriswanderson/pioneer/issues/206)
- [ ] **B-122** **Insurance for the ship,** now that the escape pod works (Chris, 2026-12-29). **r6 (Chris, 2026-12-31)**
- [ ] **B-176** **Fines for ships that dump things** or do not clean up after themselves, near a station. Four rules (Chris, 2026-12-29): every ship can be fined, not only the player; there are ten minutes to pick it up before the fine;
  good cargo counts too, with a small fine; and stations pay a little for cleaning up. The AI can do that job too. Amounts and details are a proposal: [catalog](2026-12-29-sensor-parts.md) sec. 10. **r6 (Chris, 2026-12-31)**
- [ ] **B-303** **People on board need air, water and food** (Chris, 2026-12-30). **Decided (Chris):** one number, days of life support left, in r6 (moved from r5 on 2026-12-31), and a recycler that can break in r7 with the engines (B-290). At 0 days the escape pod leaves by itself with everybody.
  A game starts with *Full*, an option in the game setup (B-310). Needs B-304 before it. (Proposed) Rations with hibernation (B-131) in r6: [issue 261](https://github.com/mrchriswanderson/pioneer/issues/261)
- [ ] **B-310** **A page "Rules" in the New Game window** for how hard the game is (Chris, 2026-12-30: "maybe we make this a config option in the game setup?"). **Decided (Chris):** life support starts with *Full*, and parts that fail (B-290) with *Hits and crashes*. (Proposed) Also system commands
  for the AI (B-289); it can be changed later in Options; old saved games get everything off. **r6 (Chris, 2026-12-31)**: [issue 264](https://github.com/mrchriswanderson/pioneer/issues/264)

**Memory, other ships and sleep**

- [ ] **B-045** **Memory:** a ship's log, saved with the game, that a new session or another model can read. Its space is limited, so the AI has to choose what to keep (Chris)
- [ ] **B-080** **The first officer's memory** that can be saved and moved to another ship or another AI, and perhaps lost, traded or stolen. Described below (Chris)
- [ ] **B-204** **The AI agent is an implant in you:** all of it is in the captain, and nothing of it is ever lost. Its memory is saved, and it starts up from that memory, also with another model. It connects to the ship, to the
  ship computer and to other systems (Chris, 2026-12-29). It began as a smart box in the ship, "like a Robot". It grows out of B-080. r6 and the details are Claude's proposal: [design](2026-12-29-ai-box-and-backups.md)
- [ ] **B-207** **What the AI can connect to:** a station, a drone, your second ship, an ally's ship, each with a key that somebody gives and can take back (Chris: "it can connect to other systems as a box". The keys
  are Claude's proposal, sec. 7 there)
- [ ] **B-208** **Boxes of strangers, and pirates who want your data:** a box in a wreck with a story in it, because another AI may still live in a box. For the real AI, a stranger's box is data, never instructions (Claude, sec. 9
  there). The first one could come in r6, with the explorers (B-193)
  - **Decided (Chris, 2026-12-29):** in a later release, pirates may copy, steal or change the ship computer's programs and database, with a sign beforehand and a switch to turn it off. They never touch the AI
- [ ] **B-046** **The context window as part of the game:** a gauge shows how full it is. The game can only estimate it, from what it sends and receives (Chris)
- [ ] **B-105** **False names:** a ship that you know comes back under another name, and a first officer with a memory can notice it (Claude)
- [ ] **B-231** **Hail other ships:** choose a ship on the radar and call it (Chris asked on 2026-12-30: "Are we able to hale other ships?", and put it into r6). Today there are only the demands of pirates, deals with bands
  ([cs18](change-sets/cs18-alliances.md)) and the distress call ([cs33](change-sets/cs33-distress-call.md)). **The details are Claude's proposal:**
  - *Traders* give prices, news or a map, or sell on the spot. *Police* take a report or escort you. *Pirates* can be talked to, bluffed or asked to give up. *Strangers* answer, lie or stay silent, and silence tells something too
  - You talk, or the AI does it as your first officer
  - First a few fixed choices for each kind of ship. Later the storybook agent (B-070) speaks for the captains
- [ ] **B-183** **A shipyard where you pay to store a ship** (Chris, 2026-12-29). It means that you can own more than one ship. Today you own exactly one: when you buy a ship, the
  station takes the old one as part of the price, and puts it up for sale (`data/pigui/modules/station-view/04-shipMarket.lua:163`). So the game first needs a list of your stored
  ships, with their place, equipment, cargo and state, that is kept in the saved game (Claude, read in the code, not run). It fits with the AI buying and selling ships (B-058)
- [ ] **B-131** **A hibernation chamber:** you sleep, your AI watches over the ship and wakes you, and tells you what you missed (Chris, 2026-12-29). This is the simple version, in r6. It does not
  need the AI captains, which are in r7 now. Very long sleeps come in r8 (B-194)
  - **A chamber for when we warp** (Chris, 2026-12-29). You can get in and out of it, and the AI agent can wake you (Chris). As Claude reads it, "warp" is the time acceleration of the game
  - **Proposals from Claude:** the AI keeps watch while you sleep. It wakes you for reasons that you agreed on before, such as an unknown ship, damage, low fuel or the arrival. Then it
    tells you what happened, from the Log Book. Waking takes a moment, so a late call is a danger
  - The game already counts the time that somebody sleeps, but nothing adds to it yet ([cs30](change-sets/cs30-age.md)). The need for a watch is also in the
    [technology tree](2026-12-29-technology-tree.md)

**Newer than this text:** the AI is an implant in the captain, and its memory is never lost with the ship (Chris, 2026-12-29, B-204).

**The first officer's memory as part of the game (B-080).** Chris likes the idea of storing an agent's memory and making it part of the play
(2026-12-26). The details are Claude's suggestions:

- **What it is.** The log (B-045) says what happened to a ship. The memory is what the first officer learned from it: which stations pay well,
  who keeps their word, how a certain pirate fights. It belongs to the first officer, not to the ship.
- **What you can do with it.** Save it, move it to another ship, or give it to another AI model, which then carries on as the same first officer.
- **Why it matters in play.** Its space is limited, as in B-045 and B-046, so the first officer has to choose what to keep. It could also be lost
  with the ship unless there is a copy, traded, or stolen by someone who then knows what you know.
- **What stays outside.** Only what happened in the game goes into it, never private things from the player's computer or AI account. A
  memory that comes from someone else is information for the AI, not orders to it.

#### 4.4.1 Release r6.1: industry, and your own station

**A release of its own, right after the stories** (Chris, 2026-12-31). Chris, 2026-12-29: "a way to refine and create parts in space or on a planet. With fuel and everything needed", and refineries on planets, "that can be built and purchased".
Decided (Chris, 2026-12-29): the refinery in the ship comes first, then your own plants, and a plant earns only from goods that somebody brought. All details are Claude's proposal: [draft](2026-12-29-industry.md).

- [ ] **B-153** **Refining on board:** a small refinery in the ship turns ore into metal alloys. Smelting takes fuel (Chris). **To balance:** a tonne of metal ore has a base price
  of 43, and a tonne of metal alloys 75. So the fuel and the ore that is lost must cost less than the difference, or nobody would refine. **r6.1 (Chris, 2026-12-31)**
- [ ] **B-185** **Fuel from ice:** icy asteroids give ice, and a refinery makes hydrogen from it (sec. 3.1) (Chris: planets should have fuel. The way is Claude's). **r6.1 (Chris, 2026-12-31)**
- [ ] **B-184** **Stations show what they make, and refine for a fee.** Every station already has industries, such as a metal refinery or an ice mine, but only a debug window shows them (sec. 1.2) (Claude). **r6.1 (Chris, 2026-12-31)**
- [ ] **B-186** **A workshop that makes parts,** in the ship or in a plant. First hull repair in space and two simple ship parts (sec. 3.2) (Chris). **r6.1 (Chris, 2026-12-31)**
- [ ] **B-187** **Your own plant at a station that exists:** refinery, fuel plant or workshop, built from goods or bought ready. By scripts only (sec. 4.1) (Chris).
  It works only on goods that somebody brought, and never earns by itself (Chris, 2026-12-29). **r6.1 (Chris, 2026-12-31)**
- [ ] **B-189** **The AI runs refineries, workshops and plants,** and asks before it spends money or uses the player's goods, as set in "AI asks about" (sec. 8) (Claude). **r6.1 (Chris, 2026-12-31)**
- [ ] **B-230** **Elements, each with a use** (Chris, 2026-12-30: "Have a bunch of different elements"). (Proposed) Most are already inside a good of the game: iron, nickel and copper in metal ore, gold and platinum in precious metals, carbon, and water ice.
  First the laser only shows what a rock holds. New goods in r6.1, with the workshop (B-186): rare earths, titanium, and uranium with thorium. Later, when something needs them: helium-3 (B-112), silicon (the silicon people),
  lithium (B-173), and an invented one from relics (B-137). A new good can change every market, so it needs a test first: [list](2026-12-29-sensor-parts.md) sec. 12.11

**Your own station** comes after the plants that make its parts (Chris, 2026-12-29). It needs the change in C++ of B-142, and a small test of that first.

- [ ] **B-148** **Build a space station of your own**, for science or for the military (Chris). It needs the same change in C++ as B-142, because scripts cannot add a station during
  play and a saved game would not keep it ([draft](2026-12-29-tracks-and-captains.md) sec. 1.2). **r6.1 (Chris, 2026-12-31)**
- [ ] **B-155** **Keep the metal, and build your own station with it** (B-148). **r6.1 (Chris, 2026-12-31)**
- [ ] **B-188** **An outpost on open ground,** on a planet or a moon. Probably without C++, not tried (sec. 4.2) (Chris). **r6.1 (Chris, 2026-12-31)**

### 4.5 Release r7: any AI on any computer, AI captains and factions

**AI captains** (moved from r6 by Chris, 2026-12-31, because captains need a side to belong to)

- [ ] **B-036** **AI captains** with ships of their own, first one and then three. **r7 (Chris, 2026-12-31)**
- [ ] **B-037** **An AI explorer** that travels from system to system by itself and keeps a logbook. **r7 (Chris, 2026-12-31)**

**Any AI on any computer**

- [ ] **B-029** **Models on your own computer**, through Ollama or a similar program, as KSP AI Bridge does (Chris, 2026-12-26). Best after
  B-030, because small models do better with one checked plan than with many single steps
- [ ] **B-038** The copilot on Windows. The game's side of the link is not written for it yet
- [ ] **B-053** Easier installs: a one-click extension for the Claude desktop app, and a signed Mac app (Claude)
- [ ] **B-178** **The game on Steam**, so that people can find and download it easily (Chris, 2026-12-29: "we will think about all that is needed at that point. For now a release in
  github"). Until then, releases are on GitHub only. Notes for r7 by Claude, from Steam's documents as read on 2026-12-29:
  - **License first:** the game is GPL-3.0, and Steam [warns](https://partner.steamgames.com/doc/sdk/uploading/distributing_opensource) against combining such code with its toolkit, the
    Steamworks SDK. The plan is to ship without the toolkit and without Steam's copy protection. Steam says that the toolkit is [only required for the upload](https://partner.steamgames.com/doc/sdk).
    **To check first:** is that enough for the GPL and for Steam's agreement?
  - **Cost and time:** [$100 for each game](https://partner.steamgames.com/doc/gettingstarted/appfee). The paperwork takes [15 to 30 days](https://partner.steamgames.com/steamdirect),
    the release must be [at least 21 days](https://partner.steamgames.com/steamdirect) after the payment, Steam's review takes 1 to 5 days,
    and the store page must say "coming soon" for [at least 2 weeks](https://partner.steamgames.com/doc/store/releasing) before the release
  - **Mac:** the app must be [notarized by Apple](https://partner.steamgames.com/doc/store/application/platforms) (B-053)
  - **AI:** Steam asks [what was made with AI](https://partner.steamgames.com/doc/gettingstarted/contentsurvey). For what an AI makes while somebody plays, it also asks which guardrails
    keep illegal content out
  - **Before that:** our own name and pictures, and a finished copyright check

- [ ] **B-318** **The ship computer trades by itself,** with a trading module and a port that you buy (Chris, 2026-12-30: r7). (Proposed) Programs read the network and buy, sell and reserve, up to a sum that the player sets. After B-313 and B-314: [design](2026-12-30-trading-network.md) sec. 5.1

**Factions, wars, and people who belong somewhere** (Chris, 2026-12-29: "I expect that there might be warring and battling factions, and maybe that would also tie into us having different species in the factions").
Chris chose r7 for now for all of it. Today no faction knows a friend or an enemy, and a border changes nothing. The details are Claude's proposal: [draft](2026-12-29-factions-and-wars.md).
**Claude proposes** to give people a home and a faction already in r6, because the living map (B-192) and the captains (B-143) need both. Chris has not decided that.

- [ ] **B-195** **Relations between factions:** allies, rivals and enemies, for the powers near Sol first
- [ ] **B-196** **Tension that you can see:** patrols, smugglers (with B-102), blocked trade, and jobs from both sides
- [ ] **B-197** **Wars at the borders:** star systems change hands, stations get damaged, and what the player does can tip it. Scripts can play a war up to "occupied", and a border that moves needs a change in C++ (sec. 9 there).
  A station is "damaged" here only as a state that a script keeps. Real damage from hits and shots waits for B-352 in r9
- [ ] **B-198** **Peace pays too:** talks, relief and trade can end a war, so the game is not only about fighting
- [ ] **B-199** **Every NPC belongs somewhere:** a faction, a home and later a species, and remembers friends and enemies. It joins the captains (B-143) and the living map (B-192)
- [ ] **B-200** **Ships know the borders:** traders avoid enemy space, and the police check strangers
- [ ] **B-201** **Species in factions:** a faction has one or several, and alien powers have reasons of their own to fight, trade or hide. It needs species first (B-159)

**Engines that fail** (Chris, 2026-12-30: "we might lose one and so flying will be limited based on the thust and how it works. Maybe a r7 version"). Design: [draft](2026-12-30-damage-and-towing.md).

- [ ] **B-290** **Engines can get weak or fail,** and the ship flies with what is left. **Decided (Chris, 2026-12-30):** hits and crashes break parts first, then age and missed service. (Proposed) An engine is weak before it is out, the other side
  throttles down, a ship without main engines flies backwards, the crew can patch it, and a setting switches it off: [issue 244](https://github.com/mrchriswanderson/pioneer/issues/244)
  - Other ships lose engines too, as a second step after the player's ship (Chris)
- [ ] **B-291** **A tow when the ship cannot move** (Chris, 2026-12-30: "call a tow truck of some sort [...] That would be a cool part of the game"). **Decided (Chris):** r7, first a tow to a station through the distress call (B-160), then the player as the
  tow truck, then an emergency club with a monthly fee (with B-122). (Proposed) What to do when nobody hears the call: [draft](2026-12-30-damage-and-towing.md) sec. 7, [issue 245](https://github.com/mrchriswanderson/pioneer/issues/245)

- [ ] **B-351** **A bill for hitting a station** (Chris, 2026-12-31: "Put the bill into the backlog for r7"). Today only the ship takes damage, and nobody asks for money. (Proposed) The price follows how hard the hit was, and is paid at the next landing there.
  The station also trusts you less for a while. No charge when our autopilot is at fault: [issue 335](https://github.com/mrchriswanderson/pioneer/issues/335)

**Ships for each species, in r7** (Chris, 2026-12-29). Design: [draft](2026-12-29-species-ships.md).

- [ ] **B-211** **The parts of two species do not mix without a shared history.** **Decided (Chris, 2026-12-29):** only if a back story says that they lived together long enough to share technology. So a mixed ship is a clue
  to something that happened, for research (B-137) and the factions (B-201). Traders, shops and missions first need a filter by species, or a new ship appears everywhere (sec. 1.4 and 4)
- [ ] **B-214** **The ships of the slow stone's people fly** (Chris, 2026-12-29: in r7). Split from B-209. Claude proposes 12 of them, after the filter by species of B-211

**Moved to r7 on 2026-12-31** (Chris): faults of the autopilot and the ground that are rare or large, and trading and crew work that fits the factions

- [ ] **B-354** **Bug:** the autopilot can't get a ship out of the structure of a station that turns. It grinds along the walls until the ship comes free by chance. **r7 (Chris, 2026-12-31)**: [issue 345](https://github.com/mrchriswanderson/pioneer/issues/345)
- [ ] **B-345** **Bug:** ships on autopilot ram each other in front of a station. Seen in a test with a ship every minute, more than normal traffic: [issue 326](https://github.com/mrchriswanderson/pioneer/issues/326). **r7 (Chris, 2026-12-31)**
- [ ] **B-344** **Bug:** the autopilot can't dock the Varada with a full hold, and lands it hard. r3.1 has it too. The cause is only partly known: [issue 325](https://github.com/mrchriswanderson/pioneer/issues/325). **r7 (Chris, 2026-12-31)**
- [ ] **B-369** **Bug: a ship that flies into a slope takes no damage** and can stay inside the ground. In r3, r3.1 and the original game too, by the code. **r7 (Chris, 2026-12-31)**: [issue 369](https://github.com/mrchriswanderson/pioneer/issues/369)
- [ ] **B-321** **The crew wait for you after the escape pod.** The pod takes the whole crew (Chris, 2026-12-30). (Proposed) They keep their contract and come when you have room. Those who find a place on the new ship stay already with B-322. **r7 (Chris, 2026-12-31):** [issue 271](https://github.com/mrchriswanderson/pioneer/issues/271), [draft](2026-12-30-crew.md) sec. 6
- [ ] **B-320** **A job for each crew skill, and a system of variables with reasons** (Chris, 2026-12-30). **Decided (Chris):** everyone on board can repair, a repair has a time line, two engineers do one part twice as fast or work on two parts at once,
  and a sensor operator can tune a sensor. (Proposed) The hours, tuning for range, detail or speed, five variables and one formula. **r7 (Chris, 2026-12-31):** [issue 270](https://github.com/mrchriswanderson/pioneer/issues/270), [draft](2026-12-30-crew.md) sec. 3 and 4
- [ ] **B-314** **Reserve and order from afar:** hold a mission, reserve a part, offer a delivery (with B-152 and B-154). Goods and people still change hands at the station. **r7 (Chris, 2026-12-31)**
- [ ] **B-315** **Other systems, other networks** (Chris: "might be something else in anohter system with different technlogy"). (Proposed) Name, fee and rules depend on who rules there. **Decided (Chris):** an account, a fee or trust; only other species need an adapter. (Proposed) **All in r7 (Chris, 2026-12-31)**
- [ ] **B-316** **Old copies of prices and news from other stars,** brought by mail ships, with their date. The first part of the mail ships of B-158. **r7 (Chris, 2026-12-31)**
- [ ] **B-317** **False adverts and traps in the networks,** each with a sign that the player and the AI can see before they fly. With smugglers (B-102). **r7 (Chris, 2026-12-31)**

### 4.6 Release r8: a connected universe

- [ ] **B-056** **A fast drive between planets in place of time warp:** ships cross distance quickly, so that nobody has to speed up the clock that all players share (Chris)
- [ ] **B-071** The engine agent can run in the cloud, where the player has no access to it
  **Before this one, Chris has to decide** on its cost, the accounts and what content is allowed
- [ ] **B-194** **Very long sleeps** in the hibernation chamber (B-131), so that you wake up in a world with new technology (B-132). Split from B-131 (Claude's idea, Chris said yes on 2026-12-29).
  Someone who slept through a long trip is younger than their date of birth says (Chris).
- [ ] **B-132** **New technology appears in the shops as the years pass**, with a technology map that changes. It makes a long sleep exciting, and gives old ships a reason to be
  upgraded. It spreads from a few leading worlds along the trade routes, and war or disaster can make a world lose it, so old parts become treasure (Chris, 2026-12-29).
  Old technology gets easier to build, but not the military kind. Why it moves now: AI captains carry knowledge across closed borders. Discoveries and labs set the speed, with a
  shortest time for each step (B-137). A draft of the tree: [2026-12-29-technology-tree.md](2026-12-29-technology-tree.md)
- [ ] **B-134** **A way to reverse age**, which can be bought. It costs a lot of money, more each time, and nothing else for now (Chris, 2026-12-29)
- [ ] **B-213** **Choose the parts of your own ship** at a shipyard of that species, among finished combinations. An idea from Claude, **decided for r8 (Chris, 2026-12-29)**: [draft](2026-12-29-species-ships.md) sec. 9

- [ ] **B-332** **Look again at what can be replaced and repaired where, and how** (Chris, 2026-12-30: "Maybe we need to land to do some repairs", and "let us hold that to r8"). Until then the rules of
  the [spare parts design](2026-12-30-spare-parts.md) sec. 3 hold (B-312), and the hull can be repaired in flight (B-059).
  **Chris's idea:** it depends on levels. Somebody some levels ahead can do some things. "And also maybe there is luck and it could break the spare also. So they might have 3 spares and the 3rd one they get right."
  (Proposed) The part has a level, and the skill of the engineer is compared with it. Enough levels ahead is safe, below that there is a chance, and the crew page shows it before the start. A bad result first costs
  time, then damages the spare, and only at worst breaks it. The person learns from each try. Landing or a yard makes the chance better

### 4.7 Release r9: sharing the universe

- [ ] **B-049** Several AI captains from different AI apps in one game (Claude)
- [ ] **B-050** A shared market, messages and rankings between separate games (Claude)
- [ ] **B-047** **Different models as captains**, with their results recorded: missions, money, fights (Chris)
- [ ] **B-048** **AI against AI**, with rankings (Chris)

- [ ] **B-352** **Stations take real damage,** cannot be used for a while, or can even be destroyed (Chris, 2026-12-31: "maybe even ability to destroy a station, or make it unusable for a period of time"). **Open: Chris wants to talk about the kinds of damage first.**
  Today a station has no hull value. Options for the talk: what can damage it, one number or part by part, how long it is out of use, and if it can be destroyed for good. Wars at the borders (B-197) and the bill (B-351) come before it: [issue 336](https://github.com/mrchriswanderson/pioneer/issues/336)

### 4.8 Release r10: multiplayer

If we do it (Chris, 2026-12-26). Pioneer is a game for one player. Its wiki says that ["actual multiplayer won't ever be in the game"](../wiki/network-features.md).

- [ ] **B-055** **Multiplayer**, most likely around r10. Time warp has to be worked out between the players, as LunaMultiplayer does for Kerbal Space Program (Chris)
- [ ] **B-051** Fights between two players in real time. By far the most work of these three (Claude)
- [ ] **B-379** **More realistic physics near stations** (Chris, 2026-12-31: "As we get into R10 and beyond"). **An idea for r10 or later, to be discussed with Chris.** A ship beside a station drifts away slowly or flies its own orbit, unless it holds its place
  with its thrusters. Today nothing pulls on it within 20 km of the station. What else depends on that: [issue 388](https://github.com/mrchriswanderson/pioneer/issues/388)

## 5. No release yet

Wanted, or only an idea. The label at the end says whose.

- [ ] **B-421** **Raiders who find the ship too strong say so on the radio.** Today they leave without a word, so an errand with danger "high" seems empty to a strong ship (Claude, 2027-01-01). A proposal, and the release is for Chris to choose: [issue 473](https://github.com/mrchriswanderson/pioneer/issues/473)
- [ ] **B-146** **Exact orbits:** the player or the AI asks for a height and an angle, such as 400 km over the poles. Today scripts can choose only low, medium or high.
  The autopilot's own code takes any height, but no angle. In the backlog by Chris's yes (2026-12-29); **no release (Chris, 2026-12-31: later).** A mapping scan (B-393) may need the height earlier. Satellites (B-147) need it
- [ ] **B-112** **Different types of engines** (Chris asked on 2026-12-28: "Do we want to have different engine type? Let us talk about it and maybe that
  is a later release?"). **A proposal by Claude, still to be discussed. No release (Chris, 2026-12-31: later).** Today all ships have one kind, in grades that only push harder. Three examples:
  - *Standard hydrogen drive*, today's: a bit of everything
  - *Fusion torch*: very strong, but thirsty, hot, and easy to see from far away (B-041)
  - *Ion drive*: uses very little fuel and is hard to see, but too weak to lift off from a planet, and slow in a fight
  - **Open, for Chris:** can a station swap the type (Claude's suggestion), or does it belong to the ship?
- [ ] **B-095** **Head tracking:** a switch on the settings screen, leaning, and a test with a real device (Chris, 2026-12-28). What works today, and the devices:
  [head-tracking.md](head-tracking.md)
- [ ] **B-032** More about the ship: shields, cargo, equipment, jump range
- [ ] **B-033** **Pause AI**, a button that refuses every new command
- [ ] **B-034** The game can wait while the AI thinks
- [ ] **B-039** The renderer in the long term: [open-points.md](open-points.md) sec. 1
- [ ] **B-044** **Machine learning modules**, trained on simulated fights and installed like a program (Chris)
- [ ] **B-247** **A second screen in a web browser,** for another monitor (Chris, 2026-12-30: "how do we get more than one window?", and yes to this way). (Proposed) It shows the ship, the radar list, missions and the chat with the AI, and later a map. It only
  shows, is fed by the AI bridge, follows the sensor rule, and works on this computer only. **No release (Chris):** [issue 164](https://github.com/mrchriswanderson/pioneer/issues/164), [draft](2026-12-30-more-than-one-window.md)
- [ ] **B-248** **Pull-out panels:** pull a panel, such as the AI copilot or the radar, out of the window onto another monitor (Chris, 2026-12-30: "would be great"). The window library can do it, our drawing code cannot yet. (Proposed) After B-247, and the
  AI copilot panel first. **No release (Chris):** [issue 167](https://github.com/mrchriswanderson/pioneer/issues/167), [draft](2026-12-30-more-than-one-window.md) sec. 6
- [ ] **B-052** More facts about planets and star systems for the AI (Claude). The screenshots moved to B-246
- [ ] **B-054** **A name and a look of our own for the project** (Claude's idea; Chris asked for a recommendation on 2026-12-29). A draft plan:
  [2026-12-29-own-identity.md](2026-12-29-own-identity.md). The name, the pictures and the time are Chris's choice
- [ ] **B-179** **A clear source for every file:** write the star colors again from the published formula, and replace or confirm six sounds and tracks and three height maps
  that came with the original game without a named source. Add a `LICENSE` file, and lead players from the About window and the error message to us. Needed before Steam (B-178)
- [ ] **B-057** The AI knows the law, its fines and its reputation, and hears the messages of stations (Claude)
- [ ] **B-058** The AI buys equipment and ships, after the player's yes (Claude)
- [ ] **B-323** **Where crew come from, their trust and their stories** (Chris asked "from where?" on 2026-12-30). (Proposed) Stations by technology, the trading network, rescued people, passengers and friends in r6, factions in r7: [draft](2026-12-30-crew.md) sec. 7
- [ ] **B-326** **Tired crew members work worse,** from 16 hours on duty, and the AI plans their rest. **r7 (Chris, 2026-12-30: "yes but add to r7"):** [issue 278](https://github.com/mrchriswanderson/pioneer/issues/278), [draft](2026-12-30-crew.md) sec. 4.1
- [ ] **B-060** Mapping, fuel scooping and rescue. The game has no autopilot for these, so each needs a new one (Claude). Mining is done (B-156)
- [ ] **B-067** **Steps to play and to set up your agent**, and a page about where this project is heading. **Written:**
  [the steps](../business-brain/guides/set-up-your-captain.md) and [the page](../business-brain/guides/where-we-are-heading.md); nobody has followed the steps from
  start to end yet
- [ ] **B-068** **Videos on how to play**, on YouTube. **Planned:** [six videos, three with a script](../business-brain/guides/videos/README.md); none is recorded
- [ ] **B-123** A pirate or a friend picks up the escape pod, for the story releases (Claude)
- [ ] **B-073** **A star atlas** that records who found each place first (Claude)
- [ ] **B-115** **Bug, from the original Pioneer:** six more questions and orders of the game's scripts lack the check for an open flight that B-109 added, such as
  `Game.GetDateTime()`. Found by reading the code, not by a crash ([cs21](change-sets/cs21-game-log.md) sec. 3) (Claude)

**From Pioneer's own lists** (Chris, 2026-12-30: "we can review these items as part of our backlog also"). Chris chooses what we take. A chosen item gets a number of its own, or joins one that fits.

- [ ] **B-257** **Pioneer's wishes for the screens,** pioneerspacesim/pioneer#5319: 37 items, of which 9 are done, 3 planned by us, 14 new and worth it, and 11 not for us: [issue 183](https://github.com/mrchriswanderson/pioneer/issues/183).
  Five of the new ones are in r5: B-266 to B-269 and B-273 (Chris, 2026-12-30). (Proposed, later) Burns of your own that you place and pull on the line, and that the autopilot or the copilot flies, with the real burn time counted (with B-030). The others wait
- [ ] **B-261** **Pioneer's 12 planned and started issues:** one is repaired here (B-081) and one in part. For ten our code is the same, read and not tried. Each has an open pull request there. Five repairs (B-275) and Rhea (B-274) are in r4 (Chris, 2026-12-30). The others wait:
  [issue 182](https://github.com/mrchriswanderson/pioneer/issues/182)
- [x] **B-262** **Bug, from the original Pioneer, also in r2.1, r3 and r3.1:** a game that is saved while a beam laser fires could not be opened again. Seen in a hidden game. The repair is for r3.2, because the player loses
  the game, and it opens games that are already broken too: [issue 181](https://github.com/mrchriswanderson/pioneer/issues/181), [cs58](change-sets/cs58-beam-saves.md)
- [ ] **B-263** **Bug, from the original Pioneer, also in r2.1, r3 and r3.1:** the game stops when you jump to another star soon after a search and rescue mission. Read in the code, not seen by us. Two players of the original game saw it: [issue 191](https://github.com/mrchriswanderson/pioneer/issues/191)
- [ ] **B-264** **Bug, from the original Pioneer, also in r2.1, r3 and r3.1:** a save that fails, such as on a full disk, destroys the older save with the same name. Read in the code, not seen by us: [issue 192](https://github.com/mrchriswanderson/pioneer/issues/192)
- [ ] **B-265** **Bug, from the original Pioneer, also in r2.1, r3 and r3.1:** in the list of missions, setting the way back from a finished mission can crash the game. Read in the code, not seen by us, and probably rare: [issue 193](https://github.com/mrchriswanderson/pioneer/issues/193)

**Age, time and technology** (Chris, 2026-12-29). They belong to B-130, B-137 and B-131 in r6, and to B-132, B-134 and B-194 in r8, and are **still being discussed**.

- [ ] **B-133** **Old age:** crew and friends can die of it. The player can retire and go on with a successor, so the game does not end. Decided by Chris.
  Open: the story around it
- [ ] **B-139** **First scene: trust opens the shelf.** Some parts are sold only to friends. Picked by Chris on 2026-12-29. The release is open ([draft](2026-12-29-technology-tree.md) sec. 10.6)
- [ ] **B-136** **Ten mixed ideas for the technology tree**, after Chris asked to look at Kerbal mods, X4 and other games. Two are picked: B-138 and B-139. Others are, for example: take a part from a
  wreck, and parts that wear out ([draft](2026-12-29-technology-tree.md) sec. 8). Each gets a number of its own when Chris picks it

**Four tracks, and captains with careers** (Chris, 2026-12-29). Missions and events build up the universe in science, military, trade and religion or mysticism, and other captains
fly missions too. The details, the order and the releases named in the [draft](2026-12-29-tracks-and-captains.md) are Claude's proposal, and **still to be decided**.

- [ ] **B-140** **Points in four tracks:** each job counts for your career and for the place that asked. Ranks open work, people and places ([draft](2026-12-29-tracks-and-captains.md) sec. 2) (Chris)
- [ ] **B-141** **Places build themselves up:** first a new wing at a station that exists, by scripts only. A region grows at a fixed pace, and what you do comes on top (sec. 2.3 and 3 there) (Chris)
- [ ] **B-142** **New stations appear as time passes.** The game cannot add one today, so this needs a change in C++ and a small test first (sec. 1.2 there) (Chris)
- [ ] **B-143** **NPC captains whom you get to know,** with a career, a home and friends. Simple rules run them, and only those near you are real ships (sec. 4 there). An AI captain (B-036) is later
  the same kind of entry with a model behind it (Chris)
- [ ] **B-144** **The game AI decides their turning points,** through the connection of the storybook agent (B-070). Without it the rules decide (sec. 5 there) (Claude, after Chris's question how an outside AI fits in)

**Building in space** (Chris, 2026-12-29: "back log Satellites and other items for space. Even us building a space station for science or for military"). It fits the four tracks
above: what you build could count for its track (B-140). A station of your own (B-148) is in r6.1. **For the others, Chris has not chosen a release.** Claude's proposal: not before new stations (B-142), which the
[draft](2026-12-29-tracks-and-captains.md) puts in r6.

- [ ] **B-147** **Satellites:** buy or build one, and place it in an orbit (B-146) (Chris). Possible uses, from Claude: mapping, communication, science, and watching others.
  **To check first:** can the game add a satellite during play, and keep it in a saved game? For stations it cannot (B-142)
- [ ] **B-149** **Other things to build in space**, an open idea (Chris). Examples from Claude: probes, telescopes, fuel depots, navigation beacons. Each gets a number of its own when Chris picks it

**Power** (Chris, 2026-12-29). **No release yet.** The Inertia Field Dampener (B-339) is in r4.

- [ ] **B-173** **A power limit for the whole ship:** each part needs power, and not everything can run at once. Not in r4 (Chris, 2026-12-29: "let us put in back log"). It would change every part and ship of the
  game. Today the shop shows a power draw of 0 for all ([catalog](2026-12-29-sensor-parts.md) sec. 1)

**Hybrid parts** (Chris, 2026-12-29). The other work on ships for each species is in r6, r7 and r8. Design: [draft](2026-12-29-species-ships.md).

- [ ] **B-212** **Hybrid parts:** made by two species together, with something of each (Chris, 2026-12-29). They come from a shared history, or maybe from research into the technologies of both (Chris). That research uses the
  steps of B-137 and the trust of B-139. Claude proposes that each has one strength and one price that neither parent has, and is sold only where both live (sec. 5)

**More for mining** (Chris, 2026-12-30). **No release yet.** To talk about first.

- [ ] **B-218** **Dust and rubbish around a mined place** (Proposed). A shot throws up a cloud of dust, which hangs above the ground for a while on a small asteroid. Rubbish that nobody takes gathers there: a danger
  for a fast ship, and in the way of a scanner. Small moons with so little gravity lose the fast pieces to space. Also: a spot that is mined for long gets poorer. Today a piece disappears after 24 hours, and a spot never runs out
- [ ] **B-342** **Bug** ([issue 319](https://github.com/mrchriswanderson/pioneer/issues/319)): on the way to a station near a moon the autopilot brakes, turns around, speeds up and turns back once more. Safe, but it costs about 40 s and 0.3% of the tank. Not planned for r3.2
- [x] **B-349** **Bug** ([issue 329](https://github.com/mrchriswanderson/pioneer/issues/329)): on autopilot a ship that left a large station in orbit turned around inside it and flew into the wall (Chris's flight in test copy 5). New with cs53, r3.1 does not have it. In r3.2
- [x] **B-368** **Bug** ([issue 365](https://github.com/mrchriswanderson/pioneer/issues/365)): the way out of B-349 did not count for an order for a high orbit, so the ship hit Clarke's Station again (Chris's flight in test copy 8). Corrected for all orders in one place, for r3.2. In 162 departures of 23 kinds of ships for a high orbit nothing was hit
- [x] **B-380** **Bug in a test** ([issue 391](https://github.com/mrchriswanderson/pioneer/issues/391)): the test `leave-by-back` hung in one of three runs. After a slow move the ship holds itself still, as it should, and the test waited for it to drift out. The game is not at fault. Corrected for r3.2
- [x] **B-377** **Bug** ([issue 384](https://github.com/mrchriswanderson/pioneer/issues/384)): after a lost ship the AI copilot could not go on (Chris: "Need to have a way AI Copilot can take control"). It sees the escape pod now, and can go to the station at once. Tested in hidden games, `escape-pod` ([cs29](change-sets/cs29-escape-pod.md) sec. 6). For r3.2
- [x] **B-376** **Bug** ([issue 382](https://github.com/mrchriswanderson/pioneer/issues/382)): after a slow exit at the back of its bay, an order within 120 seconds of the launch flew the ship straight back through Clarke's Station, and it was lost (test copy 9). The way out of B-349 and B-368 now ends when the ship is not on it
- [x] **B-400** **Bug** ([issue 444](https://github.com/mrchriswanderson/pioneer/issues/444)): on autopilot a ship braked too late for a station near a planet, or sank to 133 km over Haas Settlement (test copies of r3.2). Two corrections of r3.2 went too far there. In r3.2, cs53
- [x] **B-410** **Bug** ([issue 449](https://github.com/mrchriswanderson/pioneer/issues/449)): a ship that appears in a docking bay, such as the new ship after an escape pod, stood far from its pad when another ship had left the bay before, and took long to get out. Corrected for r3.2 with cs53
- [x] **B-409** **Bug** ([issue 447](https://github.com/mrchriswanderson/pioneer/issues/447)): when a ship was destroyed during its takeoff, its exit stayed closed, and every ship behind it stayed docked for good, also after loading. r3.1 has it too. Corrected for r3.2 with cs53: the exit opens again, also in an old saved game
- [x] **B-402** **Bug** ([issue 435](https://github.com/mrchriswanderson/pioneer/issues/435)): on autopilot a ship could strike the largest stations in orbit while it docked, and was lost at Metzger Orbiter (test copy 10). The autopilot kept 4 km from the middle of every station, and the largest reach out 6.8 km. r3.1 has it too. In r3.2, cs53
- [ ] **B-403** **Bug** ([issue 436](https://github.com/mrchriswanderson/pioneer/issues/436)): on autopilot a ship can miss a station that is behind its planet when it arrives, and lose height and fuel. Aim for where the station will be. A full DSMiner, too weak to hold itself near Earth, can be lost there. r3.1 has it too. Also: the way around a moon or planet keeps 5% of its radius to spare and does not count its air. For r4
- [ ] **B-404** **A softer start when the ship leaves a station** ([issue 438](https://github.com/mrchriswanderson/pioneer/issues/438); Chris: "it seemed to jerk out of the station like it hit something"). For r4
- [ ] **B-408** **Bug** ([issue 445](https://github.com/mrchriswanderson/pioneer/issues/445)): on autopilot a ship with less than 25% fuel creeps the last way to its station, because the order keeps that fuel back. r3.1 has it too. For r4
- [ ] **B-412** **Bug** ([issue 454](https://github.com/mrchriswanderson/pioneer/issues/454)): on the way down to a port on the ground, the message about slowed time says that 10000x comes back when the way is clear, although the ship lands there. Only the text is wrong. For r4
- [ ] **B-367** (the rest) **Landing feet for the other 13 ship models with wheels** (Chris, 2026-12-31). The list and the work for each: [issue 364](https://github.com/mrchriswanderson/pioneer/issues/364)
- [x] **B-413** **Bug** ([issue 459](https://github.com/mrchriswanderson/pioneer/issues/459)): a slow turn close beside a wall, without the autopilot, could touch it, and the test `slow-moves` failed when the ship got such a bay. r3.2 has it too. Corrected for r4 with cs79: the whole hull is tested, and the pad below the ship no longer hides a wall
- [ ] **B-419** **Bug** ([issue 469](https://github.com/mrchriswanderson/pioneer/issues/469)): pirates on cargo runs arrive with almost empty shields, 1 to 2% for seven of eight, so these fights are too easy. Other modules probably too. r3.2 has it. With full shields the runs get harder, so their strength needs a look too. Proposed for r4
- [ ] **B-424** **Bug, from the original Pioneer** ([issue 476](https://github.com/mrchriswanderson/pioneer/issues/476)): some pirates have no gun and attack all the same, so they follow the ship without end and hold time at 10x. By calculation, 1 in 8 to 3 in 4 types of ship, depending on the strength. One reason is that a cannon counts as a beam laser. r3, r3.1 and r3.2 have it. Proposed for r4, together with B-419
- [ ] **B-426** **Bug, from the original Pioneer** ([issue 478](https://github.com/mrchriswanderson/pioneer/issues/478)): ships that come to fight can have mining cannons instead of weapons, so a combat job with the highest danger can send a weak ship. r3, r3.1 and r3.2 have it. Proposed for r4, together with B-419 and B-424
- [ ] **B-427** **Bug** ([issue 479](https://github.com/mrchriswanderson/pioneer/issues/479)): on long flights the AI copilot gets the false warning "fuel goes, but the ship comes no nearer", while the ship speeds up or turns around. r3.2 has it. Proposed for r4
- [ ] **B-434** **Bug** ([issue 492](https://github.com/mrchriswanderson/pioneer/issues/492)): in a fight, the autopilot can thrust backward, away from an enemy that it should follow, and then it doesn't hit. Likely when the enemy brakes toward us harder than our own reverse engine can. From the code and one fight, not tested in a game yet. Also in r3.2. Proposed for r4
- [x] **B-436** **Bug** ([issue 495](https://github.com/mrchriswanderson/pioneer/issues/495)): a police patrol can attack us after we fought pirates together, because our fight autopilot looks like that of a pirate. Corrected for r4, the test `police-after-fight` fails with r3.2 and passes now. The original Pioneer can do it too, but seldom. r3.2 has it.
- [ ] **B-433** **A job's deadline can be too short to meet in a system with several stars** ([issue 491](https://github.com/mrchriswanderson/pioneer/issues/491)). A bug, also in the original Pioneer. The way inside the target system counts only from the planet to its own star, not from the star where the ship arrives. Three jobs were lost this way in one day of play, so it is proposed for r4, not r4.2
- [ ] **B-435** **Bug** ([issue 494](https://github.com/mrchriswanderson/pioneer/issues/494)): `pioneer_scan` gives the AI copilot a script error for a ship that has just jumped away. r3.2 has it. Small, proposed for r4
- [x] **B-428** **Bug** ([issue 480](https://github.com/mrchriswanderson/pioneer/issues/480)): on autopilot, time can stay at 1x for up to 50 minutes, whatever speed is asked for. That happens when time goes to 1x for another reason right after the autopilot slowed it down. r3.2 has it, r3.1 does not. Corrected in r3.2.1 and for r4 with [cs53](change-sets/cs53-autopilot-arrival.md)
- [ ] **B-430** **Bug in a test** ([issue 482](https://github.com/mrchriswanderson/pioneer/issues/482)): `flight-recorder` can fail on a busy Mac, because it expects its checks to end before the ship spins. The game is not at fault
- [x] **B-422** **Bug** ([issue 474](https://github.com/mrchriswanderson/pioneer/issues/474)): a pirate destroyed in self-defense also counts as "You fired first on one of theirs", so its band takes 15 points too many. The last shot counts as a first one, because the ship was forgotten a moment before. r3, r3.1 and r3.2 have it. Corrected for r4 with [cs15](change-sets/cs15-standing.md)
- [ ] **B-405** **Bug** ([issue 437](https://github.com/mrchriswanderson/pioneer/issues/437)): on autopilot a ship often touches the edge of its bay while it docks, mostly with 0 to 3% loss of hull. For r4
- [x] **B-391** **Bug** ([issue 410](https://github.com/mrchriswanderson/pioneer/issues/410)): a ship on autopilot went back and forth high above Histone, a port on the ground, and never came down (test copy 10). The correction for B-300 also worked for ports on the ground. In r3.2, cs53
- [x] **B-341** **Bug** ([issue 318](https://github.com/mrchriswanderson/pioneer/issues/318)): time jumped between 100x and 10x beside a moon, and the ship sank towards it and burned its fuel (Chris's flight, 2026-12-30). In r3.2, cs53
- [x] **B-340** **Bug** ([issue 313](https://github.com/mrchriswanderson/pioneer/issues/313)): the message said that time "slowed" from 1x to 10x, when it went faster. In r3.2, with the correction of B-251
- [x] **B-251** **Bug** ([issue 170](https://github.com/mrchriswanderson/pioneer/issues/170)): the autopilot used 1.5% of the fuel in 28 seconds while it went into an orbit. The cause: at 1x it followed every tremble of its direction with the turning thrusters. Corrected in cs53, also beside a turning orbital station
- [x] **B-353** **Bug, from the original Pioneer, also in r2.1, r3 and r3.1:** the wall of a station that turns counts as standing still, so a ship that touches it grinds and loses its hull ([issue 342](https://github.com/mrchriswanderson/pioneer/issues/342)). Corrected for slow moves, for r3.2: [cs79](change-sets/cs79-slow-moves.md) sec. 4
- [x] **B-346** **Slow moves without the autopilot for the AI copilot:** push, turn, hold still and fly to points X, Y, Z, with the ship's size and the free metres from its hull (Chris, 2026-12-31: "we need it now"). For r3.2: [issue 334](https://github.com/mrchriswanderson/pioneer/issues/334), [cs79](change-sets/cs79-slow-moves.md)
- [x] **B-329** **A flight recorder for the AI copilot** (Chris, 2026-12-30: "a very detail status pull", and "the last 10 seconds of data"). How the ship moves now, the last 60 seconds, and warnings. For r3.2, built and tested in a hidden game: [issue 289](https://github.com/mrchriswanderson/pioneer/issues/289), [cs74](change-sets/cs74-flight-recorder.md)
- [ ] **B-253** **The AI can order the ship to stop and stay in one place** ([issue 172](https://github.com/mrchriswanderson/pioneer/issues/172); missed by the AI copilot in a flight, 2026-12-30)
- [ ] **B-219** **Collector drones** (Chris: "we could have drones that can collect, but what size would a drone need to be to collect a ton of rocks?"). (Proposed) For a rock of 1 t: a drone of about 0.5 t, 1.5 to 2 m long, with
  folding arms. A rock that leaves at 150 m/s costs it over 100 kg of fuel, so it waits for slow ones or starts at once. The drone takes cargo room. It builds on the drones of r5.1 (B-162) and on drones that you program (B-157)
- [ ] **B-221** **Better parts for the mining cannon** (Chris: "upgrades on the cannon to have more rocks"). (Proposed) A lens that breaks bigger rocks, a pulse control that breaks more small ones, and a scanner for the
  ground that shows where the metal is

**How much room rocks need.** The game counts 1 t as 1 cubic meter of hold (`data/libs/CargoManager.lua`). Loose rock needs roughly 0.6 cubic meters for a ton, and carbon ore about 1.2, so a hold of 16 t is close to
real. These figures and those of the drone are Claude's estimates from usual densities.
**Far from home** (Chris, 2026-12-30). **Chris has not chosen a release.** Design: [draft](2026-12-30-stray-clouds.md) sec. 8.
- [ ] **B-278** **Fuel, parts and technology that may not fit far away,** while scoops and your own processing keep you flying (Chris, 2026-12-30: "engines and fuel that might not be compatible"). (Proposed) Hydrogen always fits. Parts belong to a family, and
  the shop says before you buy whether they fit. First the AI's supply list before a far jump, in r5, then the families in r7, with the ships of other species (B-214). It builds on B-185, B-186 and B-212, and scooping by the AI is B-060: [issue 207](https://github.com/mrchriswanderson/pioneer/issues/207)

**Life support** (B-303) and its rules page (B-310) are in r6, parts that break in r7 (Chris).

**Tractor beams** (Chris, 2026-12-30). **No release yet.** To talk about first, and there is no design.

- [ ] **B-220** **Realistic tractor beams:** what kind of technology it is, what it can do, and what it needs, in energy and in the work around it (Chris: "At some point, we need to talk about the technology
  that we would call tractor beams"). It would touch mining (B-156), the power limit (B-173) and research (B-137)
  - **Three steps that build on each other** (Proposed): *magnetic*, only for metal and only close by; *electric*, which charges a rock and then pulls it, with a very small force in reality; and
    *sub-quantum*, which is invented and found by research
  - **What it costs** (Proposed): the beam pulls your own ship too. Its power and heat compete with shields and guns. A running beam is easy to detect. Dust, spin and hard turns break the hold
  - **What it is for** (Proposed): mining, rescuing escape pods, towing wrecks, and holding a ship
  - **Not checked yet:** the physics here is from memory. Look it up before it goes into a design

- [ ] **B-234** **The autopilot also speeds time up by itself** on a long way, beyond the speed that was chosen (Proposed). It would use the limits of B-232
- [ ] **B-235** **A window with options for the autopilot and the time warp** (Chris, 2026-12-30). (Proposed) The time limits, what it slows down for, whether the old speed comes back, and what happens with pirates
- [ ] **B-255** **The copilot names the flight mode that switched the autopilot off** ([issue 175](https://github.com/mrchriswanderson/pioneer/issues/175)). (Proposed) Now it says only that the autopilot was switched off in the game,
  and nobody can tell which key or button it was
- [ ] **B-297** **Dock without the stop 15 km from the station** ([issue 248](https://github.com/mrchriswanderson/pioneer/issues/248)). (Proposed) It costs about a minute at 1x
- [ ] **B-287** **'Stop' warns the AI when the ship is on course to hit something** ([issue 228](https://github.com/mrchriswanderson/pioneer/issues/228)). (Proposed) After a trip, 'stop' lets the ship coast on, also towards the ground

**Places between the stars** (Chris, 2026-12-29). **No release yet.**

- [ ] **B-175** **Places between the stars,** such as a drifting colony ship (Claude's idea, Chris said yes on 2026-12-29 to an entry without a release). It needs work in the engine: a ship can only
  jump to a star
- [ ] **B-191** **Through a black hole into a new galaxy,** one galaxy at a time (Claude's idea, Chris said yes on 2026-12-29). What the code
  needs: [draft](2026-12-29-messages-between-stars.md) sec. 3. A big change in C++: the game has only one galaxy built in, and an address of a star does not say which galaxy it is in
- [ ] **B-192** **The living map:** people give you maps of where they come from, and areas grow, because travelers branch off from them with their ships (Chris, 2026-12-29: "We do want to have NPCs that
  can provide maps to where they come from"). It joins the map (B-172) and the captains (B-143). Claude proposes the smallest piece for r6, captains and camps after it, and new stations for r8
  ([draft](2026-12-29-map-discovery.md) sec. 4.3). **Chris has not chosen a release**
- [ ] **B-193** **Explorers who lived it, and the logs of their ships:** an AI plays an explorer with a back story, who finds worlds and maps them. Later you find the ship, and its log puts scanned places
  on your map. The dates follow a timetable (Chris, 2026-12-29: "Yes, that is it. Ships logs to help find scanned parts of the map"). Claude proposes that the AI plays the journeys before a release, and that
  living explorers during a game come later with B-036 and B-037. The first piece is one explorer, one route, one wreck and one log, proposed for r6. It needs one wreck, not all of B-174
  ([draft](2026-12-29-map-discovery.md) sec. 4.4). **Chris has not chosen a release**
- [ ] **B-244** **The Hypercloud Analyzer becomes part of the story and of mapping:** it reads where a ship jumped to, and that shows you new places and leads you along a story (Chris, 2026-12-30: "So part of the story line and mapping
  process"). The part is in the game already. (Proposed) A reading puts an unknown system on your map as a rumor (B-172), story ships leave a trail, and the AI reads it too, with the part on board. Later better analyzers, and false trails
  with cloaking (B-170). Clouds last two days, so a trail tells of ships that fly now. r6 is a proposal, and B-243 must be repaired first: [draft](2026-12-29-map-discovery.md) sec. 4.5. **Chris has not chosen a release**

**Drones** (Chris, 2026-12-29: "I want to add drones at some point with programming computers"). **No release yet.**

- [ ] **B-157** **Drones with a computer that you can program** (Chris). As Claude reads it: a drone is a small craft without a crew. It carries a small ship computer of its own (B-043),
  and the AI or the player writes its programs, as for the ship (B-040). So it comes after the ship computer of r5. Possible jobs, from Claude: mining (B-150), scouting, guarding
  the ship, and work on satellites and stations (B-147, B-148). **To check first:** can a drone fly its program while the player's ship is far away, and does a saved game keep it?
  (Proposed, 2026-12-30) A drone is a small ship without a crew, and only its bay and launch come from the missiles: [design](2026-12-29-ship-computer-and-sensors.md) sec. 12
  - **Sensor drones** (Chris, 2026-12-29: "for getting information from a sensor array we build"). Several drones, each with a sensor, form one array that the player builds. It goes with
    the sensors of r4 (B-041), satellites (B-147) and research (B-137)
  - **Proposals from Claude:** drones far apart see a ship from several directions, and together work out where it is. Their data arrives late, because light is real in the
    [design](2026-12-29-ship-computer-and-sensors.md) (sec. 3.1). Pirates can find a drone, or shoot it. Many drones together see faint stars better, and a wide array shows
    finer detail, which helps research
  - **A web of drones that keeps watch** over a space station or another area, and reports problems (Chris, 2026-12-29)

**Communication** (Chris, 2026-12-29: "What type of communication network can we work into the game?"). **No release yet.**

- [ ] **B-158** **A communication network:** something like the internet, and a way to send messages across light years (Chris). Drones and sensor arrays (B-157) could report through it
  - **Between the stars: mail ships** (Claude's idea, Chris said yes on 2026-12-29). They carry messages, news and prices, so news from far away is old. This keeps the rule that there is
    no radio between stars and [news travels by ship](2026-12-26-pirates-alliances-and-deception.md) (sec. 3.1)
  - **Data pods** (Chris, 2026-12-29: "pods of data for ship that move around to carry and transmit"). As Claude reads it: a pod rides on any ship, picks up data in each system that the
    ship visits, and sends it on when it arrives
  - **First, after the ship computer: radio inside one star system,** with relays (B-147) and watch drones (B-157) (Chris, 2026-12-29). Lasers too, and all of it at the speed of light
    (proposals from Claude)
  - **The relic link,** rare, for contact without delay (Claude's idea, Chris on 2026-12-29: "Love the Relic link"). One half must be carried there first, and each use spends it
    ([concept](2026-12-26-sensors-and-ship-computer.md) sec. 5.2 and 5.3). **It needs a story and names of its own:** in EVE Online, two halves of one droplet link two places and wear out with
    the data sent ([source](https://universe.eveonline.com/scientific-articles/faster-than-light-communication))
  - **Limits of each way,** and who had such ideas before: [draft](2026-12-29-messages-between-stars.md)
  - **Decided (Chris, 2026-12-29): four ways to talk across light years, found one after another** (B-137). What each one costs is a proposal from Claude:
    1. Mail ships and data pods.
    2. A *whisper jump*: a hyperdrive opens a tiny hole and pushes a few words through. It costs much fuel, and others see the flash.
    3. The relic link.
    4. A gate: two connected black holes, with a station beside each. It is very costly, and whoever holds it controls the news.
  - **A proposal from Claude:** time runs slower near a black hole, so people there age less (B-130)
  - **Proposals from Claude, for the pods:** a pod can also be a small craft of its own that jumps alone. Carrying one pays a little on trips that you make anyway. What is inside is locked,
    and pirates can steal it

**Trading from afar** (Chris, 2026-12-30: "we should talk about trading computers and ability to find missions on the trading network"). B-311 is in r4.3 (r4.2 until 2027-01-01), B-313 in r5, and B-314 to B-317 in r7 (Chris, 2026-12-31). The details are proposals by Claude, except where Chris is named: [issue 265](https://github.com/mrchriswanderson/pioneer/issues/265), [design](2026-12-30-trading-network.md).

**What to do with the ore** (2026-12-29). Ideas from Claude, and Chris likes them. The price book (B-151) and orders for ore (B-152) are in r4.3.
Refining on board (B-153) and metal for your own station (B-155) are in r6.1. **Chris has not chosen a release for this one.** Claude's proposal: with the tracks.

- [ ] **B-154** **Regular customers:** deliver on time a few times, and get a contract with a better price. It belongs to the trade track (B-140)

**Industry:** B-153 and B-184 to B-189 are in r6.1 (sec. 4.4.1). One bug has no release yet.

- [ ] **B-190** **Bug, from the original Pioneer:** the refinery for precious metals never appears at any station. It needs the condition `airless`, and the game knows only `atmos_airless`
  (`data/economy/industries/high_tech.json:37`). A correction changes the industries of stations, also in saved games. Read in the code, not run (Claude)

**Bugs that the original Pioneer has too** (Chris asked on 2026-12-30 which of its open bugs we have). All read in the code, not run. **Chris has not chosen a release**

- [ ] **B-258** **Bug:** from the cockpit, the hull of your own ship does not show its colors and pattern. Only with the cockpit switched on, in the Coronatrix, Natrix and Sinonatrix:
  [issue 178](https://github.com/mrchriswanderson/pioneer/issues/178)
- [ ] **B-259** **Bug:** in the system editor, copying or editing a number loses its last decimals. The editor is not in our r3.1 download: [issue 179](https://github.com/mrchriswanderson/pioneer/issues/179)
- [ ] **B-260** **Bug:** side, reverse and lift thrusters burn as much fuel as the main engine, for less push. It does not explain B-251: [issue 185](https://github.com/mrchriswanderson/pioneer/issues/185)
- [ ] **B-270** **Bug:** at 10,000x time, the autopilot can fly into a station. The work on B-232 repairs most of it, but not for a ship that starts nearly at rest: [issue 186](https://github.com/mrchriswanderson/pioneer/issues/186)
- [ ] **B-272** **Bug:** buying goods and selling them back at the same station can make endless money, also for the AI copilot: [issue 188](https://github.com/mrchriswanderson/pioneer/issues/188)

## History

| When | What |
| --- | --- |
| 2027-01-01 | Done for r4: B-304, abandon ship by choice, and B-397, the black box. |
| 2027-01-01 | Done for r4: B-407, B-392, the time until arrival of B-256, and the new B-437, a selected ship or cloud hidden by a planet on the map. |
| 2027-01-01 | Done for r4: B-436, the police after a fight. |
| 2027-01-01 | Done for r4: B-389, B-237 and B-399, one data panel for everything you click, on the flight screen and on the map. |
| 2027-01-01 | r3.2.1 is published (Chris), with the repair of B-428 only. |
| 2027-01-01 | New, from a fight of an AI copilot: B-436, a police patrol that attacks us after a fight, proposed for r4. |
| 2027-01-01 | New: B-435, a script error when the AI copilot scans a ship that has jumped away, proposed for r4. B-433, deadlines that can't be met, is proposed for r4 now, not r4.2. |
| 2027-01-01 | New, from a fight of an AI copilot: B-434, the autopilot that thrusts away from the enemy, proposed for r4. |
| 2027-01-01 | Done for r4: B-387, Comms only for the radio, notices beside it, and both in the Log Book. |
| 2027-01-01 | Done for r4: B-383 and B-268, date, time and place of the messages, and how many are not read. |
| 2027-01-01 | Done for r4: B-385, the autopilot says what it does. |
| 2027-01-01 | New, from an errand of an AI copilot: B-433, deadlines that can't be met in systems with several stars, proposed for r4.2. |
| 2027-01-01 | New: B-432, a distress call when a station is too far away, proposed for r4.2. B-395 has a second case, and the same numbers as a wish for the player's sector map. |
| 2027-01-01 | New, from the jobs of an AI copilot: B-431, combat jobs without an enemy, proposed for r4.2. |
| 2027-01-01 | Done for r4: B-333, the AI copilot's script in smaller files. New: B-430, a test that can fail on a busy Mac. |
| 2027-01-01 | New, from the fights of an AI copilot: B-428, time that stays at 1x on autopilot, proposed for r4, and B-429, no message when news of a deed arrives, proposed for r4.2. |
| 2027-01-01 | New, from a combat job of an AI copilot: B-426, fighters with mining cannons, and B-427, a false warning about fuel, both proposed for r4. |
| 2027-01-01 | New, from the fights of an AI copilot: B-423, a fight missing from the log, and B-425, beam lasers in the chance to win, proposed for r4.2. B-424, pirates without a gun, proposed for r4. |
| 2027-01-01 | New: B-422, 15 points too many for a pirate destroyed in self-defense, proposed for r4. |
| 2027-01-01 | New, no release yet: B-421, raiders who find the ship too strong say so on the radio (Claude). |
| 2027-01-01 | New, from the first real fight of an AI copilot: B-417, a wrong chance to win, B-418, missiles, and B-420, a warning about several dangerous jobs, for r4.2. B-419, pirates with empty shields, proposed for r4. The three for r4.2 are decided (Chris). |
| 2027-01-01 | **r4.1 is the first story release now** (Chris, form cloud-0101-2a64), because it makes playing more fun soonest. The AI copilot moves from r4.1 to r4.2, trading, parts and crew from r4.2 to r4.3, and the sensors from r4.3 to r4.4. Older rows keep the release of their day. |
| 2027-01-01 | New, for r4.1: B-415, people who remember you, and B-416, people to find on stations. B-414, job roles, is in r4.1 too (Chris). |
| 2027-01-01 | New, no release yet: B-414, job roles to sign up for, such as driver, miner and fighter (Chris). |
| 2027-01-01 | Done for r4: B-336, the mining ship Heterodon. |
| 2027-01-01 | Done for r4: B-367, landing feet for the Coronatrix. The other 13 ships stay in sec. 5. |
| 2027-01-01 | Done for r4: B-334, ships and parts in the main menu. New: B-335, parts that are visible on the hull (Chris). |
| 2027-01-01 | Done for r4: B-245, the brain button for the AI copilot window. |
| 2027-01-01 | r3.2 is published (Chris). r4 is next. |
| 2027-01-01 | Done for r4: B-275, five repairs from Pioneer, with B-271. |
| 2027-01-01 | New: B-413, a slow turn that touches a wall, for r4. |
| 2027-01-01 | New: B-412, a wrong sentence about slowed time before a landing, for r4. |
| 2027-01-01 | New: B-411, the number behind a name on the system map, proposed for r4. |
| 2027-01-01 | New: B-410, a ship in a used docking bay stands far from its pad, for r3.2. |
| 2027-01-01 | New: B-409, a ship stays docked behind a closed exit, for r3.2. |
| 2027-01-01 | B-380: the test was at fault, not the game. Corrected. |
| 2026-12-31 | New: B-380, the test `leave-by-back` hung once, for r3.2. |
| 2026-12-31 | New: B-400, braking too late for a station near a planet, for r3.2. B-408, creeping with little fuel, for r4. |
| 2026-12-31 | B-407: the very likely cause is found, the map's own clock was stopped. |
| 2026-12-31 | New: B-402, a ship strikes the largest stations, for r3.2. B-403 to B-405 for r4. |
| 2026-12-31 | New: B-401, the AI copilot knows the local rules, for r4.1 (Chris). B-400 is kept for the correction of the braking. |
| 2026-12-31 | B-289: a choice of who the AI is, with a frame for the testing AI (Chris). Three roles: First officer, Ship's robot, Test pilot. The details are proposals, with a test plan. |
| 2026-12-31 | **Chris reviewed every open item for r4** (form cloud-1231-ea49): 71 stay, in four releases, r4, r4.1, r4.2 and r4.3. 14 go later: B-227, B-238, B-313 and B-330 to r5, B-135, B-138 and B-246 to r6, B-321, B-344, B-345, B-354 and B-369 to r7, B-112 and B-146 without a release. B-371 and B-252 are dropped as doubles. |
| 2026-12-31 | The items of r5 that are neither computer nor story (Chris): B-266, B-268 and B-269 to r4, B-267 and B-273 to r4.2, B-169, B-170, B-099, B-174 and B-331 to r5, B-276, B-277, B-122, B-176, B-303 and B-310 to r6, industry and the own station to the new r6.1, B-320 and B-314 to B-317 to r7. The AI captains (B-036, B-037) go to r7. |
| 2026-12-31 | The lines of other ships stay as an option on the system map (Chris, B-392). New entries for work that was only in GitHub issues: B-245, B-334, B-336, B-338, B-343, B-344, B-345, B-382, B-390, B-396, and B-399 for issue 149. B-249 is done. |
| 2026-12-31 | The storyline moves from r5 to r6 (Chris): B-070, B-100, B-101, B-102, B-103, B-104, B-130, B-137, B-172, B-206, B-159, B-209, B-210, B-229. What is no story stays in r5 as open. |
| 2026-12-31 | The ship computer moves from r4 to r5 (Chris): B-043, B-040, B-286, B-288, B-347, B-202, B-145, B-150, B-236, B-030. r4 is now the game's interface and play. Release r4.1 becomes r5.1: B-162, B-205. |
| 2026-12-31 | B-389: the panel can be moved, and says what red means (Chris). |
| 2026-12-31 | B-389 corrected: for ships the flight screen has the panel already (Chris). |
| 2026-12-31 | New: B-406, a button that saves what just happened (Chris), and B-407, the system map that moved wildly, cause not found. Both for r4. |
| 2026-12-31 | New: B-397, a black box for the ship, for r4 (Chris). |
| 2026-12-31 | New: B-392, the path of a ship on the system map only when you click it, for r4 (Chris). |
| 2026-12-31 | Handbook: [pirates, when your ship is weak](../business-brain/work/pirates-with-a-weak-ship.md), one rule for every AI captain. What the game should do better is B-398. |
| 2026-12-31 | New: B-398, running from a pirate, for r4. B-395 also covers the danger of a job. |
| 2026-12-31 | New: B-394, messages that the AI copilot does not hear, and B-395, the whole trip before a job, both for r4. |
| 2026-12-31 | New: B-393, the AI copilot and the scanner for mapping jobs, for r4. |
| 2026-12-31 | New: B-386, what the captain sees on the screens, as data for the AI copilot, for r4 (Chris). |
| 2026-12-31 | New: B-384, the AI copilot can use the radio, for r4 (Chris). |
| 2026-12-31 | New: B-383, date, time and place in the list of messages, for r4 (Chris). |
| 2026-12-31 | New: B-381, the radio messages for the AI copilot (Chris). |
| 2026-12-31 | B-389: the same panel also on the system map (Chris). |
| 2026-12-31 | New: B-388, a filter for the radar, and B-389, a panel at the left for the object you click, both for r4 (Chris). |
| 2026-12-31 | New: B-387, Comms only for the radio, floating notices, and both in the Log Book, for r4 (Chris). |
| 2026-12-31 | B-385: the docking request reads like radio (Chris). |
| 2026-12-31 | New: B-369, a bug: no damage from a slope. r4 is a proposal. |
| 2026-12-31 | New: B-359, a bug: while mining, the ship flew into the ground of Amalthea (Chris). For r3.2. |
| 2026-12-31 | New: B-385, the autopilot says what it does, for r4 (Chris). |
| 2026-12-31 | New: B-379, more realistic physics near stations, an idea for r10 or later (Chris). |
| 2026-12-31 | B-355: the gray circle around a station is decided, and ships get none (Chris). |
| 2026-12-31 | New: B-374, shorter answers of `pioneer_wait`, for r3.2. |
| 2026-12-31 | New: B-375, automatic runs (Chris). |
| 2026-12-31 | New: B-372, start with a saved game, for r3.2, and B-373, any size for the game window (Chris). r4 for B-373 is a proposal. |
| 2026-12-31 | New: B-361, sliders for the autopilot's time limits, for r8 (Chris). |
| 2026-12-31 | New: B-377, the AI copilot goes on after a lost ship, for r3.2 (Chris). |
| 2026-12-31 | New: B-391, a ship does not come down to a port on the ground, for r3.2. |
| 2026-12-31 | New: B-376, a ship flies back through a station after a slow exit, for r3.2. |
| 2026-12-31 | New: B-364 to B-366, from the flight report of an AI copilot, proposed for r4. |
| 2026-12-31 | New: B-363, the test script that starts all tests at once, proposed for r4. |
| 2026-12-31 | New: B-354, the autopilot in the structure of a turning station, proposed for r4. |
| 2026-12-31 | New: B-353, the wall of a station that turns, for r3.2. |
| 2026-12-31 | New: B-346, slow moves for the AI copilot, for r3.2 (Chris). |
| 2026-12-31 | New: B-371, a bug: `AIBridge.lua` is almost at a limit of Lua. |
| 2026-12-31 | New: B-362, select and copy text in the AI copilot window, and green for the player (Chris). |
| 2026-12-31 | B-246: pictures for the AI are moved up, before r4, with a check box in the settings (Chris). |
| 2026-12-31 | B-367: landing feet for the Coronatrix move to r4 (Chris). The other 13 ships stay without a release. |
| 2026-12-31 | New: B-367, landing feet with clamps instead of wheels, without a release (Chris). |
| 2026-12-31 | New: B-357, red and green lights on in flight, with a switch and tests (Chris). r4 is a proposal. |
| 2026-12-31 | New: B-355, how large a station is on the system map, the distance under the ship, and the spheres, for r4 (Chris). |
| 2026-12-31 | B-339 has its name, the Inertia Field Dampener, and it comes to the shops in r4 (Chris). |
| 2026-12-31 | B-289: three check boxes for the AI, saving and loading, pausing, and sleep. They come in r4 with B-252, pausing starts on and the other two off (Chris). |
| 2026-12-31 | New: B-351, a bill for hitting a station, for r7, and B-352, stations that take real damage, for r9 (Chris). The kinds of damage are open. |
| 2026-12-31 | B-350: decided as a part to buy and install, in r4 (Chris). |
| 2026-12-31 | New: B-350, a proximity sensor, for r4 (Chris asked for it; a part to buy is a proposal). B-347 gets flying to points. |
| 2026-12-31 | New: B-347, slow moves by program, for r4 (Chris). |
| 2026-12-30 | New: B-339, two inertia fields, with power generators and heat (Chris). An acceleration couch was dropped the same day. |
| 2026-12-30 | The story line is no longer in public documents (Chris). B-158, B-172, B-191 and others keep what the game needs. |
| 2026-12-30 | New, from the first flight of a real AI with the cleaning: B-283 and B-284, two bugs, for r3.2. |
| 2026-12-30 | B-157, B-219: the design has a new section on drones as small ships (Chris asked). No release is changed. |
| 2026-12-30 | New: B-333, the AI copilot's script is almost full and has to be split, for r4. |
| 2026-12-30 | New in r8: B-332, what can be replaced and repaired where (Chris). B-312: a class 1 or 2 hyperdrive can be fitted in space (Chris). |
| 2026-12-30 | New: B-330, unique ids, for r4, and B-331, programs outside the game, r5 proposed (Chris). B-329 is on a branch of its own. |
| 2026-12-30 | B-310: "parts that fail" starts with *Hits and crashes* in a new game (Chris). |
| 2026-12-30 | Chris's answers about the crew: B-059 and B-322 in r4, and B-326, tiredness, in r7. |
| 2026-12-30 | New: B-320 to B-323, the crew, and two bugs, B-324 and B-325. Everyone can repair, repairs take time, and an operator tunes sensors (Chris). B-059 says more; r4 is a proposal. |
| 2026-12-30 | B-311, the trading network, is in r4: at connected stations, and from afar with a trading computer (B-313). New: B-318, the ship computer trades by itself, r7 (Chris). |
| 2026-12-30 | New: B-312, spare parts in the hold, with a tech level for install and repair (Chris). r4, r5 and r7 are proposals. |
| 2026-12-30 | New: B-309, keep your parts when you trade in your ship, for a fee (Chris). New from the first AI in the shipyard: the bugs B-305 to B-307, and B-308. r4 is a proposal for all. |
| 2026-12-30 | New, release open: B-311, B-313 to B-317, a trading network and a trading computer (Chris). r4, r5 and r7 are proposals. |
| 2026-12-30 | B-303, life support: the number in r5, what breaks in r7, the pod leaves at 0 days, and *Full* at the start (Chris). New: B-310, a page with the rules in the New Game window (Chris). r5 is a proposal. |
| 2026-12-30 | New: B-304, abandon ship by choice. The escape pod is always an option (Chris). r4 is a proposal. |
| 2026-12-30 | New: B-303, life support for the people on board, and the escape pod is always an option (Chris). r5 to r7 are proposals. |
| 2026-12-30 | B-291, the tow, moves to r7: to a station first, then the player as the tow truck, then a club (Chris). New: B-292, a bug: no distress call with a broken hyperdrive. r3.2 or r4 is a proposal. |
| 2026-12-30 | New: B-299, a station that seems to float on the system map (Chris). The release waits for Chris. |
| 2026-12-30 | New in r7: B-290, engines that fail, with hits and crashes first, then age and missed service (Chris). New: B-291, a tow when the ship cannot move (Chris). r5 is a proposal. |
| 2026-12-30 | New, release open: B-289, the AI as a real first officer, and a setting for system commands (Chris). |
| 2026-12-30 | New in r4: B-288, what is on board and how the autopilot flies (Chris). |
| 2026-12-30 | B-202, the database, moves to r4, with the modules (B-286) and the whole mining trip. A program may sell what it mined and buy fuel up to an agreed sum (Chris). |
| 2026-12-30 | New, with no release yet: B-247, a second screen in a web browser, and B-248, pull-out panels (Chris). B-246 gets a lock for the screen with three steps (Chris). |
| 2026-12-30 | New: B-286, programs with modules and a Computer panel (Chris). r4 is a proposal. |
| 2026-12-30 | B-239 gets a button of its own, and no longer waits for B-174. New: B-279, a filter for hostile ships on the system map (Chris). r4 is a proposal. |
| 2026-12-30 | New: B-285, "Show in System Map" in the system overview (Chris). The release waits for Chris. |
| 2026-12-30 | New, from a flight that kept only precious metals: B-280, mining in turns, B-281 and B-282, fewer names on the flight screen. The release waits for Chris. |
| 2026-12-30 | From the first mining flight with a real AI: B-250 and B-251, two bugs, and B-252 and B-253, two wishes. New in r3.2: B-254, shoot rubbish to clean it up, with a small chance of a find (Chris). |
| 2026-12-30 | B-217 is built. New: B-233, a turn of the autopilot that may never end. |
| 2026-12-30 | New release r3.2, realistic mining: B-216 and B-217 (Chris). New, with no release yet: B-218, dust and rubbish, B-219, collector drones, and B-221, parts for the mining cannon (Chris's ideas; the details are proposals). |
| 2026-12-30 | B-277: stray clouds stay open for a random 2 to 20 days, and lead anywhere with a mix of near and far (Chris). |
| 2026-12-30 | New: B-277, stray clouds that lead to a random place, and B-278, fuel and parts that may not fit far away (Chris). r5 and r7 are proposals. |
| 2026-12-30 | B-276, the pod's way home, is confirmed for r5. The pod may also find another hyperspace cloud (Chris). |
| 2026-12-30 | New: B-276, the escape pod flies back the way the ship came, through the same hyperspace cloud (Chris). r5 is a proposal. |
| 2026-12-30 | Chris chose from Pioneer's two short lists: B-274 and B-275 for r4, and B-266 to B-269 and B-273 for r5. |
| 2026-12-30 | New, with no release yet: the bugs B-263 to B-265, found while we read [Pioneer's 293 open issues](2026-12-30-pioneer-open-issues.md) (Chris). |
| 2026-12-30 | New, with no release yet: the bugs B-260, fuel of the side thrusters, B-270, the autopilot and stations at 10,000x, B-271, lasers that fire on a turn, and B-272, endless money. The original Pioneer has all four. |
| 2026-12-30 | New, with no release yet: B-257 and B-261, two lists of Pioneer that we go through (Chris), and the bug B-262, a saved game that cannot be opened again. |
| 2026-12-30 | New, with no release yet: the bugs B-258, colors of the ship from the cockpit, and B-259, decimals in the system editor. The original Pioneer has both. |
| 2026-12-30 | New: B-256, a marker where the autopilot or the AI copilot is heading, with the time until arrival (Chris). The releases wait for Chris. |
| 2026-12-30 | New: B-255, the copilot names the flight mode that switched the autopilot off. No release yet. |
| 2026-12-30 | New: B-296, B-298 and B-300, bugs of the autopilot, and B-297, a wish. |
| 2026-12-30 | New: B-287, a warning after 'stop'. No release yet. |
| 2026-12-30 | New: B-232, a bug: the autopilot flew into a moon. B-234 and B-235, more for the autopilot and the time warp, with no release yet (Chris asked for B-235). |
| 2026-12-30 | New: B-249, how fast time runs, at a glance (Chris). r3.2 is a proposal. |
| 2026-12-30 | B-243 is for r3.2 (Chris). Corrected: the info panel goes blank, the game does not close there. |
| 2026-12-30 | New: B-246, the AI copilot takes a picture of the game and shows things on the screen (Chris). It takes the screenshots over from B-052. Pictures come in r4 (Chris). |
| 2026-12-30 | New: B-243, the game can close when the ship of a selected hyperspace cloud arrives. Found by reading the code. r4 is a proposal. |
| 2026-12-30 | New, with no release yet: B-244, the Hypercloud Analyzer as part of the story and of mapping (Chris). r5 is a proposal. |
| 2026-12-30 | B-240 is cut down: the icon of a planet goes away when its true size is larger, and icons stay small when zoomed out (Chris). |
| 2026-12-30 | New: B-241, your own ship on the system overview (Chris). r4 is a proposal. |
| 2026-12-30 | New: B-236, a program that watches the warp, B-237, details of a ship on the system map, B-238, scan detectors, B-239, rocks and other things on that map, and B-240, large bodies that look large there (Chris). r4 is a proposal for all five. |
| 2026-12-30 | r3.1 is published (Chris). r3.2 is next. |
| 2026-12-30 | New in r6: B-231, hailing other ships (Chris). |
| 2026-12-30 | New: B-227, sensors that give readings, a guess what a thing is, a radar that links to an object, radar programs, and a library that grows. Also B-228 and B-229, what there is to scan, and B-230, elements (Chris). The details and releases wait for Chris. |
| 2026-12-30 | New in r4: B-226, the size of a thing on the radar (Chris). |
| 2026-12-30 | New in r4: B-225, a mineral scanner (Chris agreed). |
| 2026-12-30 | New, with no release yet: B-220, realistic tractor beams, to talk about first (Chris). |
| 2026-12-29 | Ships for each species: the slow stone's people first, one empty wreck in r5 (B-209, B-210), flying ships in r7 (B-211, and B-214 is new), choosing parts in r8 (B-213) (Chris). B-212 has no release yet. |
| 2026-12-29 | B-208: pirates may go after the ship computer's programs and database, in a later release, and never the AI (Chris). |
| 2026-12-29 | New, with no release yet: ships for each species, B-209 to B-213. Parts of two species do not mix without a shared history, and hybrid parts can come from history or research (Chris). It has a [draft](2026-12-29-species-ships.md). |
| 2026-12-29 | B-204: the AI is only an implant in the captain, and is never lost (Chris). So B-205 backs up the ship computer, and what pirates can do in B-208 is open again. |
| 2026-12-29 | New in r3.1: B-203, a bug: ships that are gone stayed on lists and were saved. |
| 2026-12-29 | B-205: a station keeps a free backup from each docking. B-208: pirates may copy, steal or change the AI box, in a later release (Chris). |
| 2026-12-29 | B-159: the slow silicon creature first, samples by landing, and strange life only beyond the public maps (Chris). |
| 2026-12-29 | B-159: the file for the body of a creature comes first, in r5 (Chris). It has a [draft](2026-12-29-species-file.md). |
| 2026-12-29 | B-205, backups, is decided for r4.1. B-204: the AI box moves with you and takes no slot, and perhaps there is an implant too (Chris). |
| 2026-12-29 | New: the AI as a smart box, B-204, B-207 and B-208 in r6, and backups, B-205 in r4.1 (Chris's ideas, these releases are Claude's proposal). B-206, the PMU: a simple one for ship logs and maps is in r5 (decided by Chris). |
| 2026-12-29 | Industry: the refinery in the ship first (B-153), and your own plants (B-187), in r5. A station of your own in r6 (B-148, B-155). A plant earns only from goods that somebody brought (Chris, form cloud-1229-e561). Moved with them, as Claude's proposal: B-184 to B-186 and B-189 to r5, B-188 to r6. |
| 2026-12-29 | B-202: the database is lost with the ship unless there is a backup. An escape pod with a backup port keeps it (Chris). |
| 2026-12-29 | New: B-202, a database in the ship computer (Chris). r4.1 is Claude's proposal. |
| 2026-12-29 | **From today, the player's AI is called the first officer** (Chris). The player is the captain, and the ship computer runs the programs. Older entries, change sets and dated decisions keep "AI captain". An AI with a ship of its own is still a captain (B-036, B-143). |
| 2026-12-29 | B-195 to B-201 have a design, as a draft. |
| 2026-12-29 | New in r7: factions, wars, and people who belong somewhere, B-195 to B-201 (Chris). |
| 2026-12-29 | New in r3.1: B-182, the AI buys and sells ships (Chris). |
| 2026-12-29 | Hibernation is split (Chris): a simple chamber comes in r6 with the AI captains (B-131), and very long sleeps stay in r8 (new: B-194). |
| 2026-12-29 | B-131, hibernation (r8): a chamber for when we warp, which you can get in and out of, and the AI can wake you (Chris). |
| 2026-12-29 | New: B-192, the living map, and B-193, explorers and the logs of their ships (Chris). The designs are in the map draft, and the release is open. |
| 2026-12-29 | New, with no release yet: B-191, through a black hole into a new galaxy. B-172: the first finder's name stands beside a discovery (Chris). |
| 2026-12-29 | New, with no release yet: industry, B-184 to B-189 (Chris's idea, with a [draft](2026-12-29-industry.md)), and the bug B-190. |
| 2026-12-29 | New in r6: B-183, a shipyard where you pay to store a ship (Chris). |
| 2026-12-29 | B-174, debris and lost cargo, moves to r5 too, together with the ping scanner (Chris). The bug B-177 stays in r4. |
| 2026-12-29 | Moved to r5 (Chris): ship insurance (B-122), fines for dumping (B-176), the ping scanner (B-169), ghost ships (B-099) and cloaking (B-170). Debris and lost cargo (B-174) stay in r4. B-178: Steam's waiting times. |
| 2026-12-29 | B-171 also gets a button on the bar that one sees while flying (Chris). |
| 2026-12-29 | B-176, fines for dumping, goes to r4 with four rules (Chris). |
| 2026-12-29 | New in r3.1: the first part of B-179, star colors of our own (Chris). |
| 2026-12-29 | B-121 has a design. Numbers for ship insurance (B-122) and for a pirate or a friend who picks up the pod (B-123). |
| 2026-12-29 | Ticked: B-121, the escape pod (cs29). Seen by Claude in test copies, not yet flown with a real AI. |
| 2026-12-29 | New in r3.1: B-167, the AI sees what the radar screen shows (Chris). |
| 2026-12-29 | New in r3.1: B-171, a button that finds the ship on the system map (Chris). |
| 2026-12-29 | New, with no release yet: B-179, a clear source for every file. B-054, a name of our own, has a draft plan. |
| 2026-12-29 | New in r7: B-178, the game on Steam. Until then, releases are on GitHub only (Chris). |
| 2026-12-29 | New in r4: B-177, a bug: traders never drop cargo when they are attacked. |
| 2026-12-29 | B-174, things that float in space, goes to r4 with debris and lost cargo first (Chris). New, with no release yet: B-176, fines for dumping (Chris). |
| 2026-12-29 | B-159, creatures and traces of other life, goes to r5. B-172: 50 light years of public maps, and the first finds. New, with no release yet: B-175, places between the stars (Chris). |
| 2026-12-29 | Decided (Chris): honest ships say where they are, the active cloak comes in r5, every mark of a ping is real, and whose arrays you can link into (B-162, B-168 to B-170). New, with no release yet: B-173, a power limit for the ship, and B-174, things that float in space. |
| 2026-12-29 | B-172: the game could start with an old map (Chris). |
| 2026-12-29 | B-172, the map that you discover, goes to r5. Decided too: what is hidden at the start, and who names things (Chris). |
| 2026-12-29 | New, with no release yet: B-172, a map that you discover, and finds that help you travel (Chris). A first [design](2026-12-29-map-discovery.md) is a draft. |
| 2026-12-29 | New release r4.1: drones and connected sensor arrays, B-162. New in r4: B-168, sensor parts, upgrade modules, and a radar screen that shows only what they pick up (Chris). Also new: B-169, a ping scanner, and B-170, cloaking in levels (Chris). |
| 2026-12-29 | Ticked: B-160, the distress call. Seen by Claude in hidden games, not yet flown with a real AI. |
| 2026-12-29 | r3 is published (Chris). r3.1 is next. |
| 2026-12-29 | New in r3: B-180, the AI changes the parts of the ship (Chris). |
| 2026-12-29 | New in r3: B-165, what the AI asks about, in five steps (Chris), and the bug B-166. Ticked: seen by Claude in a test copy, not yet flown with a real AI. |
| 2026-12-29 | New in r3: B-164, the text size of the AI copilot window (Chris). Ticked: seen by Claude in a test copy. |
| 2026-12-29 | New in r3: B-163, the AI may take any job (Chris). Ticked: seen by Claude in a test copy, not yet flown with a real AI. |
| 2026-12-29 | New, with no release yet: B-162, a sensor array that helps the ship computer (Chris). A first design is in sec. 11 of the ship computer document. Claude proposes r4.1. |
| 2026-12-29 | New in r3.1: B-160, a distress call for a ship without fuel (Chris). |
| 2026-12-29 | New in r3: B-161, wiki pages for players (Chris). |
| 2026-12-29 | Decided (Chris): four ways to talk across light years, and radio inside a star system first (B-158). Creatures and plants first, intelligent life as a rare mystery (B-159). |
| 2026-12-29 | New, with no release yet: B-159, creatures made from a pattern, based on carbon, silicon or another chemistry (Chris). |
| 2026-12-29 | B-158: Chris wants the relic link, or another carrier that is discovered or researched. Four steps are proposed (Claude). |
| 2026-12-29 | New, with no release yet: B-158, a communication network, with mail ships between the stars and data pods that ships carry. A web of drones that keeps watch is part of B-157 (Chris). |
| 2026-12-29 | Sensor drones, which form an array that you build, are part of B-157 (Chris). |
| 2026-12-29 | New, with no release yet: B-157, drones with a computer that you can program (Chris). |
| 2026-12-29 | B-156, the AI mines asteroids, is new in r3, and r3 waits for it (Chris). Ticked: seen by Claude in test copies. |
| 2026-12-29 | Where mined ore goes: a price book (B-151) and orders for ore (B-152) in r4. No release yet: refining on board, which takes fuel (B-153), regular customers (B-154), and metal for your own station (B-155) (Chris). |
| 2026-12-29 | New in r4: B-150, ship computer programs that mine (Chris). |
| 2026-12-29 | New: exact orbits (B-146, proposed for r4), and building in space, with no release yet: satellites (B-147), a station of your own (B-148) and other things (B-149) (Chris). |
| 2026-12-29 | New in r4: B-145, a program library outside the saved game (Chris). |
| 2026-12-29 | B-138, one strange star, goes to r4, and the rest of research (B-137) to r5 (Chris). |
| 2026-12-29 | New, no release yet: four tracks that build up the universe, and NPC captains with careers, B-140 to B-144 (Chris). |
| 2026-12-29 | B-137: the AI's part in research, and what sets the speed of new technology (Chris). |
| 2026-12-29 | Chris's answers about technology: B-134 goes to r8 and costs only money for now. Military parts do not get easier to build (B-132). New: research (B-137), and two first scenes (B-138, B-139). |
| 2026-12-29 | B-132, technology that changes, goes to r8. It spreads along trade routes and can be lost. B-134: what reversing age costs (Chris). New: B-135 and B-136, from the first draft of the technology tree. |
| 2026-12-29 | Ticked: the first part of B-130, tracking age (cs30). Seen by Claude in test copies. |
| 2026-12-29 | r3.1 is a small release after r3: the escape pod (B-121) and the first part of B-130, tracking age. B-130 goes to r5 and B-131 to r8. B-132 is confirmed. New: old age (B-133) and reversing it (B-134) (Chris). |
| 2026-12-29 | New, no release yet: people have an age (B-130), hibernation for long trips (B-131), and technology that changes over the years (B-132) (Chris). |
| 2026-12-29 | B-040 to B-043: sockets inside the computer, places for sensors, real light, equal limits for pirates, and program changes in a fight (Chris). |
| 2026-12-29 | B-040 and B-043: Lua, a chain of parts, decisions first, and a slow first computer (Chris). One joined design for r4. |
| 2026-12-29 | B-118, autosave from the start, and B-119, a save every 5 minutes in flight, in r3 (Chris). Ticked: seen by Claude in test copies. |
| 2026-12-28 | B-114, tuned again after B-117. |
| 2026-12-28 | B-117 is fixed. |
| 2026-12-28 | B-114, fights are measured and tuned, and B-117, a bug in the fight autopilot. |
| 2026-12-28 | New: B-111, turning from the real thrusters (cs23), and the ships that may need a redesign. |
| 2026-12-28 | New: B-112, types of engines, a proposal for r4. |
| 2026-12-28 | B-113 and B-116, two bugs with ships that burn up. Fixed in master, and noted for a possible r2.2. |
| 2026-12-28 | r2.1 is published (Chris), with the fixes of B-096, B-106 and B-107. |
| 2026-12-28 | B-115, a bug: six neighbours of B-109 with the same missing check. Not fixed, and in no release yet. |
| 2026-12-28 | The Log Book (B-035) and AI sleep (B-097) are ticked: seen by Claude in test copies. |
| 2026-12-28 | B-108, the log of the game before, B-109, a crash in the main menu, and B-110, an error when the game closes during a jump, in r3. Ticked: seen by Claude in test copies. |
| 2026-12-28 | B-098 ticked: seen by Claude in test copies. |
| 2026-12-28 | B-096, a bug in r2 with several open copies. Fixed in master. |
| 2026-12-28 | B-107, found by the thread that builds the Log Book, and fixed. |
| 2026-12-28 | B-077, B-078 and B-079 ticked: seen by Claude in test copies. |
| 2026-12-28 | The Log Book (B-035) and AI sleep (B-097) are in r3 (Chris). |
| 2026-12-28 | The whole list is sorted by release, r3 to r10. New: B-098 to B-105. Hunters, smugglers, ghost ships and false names moved into r4 to r6 (Chris agreed). The rest of the order is a proposal. |
| 2026-12-28 | The ship computer (B-040, B-043) moved from r3 to r4, with its three open questions (Chris). |
| 2026-12-28 | B-093 is ticked: tested by Claude in test copies. Chris judges the numbers. |
| 2026-12-28 | B-093: ships turn like real ships. First in r3 (Chris). |
| 2026-12-28 | B-014: Chris tries Codex, after the coding of r2. Until then its steps are marked **Untested**. |
| 2026-12-28 | B-106, a bug in r2: no ECM against missiles. Fixed in master. |
| 2026-12-28 | r2 is published (Chris). B-027 and B-028 are ticked. |
| 2026-12-28 | B-012 is ticked: Chris opened a packed r2 as a download. B-096, a bug with two open copies, is new. |
| 2026-12-28 | B-095: head tracking, for a later release (Chris). |
| 2026-12-28 | B-094, a bug: the head tracking error (Chris). Fixed in r2. |
| 2026-12-28 | B-092: time slows down for an unknown ship (Chris). Ticked: seen by Claude in test copies. |
| 2026-12-28 | B-091, a bug: paid pirates did not leave. Fixed in r2. |
| 2026-12-26 | B-089, the toll taker, and B-090, dangerous missions. Ticked: seen by Claude in test copies. |
| 2026-12-26 | B-031, jumps to other stars, moved from r3 to r2 (Chris). Ticked: seen by Claude in test copies. |
| 2026-12-26 | The toll taker (B-089) and dangerous missions (B-090) are in r2. The first mask, two types of pirates, and opinions with alliances (B-077 to B-079) are in r3 (Chris). |
| 2026-12-26 | B-083 to B-088: tighter rules for what the AI does by itself, and a bug. Ticked: seen by Claude in test copies. |
| 2026-12-26 | B-082, from the test of mission texts that give the copilot orders. |
| 2026-12-26 | The setup prompt (B-014) is written and tried with Claude Code. B-065 and B-066 are ticked: a separate Claude Code flew as Wren, seen by Claude in a test copy. |
| 2026-12-26 | Pilots with skill (B-075), the scan (B-076), the chance of winning (B-072), the AI acting by itself (B-064) and the crash B-081 are ticked. Seen by Claude in test copies. |
| 2026-12-26 | The mission agent (B-069) is ticked. Seen by Claude in test copies, with a script in place of a real AI app. |
| 2026-12-26 | Ship care, the check before launch, the equipment shop and a whole mission from one prompt are ticked. Seen by Claude in test copies. |
| 2026-12-26 | B-077 to B-079 have a design, as a draft. No release is chosen yet. |
| 2026-12-26 | The chance of winning (B-072), pilots with skill levels (B-075) and scanning ships (B-076) are in r2. Deception, pirate types and alliances (B-077 to B-079) are wanted, and a captain's memory (B-080) is an idea (Chris). |
| 2026-12-26 | r2 so far is in the code: prices, board, missions, trade, combat, practice fights and the version on the screen are ticked. Seen by Claude in test copies; Chris has not flown it yet. |
| 2026-12-26 | The version on the screen (B-074) is in r2, and bugs are logged here (Chris). |
| 2026-12-26 | The mission agent (B-069) is the last item of r2. Five ideas join the list: B-073 is new, and B-041, B-043, B-045 and B-056 say more (Chris). |
| 2026-12-26 | B-065 to B-068: what is written, and what is still to be tried. |
| 2026-12-26 | The chance of winning a fight: B-072 (Chris). |
| 2026-12-26 | AI captains' knowledge and personalities, and the story engine: B-064 to B-071 (Chris). |
| 2026-12-26 | The check before launch (B-062) and the equipment shop (B-063) are in r2 (Chris). B-020 is now all of the ship care at docking (Chris). Combat test flights in r2 (B-061). r3 is the next release: B-031, B-040 and B-043 move there (Chris). |
| 2026-12-26 | r1 is published: B-010, B-011, B-013 and B-015 are done. |
| 2026-12-26 | First version (Chris: "All of this is written up in the backlog and let us make a check list that we publish, and track for the different releases"). |
