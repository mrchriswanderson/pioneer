---
name: cs29-escape-pod
description: Change set cs29 -- the design of the escape pod. Losing the ship no longer ends the game. Read it before you change what happens when the player's ship is destroyed, or write a script that puts something on board.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs29: the escape pod

| | |
| --- | --- |
| **Change set** | cs29 |
| **Work item** | B-121 |
| **Status** | `LIVE-VERIFIED` in hidden test games, for r3.1. Not yet tried with a real AI |
| **Touches** | `src/Ship.cpp`, `src/Ship.h`, `src/Player.cpp`, `src/Player.h`, `src/lua/LuaPlayer.cpp`, `data/lang/ships/en.json`, `data/modules/BulkShips.lua`, and the missions: `data/modules/CargoRun/CargoRun.lua`, `data/modules/Taxi/Taxi.lua`, `data/modules/FindPerson/FindPerson.lua`, `data/modules/Scoop/Scoop.lua`, `data/modules/SearchRescue/SearchRescue.lua` |
| **Files of ours** | `data/modules/EscapePod/EscapePod.lua`, `data/lang/module-escapepod/en.json`, `data/ships/escape_pod.json`, `CustomCodeBuildScripts/tests/escape-pod.sh`, and small additions to the copilot, the Log Book, the story missions, the toll taker and the pirate types |
| **Related** | [Autosave](cs27-autosave.md), [the Log Book](cs19-log-book.md), [ships that vanish](cs24-ships-that-vanish.md) |

## 1. Why (Chris, 2026-12-29)

"Can we revisit how we can make this game maybe a little bit more enjoyable with a safety pod or something that we can get into?" Until now, losing the ship ended
the game, and only a saved game helped.

**Decided by Chris:** it comes in r3.1, a small release right after r3. The ship, its equipment and its cargo are lost, the money is not. Every ship always has a pod.
Insurance for the ship comes later (B-122).

## 2. What the player sees

1. The hull gives out, the ship explodes, and the pod drifts away with everybody on board. A window says what happens.
2. After about 8 seconds a ship answers the call for help. It comes from 4 to 5 km away and picks the pod up, after 75 seconds at the latest. **Go to the station now** skips the wait.
3. The player is at the nearest station with a simple ship. The window says what was kept and what was lost.

| Kept | Lost |
| --- | --- |
| Money, reputation, fines, the Log Book | The ship and its equipment |
| The AI captain: its memory, its orders, the permission to fly | The cargo |
| Missions that did not need the old ship | Missions with cargo or people on board |

**The new ship** is a Lunar Shuttle, the cheapest ship with a hyperdrive: full tanks, an autopilot, a radar, no weapon. Who lost a cheaper ship gets that type again, so nobody can
earn money by losing ships.

**The crew** comes along in the pod. The Lunar Shuttle holds one person, so hired crew leave at the station, alive and on good terms, and their contracts end. They can be met again.

**Passengers** are saved too. Their mission ends without pay, without a fine and without harm to the reputation.

## 3. The cases that need care

| Case | What happens |
| --- | --- |
| A system without a station that the new ship can use | The rescue ship jumps to the nearest system with one, up to 50 light years away, otherwise to Sol. That takes a day per light year, 2 to 60 days, so deadlines go on |
| Stations on worlds with too much pressure or gravity (over 12 m/s2) | They are skipped, because the simple ship could not leave again |
| All stations full | The player waits on board until a pad is free |
| Burning up, or a crash on a planet | The pod cannot be damaged. Near the ground no ship can come close, so a rescue crew comes by time and message only |
| A fight that goes on | Pirates and missiles lose their target, toll takers and raiders leave, and nobody can hurt the pod |
| Lost in the moment of a jump | The pod arrives in place of the ship, and calls there |
| Combat practice | No pod: a lost fight must end as lost |
| The copilot's program | It ends with "the ship is lost", and the AI is told where it is. The fight is in its log as lost |
| Autosave | Saves in the pod are allowed and go on from there. The game also saves at the station, as at each docking |
| Old saved games | They get a pod when they are loaded |

**Known limit:** a rescue within the system takes no game time, however far away the station is.

## 4. How it works

- **Engine.** `Ship::SavedByEscapePod` stands at both places where the hull runs out. When the player's ship has the property `escape_pod`, the engine sends `onPlayerShipLost`
  and not `onShipDestroyed`. So the player never counts as dead, and no script writes them or the crew off. Without our script there is no property, and the game ends as in upstream.
- **`Player::LaunchEscapePod`** makes the explosion, tells all other bodies that the ship is gone, and gives the same player body another ship type. The game holds on to the one player
  body in many places, so a new body would be a much larger change.
- **`EscapePod.lua`** does the rest, once per second. Its state is in the saved game.
- **Order.** Our script hears `onPlayerShipLost` first, then the missions, while the ship is still as it was. The pod starts with the next event, `onEscapePodLaunch`.
- **For a new mission script:** when something of the mission is on board, listen to `onPlayerShipLost` and end the mission there.
- **The pod's ship file has a place for thrusters.** Without one, the game's check of the ship files gives a warning, and the main menu shows a box about it.
- At the station the script sends `onShipDocked` and `onPlayerDocked` itself, because the engine does so only for a real landing.

## 5. Tests (2026-12-29, hidden test copies)

`escape-pod.sh` plays six games: a lost fight with cargo, a crew member and missions on board, the game that was saved in the pod, a saved game without the pod's property, a system without a
station, a fall on Mars, and combat practice. Each time it checks the ship, the station, the money, the missions and the Log Book. All six pass, and a real saved game from the r3 test version gets its pod too. The windows were checked in pictures.

**Not tested:** a full station, a very heavy or airless world as the only choice, a loss in the moment of a jump, and a loss with a real AI. A scripted
stand-in for the AI lost the ship while its autopilot program ran, stayed connected through the rescue, and flew the new ship out of the station.

## 6. The AI copilot in the pod (B-377, 2026-12-31)

In a test flight the ship was lost, the AI had paused the game, and nobody went on. Chris: "Need to have a way AI Copilot can take control." ([Issue 384](https://github.com/mrchriswanderson/pioneer/issues/384).)

- **`pioneer_status` has a part `escape_pod`:** the text of the window, and what can be done next. An AI that connects later sees it too.
- **`pioneer_distress` with `to_station`** does what the button **Go to the station now** does, and ends a pause. It needs "Let the AI fly".
- **Loading a saved game is not in it.** It comes in r4 with the check box "The AI may save and load", which starts off (B-289, Chris).
- The part `copilot` of `escape-pod.sh` plays it.

## 7. By choice

Since [cs98](cs98-abandon-and-black-box.md) the player can also leave a whole ship, with the button "Abandon ship" (B-304).

## 8. Later

- **B-122:** insurance for the ship.
- **B-123:** a pirate or a friend picks up the pod. An idea for the story releases.
