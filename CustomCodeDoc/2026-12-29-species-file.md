---
name: 2026-12-29-species-file
description: A draft of the file that describes a creature or plant -- its body first, for r5 -- with the rule that decides which planet it can live on, life codes and families, three example files tried on the game's own worlds, and what a pilot notices. Read it before any work on B-159.
metadata:
  status: draft -- Chris chose the body part for r5 first, the first creature, how to take a sample and where strange life is (2026-12-29, sec. 10); the fields, rules, numbers and examples are Claude's proposal; nothing is built
  owner: Chris
  written: 2026-12-29
---

# The species file: the body first

> **Since 2026-12-31 (Chris):** the storyline moved from r5 to r6. Where this document says r5 for creatures, plants and samples, read r6.

**What this is.** A design for the first part of B-159 in the [backlog](backlog.md): creatures and plants in r5. **What this is not:** code, or the file of an intelligent people. That part comes later (sec. 8).
Everything is Claude's proposal, unless it says Chris. Every number is a first guess, to be tuned in play.

> **What Chris decided (2026-12-29):** creatures made from a pattern, based on carbon, silicon or another chemistry, with DNA or something like it. Creatures and plants first, with intelligent life as a rare
> mystery. r5 brings creatures, plants, samples and traces. **The body part of the file comes first** (form Mac-1229-a024). Three more answers are in sec. 10.

| Question | Answer |
| --- | --- |
| **What is one file?** | A **pattern**, not one animal. The game makes the creatures of each world from it (sec. 2) |
| **What decides where it lives?** | The planet: temperature, gravity, air, liquid, metals (sec. 3) |
| **What is a life code?** | Three groups of letters: the family, the world, the creature. Comparing them is research (sec. 4) |
| **What does a saved game keep?** | Only what the pilot found. The creatures are worked out again each time (sec. 4) |
| **Does it work on the real data?** | The rule was tried on 199 rocky worlds that were made by hand (sec. 5) |
| **What do you notice while you fly?** | Traces from orbit, then a sample. Nobody walks (sec. 6) |

## 1. What the game has today

Read in the code at `5b825df7d`. **The game was not run for this document.**

| Part | Today | Where |
| --- | --- | --- |
| **Life on a planet** | One number, from 0 to 1, for "dead" to "teeming". It gives a line of text, such as plant life, and a picture | `SystemBody.cpp:809` |
| **Which planets get it** | Only those between -10 and 90 C all year, with liquid, around a star that lives long enough. The rest is chance | `StarSystemGenerator.cpp:787` |
| **What scripts can read** | Temperature, gravity, pressure, density of the air, how oxidizing it is, liquid, ice, metals, volcanoes, life, length of the day | `src/lua/LuaSystemBody.cpp` |
| **Reading JSON files** | Scripts can do it. The economy already uses such files | `src/lua/LuaJson.cpp`, `data/economy/` |
| **Creatures** | None. "Live animals" are goods | `data/economy/commodities/` |

**Two things follow:**

1. **The game's number for life means life like ours.** A hot or frozen world always says 0. So other chemistries need a rule of their own, and the number stays as it is.
2. **That is a gift for the story:** the map says that a world is dead, and it is wrong.

## 2. The file

One JSON file for each pattern, in a new folder such as `data/creatures/`. No file of upstream has to change.

