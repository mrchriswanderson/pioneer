---
name: 2026-12-31-radar-filter-and-target-panel
description: Design for r4 (B-388, B-389) -- a filter for what the radar shows, and the panel at the lower right of the flight screen for every object that was clicked, not only for ships. Read it before you change radar.lua or object-panel.lua.
metadata:
  status: draft -- Chris wants both; how they work is a proposal; the panel is built as cs96 (2027-01-01), the filter is not
  owner: Chris
  written: 2026-12-31
---

# A filter for the radar, and a panel for the object you click

**What this is.** The design for B-388 and B-389 in the [backlog](backlog.md): [issue 404](https://github.com/mrchriswanderson/pioneer/issues/404) and [issue 405](https://github.com/mrchriswanderson/pioneer/issues/405). The panel is built as [cs96](change-sets/cs96-data-panel.md), the filter is not. It was read in the code at `ab3b58daf`, and the map at `bcf2998e6`. Nothing was run.

**What Chris asked** (2026-12-31): "Is there a way to unselect items in the radar like departed hyperclouds?" And: "Also when I click on an object it does not pull up the left plane for that object meta data." Then, with a picture of the system map and the panel of a ship: "When click on a dot on the map should see the panel for that dot." Later, with a picture of the flight screen: "I was wrong about the ship card/panel when selecting a ship in the Ship view (Internal, External, Sidereal) as it does show the selected ship in the lower right." And: "I have a red icon on a ship, but the panel does not state anything. Does a scanner help to get more information. Also can we make the panel moveable in the lower right?"

## 1. Why the radar fills up

- **A hyperspace cloud stays for two days of game time**, also after its ship is long gone. So every ship that jumps leaves a dot.
- **Clouds and cargo have the same color** (`radarCloud` and `radarCargo` in the theme), so they cannot be told apart.
- **All departure clouds have the same name.** A click on several dots opens a list with equal lines.

## 2. The filter (Proposed)

- **A small filter button** beside the two buttons at the bottom left of the radar. It opens a list with a check mark for each kind: ships, stations, planets and moons, departure clouds, arrival clouds, cargo, rocks, rubbish, missiles.
- **Everything is on at first**, as today. The button has another color while something is hidden, so that nobody forgets it.
- **The choice is remembered**, also for the next game.
- **Always shown, whatever is chosen:** our targets, missiles that fly at us, and a ship that has attacked us.
- **Hidden dots cannot be clicked**, and the automatic zoom ignores them. The marks in space, through the window, stay.
- **Clouds get a color of their own.** In the list each cloud also has its distance.
- **The AI copilot sees as much as before.** It has its own list (`pioneer_radar`), which does not use the screen's filter. It is told what the captain has hidden, so that it does not talk about dots that are not there.

## 3. A click today

- **A click makes the object the target**, on the radar and in the window, and a second click lets it go.
- **For a ship there is a panel at the lower right of the flight screen:** name, type, hyperdrive, mass, cargo, whether the values are only what the ship reports, shields and hull. It needs a target scanner on board. It shows the target, so it does not matter whether the click was on the radar or in the window, or whether the AI copilot chose the ship.
- **For a hyperspace cloud** there is one at the same place, with a cloud analyzer on board.
- **Still missing there:** planets, moons, stars, stations, cargo, rocks and missiles have none. Without the scanner or the analyzer nothing shows, and nothing says what is missing. When the navigation target and the combat target are both ships, only the navigation target shows.
- **Red only means "your combat target".** It stands for the ship you selected, not for an enemy. The panel does not say so.
- **The advanced target scanner shows nothing more on the screen.** The panel only asks whether there is any target scanner. The advanced one also reads guns, shield generators and missiles, but only the AI gets them ([issue 149](https://github.com/mrchriswanderson/pioneer/issues/149)). It sees through a mask sooner, though, and that reaches the screen.
- **On the system map a click opens another panel,** at the upper left, and sets no target. So the one at the lower right does not change. "Set as target" in the menu of the right mouse button does that.
- **The panel of the system map** belongs to the button with the "i". For a ship: type, and with a target scanner hyperdrive, mass and cargo. For a planet, moon or star: mass, radius, temperature, pressure, gravity, orbit and population. For a station: orbit and tech level.
- **The rule is the same on the map and on the flight screen:** without a target scanner the map shows only the type of a ship. It does not say that a scanner would show more.

**Dots on the map that give no data today:**

| What | What happens |
| --- | --- |
| **Several things on one spot**, such as "Pontianak (20)" | A click takes only the main one. The others cannot be reached without zooming in |
| **A hyperspace cloud**, without a cloud analyzer | Only its name, and an empty panel |
| **L4, L5 and the triangles on an orbit** | They cannot be clicked |
| **Everything, while the "i" button is off** | The click selects, but no panel opens |
| **Cargo, rocks, missiles** | They are not on the map (B-239) |


**Does the click arrive?**

In the code it does, on the radar and in the window: nothing there drops it. Three things make it hard to notice or hit:

- **A dot on the radar must be hit within 4 pixels.**
- **Where dots lie on each other, a list opens** instead, and clouds all have the same name in it.
- **A missile that is clicked on the radar** becomes the navigation target and not the combat target, unlike in the window. That is a small bug.

## 4. The panel (Proposed)

**One panel for every dot:** on the radar, through the window and on the system map. **The one at the lower right of the flight screen is the base, and there it stands until the player moves it.** It learns the other kinds of objects, and no second one is built. The panel of the map stays at its place and gets the same lines in the same order. On the flight screen it shows the target that was chosen last, also when the AI copilot chose it, and goes away when the target is let go.

| Object | Always | More, with the right part on board |
| --- | --- | --- |
| **Every object** | Name, kind, distance, speed relative to us, how fast the distance closes | |
| **Ship** | Its type | Target scanner: hyperdrive, mass, cargo, hull, shields. The advanced one: guns, shield generators, missiles ([issue 149](https://github.com/mrchriswanderson/pioneer/issues/149)) |
| **Hyperspace cloud** | Arrival or departure | Cloud analyzer: ship type, mass, from or to which system, when |
| **Station** | Kind, the planet it belongs to, our landing bay, and the map's lines | |
| **Planet, moon, star** | Kind, and the map's lines | |
| **Cargo, rock** | What it is, and how many tons a rock has | |

- **It can be moved with the mouse.** The game remembers the place for the next time, as a distance to the nearest corner, so that it fits after the window gets another size. It cannot leave the window. A right click on it has "Back to the lower right".
- **One line says why it is marked and how the ship stands toward you,** such as "Your combat target. Nothing hostile seen." Other words for the second part: "It shot at you", "It demands your cargo", "Police", "Your ally". Only what the player can know: a pirate who hides is not given away.
- **The advanced target scanner** adds the block "Weapons and defense" with guns, shield generators and missiles. That layout is decided already ([issue 149](https://github.com/mrchriswanderson/pioneer/issues/149)). With the simple scanner the block says "Needs an advanced target scanner".
- **A line says what is missing**, such as "Needs a target scanner". So one sees what a better part would give. It says so on the map too.
- **A click always opens it**, also on the map while the "i" button is off.
- **Several things on one spot:** the click opens a list with name, kind and distance, and a choice in it opens the panel. On the map too.
- **On the map a click still sets no target.** The panel gets a button for that.
- **Two buttons:** fly there, and show it in the System Map.
- **The left side stays free** for Comms, the floating notices and the gauges.
- **A bigger area to click** on the radar, and the missile bug is fixed.
- **The AI copilot** gets the same data as values (B-386).

## 5. How to build it

1. **The filter** is one function in `data/pigui/modules/radar.lua`, used by the flat and the round radar, by the zoom and by the click. The choice is kept in the settings of the game, not in the saved game.
2. **The panel** is one script with the lines for each kind of object. It takes them over from `getObjectData` in `data/pigui/modules/system-view-ui.lua`, and from `data/pigui/modules/flight-ui/target-scanner.lua`, with the line about masks (cs14). Both places stay and draw these lines.
3. **The line about the other ship** takes its words from what our scripts know already: who hit us, toll takers, allies and the police. The filter for hostile ships (B-279) needs the same answer, so it is one function.
4. **With the sensors:** the lines for ships are the ones of the details view on the system map (B-237, [sensor parts](2026-12-29-sensor-parts.md) sec. 5.5). They come from the same script. Until the sensors are built, distance and speed are exact, as everywhere today.

**Done when:** in a hidden game, each kind can be hidden and shown again, a target stays, and the choice is there after a restart. And a click on each kind of object, on the radar and through the window, shows the panel with the right lines, with a target scanner, with the advanced one and without one. A panel that was moved is at the same place after a restart.

## History

| When | What |
| --- | --- |
| 2027-01-01 | Sec. 4 is built as [cs96](change-sets/cs96-data-panel.md). New there: a button to close the panel, and "More" for the long list of a planet. Sec. 3 tells how it was before. |
| 2026-12-31 | New: the panel can be moved, and it says what red means (Chris). What the advanced scanner adds. |
| 2026-12-31 | Corrected: the flight screen has the panel for ships already, at the lower right (Chris). It is the base and stays there, a proposal. |
| 2026-12-31 | The same panel on the map, the radar and the flight screen (Chris). |
| 2026-12-31 | First version (Chris). |
