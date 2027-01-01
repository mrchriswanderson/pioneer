---
name: README
description: Index of the Pioneer wiki copied as Markdown. Open it first to find the page on a ship, a game rule, a data format, Lua scripting or a design decision.
metadata:
  status: current
  owner: Chris
  written: 2026-12-25
---

# Pioneer wiki, as Markdown

**What this is.** A copy of the text of <https://wiki.pioneerspacesim.net>, so that an agent can look things up while it
reviews code and design. **What this is not:** our own documents. Those are in `CustomCodeDoc/`.

> **The code wins.** The wiki describes many versions of the game. 89 of its 194 articles were last edited before 2020.
> Check a page's `revised` date and `status`, then check the code, before you rely on it.

## 1. How to use it

1. Find the page in sec. 3, or search: `grep -ril "hyperdrive" wiki/`.
2. Read the front matter. `revised` is the date of the last edit on the wiki. `status` is the wiki's own mark:
   `archived`, `outdated` or `work-in-progress`. `unmarked` means only that nobody marked it. 18 pages have a mark.
3. Follow `source` for the live page, its history and its authors.

## 2. The copy and its license

- **License:** [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/), as the wiki states for its content. The
  full text is in [licenses/CC-BY-SA-3.0.txt](../licenses/CC-BY-SA-3.0.txt). Keep this license on these files and on
  anything adapted from them.
