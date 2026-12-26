---
name: introduction-to-mission-scripting
description: "Pioneer is extensible through the Lua scripting language. This document is intended to take the reader through the basics of coding up a mission for Pioneer, with working..."
metadata:
  status: unmarked
  title: "Introduction to Mission Scripting"
  source: "https://wiki.pioneerspacesim.net/wiki/Introduction_to_Mission_Scripting"
  revision: 4727
  revised: 2025-03-21
  license: CC-BY-SA-3.0
---

# Introduction to Mission Scripting

Pioneer is extensible through the Lua scripting language. This document is intended to take the reader through the basics of coding up a mission for Pioneer, with working examples. The assumption is made that the reader is already aware of basic programming concepts, and in particular has some knowledge of the Lua programming language.

If you are not familiar with Lua, the [lua-users wiki: Learning Lua](http://lua-users.org/wiki/LearningLua) page is a good place to start, or read ["learn lua in 15 minutes"](http://tylerneylon.com/a/learn-lua/). Also the first edition of Programming in Lua by Roberto Ierusalimschy (the coder behind Lua) is available online [here](https://lua.org/pil/contents.html).

## Pioneer's Lua environment

Pioneer contains a full Lua interpreter. There are three instances of the interpreter; one for defining models, one for defining the galaxy, and one for writing mission scripts. This document is focused exclusively on the latter of the three.

When Pioneer is started, the universe is generated. After the universe is generated, Pioneer traverses the data/libs directory and all subdirectories, looking for files ending in the `.lua` extension. Each of these files is loaded into the interpreter and run. After these are run, Pioneer traverses the data/modules directory and does exactly the same thing. After this, the main menu is shown, and the player can begin a game.

The order in which the Lua scripts are loaded and run is not strictly defined, other than the fact that scripts in the **data/libs** directory will be executed before scripts in the **data/modules** directory.

Any globally defined functions or variables defined in those scripts will be available to any other scripts. We recommend that any functions or variables not explicitly intended for use by other scripts be declared with the `local` keyword, which will make them available only within the scope of the current file.

Chapters:

- [Interacting with the game: Event-based programming](interacting-with-the-game-event-based-programming.md)
- [Strings and translation](strings-and-translation.md)
- [Interacting with the player: BBS forms](interacting-with-the-player-bbs-forms.md)
- [Missions and the mission list](missions-and-the-mission-list.md)
- [Missions and NPC Interaction](missions-and-npc-interaction.md)
- [Surviving a reload](surviving-a-reload.md)
