---
name: interacting-with-the-game-event-based-programming
description: "The code examples seem to be outdated. I got this working:"
metadata:
  status: unmarked
  title: "Talk:Interacting with the game: Event-based programming"
  source: "https://wiki.pioneerspacesim.net/wiki/Talk:Interacting_with_the_game:_Event-based_programming"
  revision: 4113
  revised: 2021-09-23
  license: CC-BY-SA-3.0
---

# Talk:Interacting with the game: Event-based programming

The code examples seem to be outdated. I got this working:

``` lua
local Event = import("Event")
local Comms = import("Comms")

local welcome = function()  
    Comms.Message ("welcome to Pioneer!")
end

Event.Register("onEnterSystem", welcome)
```

-- I edited the page to reflect your findings. I also think the tutorial could provide a complete **Hello.lua** file.
