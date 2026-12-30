---
name: 2026-12-29-species-ships
description: A draft design for ships of each species -- what the game can do with ship models today, how to make shapes, rules from the body to the ship, no mixing without a shared history, hybrid parts, random but fair ships, and the first three ships to look at. Read it before any work on B-209 to B-214, or before you add a ship.
metadata:
  status: draft -- the wish, the rule about mixing and the hybrid parts are Chris's (2026-12-29); so are the choices in sec. 9; the rest is Claude's proposal; nothing is built
  owner: Chris
  written: 2026-12-29
---

# Ships for each species

**What this is.** One design for B-209 to B-214 in the [backlog](backlog.md). **What this is not:** code, a model, or a promise. Everything is Claude's proposal, unless it says Chris. Every number for a new ship is a first guess.

> **What Chris said (2026-12-29):**
> - "We will want a ship design or random ships or something for the different" species.
> - "I am thinking less mixing unless we have a back story that the two" species "lived together long enough to share" technology.
> - "We could create" hybrid parts.
> - "Maybe if we discover more research for two technology allow for combining part from two species technologies."

| Question | Answer |
| --- | --- |
| **Can the game put a ship together from parts while it runs?** | No. A ship type and its model are files, read when the game starts or when the model is first needed. Doing it in the game needs C++ (sec. 1) |
| **How do we get many ships then?** | A program of ours puts the parts together beforehand and writes finished ships, for example 12 for each species (sec. 2) |
| **What makes a ship look like its species?** | Its body: size, air, heat, gravity, pace (sec. 3) |
| **May parts of two species be mixed?** | Only with a shared history or with research. So a mixed ship always means something (sec. 4) |
| **What are hybrid parts?** | Things that two peoples made together and neither can make alone (sec. 5) |
| **What do you see first?** | Three ships of one slow, silicon people, as pictures and in the model viewer (sec. 7) |

## 1. What the game can do today

Read in the code at `a7877ba55`. **The game was not run for this document.**

### 1.1 A ship is two things

| | Holds | Where |
| --- | --- | --- |
| **The ship file** | Mass, thrust, tank, cargo, price, air drag, slots for equipment, roles | `data/ships/*.json`, read by `src/ShipType.cpp` |
| **The model** | Shapes, materials, nozzles, camera points, landing gear, the shape for collisions | `data/models/ships/*/*.model`, which names mesh files, read by `src/scenegraph/` |

**The ship file names its model, and little else joins them.** Nobody checks that a big ship is heavy. The model decides four things: the size for the docking bay, how the ship turns (nozzles and size), where the cameras and guns sit, and what it hits.

### 1.2 What a model can hold

| Part | How | Good to know |
| --- | --- | --- |
| **Meshes** | `.dae` in nearly all ships, `.obj` for some collision shapes. The code also names `.gltf`, but no model in the game uses it | The loader accepts several meshes in one detail level, but no ship uses that today. **But the `.model` file cannot say where a mesh goes,** so each part must already sit at its place |
| **Points with a name (tags)** | An empty object with a name such as `tag_camera_front`, `tag_landing`, `tag_weapon_s2_1` | The slots in the ship file name the same tags |
| **Nozzles** | Empty objects called `thruster_...` with a place, a direction and a size | Read only from the most detailed level |
| **Colors** | Pattern pictures in the model's folder, and three colors that the game picks | Scripts can choose the colors, the pattern, a badge and the ship's name on the hull |
| **Collision shape** | A mesh of its own, or a plain box if there is none | |
| **Shield** | A second model, `<model>_shield` | Without it, the ship has no visible shield and no glow when it enters an atmosphere |
| **A model inside a model** | The code has it (`ModelNode`) | **Only the model viewer uses it.** So guns and equipment that you buy do not appear on the ship |

### 1.3 What needs C++, and what does not

| Thing | C++? | Why |
| --- | --- | --- |
| **A new ship,** as files | No | All files in `data/ships/` are read at the start. A mod can add them too |
| **Many finished ships from one set of parts** | No | The same, only more files. Two ships can share a folder and its pictures, as `malabar` and `vatakara` do |
| **Who flies which ship** | No | Scripts choose. They can read any extra line in a ship file (`ShipDef.raw`), such as a species |
| **A ship type that is made during play** | **Yes** | The list is filled once (`ShipType::Init`), and scripts get a copy that they cannot change |
| **Parts that are joined in the running game** | **Yes** | Place each part, join nozzles, tags and collision shapes, and save the recipe with the game |
| **Guns that you can see** | **Yes** | The model inside a model exists, but nothing in the game attaches one |
| **Turning limits of another body** | **Yes, small** | The limits for a human crew are fixed numbers in `src/ship/ShipTurning.cpp` |

