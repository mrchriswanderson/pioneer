---
name: strings-and-translation
description: "Recommended reading: Pioneer translators wikipage"
metadata:
  status: unmarked
  title: "Strings and translation"
  source: "https://wiki.pioneerspacesim.net/wiki/Strings_and_translation"
  revision: 4777
  revised: 2026-05-28
  license: CC-BY-SA-3.0
---

# Strings and translation

## Internationalization

Recommended reading: [Pioneer translators wikipage](https://dev.pioneerspacesim.net/contribute/translations)

It is important that scripters are familiar with the translation system. In the previous example **hello_world.lua** used strings directly like `print("Hello, World!")`. In order for Pioneer to be translated we instead use tokens and calls on the `'Lang'` module to substitute it for the string in the chosen language. The translated strings are stored together with their 'key' in json format, one language per file that are kept in the [data/lang/](https://github.com/pioneerspacesim/pioneer/tree/master/data/lang) directory. If the script file in which they are used is from the **data/modules** directory they have names starting with **module-** and ending with the name of the module written in one word, in small caps, and with the '.lua' ending omitted. The final translation from English to other languages is done on Pioneer's project page at [Transifex](https://www.transifex.com/pioneer/pioneer/), a dedicated online translation tool. The translations are committed to the pioneer/master branch on GitHub by a bot and are not to be edited manually apart from the **en.json** files.

## Translating strings

Below is a minimal example with one string added into the translation system. It takes two files, one in **data/modules** and one in **data/lang/module-hello**. The print statement isn't wrapped in a function so it will be executed when the **hello.lua** is being parsed on startup. You will have to scroll through the command-line history to find it interleaved with the other output.

**data/modules/hello.lua**.

``` lua
local Lang = require 'Lang'
local l = Lang.GetResource("module-hello")

print(l.HELLO)
```

And a corresponding file containing the translated string, and a description field shown to the translator, giving the context.

**data/lang/module-hello/en.json**

    {
        "HELLO": {
            "description": "A classic message.",
            "message": "Hello World!"
        }
    }

In short, any script containing strings that needs translation needs to load the `'Lang'` module:

``` lua
local Lang = require 'Lang'
```

Then load the translation resource they want to use in their module, often just named `'l'` as in:

``` lua
local l = Lang.GetResource("module-hello")
```

You may load more than one translation resource in your script but they will need to have unique names:

``` lua
local lh = Lang.GetResource("module-hello")
local lg = Lang.GetResource("module-goodbye")
```

## Working with strings

Recommended chapters from [Programming in Lua (first edition)](https://www.lua.org/pil/contents.html)  
[2.4 – Strings](https://www.lua.org/pil/2.4.html)  
[3.4 – Concatenation](https://www.lua.org/pil/3.4.html)  
[20 – The String Library](https://www.lua.org/pil/20.html)  
And from the [Lua 5.2 Reference Manual](https://www.lua.org/manual/5.2/)  
[6.4 – String Manipulation](https://www.lua.org/manual/5.2/manual.html#6.4)  

### Concatenation

Instead of serving ready made sentences we can stitch them together with the Lua string concatenation operator `..`. The following codelines result in the same output.

    print("Hello Clarice!")
    print("Hello" .. " " .. "Clarice!")

This could be created by the more generic:

``` lua
local Comms = require 'Comms'
local Event = require 'Event'
local Game = require 'Game'
local NameGen = require 'NameGen'

local GREETING = 'Hello'
local FBIAGENT = NameGen.Surname()

local onShipDocked = function (ship)
    if ship == Game.player then
        Comms.Message(GREETING .. ' ' .. FBIAGENT .. '!')
    end
end

Event.Register("onShipDocked", onShipDocked)
```

The `..` operator is used all over the codebase. Try a search for its occurrence. On Linux I would do `grep -R " \.\. " data/modules/ data/libs/ data/pigui/` and that will render a lot of output.

### Token concatenation

You concatenate strings but you also concatenate the string tokens. In the example below from **[DonateToCranks.lua](https://github.com/pioneerspacesim/pioneer/blob/b7a84a69803e17d9a47fbf9808fd012dfe1ac274/data/modules/DonateToCranks/DonateToCranks.lua#L14-L21)** we see the table `flavours` being populated by strings from **[data/lang/module-donatetocranks/en.lua](https://github.com/pioneerspacesim/pioneer/blob/b7a84a69803e17d9a47fbf9808fd012dfe1ac274/data/lang/module-donatetocranks/en.json)**

``` lua
local flavours = {}
for i = 0,9 do
    table.insert(flavours, {
        title     = l["FLAVOUR_" .. i .. "_ADTITLE"],
        desc      = l["FLAVOUR_" .. i .. "_DESC"],
        message   = l["FLAVOUR_" .. i .. "_MESSAGE"],
    })
end
```

The first string in the table is given the value of `l[FLAVOUR_" .. i .. "_ADTITLE]` is concatenated to `l[FLAVOUR_0_ADTITLE]` which corresponds to the first string in the language module which is seen below.

    {
      "FLAVOUR_0_ADTITLE": {
        "description": "",
        "message": "DONATE!"
      },
      "FLAVOUR_0_DESC": {
        "description": "",
        "message": "The Church of The Celestial Flying Spaghetti Monster needs YOUR money to spread the word of god."
      },
      "FLAVOUR_0_MESSAGE": {
        "description": "",
        "message": "Please select an amount to donate to the Church of the Celestial Flying Spaghetti Monster."
      },
      "FLAVOUR_1_ADTITLE": {
        "description": "",
        "message": "DONATE"
      },

      ...

### Lua Standard Library - String manipulation

I would start to search the **data/** register for **'string'** . to get a feeling for how it's used. Again on Linux i would use the 'grep' command. `grep -R "string\." data/`. You will see that the two most frequently used functions is `string.format()`, which is a part of the lua standard library, and `string.interp()`, which is a Pioneer global function residing in **data/libs/autoload.lua**, and is described in the next paragraph about [String variables](#string-variables).

Some examples from the Lua standard library:

    Comms.Message(string.lower('wHaT cAsE sHoULd I usE?'))

We also have extended the string class with our own Pioneer mods. **string.scase** Will capitalize the first letter in every sentence in a string. As we will see later a string can contain variables. If a string variable is both a word and is used anywhere in a sentence, then we need to be able to capitalize it on the fly if it is used as the first word.

    string.scase("a sentence. another sentence.")

Would return: "A sentence. Another sentence."

    Comms.Message(string.scase(string.lower('wHaT cAsE sHoULd I usE? AnY casE yoU waNT!')))

Back to the standard library. Maybe not the most easy function to fit into Pioneer, but it's there:

    Comms.Message('Today is opposite day!')
    Comms.Message(string.reverse('No, today is not opposite day!'))

A more complex example from **[data/pigui/modules/hyperjump-planner.lua](https://github.com/pioneerspacesim/pioneer/blob/646f13acb76ab6ff3e407258c598e9e4012f5008/data/pigui/modules/hyperjump-planner.lua#L141)**  
Here `string.format("%.2f", distance)` is used to set the number of decimals in the jump to two. The units are translatable but the system name isn't (jump_sys.name). **lc** is used as the short name for the **core** translation resource.

    textLine = jumpIndex ..": ".. jump_sys.name .. " (" .. string.format("%.2f", distance) .. lc.UNIT_LY .. " - " .. fuel .. lc.UNIT_TONNES..")"

Here is what the final formatted text looks like (right side, two selected jump routes):  
![Hyperjumpplanner](https://wiki.pioneerspacesim.net/images/9/95/Hyperjumpplanner.png)

### PiGUI - Format

Pioneer has it's own set of formatting functions accessible through PiGUI, our UI. Some of it is realised on the C++ side and described in codedoc [here](https://codedoc.pioneerspacesim.net/#CClass:Format). Most of the functions, however, are strictly Lua and reside in [data/pigui/libs/text.lua](https://github.com/pioneerspacesim/pioneer/blob/5c7b2af87913a7106b69140966578c12e8c9180a/data/pigui/libs/text.lua#L146-L385). You access the functions with **require** and make sure that **PiGUI** is in the scope.

``` lua
local ui = require 'pigui'
local Format = require 'Format'
```

Here is an example from the System overview. The table to the right is relying heavily on the Format functions. ![Systemoverview](https://wiki.pioneerspacesim.net/images/3/3c/Systemoverview.png)

The code responsible for the table is here in [data/pigui/modules/system-view-ui.lua](https://github.com/pioneerspacesim/pioneer/blob/5c7b2af87913a7106b69140966578c12e8c9180a/data/pigui/modules/system-view-ui.lua#L811-L840) with an excerpt showed below. The examples below take 1 or two arguments and the lines ending with 'or nil' is what makes the System overview info window omit values that don't apply to the selected system body.

    ...
    { name = lc.ESCAPE_VELOCITY, icon = icons.body_radius,
        value = (not starport) and ui.Format.Speed(body.escapeVelocity , true) or nil },
    { name = lc.MEAN_DENSITY, icon = icons.body_radius,
        value = (not starport) and ui.Format.Mass(body.meanDensity).."/m³" or nil },
    { name = lc.ORBITAL_PERIOD, icon = icons.body_orbit_period,
        value = op and op > 0 and ui.Format.Duration(op, 2) or nil },
    { name = lc.DAY_LENGTH, icon = icons.body_day_length,
        value = rp > 0 and ui.Format.Duration(rp, 2) or nil },
    ...

## String variables

When you want a string to present variable data such as numbers and names you use the `interp()` function. `interp()` accepts a table '{}' and the corresponding keys are then embedded in the translated strings enclosed by curly brackets '{}'.

Using '**module-stationrefuelling'** we can do:

    print(l.WELCOME_TO_STATION_FEE_DEDUCTED:interp({station = 'JFK', fee = 50}))

Example from the actual StationRefuelling module:

**data/modules/StationRefuelling/**

    Comms.Message(l.WELCOME_TO_STATION_FEE_DEDUCTED:interp({station = station.label,fee = Format.Money(fee)}))

**data/lang/module-stationrefuelling/en.json**

    "WELCOME_TO_STATION_FEE_DEDUCTED": {
        "description": "Station welcome message, ground station landing",
        "message": "Welcome to {station}. Your landing fee of {fee} has been deducted."
    }

**data/lang/module-stationrefuelling/it.json**

    "WELCOME_TO_STATION_FEE_DEDUCTED": {
        "description": "Station welcome message, ground station landing",
        "message": "Benvenuti a {station}. Vi è stata dedotta una tassa di atterraggio di {fee}."
    }

## Mission flavours

A script can define a mission and then place many instances of it onto many bulletin boards. A script that introduces many instances in the game should provide some variety; it would harm immersion if, for examle, all delivery missions were worded identically. The easiest way to achieve multiple versions, or "flavours", is by just making a number of different strings and then choosing between them with a simple random function. This is how the [deny](https://github.com/pioneerspacesim/pioneer/blob/da538b07538962a5473cf02e1da0d9b615698772/data/lang/module-deliverpackage/en.json#L18:L48) and [pirate taunt](https://github.com/pioneerspacesim/pioneer/blob/da538b07538962a5473cf02e1da0d9b615698772/data/lang/module-deliverpackage/en.json#L282:L320) messages are done in the DeliverPackage module.

**data/modules/DeliverPackage/DeliverPackage.lua**

``` lua
local num_deny = 8

        ...

if not qualified then
    local introtext = l["DENY_"..Engine.rand:Integer(1,num_deny)-1]
        form:SetMessage(introtext)
    return
end
```

**data/lang/module-deliverpackage/en.json**

    "DENY_0": {
        "description": "",
        "message": "I'm sorry, but I don't think I can trust you with this delivery."
    },
    "DENY_1": {
        "description": "",
        "message": "Come back when you have some qualifications."

            ...

    "DENY_7": {
        "description": "",
        "message": "I'm not willing to risk this delivery on someone without any qualifications like you."

You don't have to use a string variable that has been passed to the translation file. The pirate taunts, for example, have access to the clients name and the destination of the package but this information is only used in some of the strings.

    "PIRATE_TAUNTS_7": {
        "description": "",
        "message": "That package isn't going to reach its destination today."
    },
    "PIRATE_TAUNTS_8": {
        "description": "",
        "message": "You're not getting to {location} today!"

Another way to add variation is to have a table of strings that are variations of a theme, a flavour. In the example below, again from the DeliverPackage module, you have two of the lines from **FLAVOUR_0** AND **FLAVOUR_1** compared.

    "FLAVOUR_0_ADTEXT": {
        "description": "",
        "message": "GOING TO the {system} system? Money paid for delivery of a small package."
    },
    "FLAVOUR_0_FAILUREMSG": {
        "description": "",
        "message": "Unacceptable! You took forever over that delivery. I'm not willing to pay you."

            ...

    "FLAVOUR_1_ADTEXT": {
        "description": "",
        "message": "WANTED. Delivery of a package to the {system} system."
    },
    "FLAVOUR_1_FAILUREMSG": {
        "description": "",
        "message": "I'm frustrated by the late delivery of my package, and I refuse to pay you."

There are ten flavours in DeliverPackage of five strings each, each forming a short story line. They are static in that you only see lines from within the same flavour. You know what lines will follow if you accept the mission and after a short time of playing you know this already from seeing the ad if delivering things is your forte. It's hard to share strings in between the flavours as they would need to be much more similar. It's a trade off. You could build a very complex interaction with the customers but in the end it needs to be translatable.

Generally, the more specific the text is, the stranger it will appear to see it multiple times in the game. For example, consider the following two examples:

    - "Contract is to move X tonnes of Y to system Z"
    - "My uncle's cat got sick, so I can't travel right now, so I need you to take my contract for me, to move X tonnes of Y to my home system Z"

The former might not need any flavours, as it's unpersonal, and very general. Seeing the second string multiple times does break immersion. Solution is to not show it often, either by making the mission rare / single occurance (no script to date does this) or have many flavours, making probability of the same twice low.

## Trailing commas

The two most common text based files you will come across when you work with module scripting are Lua and JSON. While JSON is strictly used for information, Lua is used most as a scripting language but in some instances it's used for data. See for instance **data/modules/CargoRun/CargoTypes.lua**. It is basically just tables of data. In any way, we have used both in this chapter and it's probably a good time to address a difference between the two that could otherwise create confusion. Trailing commas after the last element in a table. The short version is: In Lua, you can use trailing commas on the last element in a table. In JSON you cannot.

### Lua

Here are the last four ladies in the Hawaiian culture file. **data/culture/haw.lua**. These are the files we stitch together characters/clients names from. As you see, the last element, '**Wanaao'** has a trailing comma after her. This is perfectly fine.

       'Pohaku',
       'Oke',
       'Wailani',
       'Wanaao',         -- Lua. A comma here is fine!
    }

### JSON

Here we see the last two elements in the **data/lang/core/en.json**. It keeps some of the strings used in the game and every language has it's own version of it. Trailing commas in JSON is explicitly forbidden in the official description of the file format. There are derivative interpreters that are relaxed and allow trailing commas but this is not the case with the one used in Pioneer.

      },
      "ZOOM_IN": {
        "description": "",
        "message": "Zoom in"
      },
      "ZOOM_OUT": {
        "description": "",
        "message": "Zoom out"
      }                   -- JSON. A comma here is NOT fine!
    }

The fastest way to find out what could happen is to simply just put a comma in that place and start Pioneer. Open the **System oveview** and click on a planet and look at the data presented in the pop up window. There is now a lot of **\[NO_JSON\]** data presented in there.

        "message": "Zoom out"
      },                   -- ;o -onoh!
    }

Also, another difference between the file formats is that the comment I added above in the Lua file is a real Lua comment and would work and be ignored by the language. The ;o emoji comment in the JSON file wouldn't work. JSON doesn't have comments in it. You would have to assign a separate element to be used as a comment like the translation file above which has elements beginning with **"description":**.
