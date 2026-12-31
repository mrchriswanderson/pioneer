---
name: change-sets
description: The register of every change we carry in upstream's files, and the rules for adding one. Read it before you edit an upstream file and at every upstream merge.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-25
---

# Change set register

**What this is.** Every change we carry in one of upstream's files. Check each upstream merge against it, because a merge
can undo a change without any error.

**The next number is cs76.** cs59 to cs63, cs72 and cs74 are on branches of their own. cs13 was not used here. cs28, cs31, cs43, cs44, cs46, cs48 to cs50, cs53, cs55 and cs57 are on branches of their own. Numbers are never used twice.

| # | Change set | Status | Document | Work item |
| --- | --- | --- | --- | --- |
| cs01 | The code compiles on a Mac | `COMMITTED` | [cs01-mac-build.md](cs01-mac-build.md) | none yet |
| cs02 | The game runs on a Mac's OpenGL 4.1 | `COMMITTED` | [cs02-mac-opengl41.md](cs02-mac-opengl41.md) | none yet |
| cs03 | A local web API for an AI copilot | `LIVE-VERIFIED` | [cs03-ai-bridge.md](cs03-ai-bridge.md) | none yet |
| cs04 | A waiting thread is always woken | `COMMITTED` | [cs04-task-graph-waiting.md](cs04-task-graph-waiting.md) | none yet |
| cs05 | The test suite | `COMMITTED` | [cs05-test-suite.md](cs05-test-suite.md) | none yet |
| cs06 | The version on the screen | `COMMITTED` | [cs06-version-on-screen.md](cs06-version-on-screen.md) | B-074 |
| cs07 | Missions with a story, and the agent that writes them | `LIVE-VERIFIED` | [cs07-story-missions.md](cs07-story-missions.md) | B-069 |
| cs08 | Scanning ships, pilots with different skill, the chance of winning | `COMMITTED` | [cs08-scan-and-pilots.md](cs08-scan-and-pilots.md) | B-072, B-075, B-076 |
| cs73 | The hull repair takes time, and a common script for the crew's work | `AWAITING REVIEW` | [cs73-hull-repair-takes-time.md](cs73-hull-repair-takes-time.md) | B-059 |
| cs71 | Crew live in passenger cabins when the seats are full | `AWAITING REVIEW` | [cs71-crew-in-cabins.md](cs71-crew-in-cabins.md) | B-322 |
| cs70 | The AI hires, tests and dismisses crew | `AWAITING REVIEW` | [cs70-ai-hires-crew.md](cs70-ai-hires-crew.md) | B-059 |
| cs75 | Damaged parts, and their repair | On a branch, seen to work in a hidden game | [cs75-repair-parts.md](cs75-repair-parts.md) | B-312 |
| cs67 | The crew fits a part without a yard | On a branch, seen to work in a hidden game | [cs67-fit-in-flight.md](cs67-fit-in-flight.md) | B-312 |
| cs66 | Fit a part from the hold, and keep the old one | On a branch, seen to work in a hidden game | [cs66-fit-from-the-hold.md](cs66-fit-from-the-hold.md) | B-312 |
| cs65 | Spare parts in the hold: buy, take out, sell | On a branch, seen to work in a hidden game | [cs65-parts-in-the-hold.md](cs65-parts-in-the-hold.md) | B-312 |
| cs64 | Keep your parts when you trade in your ship | On a branch, seen to work in a hidden game | [cs64-keep-parts.md](cs64-keep-parts.md) | B-309 |
| cs52 | Rocks with real weight | `LIVE-VERIFIED` | [cs52-real-rocks.md](cs52-real-rocks.md) | B-217 |
| cs51 | Mined pieces look like rocks | `LIVE-VERIFIED` | [cs51-mined-rocks.md](cs51-mined-rocks.md) | B-216 |
| cs58 | A game that is saved while a beam laser fires can be opened again | `AWAITING REVIEW` | [cs58-beam-saves.md](cs58-beam-saves.md) | B-262 |
| cs56 | How fast time runs, who set the speed, and why | `LIVE-VERIFIED` | [cs56-time-speed.md](cs56-time-speed.md) | B-249 |
| cs54 | A hyperspace cloud that is empty or gone does not stay selected on the system map | `AWAITING REVIEW` | [cs54-gone-cloud.md](cs54-gone-cloud.md) | B-243 |
| cs47 | Ships that are gone are taken off the lists of the scripts, and are not saved | `LIVE-VERIFIED` | [cs47-gone-ships.md](cs47-gone-ships.md) | B-203 |
| cs45 | The AI trades the ship for another one | `LIVE-VERIFIED` | [cs45-trade-ships.md](cs45-trade-ships.md) | B-182 |
| cs42 | A button on the bar at the top that opens the map with the ship in the middle | `LIVE-VERIFIED` | [cs42-find-my-ship-in-flight.md](cs42-find-my-ship-in-flight.md) | B-171 |
| cs41 | Star colors of our own | `LIVE-VERIFIED` | [cs41-star-colors.md](cs41-star-colors.md) | B-179 |
| cs29 | The escape pod: losing the ship no longer ends the game | `LIVE-VERIFIED` | [cs29-escape-pod.md](cs29-escape-pod.md) | B-121 |
| cs33 | A distress call for a ship without fuel | `LIVE-VERIFIED` | [cs33-distress-call.md](cs33-distress-call.md) | B-160 |
| cs30 | Everybody has an age | `LIVE-VERIFIED` | [cs30-age.md](cs30-age.md) | B-130 |
| cs40 | The AI sells, buys and swaps the parts of the ship | `LIVE-VERIFIED` | [cs40-ship-parts.md](cs40-ship-parts.md) | B-180 |
| cs39 | A README and a bug page of our own | `COMMITTED` | [cs39-our-readme.md](cs39-our-readme.md) | B-054 |
| cs38 | A button and a key that find the ship on the system map | `COMMITTED` | [cs38-find-my-ship.md](cs38-find-my-ship.md) | B-171 |
| cs37 | The AI sees what the radar screen shows | `LIVE-VERIFIED` | [cs37-ai-sees-radar.md](cs37-ai-sees-radar.md) | B-167 |
| cs36 | What the AI asks about, in five steps, up to full autonomy | `LIVE-VERIFIED` | [cs36-full-autonomy.md](cs36-full-autonomy.md) | B-165 |
| cs35 | The text size of the AI copilot window | `LIVE-VERIFIED` | [cs35-copilot-text-size.md](cs35-copilot-text-size.md) | B-164 |
| cs34 | The AI may take any mission, when the player allows it | `LIVE-VERIFIED` | [cs34-ai-takes-jobs.md](cs34-ai-takes-jobs.md) | B-163 |
| cs32 | The AI copilot mines asteroids | `LIVE-VERIFIED` | [cs32-ai-mining.md](cs32-ai-mining.md) | B-156 |
| cs27 | Autosave is on from the start, and saves every 5 minutes in flight | `LIVE-VERIFIED` | [cs27-autosave.md](cs27-autosave.md) | B-118, B-119 |
| cs26 | Pirates and allies, tuned for pilots who dodge | `COMMITTED` | [cs26-fight-tuning-2.md](cs26-fight-tuning-2.md) | B-114 |
| cs25 | Pilots that really dodge | `COMMITTED` | [cs25-fight-dodging.md](cs25-fight-dodging.md) | B-117 |
| cs22 | Fights are measured, and tuned | `COMMITTED` | [cs22-fight-tuning.md](cs22-fight-tuning.md) | B-114 |
| cs21 | The log of the game before is kept, and other ships do not fill the log. No crash when a script asks about hyperspace without a flight, and no error when the game closes during a jump | `LIVE-VERIFIED` | [cs21-game-log.md](cs21-game-log.md) | B-108, B-109, B-110 |
| cs23 | Turning from the real thrusters, with fuel | `COMMITTED` | [cs23-thruster-placement.md](cs23-thruster-placement.md) | B-111 |
| cs24 | The scripts hear about every ship that is destroyed | `LIVE-VERIFIED` | [cs24-ships-that-vanish.md](cs24-ships-that-vanish.md) | B-116 |
| cs19 | The Log Book, and the memory of the AI captain | `COMMITTED` | [cs19-log-book.md](cs19-log-book.md) | B-035, B-097 |
| cs20 | New kinds of story missions | `COMMITTED` | [cs20-new-story-missions.md](cs20-new-story-missions.md) | B-098 |
| cs16 | Ships turn like real ships | `COMMITTED` | [cs16-ship-turning.md](cs16-ship-turning.md) | B-093 |
| cs18 | Alliances: deals with a band of pirates | `COMMITTED` | [cs18-alliances.md](cs18-alliances.md) | B-079 |
| cs15 | What each group thinks of the player | `COMMITTED` | [cs15-standing.md](cs15-standing.md) | B-079 |
| cs14 | The mask, a device that deceives a scan | `COMMITTED` | [cs14-mask.md](cs14-mask.md) | B-077 |
| cs12 | The scavenger and the raiders, two types of pirates | `COMMITTED` | [cs12-pirate-types.md](cs12-pirate-types.md) | B-078 |
| cs17 | Head tracking is off until the player sets it up | `LIVE-VERIFIED` | [cs17-headtracking-off.md](cs17-headtracking-off.md) | B-094 |
| cs11 | Pirates who ask for cargo first, and dangerous missions | `LIVE-VERIFIED` | [cs11-danger-on-the-way.md](cs11-danger-on-the-way.md) | B-089, B-090 |
| cs10 | The AI copilot jumps to other stars | `LIVE-VERIFIED` | [cs10-star-jumps.md](cs10-star-jumps.md) | B-031 |
| cs09 | No crash when a beam laser outlives its ship | `COMMITTED` | [cs09-beam-crash.md](cs09-beam-crash.md) | B-081 |

