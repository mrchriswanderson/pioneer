---
name: cs96-data-panel
description: Change set cs96 -- one panel for every object you click, on the flight screen and on the system map, with the same lines from one script. Read it before you change object-data.lua, object-panel.lua, the click on the radar or on the system map, or what a sensor lets the player know.
metadata:
  status: draft -- that there is one panel, that it can be moved, and the block "Weapons and defense" are decided by Chris; the rest is a proposal
  owner: Chris
  written: 2027-01-01
---

# cs96: one data panel for everything you click

| | |
| --- | --- |
| **Change set** | cs96 |
| **Work item** | B-389, [issue 405](https://github.com/mrchriswanderson/pioneer/issues/405). B-237. B-399, [issue 149](https://github.com/mrchriswanderson/pioneer/issues/149). For r4 |
| **Design** | [2026-12-31-radar-filter-and-target-panel.md](../2026-12-31-radar-filter-and-target-panel.md) sec. 4, [2026-12-29-sensor-parts.md](../2026-12-29-sensor-parts.md) sec. 5.5 |
| **Status** | `LIVE-VERIFIED` in hidden games, 2027-01-01. Not tested by hand |
| **Needs** | [cs08](cs08-scan-and-pilots.md), [cs14](cs14-mask.md), [cs52](cs52-real-rocks.md), [cs57](cs57-destination.md), [cs62](cs62-show-in-system-map.md) |
| **Touches** | `data/pigui/modules/system-view-ui.lua`, `data/pigui/modules/radar.lua`, `data/pigui/views/game.lua`. Removes `data/pigui/modules/flight-ui/target-scanner.lua` |
| **Files of ours** | `data/pigui/modules/object-data.lua`, `data/pigui/modules/object-panel.lua`, `data/modules/AIBridge/Scan.lua`, `data/modules/AIBridge/Window.lua`, `data/modules/PirateTypes/PirateTypes.lua`, `CustomCodeBuildScripts/tests/data-panel.sh` |

Chris, 2026-12-31: "When click on a dot on the map should see the panel for that dot." And: "can we make the panel moveable in the lower right?" For the map, 2026-12-30: "Can we have the ability to click on the info panel and get more details, like distance speed, mass".

## 1. What the player sees

- **A click on any object shows its panel:** ship, cloud, station, planet, moon, star, cargo, rock and missile. At the lower right of the flight screen, and at the upper left of the system map, with the same lines in the same order.
- **Every object in space:** name, kind, distance, relative speed, how fast it comes closer or moves away, and about how long our ship needs to reach it.
- **A ship:** type, orbit, size, and with a target scanner hyperdrive, mass, cargo, and the block "Weapons and defense". **A line says what is missing,** such as "Needs an advanced target scanner".
- **One line says why it is marked and how a ship stands toward you:** "Your combat target. It shot at you." The others are "It demands your cargo", "Your ally", "Police" and "Nothing hostile seen". A pirate who hides is not given away.
- **On the flight screen** the panel shows the target chosen last, by the player or by the AI copilot. It can be closed, and moved with the mouse. The place is kept in the settings of the game, as the distance to the nearest corner. A right click has "Back to the lower right".
- **It starts over the height and the position** that stand at the lower right near a planet, and ends under the window of the AI copilot. A longer list scrolls. So that there is room, that window now starts at the upper right. One that the player never moved goes there by itself.
- **Planets, moons, stars and stations have up to 17 more lines there,** behind a button "More", because all of them cover much of the view. The map always shows them. (Proposed)
- **Buttons:** "Fly there" and "Show in System Map". On the map "Set as target", which does what a click does on the flight screen, and "Fly there".
- **On the map** a click opens the panel also when it was closed, but not over the trade panel, which shows the selected station itself. Several things on one spot open a list with name, kind and distance. A double click still zooms in, so the list waits a third of a second.
- **On the radar** a dot can be hit within 10 pixels and not only 4. Only the nearest dot counts, and those on the same spot. A missile becomes the combat target, as in the window.

## 2. Where each value comes from

**The table `read` in `object-data.lua` is the only place that looks at the object itself.** The sensors of r4.4 change that table: a value that the ship does not know is nil, and the panel says "unknown". Hull, shields, guns, shield generators and missiles come from `Scan.look`, as for the AI copilot, so a mask deceives both.

`ObjectData.standing(ship)` is the one answer to "is it hostile?". The filter for hostile ships (B-279) needs the same.

## 3. Not in it

- The filter of the radar (B-388), and what the number behind a name counts (B-411).
- The same lines for the AI copilot (B-386).
- How old and how sure a value is: until the sensors come, all are of now. When the map shows another time, a line says so.

## 4. What an upstream merge could break

- **Upstream may change `target-scanner.lua`, which we removed.** Keep it removed, and take the change over into `object-data.lua`. If it comes back, two panels lie on each other.
- It may also change `getObjectData` in `system-view-ui.lua`. Its lines are in `systemBodyFacts` now.

## 5. Tests

`data-panel`, in a hidden game: each kind of object by a click on the radar and through the window, each level of scanner, the map, the list, and a moved panel after a restart.

**The first games showed what was wrong,** and it is repaired: "It shot at you" could never appear, the map always said that its values are "for now", and the panel lay over the height and the position, and under the window of the AI copilot.

**`gone-cloud` fails now and then:** in 2 of 26 runs with this change set the cloud was "not on the map, or behind something else", and in 0 of 8 without it. The cause is not found. The test puts the cloud at a random place, so a planet may lie in front of it.

## History

| When | What |
| --- | --- |
| 2027-01-01 | First version. |
| 2027-01-01 | The place over the height and the position, and what the first games showed. |