| Field | Says | Example |
| --- | --- | --- |
| `id`, `version` | A short name for us, and the version of the form. **The player never sees the `id`** | `slow-stone`, 1 |
| `kind` | `creature` or `plant` | `creature` |
| `built_from` | `carbon`, `silicon` or another base | `silicon` |
| `liquid_inside` | What flows in it: `water`, `methane`, `acid`, `none` | `none` |
| `energy_from` | `light`, `food`, `chemistry`, `heat_change` | `heat_change` |
| `needs` | Hard limits, each from lowest to highest. Outside of them it cannot live | no liquid, almost no air |
| `lives_in` | Lowest, best and highest value. The nearer to the best, the more of them | 320, 480 and 900 K |
| `chance` | How many of the worlds that fit really have it, from 0 to 1 | 0.1 |
| `size_m` | Smallest and largest, in meters | 2 to 40 |
| `reacts_in_s` | How long it takes to answer something. **This is its pace** | 144,000 seconds, or 40 hours |
| `lives_years` | How long one lives | 90,000 |
| `behavior` | Five numbers from 0 to 1: `aggression`, `fear`, `curiosity`, `activity`, `togetherness` | |
| `traits` | From a fixed list. Each costs or gives points (sec. 7) | `builds_patterns` |
| `traces` | What can be found, and with which sensor | |

- **No name in the file.** Whoever finds a creature first names it, as with places on the map (B-172).
- **Names and descriptions are not in the file either.** A name comes from the finder, and a description is put together from the fields, so that it can be translated.
- **Units are part of the field's name,** so that nobody has to guess.
- **No empty values (`null`) in lists.** The game's reader turns them into holes in the Lua table.

## 3. Which planet it can live on

1. **Check `needs`.** One miss, and it cannot live there.
2. **Look at each value in `lives_in`:** 1 at the best value, falling to 0 at both ends. **The worst one counts,** because a perfect temperature does not help against crushing gravity.
3. **Roll `chance`,** with a number made from the place of the world. So the answer is the same in every game and for every player.
4. **At most three patterns on one world,** the best fits first, and at least one plant or other maker of food below an eater.

