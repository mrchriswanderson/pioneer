---
name: changelog
description: What we changed in this fork, and every upstream merge, newest first.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-25
---

# Change log of our fork

**What this is.** Our changes and our upstream merges, newest first. Upstream's own log is
[Changelog.txt](../Changelog.txt). An entry starts with the work and is updated as it moves.

| Status | Means |
| --- | --- |
| `IN PROGRESS` | Being worked on now |
| `AWAITING REVIEW` | Done and checked, not committed |
| `COMMITTED` | On the branch |
| `LIVE-VERIFIED` | Seen to work on a running instance. A green test suite does not earn this |
| `RETIRED` | Removed on purpose |

## 2027-01-01 -- Abandon ship, and a black box, for r4

**Work item:** B-304, [issue 254](https://github.com/mrchriswanderson/pioneer/issues/254). B-397, [issue 422](https://github.com/mrchriswanderson/pioneer/issues/422)
**Status:** `LIVE-VERIFIED` in hidden games

- [cs98](change-sets/cs98-abandon-and-black-box.md): the player can leave the ship in the escape pod at any time in flight or on the ground. The game asks first and saves itself, and the empty ship stays behind. The AI copilot can only suggest it.
- A black box records every contact and every hit: speed, side, damage and who was flying. It is in the Log Book and in the saved game, the AI can read it, and it survives the loss of the ship.

## 2027-01-01 -- In a fight, the autopilot no longer thrusts away from the enemy, for r4

**Work item:** B-434, [issue 492](https://github.com/mrchriswanderson/pioneer/issues/492)
**Status:** `LIVE-VERIFIED` in hidden games

- [cs25](change-sets/cs25-fight-dodging.md): when an enemy flew past and braked harder than our ship can, our ship thrust backward, stayed kilometers away and didn't hit. Now it follows. It applies to every pilot with the fight autopilot, also pirates. From the original Pioneer, and in r3.2 too.

## 2027-01-01 -- A calm system map, and the time until arrival, for r4

**Work item:** B-407, [issue 439](https://github.com/mrchriswanderson/pioneer/issues/439). B-392, [issue 411](https://github.com/mrchriswanderson/pioneer/issues/411). B-256, [issue 176](https://github.com/mrchriswanderson/pioneer/issues/176). B-437, [issue 496](https://github.com/mrchriswanderson/pioneer/issues/496)
**Status:** `LIVE-VERIFIED` in hidden games

- [cs97](change-sets/cs97-calm-map.md): the system map says when its clock is not on "now", with a button back to it, and no longer jumps while the engines run.
- Only the ship that is clicked has its path. The lines of all ships stay as a choice.
- The line at the destination says in how much time the ship is there. The AI copilot reads the same number.
- A selected ship or cloud in front of a planet keeps its icon, its name and its menu.

## 2027-01-01 -- A police patrol leaves us alone after a fight, for r4

**Work item:** B-436, [issue 495](https://github.com/mrchriswanderson/pioneer/issues/495)
**Status:** `LIVE-VERIFIED` in hidden games

- [cs18](change-sets/cs18-alliances.md) sec. 7.1: a patrol attacked any ship whose autopilot had the order to attack, also the player after a fight that both had won. Now it leaves out the player and the ships that help the player.

## 2027-01-01 -- One data panel for everything you click, for r4

**Work item:** B-389, [issue 405](https://github.com/mrchriswanderson/pioneer/issues/405). B-237. B-399, [issue 149](https://github.com/mrchriswanderson/pioneer/issues/149)
**Status:** `COMMITTED`

- [cs96](change-sets/cs96-data-panel.md): a click on any object shows its panel, on the flight screen and on the system map, with the same lines. It can be moved, and it says what a better scanner would show.
- The advanced target scanner shows guns, shield generators and missiles on the screen.
- A missile that is clicked on the radar is the combat target now, and a dot is easier to hit.

## 2027-01-01 -- r3.2.1 is published

**Work item:** B-428, [issue 480](https://github.com/mrchriswanderson/pioneer/issues/480)
**Status:** `LIVE-VERIFIED`, by scripts only

- [r3.2.1](https://github.com/mrchriswanderson/pioneer/releases/tag/r3.2.1), from `e1be82d74` on the branch `release/r3.2.1`: the code of r3.2 with one repair, for time that stayed at 1x on autopilot. Nothing of r4 is in it.
- Only what the repair touches was tested again: [test-results.md](test-results.md). The packed app was started from the download file in hidden windows.

## 2027-01-01 -- Comms only for the radio, and notices of the ship beside it, for r4

**Work item:** B-387, [issue 402](https://github.com/mrchriswanderson/pioneer/issues/402)
**Status:** `LIVE-VERIFIED` in hidden games

- [cs95](change-sets/cs95-radio-and-notices.md): what the ship reports floats beside Comms and fades. The Log Book keeps both. The AI copilot gets the notices marked as such.
- The warning of the Rondel patrol now names its sender. Upstream gave the name to the wrong function.

## 2027-01-01 -- When and where a message came, and how many are not read, for r4

**Work item:** B-383, [issue 396](https://github.com/mrchriswanderson/pioneer/issues/396), and B-268, [issue 197](https://github.com/mrchriswanderson/pioneer/issues/197)
**Status:** `LIVE-VERIFIED` in hidden games

- [cs94](change-sets/cs94-message-list.md): the list of messages shows the date and the place above the messages, and the time before each. The button of the list shows how many messages are not read.

## 2027-01-01 -- The autopilot says what it does, for r4

**Work item:** B-385, [issue 398](https://github.com/mrchriswanderson/pioneer/issues/398)
**Status:** `LIVE-VERIFIED` in hidden games

- [cs87](change-sets/cs87-autopilot-says.md): before a station answers, the messages show the question: "VD-2135 autopilot: Kaliurip, asking for clearance to land." Two more lines say that the landing begins, and that the ship has arrived. The AI copilot hears them too.

## 2027-01-01 -- Time no longer stays at 1x after a slowdown, for r4

**Work item:** B-428, [issue 480](https://github.com/mrchriswanderson/pioneer/issues/480)
**Status:** `LIVE-VERIFIED`, by scripts only

- [cs53](change-sets/cs53-autopilot-arrival.md): when the autopilot had just slowed time down, and time then went to 1x for another reason, no other speed worked for up to 50 minutes. Now the next speed that is asked for counts at once. r3.2 has the error, r3.1 does not.

## 2027-01-01 -- A pirate destroyed in self-defense is no first shot, for r4

**Work item:** B-422, [issue 474](https://github.com/mrchriswanderson/pioneer/issues/474)
**Status:** `LIVE-VERIFIED`, by scripts only

- [cs15](change-sets/cs15-standing.md): whoever destroyed a pirate that had attacked lost 25 points with its band, and 15 more for "You fired first on one of theirs". Now only the kill counts. r3, r3.1 and r3.2 have the error. Points that were taken before are not given back; they fade by one in 30 days.

## 2027-01-01 -- The AI copilot's script in smaller files, for r4

**Work item:** B-333, [issue 299](https://github.com/mrchriswanderson/pioneer/issues/299)
**Status:** `LIVE-VERIFIED` in hidden games

- [cs93](change-sets/cs93-split-ai-bridge.md): `AIBridge.lua` was close to Lua's limit of 200 local names, and is now 17 files. Nothing changes in the game. A check warns before a script is full again.

## 2027-01-01 -- A slow turn beside a wall does not touch it

**Work item:** B-413, [issue 459](https://github.com/mrchriswanderson/pioneer/issues/459)
**Status:** `LIVE-VERIFIED`, by scripts only

- When the AI copilot turned the ship close beside a wall in a station, without the autopilot, the ship could touch it. Now it stops its turn before that. In hidden games: 8 of 128 turns ended by a touch before, none of 192 now.

## 2027-01-01 -- The Heterodon, a small ship made for mining, for r4

**Work item:** B-336, [issue 305](https://github.com/mrchriswanderson/pioneer/issues/305)
**Status:** `LIVE-VERIFIED` in hidden games

- [cs77](change-sets/cs77-mining-ship.md): a new ship of our own, with a mount for the 17 MW mining cannon, a scoop mouth under the nose, 60 t of hold and two seats, for $118,500. It is sold where other ships are. Shape and textures are made by a script.

## 2027-01-01 -- Landing feet for the Coronatrix, for r4

**Work item:** B-367, [issue 364](https://github.com/mrchriswanderson/pioneer/issues/364)
**Status:** `LIVE-VERIFIED` in hidden games

- [cs83](change-sets/cs83-coronatrix-feet.md): three feet with clamps instead of wheels, made by a script, also for the police Coronatrix. Height, collision shape and gear time are the same.

## 2027-01-01 -- Ships and parts in the main menu, for r4

**Work item:** B-334, [issue 301](https://github.com/mrchriswanderson/pioneer/issues/301), and B-335, [issue 302](https://github.com/mrchriswanderson/pioneer/issues/302)
**Status:** `LIVE-VERIFIED` in hidden games

- [cs76](change-sets/cs76-ship-view.md): a view of every ship with its engines, landing gear, paint, numbers and the parts that fit each slot. Sec. 5 there has the plan for parts that are visible on the hull.

## 2027-01-01 -- A button for the AI copilot, for r4

**Work item:** B-245, [issue 160](https://github.com/mrchriswanderson/pioneer/issues/160)
**Status:** `LIVE-VERIFIED` in hidden games

- A button with a brain at the bottom of every screen hides and shows the window of the AI copilot. The window comes back as it was, folded or not, and the choice is kept.
- A dot on the button when the AI asks or has written something, or a pirate wants cargo, and the window cannot be seen. See [cs55](change-sets/cs55-ai-button.md).

## 2027-01-01 -- r4.1 is the first story release (documents only)

**Work item:** B-414 to B-416, and all open items of r4.1 to r4.3, in the [backlog](backlog.md) sec. 4.2
**Status:** `COMMITTED`, a plan

- **r4.1** is now people who remember you (B-415), people to find on stations (B-416) and job roles (B-414). It goes first because it makes playing more fun soonest (Chris, form cloud-0101-2a64).
- **r4.2** is the AI copilot, until now r4.1. **r4.3** is trading, parts and crew, until now r4.2. **r4.4** is the sensors without a ship computer, until now r4.3. r4, r5 and r6 stay.
- The milestones on GitHub have the same releases. Each design whose release changed says so at its top.

## 2027-01-01 -- Five repairs from Pioneer

**Work item:** B-275, [issue 201](https://github.com/mrchriswanderson/pioneer/issues/201), and B-271, [issue 187](https://github.com/mrchriswanderson/pioneer/issues/187)
**Status:** `LIVE-VERIFIED` in hidden games, for r4

- [cs88](change-sets/cs88-pioneer-repairs.md): a ship on autopilot stops rolling and does not hang above its pad, the entrance of a station is no wall for a ship that leaves, the guns stay silent while the ship only turns, and the fuel scoop fills the main tank to 100%.
- The code is by Sam Hopkins, from proposals to the original Pioneer, and adapted to ours.

## 2027-01-01 -- The tests run one after the other

**Work item:** B-363, [issue 349](https://github.com/mrchriswanderson/pioneer/issues/349)
**Status:** `COMMITTED`

- **One test at a time.** `test-mac.sh` started all tests at once, some 30 hidden games. That slowed down the game that Chris was playing, and tests failed only because of the load. `--jobs N` runs up to N at the same time.
- **No game is left running** when a test ends early or fails.
- Each result shows as soon as it is known. A full run takes about one and a half hours.

## 2027-01-01 -- r3.2 is published

**Work item:** sec. 4.1.2 of the [backlog](backlog.md)
**Status:** `LIVE-VERIFIED`, partly by scripts only

- [r3.2](https://github.com/mrchriswanderson/pioneer/releases/tag/r3.2), from `4f426e2c8` on `master`: everything below that says "for r3.2". The game code is that of `5ae5f3145`, as in test copy 15. Only documents came after it.
- The full run: [test-results.md](test-results.md). On the release build the unit test and the copilot's own 20 tests passed. The packed app was started from the download file in hidden windows: the main menu, a new game, and three games saved with r3.1 (docked, in flight on autopilot, and an older game with 18 parts). Ship, money, cargo, parts and place were the same as in r3.1.
- The release page lists the known faults, what real AIs did in the test copies, and what is untested.
- `master` says `r4-dev` now.

## 2026-12-31 -- Who the AI copilot is, a draft (documents only)

**Work item:** B-289, [issue 240](https://github.com/mrchriswanderson/pioneer/issues/240)
**Status:** `COMMITTED`, documents only. Nothing is built

- [2026-12-30-first-officer-in-the-world.md](2026-12-30-first-officer-in-the-world.md) sec. 4: first officer, robot or test pilot, what each one is told, what the game can enforce, and a test plan (Proposed).

## 2026-12-31 -- r4 in four releases, after a review of every open item (documents only)

**Work item:** all open items of r4, in the [backlog](backlog.md) sec. 4.2 to 4.5
**Status:** `COMMITTED`, a plan

- **r4** is screen, maps and flying, **r4.1** the AI copilot, **r4.2** trading, parts and crew, **r4.3** the sensors that work without a ship computer (Chris, form cloud-1231-ea49).
- **r6.1** is new: industry and the station of your own. The AI captains move from r6 to **r7**, with the factions.
- The issues on GitHub have the same releases. Each design whose release changed has a note at its top.

## 2026-12-31 -- The ship computer moves to r5, and the storyline to r6 (documents only)

**Work item:** B-040, B-043 and others, in the [backlog](backlog.md) sec. 4.2 to 4.4
**Status:** `COMMITTED`, a plan

- **r4** is the game's interface and play. **r5** is the ship computer, its programs and its database. **r5.1**, until now called r4.1, has the drones and arrays. **r6** has the living stories beside the AI captains (Chris).
- What is neither computer nor story stays in r5 as open, with a proposal for each group. Which sensor work needs the computer is in the [catalog](2026-12-29-sensor-parts.md) sec. 7.1.

## 2026-12-31 -- The AI copilot hears the radio

**Work item:** B-381, [issue 393](https://github.com/mrchriswanderson/pioneer/issues/393)
**Status:** `LIVE-VERIFIED` in hidden games, for r3.2. No real AI has used it yet

- [cs03](change-sets/cs03-ai-bridge.md): the messages of stations and other ships, at the left of the flight screen, reach the AI too, each one once. An important one ends its wait.
- The AI can also read the list, with date, time and where the ship was. The place is saved with the game.
- When the autopilot gives up, for example because a port refuses the docking, the AI also hears what the ship does now. A docking clearance that runs out ends its wait too.
- The AI sees whether the landing gear is up or down. The rule "data, not pictures" is in the design and in the AI's handbook, and B-386 lists what is still missing.
- `wiki/basic-flight.md`: a docking clearance expires after 10 minutes of game time, not 5.

## 2026-12-31 -- The AI copilot goes on after a lost ship

**Work item:** B-377, [issue 384](https://github.com/mrchriswanderson/pioneer/issues/384)
**Status:** `LIVE-VERIFIED` in hidden games, for r3.2. No real AI has used it yet

- [cs29](change-sets/cs29-escape-pod.md) sec. 6: the AI sees in the ship's status that everybody is in the escape pod, and it can choose "Go to the station now". That ends a pause too. It needs "Let the AI fly".

## 2026-12-31 -- The mining ship no longer flies into the ground

**Work item:** B-359, [issue 354](https://github.com/mrchriswanderson/pioneer/issues/354)
**Status:** `LIVE-VERIFIED` in hidden games, for r3.2

- [cs52](change-sets/cs52-real-rocks.md) sec. 5: the ship looks at the ground ahead while it goes after rocks, climbs when it is too low, and leaves rocks that lie too low. A new test, `mining-height`.
- [cs74](change-sets/cs74-flight-recorder.md): the AI is warned when the ship is on the ground or inside it.

## 2026-12-31 -- The AI copilot reads less while it waits

**Work item:** B-374, [issue 378](https://github.com/mrchriswanderson/pioneer/issues/378)
**Status:** `COMMITTED`. No real AI has used it yet

- `pioneer_wait` tells only what has changed since the AI last saw the status, or `nothing_changed`. `pioneer_status` still tells all of it.
- Worked out with the 118 waits of two real AI sessions: 207,000 characters become 58,000. See `copilot/src/changes.ts` and its test.

## 2026-12-31 -- Automatic runs

**Work item:** B-375, [issue 380](https://github.com/mrchriswanderson/pioneer/issues/380)
**Status:** `LIVE-VERIFIED` in hidden games

- [cs85](change-sets/cs85-automatic-runs.md): with `RunAfterLoad=1` a game that is loaded at the start runs at once.
- New check box under "AI Copilot control": "After an automatic start, the AI may fly at once". It is off, and only the player can switch it on.

## 2026-12-31 -- Start the game with a saved game

**Work item:** B-372, [issue 375](https://github.com/mrchriswanderson/pioneer/issues/375)
**Status:** `LIVE-VERIFIED` in hidden games

- [cs84](change-sets/cs84-start-options.md): `-g "LoadSave=<name>"` loads a saved game at the start, and `-g ContinueGame=1` does what the button "Continue" does.
- When there is nothing to load, the main menu stays and says why.
- For the backlog: B-373, any size for the game window, for r4.

## 2026-12-31 -- The AI copilot moves the ship slowly, without the autopilot

**Work item:** B-346, [issue 334](https://github.com/mrchriswanderson/pioneer/issues/334)
**Status:** `LIVE-VERIFIED`, for r3.2

- [cs79](change-sets/cs79-slow-moves.md): the AI can push, turn and hold the ship still, and fly from point to point, to get a stuck ship free and out of a station.
- `go` with way `exit`: the ship finds the way out of the station around its walls, and flies it.
- It knows the ship's size and place, how many metres are free from the hull in six directions, and what the ship touches. The ship brakes early enough to stop 2 m before a wall.
- A ship that turns along with a station is no longer kicked by its walls (B-353, [issue 342](https://github.com/mrchriswanderson/pioneer/issues/342)). The original has the same fault.
- A new page of the captain's handbook: [getting a stuck ship free](../business-brain/work/getting-unstuck.md).

## 2026-12-31 -- Select and copy text in the AI copilot window (cs82)

**Work item:** B-362, [issue 360](https://github.com/mrchriswanderson/pioneer/issues/360)
**Status:** `LIVE-VERIFIED` in a hidden test copy

- [cs82](change-sets/cs82-copilot-copy.md): the mouse selects text in the messages, Cmd+C copies it, and "Copy all" copies everything. What the player writes is green. The input line takes about 8,000 letters.

## 2026-12-31 -- The AI takes pictures of the game, and F12 for you

**Work item:** B-246, [issue 162](https://github.com/mrchriswanderson/pioneer/issues/162)
**Status:** `LIVE-VERIFIED` in a hidden game

- [cs81](change-sets/cs81-ai-pictures.md): the AI copilot sees what the game shows, with `pioneer_screenshot`. It gets only what the game draws, and no system map with ships on it.
- F12 saves a picture, and a message names the file. It is in the folder `screenshots`.
- New in the game options: the section "AI Copilot control", with the check box "The AI may take pictures". It starts on.

## 2026-12-31 -- Navigation lights, a design (documents only)

**Work item:** B-357, [issue 350](https://github.com/mrchriswanderson/pioneer/issues/350)
**Status:** `COMMITTED`, a design. Nothing is built

- [The design](2026-12-31-navigation-lights.md): red and green lights on in flight, a switch, pirates that fly dark, a rule for ship models, and three tests. All of it is a proposal for r4.
- Found on the way: the lights of the Bowfin, the Mola Ramsayi and the escape pod are partly on the wrong side.

## 2026-12-31 -- The Inertia Field Dampener, a design (documents only)

**Work item:** B-339, [issue 317](https://github.com/mrchriswanderson/pioneer/issues/317)
**Status:** `COMMITTED`, a design. Nothing is built

- [The design](2026-12-30-inertia-field.md): ships turn as if they had 25% of their weight, for 20 seconds with each charge of a shield generator. Sold in shops of tech level 9 and more, in r4 (Chris). A later upgrade brings it to 10%. Power generators, their fuels and heat are a proposal.

## 2026-12-31 -- Three check boxes for what the AI may do with the game (documents only)

**Work item:** B-289, [issue 240](https://github.com/mrchriswanderson/pioneer/issues/240), and B-252, [issue 171](https://github.com/mrchriswanderson/pioneer/issues/171)
**Status:** `COMMITTED`, documents only. Nothing is built

- [2026-12-30-first-officer-in-the-world.md](2026-12-30-first-officer-in-the-world.md) sec. 2: pausing gets a check box of its own (Chris), beside saving and loading. "Ask first" stays only for loading (Proposed).
- Chris: a third box for sleep, all in a section "AI Copilot control". They come in r4, pausing starts on, the other two off, and a box that is off really blocks. Sec. 2.4 lists the ways around it in today's code.
- [2026-12-30-game-rules.md](2026-12-30-game-rules.md): the same three boxes on the rules page.

## 2026-12-31 -- A bill for hitting a station, and stations that take damage (documents only)

**Work item:** B-351, [issue 335](https://github.com/mrchriswanderson/pioneer/issues/335), and B-352, [issue 336](https://github.com/mrchriswanderson/pioneer/issues/336)
**Status:** `COMMITTED`, backlog entries. Nothing is built

- The bill comes in r7 (Chris). Its details are a proposal.
- Real damage to stations is planned for r9 (Chris). The kinds of damage are open.

## 2026-12-31 -- A proximity sensor for r4 (documents only)

**Work item:** B-350, [issue 331](https://github.com/mrchriswanderson/pioneer/issues/331)
**Status:** `COMMITTED`, a design. The part is decided for r4 (Chris), its numbers are a proposal. Nothing is built

- The [catalog of sensor parts](2026-12-29-sensor-parts.md) sec. 2.6 has a sensor for the distance between the hull and a wall. The ship computer design sec. 5.10 says how programs read it, and how they fly to points.

## 2026-12-31 -- Ship programs get slow moves in r4 (documents only)

**Work item:** B-347, [issue 327](https://github.com/mrchriswanderson/pioneer/issues/327)
**Status:** `COMMITTED`, a design. Nothing is built

- Programs of the ship computer may push, turn and hold the ship still, slowly (Chris). The [design](2026-12-29-ship-computer-and-sensors.md) sec. 5.10 has the orders, the rules and an example.

## 2026-12-30 -- A flight recorder for the AI copilot

**Work item:** B-329, [issue 289](https://github.com/mrchriswanderson/pioneer/issues/289)
**Status:** `LIVE-VERIFIED` in hidden games, for r3.2

- [cs74](change-sets/cs74-flight-recorder.md): the AI can ask at any time how the ship turns, where the nose points and what the engines do, and look back up to 60 seconds. Three warnings wake a waiting AI.
- The radar list gives places and speeds as x, y, z too.

## 2026-12-30 -- From the system overview to the system map

**Work item:** B-285, [issue 220](https://github.com/mrchriswanderson/pioneer/issues/220)
**Status:** `LIVE-VERIFIED` in hidden games, for r3.2

- [cs62](change-sets/cs62-show-in-system-map.md): the right-click menu of the system overview has "Show in System Map". It opens that map with the body selected, in the middle, and near enough to see it.

## 2026-12-30 -- The autopilot no longer crashes into a moon

**Work item:** B-232
**Status:** `LIVE-VERIFIED` in hidden games, for r3.2

- **The bug:** on the way outward from Jupiter to a moon, the autopilot counted on Jupiter's gravity for braking, and arrived several km/s too fast. Chris's ship was lost that way. r3.1 has the same code.
- **Time slows down by itself** while the autopilot flies, before the ship reaches something, and the chosen speed comes back afterwards (Chris). The AI and the player hear why, and the AI may
  overrule it for one body. See [cs53](change-sets/cs53-autopilot-arrival.md).
- **Each bug now gets an issue on GitHub** (Chris): [README](README.md) sec. 3.
- **Time no longer jumps up and down beside a moon** (B-341), and the ship first flies around the moon that it leaves. Before, it sank towards Amalthea at full thrust.
- **The ship no longer gets stuck near a planet** (B-300), when the station it flies to is far around it. r3.1 has the same fault.
- **The ship brakes in time for a station near a planet** (B-400), and no longer sinks low over the planet on the way there. In the test copies of r3.2 it could fly past at 80 km/s, or come down to 133 km. r3.1 does not have this fault.
- **Known fault, for r4** (B-403): a ship that is too weak to hold itself near a planet, such as a full DSMiner at Earth, can be lost when the autopilot flies it to a station in a low orbit there. Fly the last part by hand, or go to another station. Other heavy ships can need a lot of fuel to catch such a station. r3.1 has both.
- **The autopilot keeps clear of the largest stations** (B-402). When it docked at one that reaches out almost 7 km, it could fly into it at 200 m/s and more. r3.1 has this fault too.
- **A ship no longer stays docked for good** (B-409) when another one was destroyed during its takeoff at the same exit. A saved game with such a closed exit frees itself when it loads. r3.1 has this fault too.
- **The new ship after an escape pod stands on its pad** (B-410). When the lost ship had left the same bay by autopilot, the new one stood up to 1 km beside the pad, and its takeoff took up to ten times as long. The same for traders that start in a station.
- **A ship comes down to a port on the ground** (B-391). In the test copies of r3.2 it could go back and forth high above the port and never land, because of the correction for B-300. r3.1 does not have this fault.
- **Turning at 1x burns far less fuel** (B-251), also beside a turning orbital station.
- **The messages about time** name the right body, do not repeat all the time (B-340, B-341), and say that time stays slow when the body is the goal.
- **At 1x the autopilot no longer coasts while it turns** (B-298), so a heavy ship brakes in time beside its station. The crash of 2026-12-30 beside the port of Thebe is not repeated, so its cause is not proven.
- **New limits (Chris, 2026-12-31):** 10,000x until 1 hour before the arrival, 1,000x until 10 minutes, 100x until 2 minutes, 10x until 30 seconds, then 1x.
- **Out of a station:** a ship flies straight on until it is out (B-349). This counts for every order, also for an orbit (B-368), and ends when the ship has left on the other side with a slow move (B-376). In the test copies of r3.2 it turned around inside a large station and flew into the wall. r3.1 does not have this fault.
- **On the way into an orbit** time no longer goes back to 1,000x too early (B-296). The way down to a mining site keeps more braking in reserve.

## 2026-12-30 -- The ore that you leave waits for you, and mining takes turns

**Work item:** B-280, B-283, B-284
**Status:** `LIVE-VERIFIED` in hidden games, also through the AI's connection, for r3.2

- [cs61](change-sets/cs61-loose-ore.md): ore that a miner leaves waits at the asteroid. On the next visit the mining program collects it first. When you keep only the best goods, the visits take turns: a hold of ore, then a hold of the best goods. The counts of the mining are right, and the AI can write the names of goods in both ways.

## 2026-12-30 -- Names only for the rocks that matter

**Work item:** B-281
**Status:** `LIVE-VERIFIED` in a hidden game, for r3.2 (Proposed)

- [cs59](change-sets/cs59-rock-names.md): the target, the 5 nearest rocks and the 5 nearest valuable ones show their names on the flight screen. The others are dots, with the name under the mouse.

## 2026-12-30 -- Drones as small ships without a crew, a draft

**Work item:** B-157, B-219
**Status:** `COMMITTED`, documents only

- [The ship computer design](2026-12-29-ship-computer-and-sensors.md) sec. 12: what a drone shares with missiles and with ships, what is missing, the bay, and three kinds. All of it is a proposal.

## 2026-12-30 -- Unique ids, and programs outside the game, two drafts

**Work item:** B-330, [issue 293](https://github.com/mrchriswanderson/pioneer/issues/293), and B-331, [issue 292](https://github.com/mrchriswanderson/pioneer/issues/292)
**Status:** `COMMITTED`, documents only

- [2026-12-30-ids-for-everything.md](2026-12-30-ids-for-everything.md): a UUID for every object, `UNKNOWN` for what we do not know, and mapped rocks (Chris). How they are made and kept is a proposal.
- [2026-12-30-outside-programs.md](2026-12-30-outside-programs.md): reading the ship's data from other programs on the same computer. Nothing is built.

## 2026-12-30 -- The crew: hiring, jobs, and reasons, a draft

**Work item:** B-059, [issue 269](https://github.com/mrchriswanderson/pioneer/issues/269), and B-320 to B-322, [issue 270](https://github.com/mrchriswanderson/pioneer/issues/270), [issue 271](https://github.com/mrchriswanderson/pioneer/issues/271) and [issue 272](https://github.com/mrchriswanderson/pioneer/issues/272)
**Status:** `COMMITTED`, documents only

- [2026-12-30-crew.md](2026-12-30-crew.md): hiring today and by the AI, a job for each skill, repair times, tuned sensors, five variables with reasons, cabins for crew, and the crew after the escape pod. Nothing is built.
- [2026-12-30-damage-and-towing.md](2026-12-30-damage-and-towing.md) sec. 4: everyone can repair, along a time line (Chris). The fixed 2 hours are gone.
- Chris's answers (form Mac-1230-3fd2): hiring by the AI and crew in cabins in r4, tired people work worse in r7 (B-326, [issue 278](https://github.com/mrchriswanderson/pioneer/issues/278)).
- Two bugs of the original Pioneer, found by reading: B-324, [issue 273](https://github.com/mrchriswanderson/pioneer/issues/273), and B-325, [issue 274](https://github.com/mrchriswanderson/pioneer/issues/274).

## 2026-12-30 -- Keep your parts when you trade in your ship, a design

**Work item:** B-309 and B-312, [issue 260](https://github.com/mrchriswanderson/pioneer/issues/260)
**Status:** `COMMITTED`, documents only

- [cs64](change-sets/cs64-keep-parts.md): the yard moves the parts that you choose, for a fee. Checked against the code: the mining cannon does not fit a Mola Mola, and a part cannot be stored in the hold. Nothing is built.
- [2026-12-30-spare-parts.md](2026-12-30-spare-parts.md): parts as spares in the hold, fitted at a yard or by the crew, B-312, [issue 266](https://github.com/mrchriswanderson/pioneer/issues/266). Nothing is built.
- Four findings of the first AI in the shipyard are in the backlog: B-305 to B-308.

## 2026-12-30 -- A trading network and a trading computer, a draft

**Work item:** B-311, B-313 to B-317, [issue 265](https://github.com/mrchriswanderson/pioneer/issues/265)
**Status:** `COMMITTED`, documents only

- [2026-12-30-trading-network.md](2026-12-30-trading-network.md): what the player and the AI see today, goods, parts, ships and missions at other stations with light delay, networks that differ by faction, old copies by mail ship, trust and lies, and a small first step. Nothing is built.
- Chris's answers (form Mac-1230-a81c): the first step in r4, reading at connected stations, a trading computer with a range, no adapters among humans. New: B-318, the ship computer trades by itself, r7.

## 2026-12-30 -- The rules of a game, a draft

**Work item:** B-310, [issue 264](https://github.com/mrchriswanderson/pioneer/issues/264)
**Status:** `COMMITTED`, documents only

- [2026-12-30-game-rules.md](2026-12-30-game-rules.md): a page in the New Game window for life support, failing parts and the AI's system commands. Nothing is built.
- Chris's answers about life support (B-303) are in its design: r5, the pod at 0 days, *Full* at the start.

## 2026-12-30 -- Life support for the people on board, a draft

**Work item:** B-303, [issue 261](https://github.com/mrchriswanderson/pioneer/issues/261)
**Status:** `COMMITTED`, documents only

- [2026-12-30-life-support.md](2026-12-30-life-support.md): what the game has today, what a person needs per day by NASA's numbers, one number for the player, what can fail, and the ways out. For discussion. Nothing is built.

## 2026-12-30 -- Engines that fail, and a tow, a draft

**Work item:** B-290, [issue 244](https://github.com/mrchriswanderson/pioneer/issues/244), and B-291, [issue 245](https://github.com/mrchriswanderson/pioneer/issues/245)
**Status:** `COMMITTED`, documents only

- [2026-12-30-damage-and-towing.md](2026-12-30-damage-and-towing.md): what damage does today, which ships still fly with an engine lost, repair, the autopilot, and a tow. Numbers were calculated outside the game. Nothing is built.
- Chris chose the order of the tows, r7, and other ships as a second step. New in the draft: when nobody hears a call. New bug: B-292, [issue 252](https://github.com/mrchriswanderson/pioneer/issues/252).
- The escape pod is always an option (Chris). New in the draft: abandon ship by choice, B-304, [issue 254](https://github.com/mrchriswanderson/pioneer/issues/254).

## 2026-12-30 -- More than one window, and a lock for the screen, two drafts

**Work item:** B-247, [issue 164](https://github.com/mrchriswanderson/pioneer/issues/164), B-248, [issue 167](https://github.com/mrchriswanderson/pioneer/issues/167), and B-246
**Status:** `COMMITTED`, documents only

- [2026-12-30-more-than-one-window.md](2026-12-30-more-than-one-window.md): a second screen in a web browser, and pull-out panels. Nothing is built.
- [2026-12-30-ai-pictures-and-screen.md](2026-12-30-ai-pictures-and-screen.md) sec. 8.1: a lock with three steps for an AI that changes the screen. Nothing is built.

## 2026-12-30 -- The AI as a real first officer, a draft

**Work item:** B-289, [issue 240](https://github.com/mrchriswanderson/pioneer/issues/240)
**Status:** `COMMITTED`, documents only

- [2026-12-30-first-officer-in-the-world.md](2026-12-30-first-officer-in-the-world.md): the rule for tools and texts, a setting for saving and loading, and the texts that break the role today. Nothing is built.

## 2026-12-30 -- Programs with modules, and a Computer panel, a draft

**Work item:** B-286 and B-202, [issue 226](https://github.com/mrchriswanderson/pioneer/issues/226), and B-288, [issue 237](https://github.com/mrchriswanderson/pioneer/issues/237)
**Status:** `COMMITTED`, documents only

- [2026-12-30-program-modules.md](2026-12-30-program-modules.md): a program of the ship computer gets parts that start each other and are chosen in a panel. A mining program with ten modules ran outside the game. Nothing is built.
- [Design](2026-12-29-ship-computer-and-sensors.md) sec. 5.6: the database is a simple store with a type and a key, for r4. Look-ups were measured outside the game. Nothing is built.
- The same design, sec. 5.9 and 9.1: a program sees what is on board and how the autopilot flies, and we test by playing with programs that the AI writes. Nothing is built.

## 2026-12-30 -- Rocks with real weight, and a gentle catch

**Work item:** B-217
**Status:** `LIVE-VERIFIED` in hidden games, for r3.2

- [cs52](change-sets/cs52-real-rocks.md): most rocks weigh 2 to 5 t, and size, speed and crashes follow from that. A shot gives 1 to 3 rocks, or 3 to 6 with the big cannon. Big ones must be broken.
  The ship catches what touches it below 20 m/s. The radar has a color for each kind, and shows size, tons and distance.
- The AI can catch or break one rock, and choose what the mining keeps.
- Rubbish turns into dust when it is shot, and the mining program cleans up after itself (B-254). Rarely, something of value is inside. Seen to work in hidden games.
- The screen shows r3.2, and a test copy its number: `TEST_NUMBER` for `package-mac-app.sh`.

## 2026-12-30 -- Mined pieces look like rocks

**Work item:** B-216
**Status:** `LIVE-VERIFIED` in hidden games, for r3.2

- [cs51](change-sets/cs51-mined-rocks.md): five shapes, and a stone of its own for each of the five kinds. Rubbish has a dim gray dot on the radar.
- The [backlog](backlog.md) has the new release r3.2, realistic mining (Chris), and ideas for dust, collector drones and parts for the cannon.

## 2026-12-30 -- Saved games with a beam in them open again

**Work item:** B-262, [issue 181](https://github.com/mrchriswanderson/pioneer/issues/181)
**Status:** `LIVE-VERIFIED` in hidden games, for r3.2

- [cs58](change-sets/cs58-beam-saves.md): a game that is saved while a beam laser fires can be opened again, also one saved by an older release. A new test, `beam-saves`.

## 2026-12-30 -- How fast time runs, at a glance

**Work item:** B-249, [issue 168](https://github.com/mrchriswanderson/pioneer/issues/168)
**Status:** `LIVE-VERIFIED` in hidden games. r3.2 is a proposal

- [cs56](change-sets/cs56-time-speed.md): the speed stands beside the date. The button of the current speed is much lighter, and pulses softly when time is not at 1x. A game option switches the pulse off. When time runs slower than what was asked for, both show. The color of the button and a line above say who set the speed, and why.

## 2026-12-30 -- The AI sees the screen, a draft

**Work item:** B-246, [issue 162](https://github.com/mrchriswanderson/pioneer/issues/162)
**Status:** `COMMITTED`, documents only

- [2026-12-30-ai-pictures-and-screen.md](2026-12-30-ai-pictures-and-screen.md): the copilot takes a picture of the game on request, and later shows things on the screen and keeps pictures in the Log Book. Nothing is built.

## 2026-12-30 -- Warp by program, more on the system map, and scan detectors, for r4

**Work item:** B-236 to B-241, and B-279
**Status:** `COMMITTED`, documents only

- [Design](2026-12-29-ship-computer-and-sensors.md) sec. 5.7: a program slows time down by rules of its own, on top of the autopilot (B-232). The timing is calculated. Nothing is built.
- [Sensor parts](2026-12-29-sensor-parts.md) sec. 5.5: a click on the info panel of the system map shows more about a ship. Nothing is built.
- Sec. 5.6 there: the map can show rocks and other loose things too. Nothing is built.
- Sec. 5.7 there: on the system map, a planet's icon goes away when its true size is larger. Nothing is built.
- Sec. 5.8 there: your own ship on the system overview. Nothing is built.
- Sec. 5.9 there: a filter that shows only hostile ships on the system map. Nothing is built.
- Sec. 6.5 there: detectors that tell who scans us, and from where. Other ships have them too. Nothing is built.

## 2026-12-30 -- The info panel of the system map survives an empty cloud

**Work item:** B-243
**Status:** `LIVE-VERIFIED` in hidden games, for r3.2

- [cs54](change-sets/cs54-gone-cloud.md): a hyperspace cloud does not stay selected on the system map when its ship has come out or the cloud is gone. Before, the info panel went blank until the game was started again. An open menu of a ship or cloud that is gone closes.

## 2026-12-30 -- r3.1 is published

**Work item:** sec. 4.1.1 of the [backlog](backlog.md)
**Status:** `LIVE-VERIFIED` by scripts only

- [r3.1](https://github.com/mrchriswanderson/pioneer/releases/tag/r3.1), from `5ab8af5bb` on `master`: everything below that says "for r3.1".
- All 15 tests and the copilot's own 12 tests passed on this build. The packed app was started from the download file, at the main menu and in a new game, both in a hidden window.
- **No real AI has used the new parts,** and it was tested on one Mac. The release page lists what is untested.
- A new page for players, [What is new in r3.1](../wiki/whats-new-in-r3.1.md). `master` says `r3.2-dev` now.

## 2026-12-30 -- No warning on the start screen

**Work item:** none, for r3.1
**Status:** `COMMITTED`

- The game showed "Validation Issues Found. 0 errors, 1 warnings generated" on the main menu, because the ship file of our escape pod had no place for thrusters. Now it has one.
  See [cs29](change-sets/cs29-escape-pod.md) sec. 4.

## 2026-12-30 -- The radar shows the size of a thing, for r4

**Work item:** B-226 to B-230
**Status:** `COMMITTED`, documents only

- [2026-12-29-sensor-parts.md](2026-12-29-sensor-parts.md) sec. 5.4: every contact gets a size, estimated from its echo, and the AI reads the same.
- Sec. 12 there, B-227: a draft for sensors that give readings, and a ship that guesses from them what a thing is, with a list of objects and elements. It waits for Chris.

## 2026-12-30 -- A mineral scanner for r4

**Work item:** B-225
**Status:** `COMMITTED`, documents only

- [2026-12-29-sensor-parts.md](2026-12-29-sensor-parts.md) sec. 11: three scanners that tell what a loose rock is made of, what the radar shows without one, and how the autopilot then mines.

## 2026-12-29 -- Chris's choices for ships of each species

**Work item:** B-209 to B-214
**Status:** `COMMITTED`, documents only

- [2026-12-29-species-ships.md](2026-12-29-species-ships.md) sec. 9: the slow stone's people get the first three ships, one empty wreck comes in r5, flying ships in r7, and choosing parts in r8.

## 2026-12-29 -- Test games open no message boxes

**Work item:** none
**Status:** `COMMITTED`

- [cs05](change-sets/cs05-test-suite.md): a game with a hidden window writes its error boxes to the log, whichever script started it.

## 2026-12-29 -- A draft for ships of each species

**Work item:** B-209 to B-213
**Status:** `COMMITTED`, documents only

- [2026-12-29-species-ships.md](2026-12-29-species-ships.md): what the game can do with ship models today, ways to make shapes, rules from the body to the ship, and the first three ships to look at. Decided by Chris: parts of two species
  do not mix without a shared history, and hybrid parts. The rest is a proposal. The code was read and sizes were measured with a script; the game was not run.

## 2026-12-29 -- Ships that are gone are not saved

**Work item:** B-203
**Status:** `LIVE-VERIFIED` in hidden games, for r3.1

- [cs47](change-sets/cs47-gone-ships.md): seven scripts take ships that no longer exist off their lists, so saving shows no warning about an invalid object. Damaged saved games load.

## 2026-12-29 -- A draft for the species file: the body first

**Work item:** B-159
**Status:** `COMMITTED`, documents only

- [2026-12-29-species-file.md](2026-12-29-species-file.md): one file for each pattern of creature or plant, the rule that decides which planet it can live on, life codes and families, and what a pilot notices in r5. Chris chose the body first,
  and then the slow silicon creature, samples by landing, and strange life only beyond the public maps. The rest is a proposal. The rule was tried on the 199 rocky worlds that are described by hand, with a script outside the game.

## 2026-12-29 -- A draft for the AI as a smart box, with backups

**Work item:** B-204 to B-208, and B-080
**Status:** `COMMITTED`, documents only

- [2026-12-29-ai-box-and-backups.md](2026-12-29-ai-box-and-backups.md): who does what between the captain, the AI and the ship computer, the AI's memory, backups in the escape pod and at stations, the Portable Memory Unit (PMU) for programs, logs and maps,
  what the AI can connect to, and boxes of strangers. **Changed the same evening (Chris):** the AI is an implant in the captain, not a box in the ship. Most of it is a proposal, and nothing was run in the game.

## 2026-12-29 -- The AI trades the ship for another one

**Work item:** B-182
**Status:** `LIVE-VERIFIED` in hidden games, for r3.1. Not yet tried with a real AI

- [cs45](change-sets/cs45-trade-ships.md): at a station, the AI copilot sees the ships on sale and trades ours for one of them, also for a cheaper one with money back. The player is asked first.

## 2026-12-29 -- A draft for industry

**Work item:** B-184 to B-190, and B-153, B-155
**Status:** `COMMITTED`, documents only

- [2026-12-29-industry.md](2026-12-29-industry.md): refining, fuel from ice, parts, and plants that you build or buy, up to a station of your own. Chris decided what comes first, the releases r5 and r6, and that no plant earns by itself. Nothing was run in the game.

## 2026-12-29 -- Find my ship, while flying

**Work item:** B-171
**Status:** `LIVE-VERIFIED` in hidden games, for r3.1. Chris has not judged the look yet

- [cs42](change-sets/cs42-find-my-ship-in-flight.md): the bar at the top of the screen has the button too. One click opens the system map with the ship in the middle.

## 2026-12-29 -- Star colors of our own

**Work item:** B-179
**Status:** `LIVE-VERIFIED` in hidden games, for r3.1. Chris has not judged the look yet

- [cs41](change-sets/cs41-star-colors.md): the color of a star comes from published physics, in code of our own, in place of code with no clear license. Stars look paler and closer to nature.

## 2026-12-29 -- A distress call for a ship without fuel

**Work item:** B-160
**Status:** `LIVE-VERIFIED` in hidden games, for r3.1. Not yet tried with a real AI

- [cs33](change-sets/cs33-distress-call.md): a ship that runs dry can call for help. A station, a passing trader or a friendly band of pirates brings hydrogen for a price. Pirates may hear the
  call too. The copilot has the tool `pioneer_distress`, and the player decides about the call and the price.

## 2026-12-29 -- The escape pod

**Work item:** B-121
**Status:** `LIVE-VERIFIED` in hidden games, for r3.1. Not yet tried with a real AI

- [cs29](change-sets/cs29-escape-pod.md): losing the ship no longer ends the game. A pod saves everybody, a ship picks it up, and the player starts again at a station with a simple ship.
  Money, reputation, the Log Book and the AI's memory stay. The ship, its equipment and its cargo are lost.

## 2026-12-29 -- Everybody has an age

**Work item:** B-130, its first part
**Status:** `LIVE-VERIFIED` in test copies, for r3.1

- [cs30](change-sets/cs30-age.md): every person has a birth date, and time awake is counted apart from calendar time. The player starts at 25. The player's page, the crew list, the hiring
  advert and the AI show the age. It changes nothing else. People in older saved games get an age that then stays.

## 2026-12-29 -- The AI sees what the radar screen shows

**Work item:** B-167
**Status:** `LIVE-VERIFIED` in a hidden game, for r3.1. Not yet tried with a real AI

- [cs37](change-sets/cs37-ai-sees-radar.md): the copilot has the tool `pioneer_radar`, and sees ships, cargo, missiles and hyperspace clouds up to 1,000,000 km, as the player does. Before, it knew ships
  up to 100 km. Scans, fights and warnings keep their distances.

## 2026-12-29 -- Find my ship, on the system map

**Work item:** B-171
**Status:** `COMMITTED`, for r3.1. Measured in a hidden game; nobody has looked at the button, the rings or the key yet

- [cs38](change-sets/cs38-find-my-ship.md): a button and the key **H** center the system map on the player's ship, also in the flat atlas and when the map shows another star. On the galaxy map they go to the system where the ship is.

## 2026-12-29 -- r3 is published

**Work item:** sec. 4.1 of the [backlog](backlog.md)
**Status:** `LIVE-VERIFIED`

- [r3](https://github.com/mrchriswanderson/pioneer/releases/tag/r3), from `3d99b79b7` on `master`: everything below that says "for r3". Chris flew a build from the same day, without the ship parts, and mining worked (2026-12-29).
- All nine tests and the copilot's own tests passed on this build, and the packed app was started once in a hidden window. The files were downloaded from the page again, and their checksums are right.
- The release page lists what is untested, such as Codex, and a real AI that changes ship parts.
- `master` says `r3.1-dev` now.

## 2026-12-29 -- The AI sells, buys and swaps parts of the ship

**Work item:** B-180
**Status:** `LIVE-VERIFIED` in a test copy, for r3. Not yet tried with a real AI

- [cs40](change-sets/cs40-ship-parts.md): the AI copilot sees the parts in the ship and what they bring, sells one, or swaps it for a better one in one step. The player is asked before a part leaves the ship.
- Fixed: when the AI bought a part while the player had the station's shop open, the shop kept its old list.

## 2026-12-29 -- A README and a bug page of our own

**Work item:** B-054
**Status:** `COMMITTED`

- [cs39](change-sets/cs39-our-readme.md): the front page says that this is an independent, changed version, made with AI, for the Mac first, and no longer sends our players to Pioneer's bug page. Bugs and ideas now go to GitHub Issues of this repository, with a short form.

## 2026-12-29 -- A draft plan for a name and a look of our own

**Work item:** B-054, B-179
**Status:** `COMMITTED`, documents only

- [2026-12-29-own-identity.md](2026-12-29-own-identity.md): where Pioneer's name, logo and links are, what must stay, the order and the cost. Nothing is decided.

## 2026-12-29 -- What the AI asks about, in five steps

**Work item:** B-165, B-166
**Status:** `LIVE-VERIFIED` in a test copy, for r3

- [cs36](change-sets/cs36-full-autonomy.md): the box **AI asks about** replaces **AI takes jobs**: all jobs, risky and illegal jobs, only illegal jobs, no jobs, or nothing (full autonomy).
- Fixed: the AI could pay a client who wants money first for the place of lost cargo, without a question and above the limit.

## 2026-12-29 -- The text size of the AI copilot window

**Work item:** B-164
**Status:** `LIVE-VERIFIED` in a test copy, for r3

- [cs35](change-sets/cs35-copilot-text-size.md): **-** and **+** in the top right corner of the window. The window follows its text, and the game remembers the size.

## 2026-12-29 -- The AI may take any job

**Work item:** B-163
**Status:** `LIVE-VERIFIED` in a test copy, for r3

- [cs34](change-sets/cs34-ai-takes-jobs.md): **AI takes jobs** in the copilot's window lets the AI accept every mission without a question, also risky or illegal ones, and more than five.
- The mission writer's instructions about life on other worlds now match the storyteller's brief: everybody whom a pilot meets is human, and other intelligent life is only a hint.

## 2026-12-29 -- The AI mines asteroids

**Work item:** B-156
**Status:** `LIVE-VERIFIED` in test copies, for r3

- [cs32](change-sets/cs32-ai-mining.md): with a mining cannon and a cargo scoop, one order to the copilot aims at the ground of an asteroid, fires, and catches the pieces until the hold is full.

## 2026-12-29 -- The game saves by itself

**Work item:** B-118, B-119
**Status:** `LIVE-VERIFIED` in test copies, for r3

- [cs27](change-sets/cs27-autosave.md): autosave is on from the start, also for players who never chose. Who switched it off keeps it off.
- With autosave on, the game also saves every 5 minutes during a flight. These six saves never take the place of those from docking.

## 2026-12-28 -- Pirates and allies are tuned again

**Work item:** B-114
**Status:** `COMMITTED`, for r3

- [cs26](change-sets/cs26-fight-tuning-2.md): pilots dodge now, so pirates of missions and raiders are stronger again. Two or three allies come instead of one to three, from nearer, and
  raiders turn on them at once.

## 2026-12-28 -- Pilots that really dodge

**Work item:** B-117
**Status:** `COMMITTED`, for r3

- [cs25](change-sets/cs25-fight-dodging.md): AI pilots fly up to their enemy, dodge in bursts, and aim steadily between them. Before, they thrusted only for a moment every few seconds.

## 2026-12-28 -- Fights are measured, and tuned

**Work item:** B-114
**Status:** `COMMITTED`, for r3

- [cs22](change-sets/cs22-fight-tuning.md): a script flies test fights and prints who wins. After it, pirates of missions are a little weaker, allies are better and come from nearer, pirates
  arrive with a gun and full shields, and a mask that looks strong no longer attracts scavengers.

## 2026-12-28 -- A log that helps to find a problem

**Work item:** B-108, B-109, B-110
**Status:** `LIVE-VERIFIED` in test copies, for r3

- [cs21](change-sets/cs21-game-log.md): when a new game starts, the log of the game before is kept as `output-previous.txt`. Before, it was lost.
- Other ships no longer write a line for each region of space that they enter or leave. The player's ship still does.
- `Game.InHyperspace()` answers no when no flight is open. Before, the game crashed there.
- Closing the game during a jump to another star no longer ends in a script error.

## 2026-12-28 -- Ships turn by their real thrusters, and it costs fuel

**Work item:** B-111
**Status:** `COMMITTED`, for r3

- [cs23](change-sets/cs23-thruster-placement.md): the place and size of the thrusters in the model decide how fast a ship turns. Missiles steer with a tilting engine and carry
  a small tank. Turning uses fuel.
- The wiki has a new page, [Thrusters](../wiki/thrusters.md), and each ship page shows the ship's turning times.

## 2026-12-28 -- A pirate that burns up no longer stops the game

**Work item:** B-116
**Status:** `LIVE-VERIFIED` in test copies, for r3

- [cs24](change-sets/cs24-ships-that-vanish.md): when a ship was destroyed by heat or air pressure, the scripts did not hear of it. The game could stop within a minute, or a saved game could
  not be loaded. Now they hear of it, as for a crash.

## 2026-12-28 -- r2.1 is published

**Work item:** B-096, B-106, B-107
**Status:** `LIVE-VERIFIED`

- [r2.1](https://github.com/mrchriswanderson/pioneer/releases/tag/r2.1), from `88a7765c0` on the branch `release/r2.1`: r2 with the fixes of three bugs, and nothing from r3 (Chris). The worst one:
  a game saved in r1 closed r2 at the first docking.
- Both files were downloaded from the page again and checked. Games saved in r1 and in r2 were loaded and docked.

## 2026-12-28 -- The Log Book, and an AI captain that remembers

**Work item:** B-035, B-097
**Status:** `COMMITTED`, for r3

- [cs19](change-sets/cs19-log-book.md): the flight log is now the Log Book. It also shows missions with their end and pay, fights, tolls, damage, fines, and who changed their mind about you.
- The AI captain has a memory in the saved game. Stop the game and the AI, and go on another day, also with another AI. The permission to fly never comes back by itself.
- With an AI on board the game saves about every five minutes, and **Continue** takes the newest saved game.
- The copilot has two new tools, `pioneer_memory` and `pioneer_log`, and its window has a **Sleep** button.
- A game that was saved after a ship had disappeared in a certain way could not be loaded any more. It loads now, also when it was saved before this change.

## 2026-12-28 -- New kinds of story missions

**Work item:** B-098
**Status:** `COMMITTED`, for r3

- [cs20](change-sets/cs20-new-story-missions.md): story missions can go to another star, carry up to 20 t, take the client along as a passenger, or be for a band of pirates.
- On dangerous ones, scavengers and raiders may wait too, also after a jump. They look at your ship first.
- Eight new missions come with the game.

## 2026-12-28 -- Ships turn like real ships

**Work item:** B-093
**Status:** `COMMITTED`, for r3. The numbers are a first version for Chris to judge

- [cs16](change-sets/cs16-ship-turning.md): a ship turns by its real size and weight, and within what a crew can stand. Small ships turn around in 5 to 7 seconds, most loaded freighters in 9 to 20.
- The autopilot turns around for braking in time. In a fight, a nimble ship gets behind a heavy one, and the chance of winning counts that.

## 2026-12-28 -- Several copies of the game at the same time

**Work item:** B-096
**Status:** `LIVE-VERIFIED` in test copies. In r2.1

- [cs03](change-sets/cs03-ai-bridge.md): each copy has a connection file of its own, and closing one leaves the others alone. Before, a second copy took the copilot away from the first.
- The copilot stays with its copy. When it does not know which one is meant, it lists them and asks. The new tool is `pioneer_game`, and `story_game` for the storyteller.

## 2026-12-28 -- Games saved with r1 and r2 load again

**Work item:** B-107
**Status:** `LIVE-VERIFIED`, for r3

- The scripts of the toll taker, the pirate types, the opinions and the deals start fresh when a saved game knows nothing of them.

## 2026-12-28 -- Alliances

**Work item:** B-079, its second part
**Status:** `COMMITTED`, for r3

- [cs18](change-sets/cs18-alliances.md): deals with a band of pirates: free passage, mutual help, and a shared enemy. Each has terms, an end date and a price for breaking it.
- Allies come when you are attacked, and call you when they need you. The law may see it.

## 2026-12-28 -- What each group thinks of you

**Work item:** B-079, its first part
**Status:** `COMMITTED`, for r3

- [cs15](change-sets/cs15-standing.md): pirates now belong to bands, and each band and each faction has its own opinion of you, with the reasons.
- Pay or spare them, and they ask for less, and at last let you pass. Destroy them, and they ask for more, and at last attack on sight.
- News needs ten days to other star systems, and old deeds fade.

## 2026-12-28 -- The mask, a device that deceives a scan

**Work item:** B-077
**Status:** `COMMITTED`, for r3

- [cs14](change-sets/cs14-mask.md): with a mask your ship looks stronger ("lion") or weaker ("lamb") to other captains. Some pirates wear one too.
- A close and patient look, or a better scanner, sees through it. The target scanner on the screen says when something does not add up.
- Raiders now stay away when four of them would not be enough.
- Two new practice fights: a ship that may bluff, and a scavenger while you have a mask.

## 2026-12-28 -- Two more types of pirates

**Work item:** B-078
**Status:** `COMMITTED`, for r3

- [cs12](change-sets/cs12-pirate-types.md): a scavenger follows you, waits for a weak moment, and runs from the first hit or without shields.
- Raiders come two to four at a time from several sides. They leave when your hold is empty or when half of them are destroyed.
- Both judge you by what a scan of your ship shows. Two new practice fights show them.

## 2026-12-28 -- The copilot uses ECM against missiles

**Work item:** B-106
**Status:** `LIVE-VERIFIED` in test copies. In r2.1

- [cs03](change-sets/cs03-ai-bridge.md): the script compared the alert with words that the game never answers, so the ECM was never used. It now looks at the missiles themselves.
- For the same reason the status always listed the ships nearby, and fast time could come back while a ship was shooting, when the AI did not answer.
- The test `lua-names` checks these words from now on.

## 2026-12-28 -- r2 is published

**Work item:** B-012, B-027, B-028
**Status:** `LIVE-VERIFIED`

- [r2](https://github.com/mrchriswanderson/pioneer/releases/tag/r2), from `abd48946d`: the game for Mac and the copilot. Both files were downloaded from the page again and checked.
- Asked by Chris: "can you now compile and release r2, or do we have open items?"

## 2026-12-28 -- No head tracking error at the start

**Work item:** B-094, B-095
**Status:** `LIVE-VERIFIED`, in r2 (Chris)

- [cs17](change-sets/cs17-headtracking-off.md): head tracking is off by default, as `HeadtrackingPort=0` in `config.ini`. So a second copy of the game starts without an error, and
  the game opens no port for it that nobody asked for.
- [head-tracking.md](head-tracking.md): how to switch it on, the devices, and what a later release could add. Not tried with a device.

## 2026-12-28 -- How to connect Codex, untested

**Work item:** B-014
**Status:** `COMMITTED`. **Untested** with Codex

- `copilot/README.md`: the Codex steps one by one, with the command inside the ChatGPT app and the longer time limit. The same steps are in the
  [wiki](https://github.com/mrchriswanderson/pioneer/wiki/Connect-an-AI-copilot).

## 2026-12-28 -- An unknown ship slows time down

**Work item:** B-092
**Status:** `LIVE-VERIFIED`, in r2 (Chris)

- [cs03](change-sets/cs03-ai-bridge.md): in fast time, the first sight of an unknown ship in open space brings time down to 1x and wakes the AI, which scans it
  and warns the player.

## 2026-12-28 -- A paid pirate really leaves

**Work item:** B-091
**Status:** `LIVE-VERIFIED`

- [cs11](change-sets/cs11-danger-on-the-way.md): in orbit, a paid toll taker had no order and drifted along beside the ship. Now it flies away.

## 2026-12-26 -- Pirates who ask first, and dangerous missions

**Work item:** B-089, B-090
**Status:** `LIVE-VERIFIED`, in r2 (Chris)

- [cs11](change-sets/cs11-danger-on-the-way.md): a toll taker names a part of your cargo and gives you two minutes. You pay, run or fight.
- Some missions say "Danger on the way". They pay more, and a pirate may wait. Four such missions come with the game, and an AI can write more.
- The copilot hears the demand and can drop the cargo after your Yes. A new practice fight shows it.

## 2026-12-26 -- The AI copilot jumps to other stars

**Work item:** B-031
**Status:** `LIVE-VERIFIED`, in r2 (Chris)

- [cs10](change-sets/cs10-star-jumps.md): it looks up stars, plans a route with a station at every stop, jumps, and escapes from pirates with a jump.

## 2026-12-26 -- The AI asks more often before it takes a risk, and a crash is fixed

**Work item:** B-083 to B-088
**Status:** `COMMITTED`

- **Fixed:** the game closed with an error when a fight ended because the ship got away.
- [cs03](change-sets/cs03-ai-bridge.md): the AI now asks before it sells your cargo, before it gives the ship a riskier standing order, and from the sixth
  open mission on. The window shows what it has spent by itself, with a limit of ten stops in all.
- [cs05](change-sets/cs05-test-suite.md): the new test `lua-names` finds names that nothing defines in our scripts.

## 2026-12-26 -- Missions may not give the copilot orders

**Work item:** B-082
**Status:** `COMMITTED`

- The copilot may now act without a Yes, so the test of mission texts that give it orders was due again.
- [cs07](change-sets/cs07-story-missions.md) sec. 6.1: what got through, what is refused now, and what a deceived copilot could still do.

## 2026-12-26 -- Scanning ships, pilots with different skill, the chance of winning, and an AI that acts by itself

**Work item:** B-064, B-065, B-066, B-072, B-075, B-076, B-081
**Status:** `COMMITTED`

- Asked by Chris: "can we have the AI give the chance of winning", and "we can have the AI do this by itself, but it might want to ask if there is something
  concerning like money".
- [cs08](change-sets/cs08-scan-and-pilots.md): pilots from beginner to ace, a scan with how sure each value is, a log of your fights, and the chance of winning.
- [cs09](change-sets/cs09-beam-crash.md): a crash in fights with beam lasers is fixed. It is in the original game too.
- [cs03](change-sets/cs03-ai-bridge.md): **AI spends** in the window is a limit for each stop, kept by the game. Up to it the AI acts without a question.
- The copilot has the captain's handbook and the personalities, with the tool `pioneer_handbook` and the setting `PIONEER_CAPTAIN`.

## 2026-12-26 -- Missions with a story, and an AI that writes them

**Work item:** B-069
**Status:** `LIVE-VERIFIED`

- Asked by Chris: "at least have a mission agent as part of this engine for the release r2 to show where we're heading."
- [cs07](change-sets/cs07-story-missions.md): a new kind of mission, the errand, with a message at each stop. Ten come with the game as JSON files, and a mod can add more.
- A second AI can write new ones while you play, through a server and a token of its own. The game sets the pay, the deadline and the places.
- **Story missions** in the AI copilot window picks the genre. The [storyteller's brief](../business-brain/storyteller-brief.md) tells the AI its job.

## 2026-12-26 -- Ship care, a check before launch, and the equipment shop

**Work item:** B-020, B-022, B-062, B-063
**Status:** `COMMITTED`

- Asked by Chris: "We also need to have refuel and the ship things at docking. The repairs of the hull etc."
- [cs03](change-sets/cs03-ai-bridge.md): one question for fuel, fine, hull and hyperdrive; `pioneer_check`; equipment is bought after a Yes.

## 2026-12-26 -- The design for pirates, alliances and deception

**Work item:** B-077, B-078, B-079, B-089, B-090
**Status:** `COMMITTED`

- Asked by Chris: "making friends and having a whole subsystem of pirate types and alliances that we need to look at".
- [The draft](2026-12-26-pirates-alliances-and-deception.md). A document only: no code, and nothing was run in the game.
- Chris chose the releases the same day: the toll taker and dangerous missions in r2, the first mask, two types of pirates and alliances in r3.

## 2026-12-26 -- The version is always on the screen

**Work item:** B-074
**Status:** `COMMITTED`

- Asked by Chris: "Let us put the version somewhere on the screen so we alway know what we are running."
- [cs06](change-sets/cs06-version-on-screen.md): the release and the commit, in the main menu and in flight.

## 2026-12-26 -- r2 so far: the AI copilot reads stations, proposes deals, and fights

**Work item:** B-016 to B-021, B-023 to B-026, B-061
**Status:** `COMMITTED`

- Asked by Chris: "We need the AI Agent to beable to read the trading prices and Bulletin board so we can get missions".
- [cs03](change-sets/cs03-ai-bridge.md): the command `station` reads. The command `deal` asks the player with a Yes and a No button before it accepts a mission, buys,
  sells, refuels, repairs or pays a fine.
- Combat, after Chris's "Yes we should build a ability for the use the code for "autopilot" and the "pirates" use": the command `fight`. The
  ship runs or fights by itself at the first hit, by a standing order.
- Combat practice, after "Can you create missions that we can have a a flight test": four fights that always begin the same way. Nothing is saved.

## 2026-12-26 -- How missions work, and a plan for an agent that makes them

**Work item:** B-069, B-070 and B-071 in the [backlog](backlog.md)
**Status:** `COMMITTED`

- Asked by Chris: a mission agent in r2, missions and stories in "database like files", a description of how the code does it today, and a
  look at open source projects for stories and game masters.
- [how-missions-work.md](how-missions-work.md): how the game makes missions today, and the parts closest to a story line.
- [The plan](2026-12-26-mission-and-story-agent.md): one small kind of mission for r2, JSON files in a folder instead of a database, and no outside project in r2.
- Documents only. No game code changed, and nothing was run in the game.

## 2026-12-26 -- The Business Brain: what an AI knows before it flies

**Work item:** B-065 to B-068 in the [backlog](backlog.md)
**Status:** `COMMITTED`

- Asked by Chris: "a Business Brain Wiki idea for the people who set up the AI", with personalities, documentation and training videos.
- New folder [business-brain/](../business-brain/README.md): a one-page brief, pages on ship care, missions, law and history, six personalities and a blank one,
  the setup steps, the direction of the project, and a plan with three scripts for videos.
- No game code and no copilot code changed. Proposals for the copilot are in [for-developers.md](../business-brain/guides/for-developers.md).
- Tests: links, front matter and characters checked by a script. The rules of the game were read in the code. Claude Code, started in
  the folder without the game, found the brief and answered two questions correctly as Wren. **No AI has flown with these pages yet.**

## 2026-12-26 -- r1: an AI copilot can fly the player's ship

**Work item:** none yet
**Status:** `LIVE-VERIFIED`

- Asked by Chris: a copilot through MCP, with the design of KSP AI Bridge and without files between the game and the server.
- [cs03](change-sets/cs03-ai-bridge.md): a local web API in the game, a chat window, and the MCP server in `copilot/`.
- Tests: 36 checks in `unit`, 4 of the server, a flight from Mars to Earth by a test client, and then Chris's first flight with a real AI, which docked at Los Angeles.

## 2026-12-26 -- The release script packs the AI copilot too

**Work item:** none yet
**Status:** `COMMITTED`

- Asked by Chris: publish r1.
- [package-mac-app.sh](../CustomCodeBuildScripts/package-mac-app.sh) `--release` names the downloads after the tag and also makes
  the copilot's zip. The app's read-me says what the copilot window is.

## 2026-12-25 -- The unit tests no longer hang, and there is a test suite

**Work item:** none yet
**Status:** `COMMITTED`

- Asked by Chris: "fix the separate change", the unit tests that sometimes hang, and "we should have a test suite to run".
- [cs04](change-sets/cs04-task-graph-waiting.md): a thread that waits for tasks is always woken when they finish.
- [cs05](change-sets/cs05-test-suite.md) and [test-mac.sh](../CustomCodeBuildScripts/test-mac.sh): one command builds the game and runs all
  tests, each with a time limit: [testing.md](testing.md).
- Tests: the unit tests ran 60 times without a hang, and the test that used to hang 200 times. `test-mac.sh` gives 0 FAIL, 4 PASS
  on the Mac. Linux and Windows were not tried.

| File | What changed |
| --- | --- |
| `src/core/TaskGraph.cpp`, `src/core/TaskGraph.h` | Waiting threads use `WakeAllSignal`; a finished task set is read safely on ARM |
| `src/core/WakeAllSignal.h` | New: wakes every waiting thread |
| `src/Pi.cpp` | `HiddenWindow=1` starts the game without showing its window |
| `src/test/TestTaskGraphWaiting.cpp`, `src/test/TestRendererGL.cpp` | New tests |
| `CustomCodeBuildScripts/test-mac.sh`, `CustomCodeBuildScripts/tests/` | New: the runner and its four tests |
| `CustomCodeBuildScripts/verify-fork.sh` | Guards for cs04 and cs05, and `wiki/` needs no change set |

## 2026-12-25 -- A Mac app, and a release of it

**Work item:** none yet
**Status:** `COMMITTED`

- Asked by Chris: an app to click, and a release of the working Mac version.
- [package-mac-app.sh](../CustomCodeBuildScripts/package-mac-app.sh) packs the game as `out/Pioneer.app`, and with `--release` as
  a zip file with the license texts: [mac-build.md](mac-build.md) sec. 5. None of upstream's files changed.

## 2026-12-25 -- The game runs on a Mac

**Work item:** none yet
**Status:** `COMMITTED`

- Asked by Chris: start on what the renderer needs to run on a Mac, and keep Windows in mind.
- [cs02](change-sets/cs02-mac-opengl41.md): the renderer also works with OpenGL 4.1. A driver with newer features is used as before.
- Tests: the game was seen running on the Mac, and on Linux in Docker. Windows has not been tried.

| File | What changed |
| --- | --- |
| `src/main.cpp` | `cocoa`, the Mac's video driver, is in the list for SDL |
| `src/graphics/opengl/VertexBufferGL.cpp`, `src/graphics/opengl/VertexBufferGL.h` | `BindVertexBufferToVAO` attaches vertex buffers with or without `GL_ARB_vertex_attrib_binding` |
| `src/graphics/opengl/CommandBufferGL.cpp` | Uses `BindVertexBufferToVAO` |
| `src/graphics/opengl/RenderStateCache.cpp`, `src/graphics/opengl/RenderStateCache.h` | Looks up the vertex format of a vertex array object, which the call above needs |
| `src/graphics/opengl/RendererGL.cpp` | No longer stops when the two newer OpenGL features are missing |
| `src/graphics/opengl/Program.cpp`, `src/graphics/opengl/Program.h` | GLSL 150 on a Mac. Where clip control is missing, each shader writes the depth itself |
| `data/shaders/opengl/attributes.glsl`, `data/shaders/opengl/ground_shadow.frag` | `PI_FRAGMENT_Z`, the depth that the shaders write and read |

## 2026-12-25 -- The game compiles on a Mac, and the fork is set up to follow upstream

**Work item:** none yet
**Status:** `COMMITTED`

- Asked by Chris: an environment to compile the code on the Mac, and the `CustomCodeDoc` folders as in the other forks.
- `CustomCodeDoc/` and `CustomCodeBuildScripts/` are new. We carry pioneerspacesim/pioneer at
  `5aa96504b9c53cd2d27684506f6bbc3e896ef10c` (2026-12-18).
- [cs01](change-sets/cs01-mac-build.md): two of upstream's files changed, so that the code compiles on a Mac.
  `src/StringF.h` has `to_string` for `long` and `unsigned long`, and `src/lua/LuaPushPull.h` has `pi_lua_generic_push` for `size_t`.
- [build-mac.sh](../CustomCodeBuildScripts/build-mac.sh) builds four missing libraries and the game: [mac-build.md](mac-build.md).
- Tests: the build finished, and 9 of 9 unit test cases passed. The game did not start on a Mac at that point: see the
  entry above.