## 1. Adding a change

1. Can a file of ours do the job? Then do that. Has upstream already fixed it in a later version? Then name that version
   to the operator instead.
2. Take the next number. Work on the branch `cs/<NN>-<slug>`.
3. Write `csNN-<slug>.md` in this folder: a summary table (change set, work item, status, files touched, related), then why,
   the design, the tests and the history. **Name each changed file with its full path.** `verify-fork.sh` looks for it.
4. Mark each spot in the code: `// FORK: csNN -- CustomCodeDoc/change-sets/csNN-<slug>.md`.
5. Add a guard for each spot in `CustomCodeBuildScripts/verify-fork.sh`, under `check_guards`.
6. Add the row above, a collision note in sec. 2, and a CHANGELOG entry.

## 2. Collision notes

What an upstream merge could break, per change set.

- **cs66:** when upstream changes what a shop allows in a place (`Outfitter:buildEquipmentList`, `EquipSet.CompatibleWithSlot`), compare `SpareParts.plan`.
- **cs65:** upstream plans to keep goods as a list with details in `CargoManager`, and to give parts a condition. Then see whether a part can be cargo there. A new button or list in the equipment shop needs a look at `holdMode`.
- **cs01:** upstream may add the same overloads, for instance by merging pioneerspacesim/pioneer#6286. The Mac build then
  stops at a function that is defined twice. Drop ours and retire cs01.
