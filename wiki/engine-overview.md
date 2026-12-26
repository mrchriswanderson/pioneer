---
name: engine-overview
description: "This page details the inner workings of the game's engine, and various high-level looks at the gameplay systems."
metadata:
  status: unmarked
  title: "Engine Overview"
  source: "https://wiki.pioneerspacesim.net/wiki/Engine_Overview"
  revision: 4398
  revised: 2023-01-02
  license: CC-BY-SA-3.0
---

# Engine Overview

This page details the inner workings of the game's engine, and various high-level looks at the gameplay systems.

## Rendering

For information about the game's rendering system, see [Fluffyfreak's post](https://forum.pioneerspacesim.net/viewtopic.php?f=3&t=489).

## Input

![The engine's input system, as seen from application code.](https://wiki.pioneerspacesim.net/images/d/dc/Input_system.svg)  
*The engine's input system, as seen from application code.*

TODO: details on input, including binding axes / actions, reading input, and how to add a new input method

## Lua Engine

TODO: describe the state of the lua runtime, including sandboxing, core imports, and binding *your* code to Lua.

## Models and Textures

TODO: merge the engine-specific parts of the wiki here, provide a technical overview of the scenegraph system.

## Ships

![A ship, as represented in code.](https://wiki.pioneerspacesim.net/images/6/64/Ship_systems.svg)  
*A ship, as represented in code.*

TODO: information about how a ship (should) work, describe the damage model, the equipment model, the hardpoint system, etc.
