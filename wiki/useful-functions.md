---
name: useful-functions
description: "Timer: Defined in src/lua/LuaTimer.cpp and documented in https://pioneerspacesim.net/codedoc/files/lua/LuaTimer-cpp.html."
metadata:
  status: unmarked
  title: "Useful functions"
  source: "https://wiki.pioneerspacesim.net/wiki/Useful_functions"
  revision: 4585
  revised: 2024-07-21
  license: CC-BY-SA-3.0
---

# Useful functions

## Timers and Game Time

Timer: Defined in [src/lua/LuaTimer.cpp](https://github.com/pioneerspacesim/pioneer/blob/master/src/lua/LuaTimer.cpp) and documented in <https://pioneerspacesim.net/codedoc/files/lua/LuaTimer-cpp.html>.

``` lua
local Comms = require 'Comms'
local Game = require 'Game'
local Event = require 'Event'
local Timer = require 'Timer'

local onShipDocked = function (ship, station)
    if not ship:IsPlayer() then return end

    Timer:CallAt(Game.time+10, function ()
        Comms.Message("This one last shown will be", "Yoda")
    end)
    Timer:CallAt(Game.time+6, function ()
        Comms.Message("This one will be shown in the middle", "Obi-Wan")
    end)
    Timer:CallAt(Game.time+2, function ()
        Comms.Message("This one will be shown first", "Obi-Wan")
    end)
end

Event.Register("onShipDocked", onShipDocked)
```