- **cs02:** a new `glBindVertexBuffer` or other call newer than OpenGL 4.1 in `src/graphics/opengl/` stops the Mac. A new shader
  needs `#include "attributes.glsl"`, and must use `PI_FRAGMENT_Z` in place of `gl_FragCoord.z`.
- **cs03:** upstream may change the start and the end of `src/Pi.cpp`, or the autopilot's Lua functions. Fly once after a merge. Every way
  to save must still go through `SaveGameManager::SaveGame`, or combat practice can replace a save of the player.
- **cs04:** upstream may fix the same in `TaskGraph`. The two tests in `src/test/TestTaskGraphWaiting.cpp` must pass; then drop ours.
- **cs05:** upstream may change how `src/Pi.cpp` starts the renderer. `HiddenWindow` must keep working, or a test shows a window.
- **cs16:** upstream may change how `src/ship/Propulsion.cpp` turns a ship, the fight in `AICmdKill`, or `angular_thrust` in the ship files. Then measure the times again.
- **cs23:** upstream may change `src/Missile.cpp`, `AICmdKamikaze`, the fuel in `Propulsion`, the missile files, or the thrusters of a ship model. Then measure the times again, and fire missiles.
- **cs41:** upstream may change `GenerateStarColor` in `src/galaxy/SystemBody.cpp`. Keep ours: the old function has no clear license.
- **cs39:** upstream's `README.md` conflicts with ours. Keep ours, and look for a new license or rule in theirs. Leave upstream's `bug_report.md` out.
- **cs07:** upstream may change `Mission`, `MissionUtils`, `Character` or the calls of a station's board. Then accept and finish one errand after a merge.

- **cs08:** upstream may give pilots a skill of its own ("should come from AI stats" in `src/ShipAICmd.cpp`). Then set theirs in place of ours. It may also
  rename the `Make...` functions of `ShipBuilder.lua`: then all pilots are alike again, without an error.
