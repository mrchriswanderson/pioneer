---
name: lua-console
description: "Equipment seem to have evolved a bit too much to be handled via the Lua Console. Old example:"
metadata:
  status: unmarked
  title: "Talk:Lua Console"
  source: "https://wiki.pioneerspacesim.net/wiki/Talk:Lua_Console"
  revision: 4786
  revised: 2026-06-21
  license: CC-BY-SA-3.0
---

# Talk:Lua Console

Equipment seem to have evolved a bit too much to be handled via the Lua Console. Old example:

- Add the specified amount of equipment or cargo to the players ship

&nbsp;

    require "Game".player:AddEquip("equip", amount)

Amount can be omitted, and cargo capacity applies. [Available equipment and cargo.](http://eatenbyagrue.org/f/pioneer/codedoc/files/LuaConstants-cpp.html#Constants.EquipType)