- **Added by our fork:** the pages under "Our fork" in sec. 3, the page [Thrusters](thrusters.md), the notes at the top of [Tutorials](tutorials.md) and in the [Manual](manual.md#orbital-map-f6), and the section "Thrusters and turning" on each ship page.
- **Credit:** the contributors of the Pioneer wiki. Each page's history is behind its `source` link.
- **Copied on** 2026-12-25: 228 pages, with redirects followed.
- **Changed from the original:** converted to Markdown, front matter added, links between pages made relative, and the
  ships' info boxes turned into tables. The wording is as it was, spelling mistakes included.
- **Images are links to the wiki, not copies.** Three of them contain parts under CC BY-NC 4.0, which does not allow
  commercial use: `Beardo3.png`, `Beardo4.png` and `Hatchet.png`, all on [Facegen hair](facegen-hair.md). Most of the
  others do not name a source. Check an image's page on the wiki before you copy it into the repository.
- **Left out:** user pages, templates, one spam page and one empty talk page.
- "(page does not exist)" after a name means that the wiki links to a page nobody has written.
- **Do not edit the copied pages by hand.** The next copy would overwrite the change. Our own pages are edited here, and then published on the GitHub wiki.

## 3. Pages

### Our fork

| Page | Last edit | Wiki's mark | Starts with |
| --- | --- | --- | --- |
| [What is new in r3.2](whats-new-in-r3.2.md) | 2026 | our own page | What a player meets in release r3.2 of this fork: real rocks, an autopilot that brakes in time, and time that slows down by itself. Start here. |
| [What is new in r3.1](whats-new-in-r3.1.md) | 2026 | our own page | What a player meets in release r3.1 of this fork: an escape pod, a distress call, and more. |
| [What is new in r3](whats-new-in-r3.md) | 2026 | our own page | What a player meets in release r3 of this fork, with a link to the page about each part. |
| [Groups and reputation](groups-and-reputation.md) | 2026 | our own page | What each band of pirates and each faction thinks of the player, what changes it, and what it does. New in r3 of this fork. |
| [Pirates](pirates.md) | 2026 | our own page | The kinds of pirates in this fork, what each of them wants, and what to do when one comes. Read it before you carry valuable cargo. |
| [Deals with pirates](deals-with-pirates.md) | 2026 | our own page | The three deals that a player can make with a band of pirates, what each side promises, and what breaks a deal. New in r3 of this fork. |
| [The mask](the-mask.md) | 2026 | our own page | A device that makes a ship look stronger or weaker to a scan, how to use it, and how to see through one. New in r3 of this fork. |
| [Mining asteroids](mining-asteroids.md) | 2026 | our own page | How to mine an asteroid by hand or with the AI copilot, what the ship needs, what comes out, and what it earns. |
| [Errands](errands.md) | 2026 | our own page | Errands are small missions with a story on the Bulletin Board. What kinds there are, what they need, and which are dangerous. |
| [Log Book and saved games](log-book-and-saved-games.md) | 2026 | our own page | The Log Book of missions, events and notes, when the game saves by itself, and how to go on another day. New in r3 of this fork. |

### Playing the game

| Page | Last edit | Wiki's mark | Starts with |
| --- | --- | --- | --- |
| [Manual](manual.md) | 2024 |  | Pioneer is a space adventure game set in the Milky-way galaxy at the turn of the 31st century. The game is... |
| [Your first hour](your-first-hour.md) | 2026 | our own page | From the main menu to the first money: a job, take-off, autopilot, docking, pay. |
| [System map](system-map.md) | 2026 | our own page | Every button of the system map, its two clocks, finding your ship, L4 and L5, and the hyperspace clouds. |
| [Spheres and distances](spheres-and-distances.md) | 2026 | our own page | **Planned for r4.** The circle around a station, the number under your ship, and whose gravity pulls on you. |
| [Autopilot and warp](autopilot-and-warp.md) | 2026 | our own page | How to give orders to the autopilot, where it is not safe, and when to slow down. |
| [Time acceleration](time-acceleration.md) | 2026 | our own page | The time buttons, the colors, the gray box, and what each message means. |
| [How the autopilot flies and brakes](how-the-autopilot-flies.md) | 2026 | our own page | When it starts to brake, why a heavy ship needs more room, and what to do when an approach is too fast. |
| [Orbit planner](orbit-planner.md) | 2026 | our own page | What the Orbit planner on the system map is for, what each of its rows does, and one example. |
| [Playing with your AI](playing-with-your-ai.md) | 2026 | our own page | What to say to the AI copilot, what it can and cannot do, and what it asks first. |
| [Programming the ship computer](programming-the-ship-computer.md) | 2026 | our own page | **Planned for r5.** A guide for players who have never programmed: a first program, Lua in five minutes, modules, the database and the Computer panel. |
| [Ship computer reference](ship-computer-reference.md) | 2026 | our own page | **Planned for r5.** Every word that a program can use, on one page. |
| [Fighting and staying alive](fighting-and-staying-alive.md) | 2026 | our own page | Run or fight, shields, guns, missiles, the law, and what happens when the ship is lost. |
| [Making money](making-money.md) | 2026 | our own page | Deliveries, cargo runs, trading, taxi, mining and fighting compared. |
| [Buying ships and parts](buying-ships-and-parts.md) | 2026 | our own page | What to upgrade first, and which ship comes next. |
| [Basic flight](basic-flight.md) | 2021 |  | Space flight could feel quite different for someone who was born on a planet and used to driving a car or... |
| [How to start](how-to-start.md) | 2025 |  | You have found a game called Pioneer? Great!Pioneer is a space adventure game, and the best is: it is... |
| [How space flight works](how-space-flight-works.md) | 2018 |  | Pioneer simulates the physics of spaceflight to a high degree, so it is useful to know some concepts in... |
| [How to fly without autopilot](how-to-fly-without-autopilot.md) | 2018 |  | Fed up with the autopilot wasting propellant? Want to take things into your hand? Look no more! |
| [Flight UI](flight-ui.md) | 2022 |  | The flight UI or HUD of Pioneer is made of several different parts: |
| [Keyboard and mouse controls](keyboard-and-mouse-controls.md) | 2021 |  | F3: Look at your own information. |
| [Settings Menu](settings-menu.md) | 2016 |  | This menu is accessed by pressing ESC. We detail here the meaning of some of the options available. |
| [FAQ](faq.md) | 2025 |  | Pioneer is a freeform single player space adventure in the spirit of Frontier: Elite II. |
| [Mission Types and BBS](mission-types-and-bbs.md) | 2024 |  | The spaceport BBS-es are the avenue where pilots can look for work and other useful things and services. |
| [Ship Equipment](ship-equipment.md) | 2024 |  | Please note, this is work in progress, feel free to fill in the blanks. |
| [Hydrogen scoop](hydrogen-scoop.md) | 2021 |  | You can scoop Hydrogen from the atmosphere of a gas giant, if you have Fuel Scoop installed on your ship. |
| [Hyperspace](hyperspace.md) | 2018 |  | In Pioneer universe, hyperspace is a form of (actually, the only form of) Faster Than Light travel. It is... |
| [Combat rating](combat-rating.md) | 2017 |  |  |
| [Reputation](reputation.md) | 2017 |  |  |
| [Places of interest](places-of-interest.md) | 2024 |  | If you've found something bizarre and/or wonderful, let other players know where here. Though if it's a... |
| [Aerodynamics](aerodynamics.md) | 2022 |  | Pioneer simulates aerodynamic drag and lift in a relatively simple manner. All non-ship dynamic objects... |

### Flight tutorials

| Page | Last edit | Wiki's mark | Starts with |
| --- | --- | --- | --- |
| [Tutorials](tutorials.md) | 2017 |  |  |
| [Basic flying tutorial](basic-flying-tutorial.md) | 2013 |  | Pioneer is part of a small subset of space-simulator games that are based on Classical Mechanics. Because... |
| [Basics Tutorial Part 1](basics-tutorial-part-1.md) | 2013 |  | It is funny how most people who want to become a trader pilot are born and raised planetside, while most... |
| [Basics Tutorial Part 2](basics-tutorial-part-2.md) | 2013 |  | An orbit around a planet like Lave is a fall toward that planet with enough horizontal speed so that the... |
| [Basic Tutorial Lesson 1.0](basic-tutorial-lesson-1-0.md) | 2013 |  | You start out at New Hope in the Eridani System. Since our lessons will take place in space, we will first... |
| [Basic Tutorial Lesson 1.1](basic-tutorial-lesson-1-1.md) | 2013 |  | You are placed in the Tranquility High Security Prison in the Barnard's star system. First call the... |
| [Basic Tutorial Lesson 1.2](basic-tutorial-lesson-1-2.md) | 2013 |  | Take off again. Retract your landing gear (F6). The landing gear is a surprisingly fragile part of your... |
| [Basic Tutorial Lesson 1.3](basic-tutorial-lesson-1-3.md) | 2018 |  | Take off. Retract your landing gear. Make a lateral roll to face the station and assume relative position.... |
| [Basic Tutorial Lesson 1.4](basic-tutorial-lesson-1-4.md) | 2013 |  | Selecting ships in the wind shield. |
| [Basic Tutorial Lesson 1.5](basic-tutorial-lesson-1-5.md) | 2013 |  | Take off. Retract your landing gear. Make a lateral roll to face Lave station and assume relative... |
| [Basic Tutorial Lesson 1.6](basic-tutorial-lesson-1-6.md) | 2013 |  | The following is trickier than it sounds, so keep your speeds low. |
| [Basic Tutorial Lesson 1.7](basic-tutorial-lesson-1-7.md) | 2013 |  | Do the following without assuming position anywhere. |
| [Basic Tutorial Lesson 2.1](basic-tutorial-lesson-2-1.md) | 2016 |  | get close to a tonne of rubbish |
| [Lesson 1](lesson-1.md) | 2013 |  | Ask for permission to take off by bringing up the communications console (F4) and clicking the top most... |

### Universe and story

| Page | Last edit | Wiki's mark | Starts with |
| --- | --- | --- | --- |
| [Pioneer Universe](pioneer-universe.md) | 2021 |  | These pages are based on Thargoid's Story article. |
| [Story](story.md) | 2013 |  | This story contributed by: thargoid |
| [Timeline of the Pioneer universe](timeline-of-the-pioneer-universe.md) | 2026 |  | One of the nations of Earth launches a satellite named "Sputnik" into low Earth orbit. |
| [Diaspora](diaspora.md) | 2026 |  | The Diaspora (2285-2350) is the second wave of human colonization out of Sol system. |
| [Solar Federation](solar-federation.md) | 2018 |  | Solar Federation (SolFed) is a centralized imperialistic democratic power keen on expansion. It is a... |
| [Commonwealth of Independent Worlds](commonwealth-of-independent-worlds.md) | 2018 |  | Commonwealth of Independent Worlds (CIW) is a loose democratic alliance founded after the War of Hope that... |
| [Space Stations](space-stations.md) | 2020 |  | Space stations, spaceports or starports are facilities designed to provide services such as refueling,... |
| [Sol](sol.md) | 2024 |  |  |
| [List of real life star systems in Pioneer](list-of-real-life-star-systems-in-pioneer.md) | 2020 |  | This list may be incomplete, you can help by expanding it. |
| [1 Orionis Cluaran](1-orionis-cluaran.md) | 2018 |  | Stable system with 25 major bodies an 6 starports (3 on surface) |
| [61 Cygni](61-cygni.md) | 2021 |  | Stable system with 27 major bodies and 8 starports (5 on surface) |
| [Tau Ceti](tau-ceti.md) | 2018 |  | Stable system with 20 major bodies an 13 starports (10 on surface) |

### Ships and manufacturers

| Page | Last edit | Wiki's mark | Starts with |
| --- | --- | --- | --- |
| [AC33 Dropstar](ac33-dropstar.md) | 2021 |  | After the success of the Deneb, Albr Corp was one of the corporations approached by the Federation Navy to... |
| [Amphiesma](amphiesma.md) | 2023 |  | Smaller and relatively faster sister of the Natrix. It's a no-frills multi-role craft mainly for courier... |
| [Bluenose](bluenose.md) | 2021 |  | A rugged medium Haber Corp/OKB freighter with a chequered history. A lack of maneuverability is made up... |
| [Bowfin fighter](bowfin-fighter.md) | 2021 |  | The Bowfin fighter is a six-engine single-seater short range combat and patrol spacecraft designed and... |
| [Coronatrix](coronatrix.md) | 2023 |  | Smaller and relatively faster sister of the Sinonatrix. It's a no-frills craft mainly for courier and... |
| [Deep Space Miner](deep-space-miner.md) | 2021 |  | The Deep Space Miner is a large transport and mining vessel. It was developed for several rich mining... |
| [Deneb](deneb.md) | 2021 |  | The Deneb was designed as a low cost, no frills, atmospheric capable shuttle for ferrying goods (or... |
| [Kanara Interceptor](kanara-interceptor.md) | 2021 |  | The Kanara is a two-engined, small combat spaceship with limited cargo space. It was developed in the... |
| [Lodos](lodos.md) | 2021 |  | Lodos is a medium freighter designed by Auronox Corporation in the late 3100's. The ship has become known... |
| [Lunar Shuttle](lunar-shuttle.md) | 2021 |  | The LunarShuttle was built in the 3170's as an alternative to large tourist ships. These little shuttles... |
| [Malabar](malabar.md) | 2021 |  | Malabar is the mainline mid-to-long range, medium passenger transport vessel from Mandarava-Csepel... |
| [Mola Mola](mola-mola.md) | 2021 |  | Mola Mola is a small, mid range cargo transport from OKB Kaluri. It's a rugged and dependable craft with a... |
| [Mola Ramsayi](mola-ramsayi.md) | 2021 |  |  |
| [Natrix](natrix.md) | 2021 |  | The Natrix is a small multi-role craft manufactured by OPLI-Barnard Inc. As a cheap vessel with limited... |
| [Nerodia](nerodia.md) | 2021 |  | Neroida is the OPLI Barnard workhorse interstellar medium freighter. A very rugged but relatively easy to... |
| [Pumpkinseed](pumpkinseed.md) | 2021 |  | The Pumpkinseed's design goal was to build a light, very fast and maneuverable craft, mainly for courier... |
| [Sinonatrix](sinonatrix.md) | 2022 |  | Sinonatrix is an older OPLI Barnard courier model which shares some parts and structural elements with the... |
| [Skipjack](skipjack.md) | 2021 |  |  |
| [Storeria](storeria.md) | 2021 |  | Storeria is a medium freighter manufactured OPLI-Barnard Inc. Not intended for atmospheric reentry, and... |
| [Thrusters](thrusters.md) | 2026 | our own page | How ships and missiles push and turn, what it costs in fuel, and how to place thrusters on a model. New in r3 |
| [Varada](varada.md) | 2021 |  | A small but fast one seater shuttle which is widely used as short range courier. It has a very small cargo... |
| [Vatakara](vatakara.md) | 2021 |  | Vatakara is the mainline mid-to-long range medium cargo freighter vessel from Mandarava-Csepel Shipworks,... |
| [Venturestar](venturestar.md) | 2024 |  | Once the initial rush of manufacturing the AC33 had tailed off, Albr Corp saw the opportunity to make more... |
| [Wave](wave.md) | 2021 |  | The Wave is a medium-sized, yet highly capable, multi-role craft. Designed by Auronox Corporation for... |
| [Xylophis](xylophis.md) | 2022 |  | The smallest and lightest vessel from the OPLI shipyard. A simply built, easy to operate light shuttle... |
| [Albr Corp](albr-corp.md) | 2018 |  | Albr Engineering was founded in 3097 when Joseph Allen, Bradley Leon, Kirk Bedwell and Scott Riley left... |
| [Auronox Corporation](auronox-corporation.md) | 2019 |  | Auronox Corporation is a small ship manufacturer situated on Mars High in the Sol system. Due to their... |
| [Haber Corporation](haber-corporation.md) | 2018 |  | Haber Corporation is a cluster of five systems under corporate rule, with roots going back to about 100... |
| [Mandarava-Csepel](mandarava-csepel.md) | 2018 |  | One of the major ship manufacturers of the Solar Federation, in close relationship with the government.... |
| [OKB Kaluri](okb-kaluri.md) | 2024 |  | OKB Kaluri is a major CIW shipyard famous for it's dependable vessels. A typical Kaluri has robust but... |
| [OPLI-Barnard Inc.](opli-barnard-inc.md) | 2014 |  | Ophiuchus Penal Labor Institute - Barnard Incorporated. A special branch of the Barnard Prison Colony that... |
| [Mandarava-Csepel Shipworks - design](mandarava-csepel-shipworks-design.md) | 2015 |  | One of the major ship manufacturers of the Solar Federation, closely related with the government. It's... |
| [Mandarava-Csepel ship names](mandarava-csepel-ship-names.md) | 2018 |  | Some names for Mandarava-Csepel Shipworks. The shipyard is the result of a merger between Mandarava... |
| [OKB Kaluri - design](okb-kaluri-design.md) | 2015 |  | One of the largest and most influential ship maunfacturer in CIW space, with a long history rooting in the... |
| [OKB Kaluri Ship names](okb-kaluri-ship-names.md) | 2020 |  | Some name ideas for OKB Kaluri ships. All of these are fishes from around the world. It started with a... |
| [Dev.Shiplist](dev-shiplist.md) | 2015 |  |  |

### Code: engine and data formats

| Page | Last edit | Wiki's mark | Starts with |
| --- | --- | --- | --- |
| [Engine Overview](engine-overview.md) | 2023 |  | This page details the inner workings of the game's engine, and various high-level looks at the gameplay... |
| [Model system](model-system.md) | 2022 |  | tl;dr: a simple scenegraph-based approach that has nothing to do with the old system or Lua, focus is on... |
| [Transitioning to the new model system](transitioning-to-the-new-model-system.md) | 2014 |  | This page is aimed at people wanting to convert their old Lua-based models to the new model system, which... |
| [Model debug flags](model-debug-flags.md) | 2016 |  | The model system can be instructed to draw models with extra information visible, such as the collision... |
| [Model viewer](model-viewer.md) | 2013 |  | Create a shortcut to pioneer.exe. Edit shortcut properties, and add " -mv" to the end of the Target box,... |
| [Draw Refactoring Notes](draw-refactoring-notes.md) | 2013 |  | The main goal is the correct drawing of transparent objects. This is also a nice chance to get rid of the... |
| [Ship AI](ship-ai.md) | 2012 |  | \[explanation as of alpha 18\] |
| [Ship struct](ship-struct.md) | 2020 |  | A general idea about how the slots, equipments, and the power/resource system could work. I've started... |
| [Ship.json for setting up ship properties](ship-json-for-setting-up-ship-properties.md) | 2020 |  | Ship.json files are used for setting up the properties and capabilities of the ships. They are found in... |
| [The list and amount of compatible equipment for the ship.](the-list-and-amount-of-compatible-equipment-for-the-ship.md) | 2020 |  | Each ship has a list of compatible equipment, and the amount the ship can carry of it. If any of these are... |
| [Custom Systems](custom-systems.md) | 2024 |  | Pioneer defines systems in JSON format (as of 2024, definitions in Lua are deprecated), edited using the... |
| [Custom Star Systems](custom-star-systems.md) | 2024 |  | Most of the star systems in Pioneer are procedurally generated. But some of them (such as Sol) are custom... |
| [Planet Heightmaps](planet-heightmaps.md) | 2012 |  | Height maps live in data/heightmaps/\*. There are currently two types. Each type has a different data... |
| [DDS textures](dds-textures.md) | 2020 |  | In Pioneer we support DXT1 and DXT5 formats, many places will give a long and detailed explanation for... |
| [ServerAgent](serveragent.md) | 2015 |  | The ServerAgent is an experimental feature that allows Pioneer scripts to make calls to an API server. Out... |
| [Game Data](game-data.md) | 2012 |  | Compiled from alpha 20 data: |
| [Lua-based equipment](lua-based-equipment.md) | 2020 | outdated | As of March 2013, there's been an ongoing effort for about a year to rewrite the equipment system to be... |
| [Moving to Lua](moving-to-lua.md) | 2018 |  | This article assumes that a development goal of Pioneer is to move as much game logic as possible out of... |
| [Transparency](transparency.md) | 2013 |  | Not updated since addition of alpha test - see this thread:... |

### Code: Lua scripting, missions, UI and mods

| Page | Last edit | Wiki's mark | Starts with |
| --- | --- | --- | --- |
| [Scripting and Mission Creation](scripting-and-mission-creation.md) | 2025 |  | See Lua Tutorial to learn basics of lua. |
| [Introduction to Mission Scripting](introduction-to-mission-scripting.md) | 2025 |  | Pioneer is extensible through the Lua scripting language. This document is intended to take the reader... |
| [Interacting with the game: Event-based programming](interacting-with-the-game-event-based-programming.md) | 2026 |  | The Lua scripts are all executed at startup. If you were to add a single file named hello\_world.lua to the... |
| [Interacting with the player: BBS forms](interacting-with-the-player-bbs-forms.md) | 2025 |  | The bulletin board system is currently the only place where real dialogue between a script and the player... |
| [Missions and the mission list](missions-and-the-mission-list.md) | 2025 |  | Once the player has negotiated with your form, there might well be a mission in play. It could be a... |
| [Missions and NPC Interaction](missions-and-npc-interaction.md) | 2025 |  | Non-player characters can be defined and stored easily using the Character class. Character provides an... |
| [Missions and NPC Interaction Code Example](missions-and-npc-interaction-code-example.md) | 2022 |  |  |
| [Strings and translation](strings-and-translation.md) | 2026 |  | Recommended reading: Pioneer translators wikipage |
| [Surviving a reload](surviving-a-reload.md) | 2025 |  | When a game is saved, a script is responsible for informing Pioneer exactly which of its data needs to be... |
| [Surviving a reload WIP](surviving-a-reload-wip.md) | 2025 |  | When a game is saved, a script is responsible for informing Pioneer exactly which of its data needs to be... |
| [Lua Scripting](lua-scripting.md) | 2021 | outdated | A lot of game functionality (for example, several of the mission types) is implemented as script files,... |
| [Lua Module Tutorial](lua-module-tutorial.md) | 2026 | outdated | This tutorial is intended to give a brief overview of the Pioneer module system. |
| [Lua Console](lua-console.md) | 2026 |  | There are two main ways of reaching in under the hood of the game when it's running. The Lua console,... |
| [Modules](modules.md) | 2024 | outdated | Modules are Lua scripts found under data/modules. They add missions, NPC spaceships and other game... |
| [Useful functions](useful-functions.md) | 2024 |  | Timer: Defined in src/lua/LuaTimer.cpp and documented in... |
| [Old scripting info](old-scripting-info.md) | 2023 |  | Older pages from the scripting tutorials that could be useful with some tlc. Adopt, adapt and move back. |
| [GUI introduction](gui-introduction.md) | 2024 |  | This page aims to give pointers as to how to get started making UI using pioneer's Lua scripts. For deeper... |
| [Mods](mods.md) | 2026 |  | Since Alpha 22, Pioneer has had support for modding. This is done by allowing core game data to be added... |
| [Translations](translations.md) | 2026 |  | All text in Pioneer is translatable, and the game ships with several translations. Here's everything you... |

### Development process

| Page | Last edit | Wiki's mark | Starts with |
| --- | --- | --- | --- |
| [Getting Started with Development](getting-started-with-development.md) | 2023 |  | Pioneer is managed using Git, and is stored on Github. The official repository is the best one to get. To... |
| [How you can contribute](how-you-can-contribute.md) | 2023 |  | Believe it or not, but most developers don't have time to actually play the game. Thus, bug reporting is... |
| [Compiling](compiling.md) | 2020 |  | Since pioneer is currently only available from the source repository, you also need autoconf and automake... |
| [Building with Code::Blocks](building-with-code-blocks.md) | 2018 |  | These are instructions for building Pioneer for Windows using the Code::Blocks IDE, with GCC as the compiler. |
| [Coding Conventions](coding-conventions.md) | 2021 |  | This page describes some of the code style used in Pioneer. As of 2019, we rely on clang to do our... |
| [Code review](code-review.md) | 2020 |  | Code review is simply getting someone to check your code before you it gets included in the Pioneer code... |
| [Commit access](commit-access.md) | 2020 |  | Having commit access means you have the ability to push code directly to the main Pioneer repository. |
| [Development Model](development-model.md) | 2017 |  | Pioneer's primary repository is hosted at https://github.com/pioneerspacesim/pioneer. To do any hacking... |
| [Development Tools](development-tools.md) | 2023 |  | Here we aim to document little known features that developers add to help themselves in the development... |
| [Development team](development-team.md) | 2021 |  | This page lists a few of the people that work on Pioneer, and their roles. If you need help with with a... |
| [Using git and GitHub](using-git-and-github.md) | 2023 |  | Page moved to: https://dev.pioneerspacesim.net/contribute/git-and-github |
| [Making a release](making-a-release.md) | 2023 |  | Page moved to: https://dev.pioneerspacesim.net/contribute/making-a-release |
| [Licensing](licensing.md) | 2013 |  | All GPL code contributed to Pioneer belongs to all the authors of Pioneer, and no individual's names... |
| [Roadmap](roadmap.md) | 2023 |  | Please note: this page is old, not updated, and should be more thought of as a general outline of the... |

### Game design and ideas

| Page | Last edit | Wiki's mark | Starts with |
| --- | --- | --- | --- |
| [Design Scope](design-scope.md) | 2023 |  | That pretty much sums up the spirit of Pioneer. You are one person in a vast universe that does not care... |
| [Design Process](design-process.md) | 2012 |  | Pioneer is an open source project. As such we don’t have a single designer but rather try to design based... |
| [Design Workflow](design-workflow.md) | 2017 |  | Table thingy outlining the appropriate places for use at different stages of the workflow for both design... |
| [Design and Concept art](design-and-concept-art.md) | 2023 |  | You can find articles related to designing things for pioneer. (WIP) |
| [Visual Style guide](visual-style-guide.md) | 2023 |  | This guide is work in progress and subject to changes and expansion and elaboration mostly. |
| [Commodity Prices](commodity-prices.md) | 2026 |  | This page tries to collect what we want, and where we want to go with the next version of economy system... |
| [Fuel](fuel.md) | 2012 |  | Or, more accurately, propellant. Fuel is the stuff you have to provide energy, propellant is what you... |
| [Cities](cities.md) | 2016 |  | Details:Roads/streetlights, road layouts/city shapes vary based on faction.Building placement based on... |
| [Flight Control](flight-control.md) | 2019 |  | planning and notes for kuroneko's flight control / joystick control related changes. |
| [Faction Extension Ideas](faction-extension-ideas.md) | 2014 |  | Each faction should have some sort of banner/symbol/flag with which we can decorate the station screen. It... |
| [Crew](crew.md) | 2021 |  | All ships require crew. Many ships only require a crew of one, and the player fills this role. Some ships,... |
| [Escape Capsules](escape-capsules.md) | 2012 |  | Escape capsules should deploy automatically, or on demand by the player. Depending on the possibility of... |
| [Network features](network-features.md) | 2015 |  | Whilst actual multiplayer won't ever be in the game, it should be possible to include some network code to... |
| [Power Use in Ships](power-use-in-ships.md) | 2012 |  | A ship has a power budget. Power is sourced, and used. All power used must be expelled, or will become... |
| [Ship Systems](ship-systems.md) | 2015 |  | add more variety beyond "ships have hit points and sometimes also shield points" |
| [Space Only Ships](space-only-ships.md) | 2012 |  | A flyable ship that cannot make landfall upon a planet. Something like the Lynx Bulk Carrier, although it... |

### Archived design discussions (2012)

| Page | Last edit | Wiki's mark | Starts with |
| --- | --- | --- | --- |
| [Discussion Celebrities](discussion-celebrities.md) | 2014 | archived | This text by: github.com/Thargoid |
| [Discussion FTL Jumps](discussion-ftl-jumps.md) | 2014 | archived | FTL travel is achieved through the use of jump drives. These are used for system-to-system travel and also... |
| [Discussion Input System](discussion-input-system.md) | 2014 | archived | Support button and key-remapping |
| [Discussion Model System Overhaul](discussion-model-system-overhaul.md) | 2014 | archived | While LMR (the current Lua modelling system) is quite flexible, it is difficult to use correctly,... |
| [Discussion Modelling Guidelines](discussion-modelling-guidelines.md) | 2014 | archived | Pioneer modelling guidelines: |
| [Discussion Planetary System Information](discussion-planetary-system-information.md) | 2014 | archived | local s = CustomSystem:new(‘Sol’, { ‘STAR\_G’ }) :govtype(‘EARTHDEMOC’) |
| [Discussion Political Entitites](discussion-political-entitites.md) | 2014 | archived | This text by: github.com/Thargoid |
| [Discussion Storyline, Background, Narrative](discussion-storyline-background-narrative.md) | 2014 | archived | Pioneer is in dire need of some visimilitude. Before a framework can be made, there are some questions... |
| [Discussion Sysgen and Custom Systems](discussion-sysgen-and-custom-systems.md) | 2014 | archived | We require each SBody to have a unique ID of some sort. At the moment, this is SystemPath. SystemPath... |
| [Discussion Timeline](discussion-timeline.md) | 2014 | archived | This text by: github.com/Thargoid |

### Art, models and sound

| Page | Last edit | Wiki's mark | Starts with |
| --- | --- | --- | --- |
| [Modeling, Texturing, Graphics Design](modeling-texturing-graphics-design.md) | 2023 |  | Assets already made, or work in progress can be found in the Asset List |
| [Creating Ships and Stations](creating-ships-and-stations.md) | 2025 |  | Before a ship or station can appear in the game, you have to specify its properties. |
| [Making your first ship from scratch](making-your-first-ship-from-scratch.md) | 2017 |  | Creating a ship for Pioneer, step by step. This step by step tutorial is intended to guide contributors... |
| [Making your first ship](making-your-first-ship.md) | 2020 | outdated | This page describes point by point how to create your first ship, and get it into Pioneer. You should be... |
| [Modelling stations](modelling-stations.md) | 2021 |  | There are only 3 tags for a station now: |
| [Modeling cockpits](modeling-cockpits.md) | 2022 |  | Making cockpits is quite similar to modeling ships technically. |
| [Pioneer Wiki/Cockpit creation](pioneer-wiki-cockpit-creation.md) | 2014 | work-in-progress | How to create cockpits for Pioneer. Work in progress, I'm writing it as I'm working on them. Shouldn't be... |
| [Model QA Checklist](model-qa-checklist.md) | 2014 |  | They should be put to the asset repository. |
| [Asset List](asset-list.md) | 2016 |  | A list of models that we have/want/need in the core game. |
| [Textures](textures.md) | 2013 |  | See UV coordinates in Blender for how to draw your UV coordinates |
| [UV coordinates in Blender](uv-coordinates-in-blender.md) | 2023 |  | This page is intended for a crash course in UV coordinates in Blender. |
| [Optimising geometry](optimising-geometry.md) | 2016 |  | This page needs vetting by someone who understands rendering. Believe it at your peril. |
| [LOD-ing tips](lod-ing-tips.md) | 2014 |  | It's quite easy to do a lower level LOD in Blender, on an already UV-ed model. You take advantage of... |
| [3DS Max](3ds-max.md) | 2013 |  | I recommend reading the Model system page first as most of whats there is still relevant when it comes to... |
| [LibreCAD](librecad.md) | 2013 |  | http://librecad.org/cms/home.html |
| [Asteroids and rocks in Blender](asteroids-and-rocks-in-blender.md) | 2013 |  | Pieced together from various tutorials around the net, which tend to be focused on rendering an asteroid.... |
| [Blender Model Export](blender-model-export.md) | 2016 |  | Note that much of the information on this page relates to the old LMR model system, and no longer applies... |
| [Blender Tips](blender-tips.md) | 2018 |  | Some things to keep in mind when using Blender: |
| [Scripting Blender](scripting-blender.md) | 2013 |  | It's actually really easy, and the kind of geometrically regular 'box modelling' building a spaceship... |
| [Cutaway panels in GIMP](cutaway-panels-in-gimp.md) | 2013 |  | Draw your outline in another program - GIMP isn't really suited to this. LibreCAD is pretty good, Inkscape... |
| [GIMP Tips](gimp-tips.md) | 2013 |  | Use middle mouse to pan - this lets you 'overshoot' the edge of the image, and the scrollbars don't. |
| [Creating Simple Pattern Textures in GIMP](creating-simple-pattern-textures-in-gimp.md) | 2020 |  | This page shows some ways to make textures that look detailed but are 'random,' without any specific... |
| [Facegen hair](facegen-hair.md) | 2023 |  | I wanted to see what the Pioneer faces would look like with better hair pictures. The license is not... |
| [Facegen picture cleanup](facegen-picture-cleanup.md) | 2023 |  | Before and after of a quick clean-up of the facegen hair images. |
| [Facemorph](facemorph.md) | 2024 |  | Testing image morphing to improve the Pioneer faces. If you upload a Pioneer character image to... |
| [Music](music.md) | 2020 |  | Music files should be placed in a subdirectory of data/music/. They must be in .ogg format, sampled at... |
| [Music and Sound](music-and-sound.md) | 2014 |  |  |
| [Sound Effects](sound-effects.md) | 2018 |  | Pioneer sound effects are in ogg vorbis format! |

### Community and the wiki itself

| Page | Last edit | Wiki's mark | Starts with |
| --- | --- | --- | --- |
| [Pioneer Wiki](pioneer-wiki.md) | 2026 |  | Pioneer is a space adventure game set in the Milkyway galaxy at the turn of the 33rd century. The game is... |
| [Getting started](getting-started.md) | 2026 |  | To Create a new page: type the URL of the page you would like to create e.g. Mods . You will then be taken... |
| [How to communicate](how-to-communicate.md) | 2023 |  | Communication with the developers is a great step to becoming a developer yourself. |
| [IRC](irc.md) | 2024 |  | IRC stands for Internet Relay Chat. We use it for real-time internet text messaging related to the project. |
| [Bouncer](bouncer.md) | 2026 |  | The IRC Bouncer will create an alternative IRC server, that will keep your nick perpetually logged in to a... |
| [Jameson](jameson.md) | 2018 |  | jameson is our IRC bot, is case insensitive, and his memory persists between startups. jameson lives over... |
| [Media Coverage](media-coverage.md) | 2026 |  | The following websites or publications have mentioned or featured Pioneer. |
| [Deadlock](deadlock.md) | 2013 |  | Hi, My name is Chaos Deadlock and I'm a 3D CGI Artist. I grew up playing Elite and Frontier....then on to... |
| [Github Wiki Migration](github-wiki-migration.md) | 2014 | archived | Page checklist from the old wiki: https://github.com/pioneerspacesim/pioneer/wiki/\_pages |
| [Sandbox](sandbox.md) | 2014 | work-in-progress | Feel free to experiment with editing. |

### Category pages

- [Category:Archived](categories/archived.md)
- [Category:Art](categories/art.md)
- [Category:Blender](categories/blender.md)
- [Category:Candidates for deletion](categories/candidates-for-deletion.md)
- [Category:Contents](categories/contents.md)
- [Category:Design](categories/design.md)
- [Category:Discussions 2012](categories/discussions-2012.md)
- [Category:GIMP](categories/gimp.md)
- [Category:Ideas](categories/ideas.md)
- [Category:Manufacturers](categories/manufacturers.md)
- [Category:Outdated](categories/outdated.md)
- [Category:Pages with broken file links](categories/pages-with-broken-file-links.md)
- [Category:Ships](categories/ships.md)
- [Category:Tutorials](categories/tutorials.md)
- [Category:Wiki management](categories/wiki-management.md)
- [Category:Work in progress](categories/work-in-progress.md)

### Talk pages

- [Talk:Auronox Corporation](talk/auronox-corporation.md)
- [Talk:Basics Tutorial Part 1](talk/basics-tutorial-part-1.md)
- [Talk:Github Wiki Migration](talk/github-wiki-migration.md)
- [Talk:How to communicate](talk/how-to-communicate.md)
- [Talk:Hydrogen scoop](talk/hydrogen-scoop.md)
- [Talk:Hyperspace](talk/hyperspace.md)
- [Talk:Interacting with the game: Event-based programming](talk/interacting-with-the-game-event-based-programming.md)
- [Talk:Lua Console](talk/lua-console.md)
- [Talk:Manual](talk/manual.md)
- [Talk:Mods](talk/mods.md)
- [Talk:Pioneer Wiki](talk/pioneer-wiki.md)
- [Talk:Pumpkinseed](talk/pumpkinseed.md)
- [Talk:Ship Equipment](talk/ship-equipment.md)
- [Talk:Tau Ceti](talk/tau-ceti.md)
- [PioneerWiki talk:Community portal](talk/project-community-portal.md)
- [Category talk:Candidates for deletion](talk/category-candidates-for-deletion.md)

### Pages about running the wiki

- [PioneerWiki:Community portal](project/community-portal.md)
- [PioneerWiki:Move requests](project/move-requests.md)

## 4. Other names

The wiki sends these names to another page.

| Name | Page |
| --- | --- |
| AC33 | [AC33 Dropstar](ac33-dropstar.md) |
| Code style | [Coding Conventions](coding-conventions.md) |
| DenebTransport | [Deneb](deneb.md) |
| Design and concept art | [Design and Concept art](design-and-concept-art.md) |
| Haber Corporation. | [Haber Corporation](haber-corporation.md) |
| How to be a furry artist | [Lodos](lodos.md) |
| Idea Crew | [Crew](crew.md) |
| Idea Escape Capsules | [Escape Capsules](escape-capsules.md) |
| Idea Fuel | [Fuel](fuel.md) |
| Idea Network features | [Network features](network-features.md) |
| Idea Power Use in Ships | [Power Use in Ships](power-use-in-ships.md) |
| Idea Space Only Ships | [Space Only Ships](space-only-ships.md) |
| In the media | [Media Coverage](media-coverage.md) |
| Main Page | [Pioneer Wiki](pioneer-wiki.md) |
| Makeing a release | [Making a release](making-a-release.md) |
| Mandarava-Csepel Shipworks - desing | [Mandarava-Csepel Shipworks - design](mandarava-csepel-shipworks-design.md) |
| Missions | [Missions and the mission list](missions-and-the-mission-list.md) |
| Model System | [Model system](model-system.md) |
| Newmodelviewer | [Model viewer](model-viewer.md) |
| Pioneer Wiki/Making your first ship scratch | [Making your first ship from scratch](making-your-first-ship-from-scratch.md) |
| Pioneer Wiki/manual | [Manual](manual.md) |
| Stations | [Modelling stations](modelling-stations.md) |
| Talk:Pioneer Wiki/manual | [Talk:Manual](talk/manual.md) |

## History

| When | What |
| --- | --- |
| 2026-12-31 | The pages of our own describe r3.2, with a new page about what is new in it. |
| 2026-12-31 | A draft for r4, Spheres and distances (Chris). It goes on the GitHub wiki with r4, not before. |
| 2026-12-30 | A page of our own about r3.1. |
| 2026-12-29 | Eight pages of our own about r3, for players (Chris). They are on the GitHub wiki since r3 was published, the same day. |
| 2026-12-25 | First copy (Chris: "I want to pull the wiki into Markdown files"). |