| Built from | Lives where | How real is it |
| --- | --- | --- |
| **Carbon, in water** | Where the game says that there is life | REAL. We are the proof |
| **Carbon, in liquid methane** | Very cold worlds with thick air, like Titan | PLAUSIBLE. [Titan has liquid methane](https://en.wikipedia.org/wiki/Hypothetical_types_of_biochemistry), but nobody knows if life could use it |
| **Partly silicon, in sulfuric acid** | Hot, volcanic worlds with thick air | PLAUSIBLE. [A study from 2020](https://pmc.ncbi.nlm.nih.gov/articles/PMC7345352/) finds that acid allows far more silicon chemistry than water does |
| **Silicon, dry, in rock** | Hot worlds with hardly any air | INVENTED. The same study doubts life made only of silicon: with oxygen and water, it ends as plain rock |

**So oxygen is poison for silicon life.** It is also a good clue: where there is air like ours, no one needs to look for it.

**Two rules for the story:**

- **No strange life on the public maps,** which reach about 50 light years (B-172) (decided, Chris). Somebody would have seen it long ago. There, only life like ours exists.
- **None where many people live.** They would have built on it (Claude).

## 4. Life codes and families

A code such as `SKAV-ORIM-TULE` has three groups. (These letters are only an example.)

| Group | The same for | Two samples share it when |
| --- | --- | --- |
| **1. Family** | All life with one origin | They are related |
| **2. World** | All creatures of one world | They grew up together |
| **3. Creature** | One kind | They are the same kind |

- **Normally each world has a family of its own.** Life began there by itself.
- **The clue to look for: the same family on two worlds.** Life does not cross light years alone, so somebody carried it. That is a trace of intelligent life that nobody has to announce, and it fits
  the way research works: notice, study, explain, test, decide ([draft](2026-12-29-technology-tree.md) sec. 10.1).
- **The code is worked out, not saved.** It comes from the place of the world and the pattern. The saved game keeps only what the pilot has found: which world, which group is known, and who was first.
- **A sample gives one group at a time.** A quick look says the family. A lab says the rest.
- **The AI sees the same letters as the player.** It is not told what they mean until somebody finds out.

## 5. Three examples, tried on the game's worlds

A small script outside the game applied steps 1 and 2 of sec. 3 to the 199 rocky worlds and moons that are described by hand in `data/systems/`. The game gives 24 of them some life. The two story rules and
`chance` were left out, so that the table shows the rule alone.

| Pattern | Worlds that fit | Which, with the score from 0 to 1 |
| --- | --- | --- |
| **Grazer** | 8 | Earth, New Hope, Terranova and three more 0.82; two worlds of TRAPPIST-1 0.77 and 0.68 |
| **Cold drifter** | 1 | Titan 0.90 |
| **Slow stone** | 4, all of them poor | Ellasar at 61 Cygni 0.20, Mercury 0.12, Achel 0.12, Rocksated 0.05 |

**What the test showed:**

- **The rule works with values that the game has.** No new data for planets is needed.
- **Titan has no liquid in the game's data,** although the real one has lakes. So the cold pattern asks for thick air and not for liquid.
- **Strange life near Sol is out** (sec. 10), so Titan and Mercury stay empty in the game. They only show that the rule works. The slow stone needs worlds from the generator, farther out.
- **Not known yet:** how many of the galaxy's other planets would fit. They come from the generator, and only the game can count them. That is the first step in sec. 9.

**A grazer,** life like ours:

```json
{
	"id": "herd-grazer",
	"version": 1,
	"kind": "creature",
	"built_from": "carbon",
	"liquid_inside": "water",
	"energy_from": "food",
	"needs": { "life": [0.5, 1], "liquid": [0.05, 1], "air": [0.2, 10] },
	"lives_in": { "temperature_k": [255, 290, 335], "gravity_ms2": [2, 8, 18] },
	"chance": 0.8,
	"size_m": [1, 6],
	"reacts_in_s": 0.5,
	"lives_years": 30,
	"behavior": { "aggression": 0.1, "fear": 0.8, "curiosity": 0.3, "activity": 0.6, "togetherness": 0.9 },
	"traits": ["travels_with_seasons", "large_herds", "short_life"],
	"traces": [
		{ "what": "paths_in_the_plants", "sensor": "telescope" },
		{ "what": "warm_spots_that_move", "sensor": "infrared" }
	]
}
```

**A cold drifter,** in thick air over methane:

```json
{
	"id": "cold-drifter",
	"version": 1,
	"kind": "plant",
	"built_from": "carbon",
	"liquid_inside": "methane",
	"energy_from": "chemistry",
	"needs": { "air": [1, 100], "life": [0, 0] },
	"lives_in": { "temperature_k": [85, 95, 115], "gravity_ms2": [0.3, 1.4, 6] },
	"chance": 0.2,
	"size_m": [5, 300],
	"reacts_in_s": 600,
	"lives_years": 4000,
	"behavior": { "aggression": 0, "fear": 0.1, "curiosity": 0, "activity": 0.1, "togetherness": 0.7 },
	"traits": ["floats", "very_long_life", "dies_when_warm"],
	"traces": [
		{ "what": "layer_in_the_air_at_one_height", "sensor": "radar" },
		{ "what": "gas_that_should_not_be_there", "sensor": "sample" }
	]
}
```

**The slow stone,** the strange one:

```json
{
	"id": "slow-stone",
	"version": 1,
	"kind": "creature",
	"built_from": "silicon",
	"liquid_inside": "none",
	"energy_from": "heat_change",
	"needs": { "liquid": [0, 0], "air": [0, 0.05], "life": [0, 0], "metals": [0.3, 10] },
	"lives_in": { "temperature_k": [320, 480, 900], "gravity_ms2": [0.5, 4, 15] },
	"chance": 0.1,
	"size_m": [2, 40],
	"reacts_in_s": 144000,
	"lives_years": 90000,
	"behavior": { "aggression": 0, "fear": 0, "curiosity": 0.6, "activity": 0.05, "togetherness": 0.8 },
	"traits": ["builds_patterns", "very_long_life", "very_slow", "dies_in_oxygen"],
	"traces": [
		{ "what": "lines_in_the_rock_that_change", "sensor": "telescope" },
		{ "what": "ground_that_cools_too_slowly", "sensor": "infrared" }
	]
}
```

## 6. What a pilot notices in r5

| Step | What happens | What it needs in the game |
| --- | --- | --- |
| **1. From orbit** | A reading does not fit: a warm spot that moves, a line in the rock that was not there last week | The planet scanner, which works for missions only today (B-138 needs the same change) |
| **2. A closer look** | Your AI suggests what could explain it. You choose what to test | Research (B-137) |
| **3. A sample** | The ship lands near the place and takes one | A new part for the ship (decided, Chris) |
| **4. The code** | One group of letters, then more from a lab | A page for finds in the Log Book |
| **5. What you do with it** | Publish, sell or keep it. Name the creature | B-137 and B-172 |

- **Nobody walks,** and in r5 no creature is drawn on the ground. You see readings, pictures of the terrain with marks on it, words and codes. Moving animals need new art and are a separate choice.
- **A sample behaves like its owner.** The grazer's spoils without cooling. The drifter's boils away when it gets warm. The slow stone's needs nothing, except to be kept from the ship's air.
- **Pace is something you play.** You ping the slow stone and get no answer. Two days later, the pattern has changed. Whoever flies away at once never knows.
- **Taking a sample has a price.** From a herd it is nothing. From a stone that lives 90,000 years, it is a wound. Nobody tells you, but the pattern does.

## 7. Checks for each file

A test reads all files and refuses one that breaks a rule:

1. All fields are there, and every number has the right order: lowest, best, highest.
2. **At least one kind of world fits, and not more than a set share of them.**
3. **The traits balance.** Good ones cost points and bad ones give points, so that nothing is good at everything.
4. The chemistry agrees with itself: silicon and air that oxidizes do not go together, and an eater needs something to eat.
5. **It changes something that the pilot does.** A machine cannot check this one. If a creature is only another picture, it is not ready.

## 8. Later: the part for a people

The same file gets a second part when aliens can talk. Chris has not confirmed that step (r6), so these are only the headings:

| Heading | Says |
| --- | --- |
| **One strange idea** | One sentence that explains the rest. For the slow stone: to them, ships are weather |
| **Needs, fears, and how long "soon" is** | The three answers that an alien power gives in the [design for factions](2026-12-29-factions-and-wars.md) sec. 7 (B-201, r7) |
| **Offers and wants** | What they trade |
| **Voice** | How it thinks and speaks, for an AI that plays it |
| **Known and rumored** | What people say about them, kept apart from what is true |

**A people grows from a body.** So an intelligent species keeps its life code, and has relatives among the animals of its world.

## 9. In which order

| Step | What | Done when | Effort (a guess) |
| --- | --- | --- | --- |
| **1** | Read the files, apply the rule, count fitting worlds in the galaxy | A test prints how many worlds in 1,000 have each pattern | Small |
| **2** | Life codes, and the page for finds | The same world gives the same code in two new games | Small |
| **3** | The slow stone with one trace, from orbit | A player who flies past twice notices the change | Medium. Needs the free planet scan of B-138 |
| **4** | Samples and the lab | A sample brings the second group of letters | Medium |
| **5** | More patterns, and one family on two worlds | A player asks who carried it | Small for each pattern |

Steps 1 and 2 can be written with scripts alone, by what was read.

## 10. Decided by Chris

Form Mac-1229-6d5a, 2026-12-29:

| Question | Answer |
| --- | --- |
| **Which creature comes first?** | The slow stone. It needs no moving animal on the screen, and nothing else in the game is like it |
| **How do you take a sample?** | The ship lands and uses a new part. A drone can follow later, where landing is too dangerous (Claude) |
| **Where is strange life?** | Only beyond the public maps, about 50 light years out |

## History

| When | What |
| --- | --- |
| 2026-12-29 | Chris answered the three open choices (sec. 10, form Mac-1229-6d5a). |
| 2026-12-29 | First version (Chris: the body part for r5 first, form Mac-1229-a024). |
