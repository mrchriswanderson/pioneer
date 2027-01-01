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
| **Status** | `LIVE-VERIFIED` in hidden games, for r4 |
| **Touches** | `data/pigui/views/mainmenu.lua`, `src/pigui/ModelSpinner.h`, `src/pigui/ModelSpinner.cpp`, `src/pigui/LuaModelSpinner.cpp`, `src/graphics/opengl/RenderStateCache.cpp` |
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
| Middle | The ship, turning. Drag to turn it, scroll to zoom. Below it: turn or stand still, landing gear, the scoop door when the ship has one, and the engines: one direction, or all one after the other |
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

`PiGui::ModelSpinner`, which already draws the ship in the ship market, gets seven small functions for Lua: `setBackground`, `setThrust`, `setThrusterColors`, `setAnimation`, `hasAnimation`, `hasTag` and `isTagInFront`. The other
screens do not call them, so they look as before. Everything else is in `ship-view.lua`.

**The background is opaque** in this view. Flames only add light, and on a transparent picture they left dark blocks around them. This needed a fix in `src/graphics/opengl/RenderStateCache.cpp`: the color for clearing the
screen went to OpenGL as 0 to 255 instead of 0 to 1, so every part of it above 0 became full.

**For somebody who makes a model:** a flame is as long as the scale of its thruster (4 for the main engines of the Coronatrix), and a moving part needs its own name in each level of detail, or it moves in only one of them.

**Found on the way:** the ship files name a place for each slot on the outside, but the models do not have all of them. Weapons, pylons and most missile bays have one. Utility slots, fuel scoops, turrets and the shuttle bay
have none. The view then says that the model does not show the place.

## 5. Next: parts that are visible on the hull (B-335, r5 proposed)

A draft. Nothing is built or decided.

1. **One model, one ship.** A small mining cannon, placed at the tag of a weapon slot of the starter ship, in this view. It shows how large a part must be, and which way each tag points.
2. **All cannons,** in the size of the slot. Then the missiles on their pylons, whose models exist (`data/models/weapons/missile`).
3. **In flight,** also on other ships. To solve: far-away ships, collisions (Proposed: a part has none), and a part that is gone after damage (B-290).
4. **Utility parts, scoops and turrets** need a place in each ship's model first.

One way (Proposed): the model takes a second model as a child of the tag, as `src/NavLights.cpp` does with the lights. A part then moves and turns with the ship by itself.

### 5.1 Scoops (Proposed)

Chris, 2026-12-30: "What do you think about the scoop design and that needing to be attached?" Everything below is Claude's proposal, nothing is decided or built.

**Today,** read in the code:

| Scoop | Its place on the ship | How it works |
| --- | --- | --- |
| **Cargo scoop** (`misc.cargo_scoop`) | None: no slot, no place on the hull. It is only an ability of the ship | Any part of the hull that touches a piece gently catches it (`Ship::OnCollision` in `src/Ship.cpp`, [cs52](cs52-real-rocks.md)) |
| **Fuel scoop** | A slot on the outside, in 19 ship files. No model has its tag | It fills while the ship flies nose first, fast enough, through dense enough gas (`src/Ship.cpp`). The place does not matter |

**Proposal: a scoop is a part at a fixed place on the hull,** and you can see it.

1. **The cargo scoop gets a mouth,** with a place, a direction and a size. Only a gentle piece that comes in there is caught. A piece that hits elsewhere bounces off, as a fast one does today.
2. **A ship without a mouth keeps today's rule,** so no ship and no saved game stops working. The new mining ship is the first with a real mouth. Others follow when their models have one.
3. **The fuel scoop is only drawn at its place.** Nose first already fits a scoop that opens to the front, so its rule stays.
4. **The autopilot must aim the mouth.** `AICmdCatch` (`src/ShipAICmdMine.cpp`) now flies the middle of the ship to the piece. It must turn the mouth to the piece and bring that place to it. This comes in the same
   change, or the AI could no longer mine with such a ship.
5. **The player needs help on the screen,** such as a mark for the mouth, because hitting one place by hand is harder than touching a rock with any side.

**To find out first:** how wide the mouth must be for the largest piece, whether a catch by hand is still fun, and what a mouth does when a rock is larger than it. **To decide:** whether the cargo scoop then needs a slot
on the outside, which today's ships do not have.

## 6. Tests

`CustomCodeBuildScripts/tests/ship-view.sh` presses the button in the main menu of a hidden game, and draws every ship with each of its slots chosen, all engines, the landing gear and the tour.

**2026-12-30, on a Mac:** `ship-view` passes with 27 ships and 555 slots, 103 of them with a place on the hull. `renderer`, `unit` and `lua-names` pass too. Pictures at 1280 x 720 of the Coronatrix, the Dropstar and the Xylophis
were looked at: rings, flames, landing gear and part cards are right.

**Not tested:** a click on a ring, the drag, the zoom, the list and the colors by hand, other sizes of the window, Windows and Linux, and the other tests with a game.

## History

| When | What |
| --- | --- |
| 2027-01-01 | Brought up to date with r4. |
| 2026-12-30 | First run in the game: opaque background, wider column for the parts, and the clear color fixed. |
| 2026-12-30 | A switch for the scoop door, for a model with the animation `scoop_door`. The first such ship is the Heterodon ([issue 305](https://github.com/mrchriswanderson/pioneer/issues/305)), which is not merged. |
| 2026-12-30 | Sec. 5.1, scoops, a proposal (Chris asked). |
| 2026-12-30 | First version (Chris). |
