---
name: cs03-ai-bridge
description: Change set cs03 -- the local web API inside the game, through which an AI copilot flies the player's ship. Read it before you change src/aibridge, the AIBridge module or the MCP server.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-26
---

# cs03: the AI bridge

| | |
| --- | --- |
| **Change set** | cs03 |
| **Work item** | none yet |
| **Release** | r1 |
| **Status** | `LIVE-VERIFIED` |
| **Touches** | `src/Pi.cpp`, `src/SaveGameManager.cpp`, `src/SaveGameManager.h`, `CMakeLists.txt`; new: `data/modules/AIBridge/Practice.lua`, `src/aibridge/AiBridge.cpp`, `src/aibridge/AiBridge.h`, `src/aibridge/LuaAiBridge.cpp`, `src/aibridge/LuaAiBridge.h`, `data/modules/AIBridge/AIBridge.lua`, `src/test/TestAiBridge.cpp`, and in `copilot/`: `copilot/.gitignore`, `copilot/LICENSE`, `copilot/README.md`, `copilot/package-lock.json`, `copilot/package.json`, `copilot/src/game.ts`, `copilot/src/handbook.ts`, `copilot/src/server.ts`, `copilot/test/game.test.ts`, `copilot/test/handbook.test.ts` |
| **Related** | [copilot/README.md](../../copilot/README.md) |

## 1. Why (Chris, 2026-12-26)

"We want to align with the design that the KSP AI Bridge uses, as we do not want to use files." A first version was a mod
that exchanged two files with the MCP server. A mod cannot open a port, so this needs C++.

## 2. The design