### 1.4 Four traps

1. **A new ship appears everywhere at once.** Every shop picks from all ships with a price (`data/libs/SpaceStation.lua:446`), and every trader from all ships with a hold and a hyperdrive (`data/modules/TradeShips/Flow.lua`). `ShipBuilder.lua` looks only
   at roles and strength. So these three need a filter by species **before** the first alien ship goes in.
2. **The start screen loads the model of every ship that has a price** (`src/Intro.cpp:44`). Many new ships would make the start slower. A price of 0 keeps a ship out of the start screen and the shops, but not away from the traders.
3. **A ship file can never be deleted.** Saved games keep its name, and the game does not check that the name still exists (`Ship::SetShipId`).
4. **All of the game's flight limits are human:** 1 g at the seat, and 6 turns a minute.

## 2. Ways to make the shapes

| Way | For | Against | Verdict |
| --- | --- | --- | --- |
| **A. Our own generator:** a program that writes mesh files from simple bodies, with nozzles, tags and collision shape | Everything fits by calculation. Repeatable: a change to a rule makes all ships new. No copied art | Simple shapes. Good for stone and shells, poor for fine machines | **Start here** |
| **B. Blender, run by a script** | Better shapes: rounded edges, cuts, baked shadows | Blender is not on this Mac. Since version 5.0 it [no longer writes `.dae` by itself](https://projects.blender.org/blender/blender-developer-docs/raw/branch/main/docs/release_notes/5.0/pipeline_io.md), so we need 4.5, or `.gltf`, which our game has not been tried with | The next step, if A looks too plain |
| **C. Remix the ships of today** | Looks good at once | Each is one piece, made by hand. It looks human, because it is. Its license comes with it | For human ships and wrecks only |
| **D. Join parts in the running game** | Endless ships, and players could build freely | C++ in the model loader, the ship list and the saved games. Every combination would have to work without anybody having looked at it | Later, only if B-213 needs it |
| **E. An artist** | The best result | Money and time, for each species | For the few ships that everybody sees |

**A and B make finished ships before the release.** The parts exist only for us. The player sees ships.

**Licenses:** the art of Pioneer is under [CC BY-SA 3.0](../licenses/CC-BY-SA-3.0.txt). A remix of it (C) must credit its authors, say that it was changed, and stay under a license that CC BY-SA allows. Shapes that our own program makes from nothing (A) do not
carry that duty. **We never copy a design from another game or film,** and never ask for one "in the style of" it.

## 3. From the body to the ship

**The rules read the [species file](2026-12-29-species-file.md) (B-159) and add no field to it.** A second file, the **kit**, names the species by its `id` and holds the parts. So a species without ships stays as it is.

| Field of the species file | Decides about the ship |
| --- | --- |
| `size_m` | The room for the crew, and so the smallest possible hull. **Whoever is too big for a ship does not fly it:** only the small or young ones do |
| `built_from` | The skin: metal and plates for carbon people who live in water worlds, grown stone for silicon |
| `liquid_inside`, `needs.air` | A pressure hull or none. Windows, tanks and locks, or a solid body |
| `lives_in.temperature_k` | Cooling fins, or insulation. A ship for 90 K needs large fins just to stay cold near a star |
| `lives_in.gravity_ms2` | How hard it may accelerate: the limit is about 2 to 3 times the highest gravity in the file |
| `energy_from` | What the outside is used for: sails for light, a hot and a cold side for changes of heat |
| `reacts_in_s` | Who flies. A people that needs hours to react **cannot steer or shoot.** Its programs do |
| `lives_years` | Speed. Who lives 90,000 years builds small engines and thick walls |
| `behavior` | `fear`: many exits, windows all around, strong side thrusters. `togetherness`: one large room or many cells. `aggression`: how many gun mounts. `curiosity`: sensors |
| `traits` | Small signs: `builds_patterns` makes lines in the skin, `floats` makes a bladder in place of a frame |

**Tried on the three examples of the species file.** They are animals and plants there. A people would grow from such a body (sec. 8 there).

| | From the grazer | From the cold drifter | From the slow stone |
| --- | --- | --- | --- |
| **Outline** | A wide, flat hull with a ring of windows | A long, thin bladder between large fins | A lump of dark stone, split by straight lines |
| **Crew room** | One big hall. Nobody travels alone | Small, very cold, thick gas | None. They stand in hollows of the rock |
| **Engines** | Strong to all sides, to get away | Weak. The highest gravity they can stand is 6 m/s2 | Weak and always on |
| **Weak point** | Few guns, and it runs | Heat. A warm star is a danger | It answers after 40 hours. A program guards it |
| **You know it by** | Lights all around | It glows in the infrared, and is dark to the eye | No window, no light, and lines that have moved since last time |

**One rule for all of them: a pilot can tell the species from the outline alone,** in black, at 50 pixels. If not, the kit is not ready.

### 3.1 Numbers from parts

Mass, thrust and cargo follow from the parts, so that a ship never lies about what it is:

| Number | From |
| --- | --- |
| **Size and collision shape** | The parts themselves |
| **Hull mass** | The volume of the walls, times the weight of the material. Stone is heavier than metal |
| **Cargo and room for equipment** | The space that is left inside |
| **Thrust** | The area of the nozzles, times one strength for each species |
| **Air drag** | The area seen from the front, the side and the top |
| **Price** | Worked out from the numbers above, and compared with human ships of the same size |

**A check compares each new ship with the ones of today:** cargo for its size, acceleration, turning and price. No species may be better at everything.

## 4. No mixing without a history (decided)

**Decided by Chris (2026-12-29): the parts of two species do not mix, unless a back story says that they lived together long enough to share technology.** Inside one species, its own parts vary freely.

How it could work:

- **Each part names its makers.** A ship may only use parts of one species, or of two that have a **link**.
- **A link is a line in a data file:** which two, where, from when to when, how it ended, and whether it comes from history or from research. No line, no mixed ship. The generator refuses it, and a test looks for it.
- **So every mixed ship is a clue.** Nobody explains it to the player.

**An example (Claude's):** you meet a ship with a hull of grown stone and human engines. So these two once lived side by side. Where? The engines are of a kind that was built 300 years ago. Your first officer compares them with the map, and one old colony
is on no public map. There you find what is left of a town for both, and the reason why it ended.

| It joins | How |
| --- | --- |
| **Factions** (B-201, [draft](2026-12-29-factions-and-wars.md) sec. 7) | A *mixed* power, such as a free port of two species, is where a link lives today. Its police and traders fly mixed ships |
| **How technology spreads** ([tree](2026-12-29-technology-tree.md) sec. 5) | A part travels with ships and trade, but **a bought part is not a link.** It can be used in its slot. Building the two together takes years of living together, or research |
| **Research** (B-137) | Notice the ship, study it, explain it, test the explanation: the same five steps as for a strange star |
| **Life codes** ([species file](2026-12-29-species-file.md) sec. 4) | The same family on two worlds says that somebody carried life. A mixed ship says who |

**Wrecks keep the rule.** A pirate who patches a ship with foreign plates has a damaged ship, not a new kind.

## 5. Hybrid parts (Chris's idea)

**A hybrid part is new.** It is not a part of A on a ship of B, but something that both made, with a bit of each.

**Two ways lead to one:**

| Way | Where it comes from | You find it |
| --- | --- | --- |
| **A shared history** | The two lived together long ago, or still do | For sale where both live, or in a wreck |
| **Research** (Chris: "maybe") | Somebody understands the technologies of both well enough | It appears after the work, first at the place that did it |

**Research uses the system that is already planned** ([tree](2026-12-29-technology-tree.md) sec. 10, B-137), not a second one. A hybrid is a step of the tree that needs findings from **two** species in place of one:

1. **Findings:** a supported one about each people's technology, and one about both together, for example from a mixed wreck.
2. **Trust:** both peoples must let you see how their part works. That is "trust opens the shelf" (B-139), twice.
3. **A lab where both can work,** and the shortest time that every step has.
4. **Then you choose,** as with every result: keep it, publish it, sell it or give it away.

**Rules (Claude's proposals):**

- **It can do one thing that neither parent can,** and it has one price that neither parent has.
- **It is never simply better.** Otherwise everybody flies it, and it says nothing any more.
- **It is not for sale everywhere.** Only where both live, or where the research was done.
- **It carries both looks,** so that you see it from outside if it is a part of the hull.

| Example (Claude's) | From | Can | Price |
| --- | --- | --- | --- |
| **Living-rock hull** | Stone people grow it, humans add the wiring | Heals itself slowly | Very heavy, and it needs heat to heal |
| **Patient gunner** | Their way to see patterns, our fast computers | Aims better, the longer it has watched one ship | Useless in the first minute |
| **Deep-cold tank** | People of the methane worlds, and human pumps | Holds more fuel in the same space | Loses it quickly near a hot star |

**The cheap way in:** a hybrid that goes into an equipment slot is a script and a line of text, as the hull repair system is today. It needs no new model and, by what was read, no C++. The living-rock hull is a hull, so it needs a finished ship file. It can lie in the
game from the start, and a script lets it appear when its time has come.

## 6. Random, but fair

**The kit is random for us, not for the player.** The program makes all allowed ships of a species, checks each, and a person looks at them. In the game, the seed only picks one.

| | Rule |
| --- | --- |
| **Same seed, same ship** | The pick is worked out from the home system and the ship's number. The saved game keeps the name of the ship file and the colors, as today |
| **How many** | 3 hulls, 2 engines and 2 kinds of fins make **12 ships** for each species. With patterns and colors, few look the same |
| **It fits the bay** | See below |
| **It turns** | The nozzles decide, by their place and size ([cs23](change-sets/cs23-thruster-placement.md)). Each way needs a pair that pushes equally, or it does not count. The program uses the same calculation and moves the nozzles until a full ship turns around in the time meant for its class |
| **It lands** | `tag_landing` at the lowest point. Landing gear that moves is not in the first three ships |
| **You can see out** | A camera point in front that no part covers, and one for each side. **The view for a people without eyes is a question of its own.** Without a cockpit of its own, a ship gets the default one, if cockpits are switched on |
| **Guns** | Each gun slot names a point that exists, with free sight. The shape of the gun is part of the hull, because the game shows none |
| **It is hit where it is** | A simple collision shape from the same parts. The shield model comes from the same outline |

**Bays.** A station compares the ship's radius with the bay. The radius goes **from the model's zero point to its farthest corner**, so a ship whose zero point is not in the middle counts as bigger than it is.

| Place | Bays, by the largest radius |
| --- | --- |
| **Orbital station, large** | 36 up to 33 m, 24 up to 50 m, 4 up to 100 m |
| **Orbital station, small** | 9 up to 33 m, 8 up to 50 m, 1 up to 100 m |
| **Starport on the ground** | 8 up to 20 m, 6 from 20 to 500 m |
| **The new ground station** | 6 up to 100 m |

For comparison, measured from the collision shapes: `coronatrix` 11.3 m, `sinonatrix` 14.5, `bluenose` 28.3, `malabar` 40.6 and `lodos` 41.6. **So a small ship stays below 20 m, a trader below 33 m and a big one below 50 m.**

**The first ships use up to 15,000 triangles,** as those of today: the ones that could be counted have between 4,000 and 19,000 in their finest level.

**Each ship must pass a test before anybody looks at it:** all files are there, it fits its bay, every slot has its point, it turns, the numbers are within the limits, and all makers have a link.

## 7. The first piece to see

**One species, three ships: the slow stone's people.** A small scout, a trader and a big old one.

- **Why this one?** Stone is what a simple generator can do well. Nothing else in the game looks like it. No window, no cabin and no face is needed. And the slow stone is the first creature in the game (Chris, 2026-12-29, B-159), so its people would be no stranger.
- **Why three ships?** One could be luck. Three show whether the family look works.

| Step | What | Done when | Who judges |
| --- | --- | --- | --- |
| **1** | Three outlines in black, from three sides, beside `coronatrix` for the size. **Drawn, see 7.1** | Chris picks a direction | **Chris's eye** |
| **2** | The generator makes the three models, with nozzles, points and collision shape | They load in the model viewer, and the test of sec. 6 is green | Machine |
| **3** | Pictures from all sides, near and far | It looks like a people, not like a rock with an engine | **Chris's eye,** probably two or three rounds |
| **4** | One of them flies in a test game: dock, land, turn, fight | Docked with 100% hull. The turning time is as calculated | Machine, then a short flight by Chris |
| **5** | All 12, on one page | Chris strikes out the ugly ones | **Chris's eye** |

### 7.1 Step 1: four directions to choose from

**Pictures, not models.** Drawn by [outlines.py](../CustomCodeBuildScripts/ship-outlines/outlines.py) from simple stones, with a fixed seed. Nothing in the game reads them. All designs are Claude's proposal; **Chris has not chosen yet.**

![All four directions](species-ships/0-all-directions.png)

| | Direction | For | Against |
| --- | --- | --- | --- |
| **A** | [Split boulder](species-ships/a-split-boulder.png) | Closest to the creature. Compact | From far away it could be a rock |
| **B** | [Standing stones](species-ships/b-standing-stones.png) | Clearly built by somebody, and a new outline | Tall, with the engines far below the middle. The turning and the push have to be worked out |
| **C** | [Broken ring](species-ships/c-broken-ring.png) | The strongest outline from the side | Thin from the front and from above. Little room inside |
| **D** | [Stone columns](species-ships/d-stone-columns.png) | Looks grown. Easy to build from equal parts, compact | From the side it is a plain block |

- **Sizes** are scaled to a radius of 17, 30 and 47 m, inside the limits of sec. 6. Only that was calculated: not the turning, the mass or the landing.
- **What holds the stones together?** The gaps are empty in the pictures. In a model, a dark core or thin arms could fill them. Not decided.

**How much must Chris judge?** A guess: a third of the work is a matter of taste, and no test can do it. For Chris that is about four looks of 10 to 15 minutes, and one flight. The other two thirds, that a ship fits, turns, docks and is fair, the machine can check.

**Effort, a guess:** steps 1 to 3 are one medium change set, step 4 a small one. The filter of sec. 1.4 is a small one and comes before anybody meets such a ship.

**The risk:** the shapes look cheap. Then we know it after step 3, before anything depends on it, and go on with Blender (way B).

## 8. Which release

**Chris chose r5 for the empty ship, r7 for flying ones and r8 for choosing parts (sec. 9).** The other rows are Claude's proposal. The idea before was r8 or later, "because each needs new art" (B-159). A generator makes that cheaper.

| When | What | Number | Why then |
| --- | --- | --- | --- |
| **r5, first** | Steps 1 to 3: pictures and the model viewer. Nothing in the game | B-209, B-210 | It needs no aliens, and tells us early whether the way works |
| **r5** (Chris) | **One old, empty ship of the slow people, as a find,** more than 50 light years out, where strange life is (Chris, B-159). No one is on board | B-209 | r5 brings traces of other life, and Chris wants intelligent life as a rare mystery |
| **r7** (Chris: they fly) | They fly: 12 ships, the filter by species, the first link and the first mixed ship as a clue | B-214, B-211 | Species in factions are in r7 (B-201). That design expects ships that look like ours there, and this would change it |
| **r7 or r8** | Hybrid parts: first one from history, as equipment. Then one from research | B-212 | Research is in r5, but trust between two peoples needs peoples. New technology appears in shops from r8 (B-132) |
| **r8** (Chris) | Choosing parts for your own ship | B-213 | |
| **r8 or later** | More species, one at a time | B-209 | |

## 9. What Chris chose

**Decided (Chris, 2026-12-29, answer form Mac-1229-a193):**

| # | Question | Answer |
| --- | --- | --- |
| 1 | **Which people gets the first three ships?** | The slow stone's |
| 2 | **When do you first meet such a ship?** | One empty wreck in r5, and flying ships in r7: a mystery first |
| 3 | **Can players design their own ship from the parts (B-213)?** | Yes, by choosing among finished combinations at a shipyard, in r8 |

**Still open:** which of the outlines (sec. 7, step 1), and the release of the hybrid parts (B-212).

## 10. How sure is this?

| | |
| --- | --- |
| **Read** | Sec. 1, and the rules for bays and nozzles in sec. 6, with the files named |
| **Measured** | The radius of the ships and the triangles, with a script outside the game. It could not read the files of `ac33`, `deneb`, `natrix`, `nerodia`, `storeria`, `venturestar` and `xylophis`. The bays come from the names in the station models |
| **Inferred** | That ships made beforehand and equipment hybrids need no C++ |
| **Guessed** | All numbers for new ships, sizes of work, releases, and what looks good |
| **Not tried** | Loading a generated model, `.gltf` in our game, how much 12 or 50 more ships slow down the start, and what the game does when a gun slot names a point that is missing |

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version (Chris: ships for the different species, no mixing without a shared history, hybrid parts, and research that opens them). |
| 2026-12-29 | The first three choices are made (Chris, sec. 9). The flying ships have a number of their own, B-214. |
| 2026-12-29 | Step 1 is drawn: four directions with three ships each (sec. 7.1). |