- **cs09:** upstream may fix the same line in `src/Beam.cpp`. Then drop ours.
- **cs58:** upstream may give the beam a type of its own (pioneerspacesim/pioneer#6496). Take it, and keep our check in `Body::FromJson`: saved games from before still need it. Then run the test `beam-saves`.
- **cs17:** upstream may add a switch for head tracking, or change the lines in `src/ship/ShipViewController.cpp`. Then drop ours, or move it.
- **cs11:** upstream may change the line in `data/modules/Pirates.lua` where a waiting pirate attacks. Then no toll taker comes by itself, without an error.
- **cs12:** the same line, and the one in `onShipHit` where a hit pirate attacks. Then no scavenger and no raiders come by themselves, or they fight on when they should run.
- **cs15:** the same line in `data/modules/Pirates.lua` as cs11 and cs12. Then enemies no longer attack on sight. Upstream may also rename `GenericPirate` or the `Make...` functions of
  `ShipBuilder.lua`: then no pirate has a band, and all are strangers, without an error.
- **cs29:** upstream may change how a ship dies: `Ship::OnDamage`, `Ship::DoDamage` and `SetShipType`. Our call must stand before `onShipDestroyed` at both places. A new mission script from
  upstream needs a listener for `onPlayerShipLost` when it puts something on board.
- **cs30:** upstream may change `New`, `Clone`, `Unserialize` or the start of a game in `data/libs/Character.lua`. Then somebody could have no age, and the crew list shows "nil". Upstream may also
  give characters an age itself. Then drop ours, and take over the birth dates in saved games.
- **cs27:** upstream may give `EnableAutosave` a default, or save on time itself. Then drop ours. It may also rename the `_autosave` files: see `newest` in `data/modules/LogBook/Saves.lua`.
- **cs32:** upstream may add an autopilot command of its own at the end of `CmdName` in `src/ShipAICmd.h`. The number is in saved games, so ours must then move behind it. It may also change
  `Projectile::StaticUpdate`, `AICmdKamikaze`, which catches the pieces, or the groups of `GunManager`. Then run the test `mining`.
- **cs37:** upstream may change how far the radar or the labels in space reach. `verify-fork.sh` then fails: take the new numbers into `Sensors.lua`.
- **cs56:** upstream may change the buttons in `time-window.lua`, or show the speed itself: then drop ours. It may also change the distances in `Game::UpdateTimeAccel`: take the new ones into `time-info.lua`. Then run the test `time-speed`.
- **cs42:** upstream may add a button to the bar in `fx-window.lua`. Then the count in `numButtons` must be right again, or the last button is cut off. Then run the test `find-my-ship`.
- **cs38:** upstream may change how `SystemView::Update` sets the system, or split the atlas from `SystemMapViewport` (a FIXME there says so). It may also take the key H on the map, or add such a
  button itself: then drop ours. Then run the test `find-my-ship`.
- **cs51:** upstream may change `MiningLaserSpawnTastyStuff` in `src/Projectile.cpp` and `src/Beam.cpp`, or merge the two. The piece must still come from `MinedPiece`. Then run the test `mined-rocks`.
- **cs52:** upstream may change the catch in `Ship::OnCollision`, the mass in `CargoBody`, or how a `ModelBody` moves its shape. Then run the tests `real-rocks` and `ai-rocks`.
- **cs51:** upstream may change `MiningLaserSpawnTastyStuff` in `src/Projectile.cpp` and `src/Beam.cpp`, or merge the two. The piece must still come from `MinedPiece::Make`. Then run the test `mined-rocks`.
- **cs54:** upstream may fix the same in `SystemView::Update` or in `getObjectData` of `system-view-ui.lua`. Then drop ours. Then run the test `gone-cloud`.
- **cs47:** upstream may change how `data/modules/PolicePatrol/PolicePatrol.lua` keeps its `target`. If it drops one that is gone itself, drop ours. Then run the test `gone-ships`.
- **cs75:** upstream plans to give parts a condition of their own, shown in `Stats.lua`. Then see whether `PartHealth.lua` can use it. A new layout of `06-shipRepairs.lua` must keep `drawPartRepair`.
- **cs73:** upstream may change `ATTEMPT_TO_REPAIR_HULL` in `05-crew.lua`. We have removed it. Take a new rule into `HullRepair.lua`, then run the tests `crew-work` and `crew`.
- **cs71:** upstream may give crew cabins of their own (pioneerspacesim/pioneer#6017), or change `Enroll`, `Dismiss` or `HasCorrectCrew` in `data/libs/Ship.lua`. If it has crew in cabins, drop ours. Then run the test `crew`.
- **cs70:** upstream may change the window of the crew advert in `CrewContracts.lua`, or `dismissButton` in `05-crew.lua`. Take the new rule into the functions of `Hiring`, because the AI uses them too. Then run the test `crew`.
- **cs64:** `buyShip` in `04-shipMarket.lua` calls `ShipTrade` in three places. Compare them when upstream changes how the new ship gets its parts.
- **cs45:** nothing of upstream is touched, but `Ships.lua` repeats the rules of the ship market. Compare it with `buyShip` and `tradeInValue` in `04-shipMarket.lua` after a merge.
- **cs40:** nothing of upstream is touched, but `Parts.lua` repeats the rules of the shop. Compare it with `equipment-outfitter.lua` and `ship-equipment.lua` after a merge.
- **cs36:** upstream may change `placeAdvert` in `data/modules/Scoop/Scoop.lua`. Then the AI pays for a tip without a question again, without an error.
- **cs35:** it changes none of upstream's files. It needs `ui.withFont` with any size, and `Engine.SettingsGetInt`, `SettingsSetInt` and `SaveSettings`.
- **cs34:** nothing. It touches no file of upstream.
- **cs26:** nothing. It touches no file of upstream.
- **cs25:** upstream may repair `AICmdKill` itself, or change `BeginAISequentialThrusters`. Then compare both with the same fights, and keep the better one.
- **cs22:** upstream may let scripts set a ship's shields. Then use that and drop `SetPercentShields`. After any change of fights, run `measure-fights.sh`.
- **cs24:** upstream may change `Ship::DoDamage` in `src/Ship.cpp`, or send `onShipDestroyed` there itself. Then drop ours, or the event comes twice.
- **cs19:** upstream may change `FlightLogEntry.Custom`, how the flight log is saved, or the Continue button in `data/pigui/views/mainmenu.lua`. The author of a note must stay the last
  field. If `Mission.Remove` or `PlayerState.AddMoney` changes, missions show the wrong pay, without an error.
  In `src/lua/LuaSerializer.cpp`, a table entry without a key must be skipped at loading, or some saved games stop at "table index is nil".
- **cs18:** it changes none of upstream's files. It needs `onShipHit` with the attacker, and `MakeShipNear` of `ShipBuilder.lua`.
- **cs21:** upstream may open its log elsewhere than in `Pi::App::OnStartup`, or keep an older log itself. Then move our line in `src/Pi.cpp`, or drop it. It may also
  fix `l_game_in_hyperspace` in `src/lua/LuaGame.cpp`, or `destroySystem` in `data/libs/SpaceStation.lua`: then drop ours.
- **cs20:** it changes none of upstream's files. It needs `Passengers.lua`, and `TravelTime` of `MissionUtils.lua`.
- **cs14:** upstream may change `displayTargetScannerFor` in `data/pigui/modules/flight-ui/target-scanner.lua`. The panel must read `Scan.look`, or it shows the truth behind every mask.
  A new screen that reads another ship's hull or shields must do the same. It may also rename the `Make...` functions of `ShipBuilder.lua`: then no pirate wears one.

## History

| When | What |
| --- | --- |
| 2026-12-30 | cs65 and cs66, spare parts in the hold. |
| 2026-12-30 | cs64, first the design, then the code. |
| 2026-12-30 | cs51, cs52. |
| 2026-12-30 | cs51. |
| 2026-12-30 | cs58. |
| 2026-12-30 | cs56. |
| 2026-12-29 | cs47. |
| 2026-12-29 | cs45. |
| 2026-12-29 | cs42. |
| 2026-12-29 | cs29. |
| 2026-12-29 | cs30. |
| 2026-12-29 | cs37. |
| 2026-12-29 | cs38. |
| 2026-12-29 | cs40. |
| 2026-12-29 | cs36. |
| 2026-12-29 | cs35. |
| 2026-12-29 | cs34. |
| 2026-12-29 | cs32. |
| 2026-12-29 | cs27. |
| 2026-12-28 | cs26. |
| 2026-12-28 | cs25. |
| 2026-12-28 | cs22. |
| 2026-12-28 | cs21. |
| 2026-12-28 | cs23. |
| 2026-12-28 | cs24. |
| 2026-12-28 | cs19. |
| 2026-12-28 | cs20. |
| 2026-12-28 | cs16. |
| 2026-12-28 | cs18. |
| 2026-12-28 | cs15. |
| 2026-12-28 | cs14. |
| 2026-12-28 | cs12. |
| 2026-12-28 | cs17. |
| 2026-12-26 | cs11. |
| 2026-12-26 | cs10. |
| 2026-12-26 | cs08 and cs09. |
| 2026-12-26 | cs07. |
| 2026-12-26 | cs06. cs03 with r2. |
| 2026-12-26 | cs03. |
| 2026-12-25 | cs04 and cs05. |
| 2026-12-25 | First version, with cs01 and cs02. |