**The rule: data, not pictures** (Chris, 2026-12-31: "We do not want the AI Copilot to do things by picture. We need to code this into the connection to the AI Copilot"). What the AI needs to know comes as data through this connection.
A picture ([cs81](cs81-ai-pictures.md)) stays for how something looks, and for finding a fault. So a new thing on a screen that matters for a flight gets a field or a tool too. The AI asks the tools first, and says so when only a picture had the answer.
What is still missing is in [issue 399](https://github.com/mrchriswanderson/pioneer/issues/399) (B-386).

| Part | Does |
| --- | --- |
| `src/aibridge/AiBridge.cpp` | The web server, on threads of its own. It checks each request and puts it in a queue. It never touches the game |
| `src/aibridge/LuaAiBridge.cpp` | `AIBridge.Next`, `Reply`, `IsWaiting` and `Port` for the game's scripts. Mods cannot use them |
| `data/modules/AIBridge/AIBridge.lua` | The list of commands and the hooks into the game. The work is done in the files beside it: [cs93](cs93-split-ai-bridge.md) |
| `src/Pi.cpp` | Starts the bridge after Lua, and stops it first when the game closes |
| `copilot/` | The MCP server, a program of its own |

**The interface.** `GET /health` needs no token. `POST /rpc` wants the header `X-Pioneer-Token` and this body:

```json
{"method": "status", "params": {"all": true}, "timeout": 10, "client": "<any id>", "game": "<from the last answer>", "seen": 7}
```

| Method | Params | |
| --- | --- | --- |
| `status` | `all` | Ship, place, controls, time, program. With `all`: also places, ships within 100 km, cargo |
| `nearby` | `name`, `kind`, `limit` | Places in this system, with handles |
| `station` | `show`, `ad`, `name` | `prices`, `board`, `missions` or `equipment`. It only reads. From r2 |
| `deal` | `action`, `ad`, `name`, `amount` | Asks the player: `refuel`, `refuel_hyperdrive`, `repair`, `pay_fine`, `buy`, `sell`, `accept_mission`, `buy_equipment`, `service_hyperdrive`, and `take_care`: one question for all that the ship needs. `cancel` takes the question back. From r2 |
| `check` | `target` | Before a launch: what stops the ship or spoils the trip, and about how long it takes. It only reads. From r2 |
| `load_cargo` | | Takes the waiting cargo of an accepted mission on board. From r2 |
| `fight` | `action`, `target`, `run_below_hull`, `if_attacked` | `attack`, `escape` or `standing_order`. From r2 |
| `scan` | `target`, `log` | What the ship knows about other ships, a guess of the pilot, and the chance of winning: [cs08](cs08-scan-and-pilots.md). From r2 |
| `practice` | `scenario` | Starts a practice fight, only in a practice game. From r2 |
| `target` | `target` | Set the navigation target |
| `fly` | `action`, `target`, `orbit` | `fly_to`, `orbit`, `dock` or `stop` |
| `time` | `acceleration` | `paused`, `1x` to `10000x` |
| `say` | `text` | A line in the chat window |
| `wait` | `max_s` | Answered when the player writes, when something happens, or after at most 60 s |
| `bye` | | Lets another AI connect at once |
| `hello` | | Which copy of the game this is: ship, place, whether an AI is connected. Any AI may ask, and it changes nothing |

- Each answer has `ok`, `result` or `error`, `game`, `busy`, and the `player_messages` and `events` that the AI has not confirmed
  with `seen`. So nothing is lost when an answer does not arrive.
- The port is the first free one from 5780 to 5789. Port and token are in `ai-bridge/bridge-5780.json` in the user folder, readable
  by the user only. The number is the port, so each open copy of the game has a file of its own, and removes only that one (B-096).
- `ai-bridge/bridge.json` is the same file for the first copy that is open. A copilot from r2 or before knows only this one.
  A later copy takes the name only when the process in it is gone. The storyteller's `missions.json` works in the same way.
- **Several copies:** the copilot stays with the copy whose token it has. Without one, it asks each copy with `hello`, and takes the only one that has a flight.
  When several have one, it refuses, lists them, and the AI picks one with `pioneer_game` after it has asked the player.
- Refused: a wrong token, `Origin` or `Sec-Fetch-Site` (a browser), a foreign `Host`, more than 256 KB, more than 16 connections.
- **A flight starts with the autopilot, then undocks.** Without a running program the game takes the pilot for a human and leaves the
  ship inside the station.
- `EnableAIBridge=0` in `config.ini` switches it off. It does not run without a window (`-s`), and on Windows it is not written yet.

### Reading an advert (r2)

The details of an advert exist only as a conversation: the advert's script answers with a text and with choices. So the command holds that
conversation without a window. **One of the choices accepts the mission,** and others spend money. The command therefore asks only
the questions that are listed by name in `QUESTIONS`, in any language of the game, and never another choice. A new kind of mission
shows its first text until its questions are added there. Prices and the board can be read only while docked, as by the player.

### Deals (r2)

What costs money or binds the player becomes a question in the window. Only the player's **Yes, do it** runs it, and the price is worked
out again at that moment. One question at a time, and it is gone when the ship leaves the station.

The game has the logic of refueling, repair, fines and trade inside its station screens, where no other script can call it. So `deals`
repeats it. **After a merge with upstream, compare it** with `01-lobby.lua`, `06-shipRepairs.lua`, `07-police.lua` and
`commodity-market.lua`. A station also lets the ship go only without a fine and with the right crew, as with its launch button.

### Combat (r2)

An AI needs many seconds for an answer, and a test pirate destroyed an idle ship in about 30. So **the fight runs in the game**, and the AI
only sets the rules before.

| Part | Does |
| --- | --- |
| `contacts()` | What a scan and a fight reach, not all that the AI sees ([cs37](cs37-ai-sees-radar.md)): ships within 100 km with a radar, 10 km without one; hull and shields only with a target scanner. Combat reads nothing else, so that other sensors can later change it |
| `react()` | The standing order, at the first hit of each attacker: `escape` (the start setting), `attack` or `report`. Only while the AI may fly |
| `attack()` | `Ship:AIKill`, the autopilot of the pirates. Lasers only |
| `updateFight()` | Ends the fight when the target is destroyed or gone, and turns it into an escape when the hull is below `run_below_hull` |
| `defend()` | ECM against a missile that comes nearer, while the AI may fly, and not where a station enforces the law. The first try comes when there is just time for a second one, because the chance grows as the missile comes nearer |
| `needsYes()` | The player is asked before an attack on a ship that has not hit us, on the police, or within a station's law range (50 km) |

One script can register an event of the game only once. A second `Event.Register` for the same event replaces the first without an error.

### What the AI may do by itself (r2, B-064)

**AI spends** in the window is a limit for each stop at a station: nothing at the start, then $250, $1,000, $5,000 or $20,000. `deal` acts at once when the player has let the AI fly and
the price fits into what is left of it. It asks with Yes and No for the rest, and always for:

- a mission about killing or fighting, or one in another star system to which there is no safe route ([cs10](cs10-star-jumps.md))
- goods that are illegal there, and all trade while the limit is nothing
- cargo that it did not buy by itself: it is the player's (B-083)
- the next mission when five are open (B-086)
- a mission with a danger on the way ([cs11](cs11-danger-on-the-way.md)), or for a band of pirates
- a price that would bring all it has spent by itself above ten times the limit. The window shows the sum, and **Count anew** sets it back to zero (B-084)

`fight` asks before a standing order that is riskier than the one that the player has said Yes to: `escape` and `jump` are the safest, then `report`, then `attack`, and
`attack` with a lower limit for the hull. At the start the player's order is `escape`. An attack on an attacker with a lower limit asks too (B-085). In combat
practice nothing is asked.

With **AI asks about** the player can switch off some or all questions about missions in this list ([cs34](cs34-ai-takes-jobs.md)), or all questions of any kind ([cs36](cs36-full-autonomy.md)).

Lawful missions that cost nothing are accepted without a question. The limit lies in the game and is saved with it. So neither the AI nor a text in an advert can raise it. It starts
again at each docking.

### The watch for unknown ships (r2, B-092)

When a ship that the AI has not met comes within 100 km in open space, the AI's `wait` ends, and the news says what the ship is, how far away, and whether it
comes nearer. Time goes from its fast speed down to 1x, so that there is time to scan the ship and warn the player.

- **Each ship counts once.** A ship that was scanned, or has attacked, does not slow time down again.
- **Open space** means more than 500 km from every station. Nearer than that there is always traffic, so nothing changes there.
- **The AI goes on by itself** with `time` when the ship looks harmless. The game's own rule stays: at most 10x until the ship is 100 km away.
- **If the AI does not answer for 90 s**, the old speed comes back, but only while its program still runs, and nobody has attacked or asked for a toll.
- **When the player has the controls**, time stays at 1x until the player speeds it up. The window says so.
- **Without an AI that listens, and in combat practice, there is no watch.** Without a radar the ship sees nothing.
- It looks at every frame, not once a second as the game's alert does. At 10000x one step is still up to 167 s, so a ship that only flies past can be missed.

### Combat practice (r2)

`data/modules/AIBridge/Practice.lua` adds a button to the main menu and five fights with fixed ships and equipment. Each later fight is a
new game, so that nothing is left of the one before. A new ship has empty shields, so time runs at up to 100x until all are full.

**It must never replace a save of the player.** The game saves in many places (F9, docking, leaving), so the block is in the one function
they all use: `SaveGameManager::SaveGame` in `src/SaveGameManager.cpp`. `AIBridge.AllowSaves` switches it, and the end of the practice game
switches it back. No enemy of the game fires missiles by itself, so the practice script fires them, one every 12 seconds.

### The radio messages (B-381, 2026-12-31)

A station told the ship its docking bay, the captain read it at the left of the flight screen, and the AI had nothing of it. Chris: "Do we have a way for AI to get message sent?" ([issue 393](https://github.com/mrchriswanderson/pioneer/issues/393).)

- **Each new message comes once,** with the next answer, as `radio_messages`: the game's time, the sender, the text, the date and the place when they changed, and "(important)" where the game shows it in yellow or red. An important one ends `pioneer_wait` at once.
- **`pioneer_status` shows the last four that came before,** as `radio_heard`. So an AI that connects later, or after a load, knows them too.
- **A list to check** (Chris: "for it to get a list of message to check"): `pioneer_log` with `radio`, newest first, 10 at a time, with `skip` for older ones. `radio_all` also has the lines about the target. Since [cs95](cs95-radio-and-notices.md) `radio` is only what somebody said, and `notices` is what our ship reports.
- **Date, time and place** (Chris: "we need location and date and time"). The place is where our ship was: the star system and the station or body. It is one more field, `place`, in the game's own line, so it is saved
  with the game. Lines from older saves have none, and are shown without. Where the sender was is not known: the game keeps only a name.
- **A refused docking ends the wait too** (Chris: "We need to make sure the AI Copilot also gets notified so it can change orders"). It did before, with the reason. Now the reason also says what the ship does since then,
  such as "The ship holds its place now, 15 km from Kaliurip", and that nobody asks again. The same for too much gravity or pressure, and for an orbit that is not possible. A docking clearance that runs out ends the wait as well.
  It does so after 10 minutes of game time (`src/SpaceStation.h`); `wiki/basic-flight.md` said 5.
- What the AI does with them is in its handbook, `work/flying.md` sec. 7.
- **The landing gear** is in `pioneer_status` too, as `landing_gear`: up, down or moving.
- **Left out:** lines about the target, which the status has, and the same words again within 10 seconds.
- `data/modules/AIBridge/Radio.lua` listens at `Game.AddCommsLogLine`, where all these lines pass.

## 3. Tests (2026-12-26)

- `CustomCodeBuildScripts/tests/ai-radio.sh`: the radio messages, in two hidden games, one after the other (B-381). Passed on 2026-12-31. A docking clearance that runs out is not in it.

- `src/test/TestAiBridge.cpp`: the token file, eight kinds of refusal, an answer, no flight, closing during a call. 36 checks.
- `copilot/test/changes.test.ts`: `pioneer_wait` tells only what has changed since the AI last saw the status (`copilot/src/changes.ts`, B-374).
- `copilot/test/`: 4 tests of the MCP server's link to the game and 4 of the handbook, with `npm test`.
- In the running game, in a hidden window, with an MCP test client: orbit around Mars, docked at Mars High, orbit around Earth, chat,
  Take controls, a second AI refused, the game closed during a wait. The flight to Earth was with the packed app.
- **The first flight with a real AI** (Chris, 2026-12-26): to Los Angeles on Earth, and docked.
- **r2, `station`:** every advert of two boards read (81), without a change of money, cargo or missions. A delivery taken by the test, flown
  to Los Angeles and paid. No real AI has used it yet.
- **r2, `deal`:** Yes, No, cancel, too expensive, too much cargo, wrong goods, a fine, and 9 missions, one of them refused by its client for want
  of cargo space. Money, hull, fuel and cargo were right after each. Not tried: fuel for a hyperdrive, and cargo to pick up elsewhere.
- **r2, combat,** against pirates placed 3 to 4 km away: escaped 3 of 3, won 2 of 2 fights. An attack on a peaceful ship was asked first, with Yes and No.
  Take controls ended a fight, and a hull below the limit turned one into an escape. A small sample with weak pirates and one ship type.
  Not tried: several pirates, missiles and ECM, the police, a target scanner.
- **r2, the limit for spending,** with a test client: with no limit, or while the player flies, it asked. Within the limit it bought fuel, a radar and goods and took a mission at once; above it, it asked. The limit was the same after saving and loading. Not tried in the game: an illegal purchase and a mission about killing.
- **r2, a separate AI app** (Claude Code, 2026-12-26), which knew only what the server told it, with the captain `wren` and a limit of $250: it read the handbook
  by itself, asked for a repair of $481, flew two errands to Deimos and back, took eleven deliveries, flew to Ganymede and was paid for four jobs, $425. It bought
  fuel within the limit without a question, answered the player in character, and stopped when it was told to. 88 turns in 11 minutes. No error in the game's log.
- **r2, practice,** with a test client and the order to fight until the hull is below 40%: the weak pirate was beaten with 89% of the hull left.
  The ship ran from the strong one with 19%, and from three with 23% after destroying one. It was lost to the missiles. Without any answer
  it was lost to the strong one after 135 s. One run each. The save files were the same before and after.
- **r2, practice with a real AI** (Claude, through the MCP server, 2026-12-26), all shields full: it beat the strong pirate in 94 s with no hull
  damage, by an order to run below 60%. Against three it ran at 69% with two destroyed, let the shields recover, then turned back by its own
  decision and destroyed the third. 58% of the hull was left after 599 s. The missile fight was not flown by a real AI.
- **r2, ship care:** fuel, fine, repair and hyperdrive fuel in one question of $1,385.17, all done and paid. With too little money the repair was
  left out, and the question said so. The hyperdrive service was offered only when the last one was over a year ago (its date was faked).
- **r2, a whole mission by a real AI** (Claude, through the MCP server): accepted, flown to the Moon, cargo on board, refuelled, back to Mars
  High, paid $225. The check said 1.57 days and 59% fuel for the way there; it took 1.67 days and 64%.
- **r2, practice with a real AI, the other two fights:** the weak pirate was beaten in 79 s with 100% hull. From the pirate with missiles the ship ran
  at 47% hull and got away; it did not win.
- **ECM (B-106, 2026-12-28),** in the practice fight with four missiles. Before: it was never used, and the hull went down to 48%. After, in two fights: 7 of 8 missiles were
  stopped, one hit the shields, and the hull stayed at 100%. All fights with missiles above are from before this fix.
- **Several copies (B-096, 2026-12-28),** two hidden copies with one user folder: opened, closed and crashed in turn, one at the main menu, and a copy of r2 beside
  a new one. The copilot stayed with its copy, or listed them. The copilot of r2 still found the first copy. Not tried: with a real AI, and the storyteller.
- **r2, the tighter rules,** with a test client: it sold what it had bought and asked for the player's cargo, asked for each riskier order and for no safer one, and
  asked at the sixth mission. The sum was kept in a saved game, and the button set it to zero. A ship that was hit fled and docked, and the log had the fight.
- **Not tested:** the limit of ten stops when it is reached. Linux, Codex. Windows has no bridge yet.

**The watch (B-092, 2026-12-28), in hidden test copies**

| Test | Result |
| --- | --- |
| A harmless ship 65 km away at 1000x | 1x, the AI told. After its `time 1000x`, the same ship did not slow time down again |
| A ship beside the station where the flight began | No stop |
| A toll taker 8 km away at 10000x | 1x, before its two minutes were over. Escape started |
| The AI does not answer | 1000x again, seen after 96 s |
| The player at the controls at 1000x | 1x, and it stayed so until the player's side asked for 1000x |

## History

| When | What |
| --- | --- |
| 2027-01-01 | `AIBridge.lua` is split into smaller files (cs93). |
| 2026-12-31 | `pioneer_wait` tells only what has changed (B-374). |
| 2026-12-28 | Several copies of the game at the same time (B-096). |
| 2026-12-28 | ECM really works against missiles (B-106). |
| 2026-12-28 | r2: the watch for unknown ships (B-092). |
| 2026-12-26 | r2: the AI asks before it sells the player's cargo, takes a sixth mission or gives a riskier order, and has a limit in all. |
| 2026-12-26 | r2: the AI acts by itself up to a limit, `scan`, the captain's handbook, and a pilot of unknown skill in combat practice. |
| 2026-12-26 | r2: combat practice. ECM also before a program flies. |
| 2026-12-26 | r2: combat with `fight`, and an orbit beside a station counts as reached. |
| 2026-12-26 | r2: `station`, `deal`, `load_cargo`. |
| 2026-12-26 | First version. |
