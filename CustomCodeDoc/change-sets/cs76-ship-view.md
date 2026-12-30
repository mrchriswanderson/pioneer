---
name: cs76-ship-view
description: Change set cs76 -- "Ships and parts" in the main menu, a view of every ship with its engines, landing gear, paint, numbers and the parts that fit each slot, and the plan for parts that are visible on the hull. Read it before you change that view or the ship spinner.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-30
---

# cs76: ships and parts in the main menu

| | |
| --- | --- |
| **Change set** | cs76 |
| **Work item** | B-334, [issue 301](https://github.com/mrchriswanderson/pioneer/issues/301) |
| **Status** | `IN PROGRESS`. r4 (Proposed): merge it only after r3.2 is published |
| **Touches** | `data/pigui/views/mainmenu.lua`, `src/pigui/ModelSpinner.h`, `src/pigui/ModelSpinner.cpp`, `src/pigui/LuaModelSpinner.cpp` |
| **Files of ours** | `data/pigui/modules/ship-view.lua`, `data/lang/module-shipview/en.json`, `CustomCodeBuildScripts/tests/ship-view.sh` |
| **Related** | B-335, [issue 302](https://github.com/mrchriswanderson/pioneer/issues/302): parts that are visible on the hull, sec. 5 |

## 1. Why (Chris, 2026-12-30)

"Can we have a view in the main menu of the program to see the ship and run though all the parts that can be added on to the visual design link cannons and other items?  The opening page has a ship and rotates so much
the same." And: "How do we do the animation for the engines and other parts?"

## 2. What the player sees

A button **Ships and parts** in the main menu, above Options. It opens a large window:

| Where | What |
| --- | --- |
| Left | The ship, from a list or with `<` and `>`. Its class, numbers, colors and pattern |
| Middle | The ship, turning. Drag to turn it, scroll to zoom. Below it: turn or stand still, landing gear, and the engines: one direction, or all one after the other |
| Right | The slots of the ship. For the chosen one, the parts on sale that fit, with price, mass and numbers |

- **A ring on the hull marks each slot** that has a place in the model. The chosen one is yellow, with its name. A ring on the far side is dim. A click on a ring chooses the slot.
- **Go through all slots** stays three seconds at each slot, and then goes to the next ship.
- Prices and masses are those in this ship, because a few parts depend on its size. Parts that no shop sells are left out.
- It is only for looking. It buys nothing, and needs no running game.

## 3. How the ships move

- **Engines are not part of the drawing.** Each thruster in a model has a place, a direction and a color. The game says in which direction the ship pushes, and every thruster that pushes that way shows a flame. Its
  length follows the power, and it flickers with time (`src/scenegraph/Thruster.cpp`).
- **The landing gear is an animation in the model file,** made in a 3D program, with the name `gear_down`. The game only says how far it is, from 0 to 1. Each of the 27 ships has one.
- **Other moving parts** could work the same way: a turret that turns, a drill, or a door of a missile bay.

## 4. How it is built

`PiGui::ModelSpinner`, which already draws the ship in the ship market, gets six small functions for Lua: `setThrust`, `setThrusterColors`, `setAnimation`, `hasAnimation`, `hasTag` and `isTagInFront`. The other
screens do not call them, so they look as before. Everything else is in `ship-view.lua`.

**Found on the way:** the ship files name a place for each slot on the outside, but the models do not have all of them. Weapons, pylons and most missile bays have one. Utility slots, fuel scoops, turrets and the shuttle bay
have none. The view then says that the model does not show the place.

## 5. Next: parts that are visible on the hull (B-335, r5 proposed)

A draft. Nothing is built or decided.

1. **One model, one ship.** A small mining cannon, placed at the tag of a weapon slot of the starter ship, in this view. It shows how large a part must be, and which way each tag points.
2. **All cannons,** in the size of the slot. Then the missiles on their pylons, whose models exist (`data/models/weapons/missile`).
3. **In flight,** also on other ships. To solve: far-away ships, collisions (Proposed: a part has none), and a part that is gone after damage (B-290).
4. **Utility parts, scoops and turrets** need a place in each ship's model first.

One way (Proposed): the model takes a second model as a child of the tag, as `src/NavLights.cpp` does with the lights. A part then moves and turns with the ship by itself.

## 6. Tests

`CustomCodeBuildScripts/tests/ship-view.sh` presses the button in the main menu of a hidden game, and draws every ship with each of its slots chosen, all engines, the landing gear and the tour.

**Not run yet.**

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version (Chris). |
