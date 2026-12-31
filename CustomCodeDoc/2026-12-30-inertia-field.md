---
name: 2026-12-30-inertia-field
description: The design of the inertia field, a device with relic matter that lets a ship turn as if its weight sat near its middle, and of power generators, their fuels and heat -- how a shield generator runs the field, what it does to shields and cargo weight, its limits, and the acceleration couch beside it. Read it before any work on turning technology or shield generators.
metadata:
  status: draft -- Chris wants both parts in the technology tree (2026-12-30). How the field works is a proposal, and nothing is built
  owner: Chris
  written: 2026-12-30
---

# The inertia field, and the power behind it

**What this is.** A design for B-339 ([issue 317](https://github.com/mrchriswanderson/pioneer/issues/317)): a device that lets ships turn faster than their thrusters allow. **What this is not:** code. Everything is **(Proposed)** unless it names Chris. All times are calculated, not flown.

> **Chris, 2026-12-30:** "What we need to invent is some technology that make space easier to turn in."
> On the field (form Mac-1230-cb2d): "How do we power the deploy the 'inertia field' for a ship, it would be like the force fields, and maybe we can talk about how work together or maybe only some shield generator can do one at a time on cannot do 'inertia fields'. Also we would just calculate the ship as less weight, even with cargo?"
> On power, the same day: "What we can talk about is different energy sources, as that make sense to find and find special elements. So power generator and heat created is key to talk about."

## 1. In short

| Question | Answer |
| --- | --- |
| **What does it do?** | The ship turns as if all its weight sat closer to its middle, like a skater who pulls in the arms |
| **Does the ship weigh less?** | For turning, yes, with its cargo and fuel. For everything else no (sec. 4) |
| **What powers it?** | The charge of a shield generator (sec. 2). A power generator fills that charge, and its fuel is something to find (sec. 3) |
| **What limits it?** | Heat. Too much of it, and the field and the shields stop (sec. 3.2) |
| **Shield and field at once?** | One generator does one or the other. A ship with two generators can do both, each at half |
| **Can every generator do it?** | No. It needs a relic core, and an ordinary generator has no place for one |
| **What does it cost?** | Shields while it runs, heat that others see, and a little relic matter each time |
| **Who gains?** | Heavy ships. Small ones are limited by their crew, and need the acceleration couch (sec. 6) |

## 2. Power: the shield generator

**Shields have a store today:** a charge that hits use up, and that fills again in 250 seconds (`Ship::StaticUpdate` in `src/Ship.cpp`). The field uses that charge. Where the power to fill it comes from is not in the game yet: every part shows "Power draw", but the value is always 0 (B-173). That is sec. 3.

| | Ordinary generator | **Field generator** |
| --- | --- | --- |
| **Slot** | Shield, size 1 to 4 | The same slot, so it takes the place of a shield generator |
| **Shield** | Yes | Yes, as strong as an ordinary one of its size |
| **Inertia field** | Never | Yes, after a switch. One at a time |
| **Needs** | -- | A **relic core**: a grain of relic matter, split in two. One half sits at the bow, one at the stern |

**How it runs:**

1. **You switch a generator to field.** It takes 3 seconds. Its part of the shield is gone during that time and afterwards. The other generators go on as shields.
2. **The field works only while the ship turns,** and only then uses charge. A full charge lasts for 20 seconds of turning: one or two half turns of a heavy ship.
3. **An empty generator is no field and no shield.** It fills again in 250 seconds, like today, or faster with a better power generator. The part that fills shields faster helps here too.
4. **You switch back.** The shield starts with the charge that is left.

**So the choice in a fight is real:** turn your guns to the enemy now, or keep the shield that you need if you miss.

**Three of our 27 ships have no shield slot** (`kanara_civ`, `varada`, `xylophis`), so they cannot carry it. All three are small and turn in 6 seconds already.

## 3. Power and heat

### 3.1 The power generator and its fuel

**Every ship gets one power generator.** With the one that it has at the start, nothing changes from today. Another one is a part that you buy, and its fuel is an element that you find.

| Generator | Fuel, and where it is found | Fills a shield or a field in | Heat | Its price in play | Label |
| --- | --- | --- | --- | --- | --- |
| **Hydrogen fusion**, the standard | Hydrogen from the tank | 250 s, as today | Middle | None | PLAUSIBLE |
| **Uranium or thorium**, old and cheap | Heavy metals in rocks. The mineral scanner shows them (B-225) | 400 s | Much | Runs for years on one load, also with an empty tank. Police and stations notice it when they scan you | REAL |
| **Helium-3 fusion** | The dust of old moons without air | 125 s | Little | The fuel is far from the busy worlds, or expensive | PLAUSIBLE |
| **Antimatter cell** | Not found: made in a few places, a little at a time | 50 s | Very much, all at once | A hit on it is the end of the ship. Not allowed on many worlds | PLAUSIBLE |

- **Relic matter is not a fuel.** The power generator makes the field run, and the relic core makes it possible at all. So there are two things to look for: a common one that you use up all the time, and a rare one.
- **Lithium** makes a battery: one more charge, kept for the right moment. It fills slowly and needs a utility slot.
- **Uranium with thorium, helium-3 and lithium** are goods of their own in the [list of minerals](2026-12-29-sensor-parts.md) (sec. 12.11 there). They waited for a use, and this is one. Uranium with thorium is planned for r5, the others for when something needs them.
- **An empty generator does not strand you.** The engines burn hydrogen as they do today. Without power the shield and the field just do not fill.

### 3.2 Heat

**Why heat is the right limit (REAL):** in space nothing carries heat away, so it has to be radiated, and that takes time and a large area. A NASA design for a reactor on the Moon
makes 240 kW of heat [for 40 kW of electricity](https://ntrs.nasa.gov/api/citations/20220012395/downloads/TM-20220012395.pdf). Most of the rest has to go out through radiators.

**One gauge for the ship,** from 0 to 100%:

| What | Heat |
| --- | --- |
| One half turn of a heavy ship with the field | + 25% |
| Filling a shield or a field from empty | + 10% with helium-3, + 20% with hydrogen, + 35% with uranium, + 60% with antimatter |
| Radiators | - 100% in 3 minutes. Slower close to a star |
| Blowing off hot water or hydrogen from the hold | - 40% at once for 1 t. So ice is worth something in a fight |

| Above | Then |
| --- | --- |
| **50%** | Infrared sensors see you from twice as far |
| **80%** | A warning, and the AI copilot says it |
| **100%** | The field goes off and shields stop filling, until you are below 60%. Going on by force damages parts |

- **It joins what is planned:** the heat store for sneaking (engines off, two minutes), infrared sensors, and the fusion torch (B-112), which is hot too.
- **Guns** keep their own heat for now. Whether they share this gauge is decided when the fights are measured.

### 3.3 Small first, or the whole ship

A limit for every part would change every part and every ship, which is why Chris put it off (B-173). **Proposal: begin with shields and the field only.** Later the sensors, guns and the ship computer can draw power from the same generator, one after another, without a new design.

## 4. Weight: only for turning

**The true weight stays, and the field changes how hard it is to turn.** That counts everything on board: hull, parts, fuel and cargo. A skater with the arms pulled in turns faster and weighs the same.

**Why not simply make the whole ship lighter?** It would break other things:

| With a lighter ship | What happens |
| --- | --- |
| **Speed** | Speed up with the field on, switch it off, and you have the speed of a light ship for half the fuel. Every trip gets cheaper |
| **Take-off** | A ship that is too full to leave a planet leaves it anyway |
| **Mining and trade** | Cargo would weigh nothing when it matters, so real weights (B-217) lose their sense |
| **Crashes** | A lighter ship hits less hard, or the numbers jump when the field goes off in the middle of it |

**How strong it is** depends on the generator and on what the ship weighs right now:

`turning weight = real weight / (1 + strength / real weight)`, but never less than a quarter.

| Generator | Strength | |
| --- | --- | --- |
| Size 1 | 60 t | A ship of 60 t turns as if it had 30 t |
| Size 2 | 350 t | |
| Size 3 | 900 t | |
| Size 4 | 1,500 t | |

**So cargo counts by itself.** A full hold makes the field weaker, and two generators in field together make it stronger.

## 5. What it gives

Seconds for a turn by 180 degrees, the slower way, with the larger side nozzles of r4 (cs78):

| Ship | Generators | Full, without | One in field | All in field | Empty hold, without | Empty hold, one in field |
| --- | --- | --- | --- | --- | --- | --- |
| `coronatrix` | 2 of size 1 | 5.9 | 5.8 | 5.8 | 5.8 | 5.8 |
| `bowfin` | 2 of size 1 | 7.0 | 5.8 | 5.6 | 6.8 | 5.7 |
| `wave` | 2 of size 2 | 8.3 | 5.8 | 5.8 | 8.0 | 5.8 |
| `natrix` | 1 of size 3 | 8.6 | 6.5 | 6.5 | 7.6 | 6.5 |
| `ac33` | 2 of size 4 | 13.0 | 9.1 | 7.7 | 11.2 | 7.6 |
| `venturestar` | 2 of size 4 | 14.9 | 11.1 | 9.3 | 10.7 | 7.3 |
| `bluenose` | 2 of size 2 | 15.0 | 12.1 | 10.5 | 11.3 | 8.3 |
| `vatakara` | 4 of size 3 | 18.1 | 16.6 | 13.7 | 13.7 | 11.8 |
| `dsminer` | 3 of size 3 | 30.0 | 27.7 | 24.4 | 19.0 | 16.0 |

### 5.1 All ships, by how much weight is left

The same seconds, fully loaded, if the turning weight were 75%, 50%, 25%, 10% or 5% of the real one. `100%` is without a field. The formula of sec. 4 never goes below 25%.

| Ship | Full weight | 100% | 75% | 50% | 25% | 10% | 5% | 25% with the couch | 10% with the couch | 5% with the couch |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `dsminer` | 5,358 t | 30.0 | 26.0 | 21.2 | 15.0 | 9.8 | 8.0 | 15.0 | 9.5 | 6.7 |
| `lodos` | 5,318 t | 19.2 | 16.6 | 13.5 | 10.0 | 8.6 | 8.6 | 9.6 | 6.2 | 5.0 |
| `vatakara` | 4,791 t | 18.1 | 15.7 | 12.8 | 9.5 | 8.1 | 8.1 | 9.1 | 5.9 | 4.7 |
| `bluenose` | 671 t | 15.0 | 13.0 | 10.6 | 7.8 | 6.3 | 6.3 | 7.5 | 4.8 | 3.7 |
| `venturestar` | 1,879 t | 14.9 | 12.9 | 10.5 | 7.8 | 6.5 | 6.5 | 7.4 | 4.8 | 3.8 |
| `malabar` | 3,127 t | 14.7 | 12.7 | 10.5 | 8.4 | 8.1 | 8.1 | 7.3 | 5.1 | 4.7 |
| `ac33` | 1,411 t | 13.0 | 11.3 | 9.2 | 7.1 | 6.6 | 6.6 | 6.5 | 4.4 | 3.8 |
| `storeria` | 1,845 t | 12.1 | 10.5 | 9.0 | 7.9 | 7.9 | 7.9 | 6.1 | 4.5 | 4.5 |
| `nerodia` | 2,498 t | 9.9 | 8.8 | 7.7 | 7.3 | 7.3 | 7.3 | 5.1 | 4.2 | 4.2 |
| `deneb` | 477 t | 9.6 | 8.5 | 7.4 | 6.8 | 6.8 | 6.8 | 4.9 | 3.9 | 3.9 |
| `natrix` | 433 t | 8.6 | 7.7 | 6.8 | 6.5 | 6.5 | 6.5 | 4.4 | 3.7 | 3.7 |
| `wave` | 69 t | 8.3 | 7.5 | 6.6 | 5.8 | 5.8 | 5.8 | 4.1 | 3.2 | 3.1 |
| `molamola` | 135 t | 8.0 | 7.2 | 6.5 | 5.7 | 5.4 | 5.4 | 4.0 | 3.1 | 2.8 |
| `lunarshuttle` | 47 t | 7.8 | 7.1 | 6.4 | 5.7 | 5.7 | 5.7 | 3.9 | 3.1 | 3.0 |
| `pumpkinseed_police` | 30 t | 7.1 | 6.6 | 6.0 | 5.5 | 5.5 | 5.5 | 3.5 | 2.9 | 2.8 |
| `bowfin` | 44 t | 7.0 | 6.5 | 6.0 | 5.6 | 5.6 | 5.6 | 3.5 | 2.9 | 2.9 |
| `pumpkinseed` | 27 t | 6.9 | 6.4 | 5.9 | 5.5 | 5.5 | 5.5 | 3.4 | 2.9 | 2.8 |
| `heterodon` | 162 t | 6.8 | 6.4 | 5.9 | 5.9 | 5.9 | 5.9 | 3.4 | 3.1 | 3.1 |
| `skipjack` | 281 t | 6.5 | 6.4 | 6.4 | 6.4 | 6.4 | 6.4 | 3.6 | 3.6 | 3.6 |
| `sinonatrix` | 117 t | 6.3 | 6.0 | 5.9 | 5.9 | 5.9 | 5.9 | 3.2 | 3.1 | 3.1 |
| `molaramsayi` | 1,063 t | 6.0 | 6.0 | 6.0 | 6.0 | 6.0 | 6.0 | 3.2 | 3.2 | 3.2 |
| `coronatrix` | 60 t | 5.9 | 5.8 | 5.8 | 5.8 | 5.8 | 5.8 | 3.0 | 3.0 | 3.0 |
| `coronatrix_police` | 60 t | 5.9 | 5.8 | 5.8 | 5.8 | 5.8 | 5.8 | 3.0 | 3.0 | 3.0 |
| `sinonatrix_police` | 124 t | 5.9 | 5.9 | 5.9 | 5.9 | 5.9 | 5.9 | 3.1 | 3.1 | 3.1 |
| `kanara_civ` | 22 t | 5.9 | 5.7 | 5.4 | 5.4 | 5.4 | 5.4 | 2.9 | 2.7 | 2.7 |
| `kanara` | 23 t | 5.8 | 5.6 | 5.4 | 5.4 | 5.4 | 5.4 | 2.9 | 2.7 | 2.7 |
| `varada` | 12 t | 5.4 | 5.4 | 5.4 | 5.4 | 5.4 | 5.4 | 2.8 | 2.8 | 2.8 |
| `xylophis` | 18 t | 5.4 | 5.4 | 5.4 | 5.4 | 5.4 | 5.4 | 2.7 | 2.7 | 2.7 |

- **Half the weight is about 30% less time,** not half: the time goes with the square root of the weight.
- **Below 25% most ships gain nothing,** because the crew is the limit then. With the nozzles of r4, the heaviest gain 1 to 5 seconds more down to 10%, and below that only the `dsminer` still does.
### 5.2 Compared with the time before r3

Seconds for a half turn, fully loaded. `Before r3` was measured in the game ([cs16](change-sets/cs16-ship-turning.md) sec. 5), when a ship turned like a ball, equally fast each way. The other columns are calculated for the slower way.
Three police ships were not measured then, and the `heterodon` is new. `Side nozzles in r4` is their size in the model, compared with today ([cs78](https://github.com/mrchriswanderson/pioneer/blob/cs/78-side-nozzles/CustomCodeDoc/change-sets/cs78-side-nozzles.md)). All columns from `50%` on have these nozzles too.

| Ship | Side nozzles in r4 | Before r3 | r3 today | r4 nozzles | 50% | 25% | 10% | 5% | 5% and couch |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `dsminer` | 205% | 12.7 | 51.7 | 30.0 | 21.2 | 15.0 | 9.8 | 8.0 | 6.7 |
| `lodos` | 100% | 8.3 | 19.2 | 19.2 | 13.5 | 10.0 | 8.6 | 8.6 | 5.0 |
| `vatakara` | 100% | 5.0 | 18.1 | 18.1 | 12.8 | 9.5 | 8.1 | 8.1 | 4.7 |
| `bluenose` | 215% | 3.2 | 30.6 | 15.0 | 10.6 | 7.8 | 6.3 | 6.3 | 3.7 |
| `venturestar` | 250% | 4.3 | 30.2 | 14.9 | 10.5 | 7.8 | 6.5 | 6.5 | 3.8 |
| `malabar` | 100% | 4.0 | 14.7 | 14.7 | 10.5 | 8.4 | 8.1 | 8.1 | 4.7 |
| `ac33` | 240% | 3.7 | 52.3 | 13.0 | 9.2 | 7.1 | 6.6 | 6.6 | 3.8 |
| `storeria` | 100% | 4.8 | 12.1 | 12.1 | 9.0 | 7.9 | 7.9 | 7.9 | 4.5 |
| `nerodia` | 100% | 5.9 | 9.9 | 9.9 | 7.7 | 7.3 | 7.3 | 7.3 | 4.2 |
| `deneb` | 100% | 3.2 | 9.6 | 9.6 | 7.4 | 6.8 | 6.8 | 6.8 | 3.9 |
| `natrix` | 100% | 4.6 | 8.6 | 8.6 | 6.8 | 6.5 | 6.5 | 6.5 | 3.7 |
| `wave` | 100% | 2.8 | 8.3 | 8.3 | 6.6 | 5.8 | 5.8 | 5.8 | 3.1 |
| `molamola` | 180% | 3.2 | 12.8 | 8.0 | 6.5 | 5.7 | 5.4 | 5.4 | 2.8 |
| `lunarshuttle` | 100% | 2.2 | 7.8 | 7.8 | 6.4 | 5.7 | 5.7 | 5.7 | 3.0 |
| `pumpkinseed_police` | 220% | -- | 12.7 | 7.1 | 6.0 | 5.5 | 5.5 | 5.5 | 2.8 |
| `bowfin` | 205% | 1.4 | 10.9 | 7.0 | 6.0 | 5.6 | 5.6 | 5.6 | 2.9 |
| `pumpkinseed` | 220% | 2.6 | 12.1 | 6.9 | 5.9 | 5.5 | 5.5 | 5.5 | 2.8 |
| `heterodon` | 100% | -- | -- | 6.8 | 5.9 | 5.9 | 5.9 | 5.9 | 3.1 |
| `skipjack` | 100% | 2.2 | 6.5 | 6.5 | 6.4 | 6.4 | 6.4 | 6.4 | 3.6 |
| `sinonatrix` | 100% | 3.0 | 6.3 | 6.3 | 5.9 | 5.9 | 5.9 | 5.9 | 3.1 |
| `molaramsayi` | 100% | 4.1 | 6.0 | 6.0 | 6.0 | 6.0 | 6.0 | 6.0 | 3.2 |
| `coronatrix` | 100% | 1.9 | 5.9 | 5.9 | 5.8 | 5.8 | 5.8 | 5.8 | 3.0 |
| `coronatrix_police` | 100% | -- | 5.9 | 5.9 | 5.8 | 5.8 | 5.8 | 5.8 | 3.0 |
| `sinonatrix_police` | 100% | -- | 5.9 | 5.9 | 5.9 | 5.9 | 5.9 | 5.9 | 3.1 |
| `kanara_civ` | 100% | 1.8 | 5.9 | 5.9 | 5.4 | 5.4 | 5.4 | 5.4 | 2.7 |
| `kanara` | 100% | 1.8 | 5.8 | 5.8 | 5.4 | 5.4 | 5.4 | 5.4 | 2.7 |
| `varada` | 100% | 2.1 | 5.4 | 5.4 | 5.4 | 5.4 | 5.4 | 5.4 | 2.8 |
| `xylophis` | 100% | 1.7 | 5.4 | 5.4 | 5.4 | 5.4 | 5.4 | 5.4 | 2.7 |

### 5.3 The ships as they are today

The same without the larger side nozzles of cs78, so with the ships of r3. Seconds for a half turn, fully loaded.

| Ship | Before r3 | 100% (r3 today) | 75% | 50% | 25% | 10% | 5% |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `ac33` | 3.7 | 52.3 | 45.3 | 37.0 | 26.1 | 16.5 | 11.7 |
| `dsminer` | 12.7 | 51.7 | 44.8 | 36.6 | 25.9 | 16.4 | 11.6 |
| `bluenose` | 3.2 | 30.6 | 26.5 | 21.6 | 15.3 | 9.7 | 7.3 |
| `venturestar` | 4.3 | 30.2 | 26.1 | 21.3 | 15.1 | 9.6 | 7.3 |
| `lodos` | 8.3 | 19.2 | 16.6 | 13.5 | 10.0 | 8.6 | 8.6 |
| `vatakara` | 5.0 | 18.1 | 15.7 | 12.8 | 9.5 | 8.1 | 8.1 |
| `malabar` | 4.0 | 14.7 | 12.7 | 10.5 | 8.4 | 8.1 | 8.1 |
| `molamola` | 3.2 | 12.8 | 11.1 | 9.1 | 7.1 | 5.8 | 5.4 |
| `pumpkinseed_police` | -- | 12.7 | 11.0 | 9.1 | 7.0 | 5.8 | 5.5 |
| `pumpkinseed` | 2.6 | 12.1 | 10.5 | 8.6 | 6.8 | 5.7 | 5.5 |
| `storeria` | 4.8 | 12.1 | 10.5 | 9.0 | 7.9 | 7.9 | 7.9 |
| `bowfin` | 1.4 | 10.9 | 9.5 | 8.0 | 6.5 | 5.6 | 5.6 |
| `nerodia` | 5.9 | 9.9 | 8.8 | 7.7 | 7.3 | 7.3 | 7.3 |
| `deneb` | 3.2 | 9.6 | 8.5 | 7.4 | 6.8 | 6.8 | 6.8 |
| `natrix` | 4.6 | 8.6 | 7.7 | 6.8 | 6.5 | 6.5 | 6.5 |
| `wave` | 2.8 | 8.3 | 7.5 | 6.6 | 5.8 | 5.8 | 5.8 |
| `lunarshuttle` | 2.2 | 7.8 | 7.1 | 6.4 | 5.7 | 5.7 | 5.7 |
| `skipjack` | 2.2 | 6.5 | 6.4 | 6.4 | 6.4 | 6.4 | 6.4 |
| `sinonatrix` | 3.0 | 6.3 | 6.0 | 5.9 | 5.9 | 5.9 | 5.9 |
| `molaramsayi` | 4.1 | 6.0 | 6.0 | 6.0 | 6.0 | 6.0 | 6.0 |
| `coronatrix` | 1.9 | 5.9 | 5.8 | 5.8 | 5.8 | 5.8 | 5.8 |
| `coronatrix_police` | -- | 5.9 | 5.8 | 5.8 | 5.8 | 5.8 | 5.8 |
| `sinonatrix_police` | -- | 5.9 | 5.9 | 5.9 | 5.9 | 5.9 | 5.9 |
| `kanara_civ` | 1.8 | 5.9 | 5.7 | 5.4 | 5.4 | 5.4 | 5.4 |
| `kanara` | 1.8 | 5.8 | 5.6 | 5.4 | 5.4 | 5.4 | 5.4 |
| `varada` | 2.1 | 5.4 | 5.4 | 5.4 | 5.4 | 5.4 | 5.4 |
| `xylophis` | 1.7 | 5.4 | 5.4 | 5.4 | 5.4 | 5.4 | 5.4 |

### 5.4 If the field protects the crew too

**Chris's idea, 2026-12-30:** "What is the G force with out the couch, and maybe the 'inertia field' helps with that on a percentage." Not decided. In sec. 5.1 to 5.3 and in sec. 6 the field does nothing for the crew.

Here the crew feels only the same percentage of the force and of the spin. Each cell has the seconds for a half turn and the g that the turn really makes at the pilot's seat, at its highest. **What the crew feels never goes above 1 g.** With the nozzles of r4, fully loaded, without a couch.

| Ship | Before r3 | No field | 50% | 25% | 10% | 5% |
| --- | --- | --- | --- | --- | --- | --- |
| `dsminer` | 12.7 s | 30.0 s, 0.1 g | 21.2 s, 0.2 g | 15.0 s, 0.5 g | 9.5 s, 1.2 g | 6.7 s, 2.4 g |
| `lodos` | 8.3 s | 19.2 s, 0.3 g | 13.5 s, 0.7 g | 9.6 s, 1.4 g | 6.1 s, 3.5 g | 4.3 s, 6.9 g |
| `vatakara` | 5.0 s | 18.1 s, 0.3 g | 12.8 s, 0.7 g | 9.1 s, 1.4 g | 5.7 s, 3.4 g | 4.1 s, 6.9 g |
| `bluenose` | 3.2 s | 15.0 s, 0.3 g | 10.6 s, 0.5 g | 7.5 s, 1.1 g | 4.7 s, 2.7 g | 3.3 s, 5.4 g |
| `venturestar` | 4.3 s | 14.9 s, 0.3 g | 10.5 s, 0.6 g | 7.4 s, 1.2 g | 4.7 s, 3.1 g | 3.3 s, 6.2 g |
| `malabar` | 4.0 s | 14.7 s, 0.5 g | 10.4 s, 1.1 g | 7.3 s, 2.1 g | 4.6 s, 5.3 g | 3.3 s, 10.6 g |
| `ac33` | 3.7 s | 13.0 s, 0.4 g | 9.2 s, 0.9 g | 6.5 s, 1.8 g | 4.1 s, 4.4 g | 2.9 s, 8.9 g |
| `storeria` | 4.8 s | 12.1 s, 0.7 g | 8.5 s, 1.4 g | 6.0 s, 2.9 g | 3.8 s, 7.2 g | 2.7 s, 14.5 g |
| `nerodia` | 5.9 s | 9.9 s, 0.8 g | 7.0 s, 1.5 g | 4.9 s, 3.1 g | 3.1 s, 7.6 g | 2.2 s, 15.3 g |
| `deneb` | 3.2 s | 9.6 s, 0.8 g | 6.8 s, 1.5 g | 4.8 s, 3.0 g | 3.0 s, 7.5 g | 2.1 s, 15.1 g |
| `natrix` | 4.6 s | 8.6 s, 0.7 g | 6.1 s, 1.5 g | 4.3 s, 3.1 g | 2.7 s, 7.6 g | 1.9 s, 15.3 g |
| `wave` | 2.8 s | 8.3 s, 0.4 g | 5.7 s, 1.2 g | 4.1 s, 2.4 g | 2.6 s, 5.9 g | 1.8 s, 11.8 g |
| `molamola` | 3.2 s | 8.0 s, 0.2 g | 5.5 s, 0.6 g | 3.9 s, 1.2 g | 2.4 s, 2.9 g | 1.7 s, 5.9 g |
| `lunarshuttle` | 2.2 s | 7.8 s, 0.4 g | 5.3 s, 1.2 g | 3.7 s, 2.5 g | 2.3 s, 6.1 g | 1.7 s, 12.3 g |
| `pumpkinseed_police` | -- | 7.1 s, 0.3 g | 4.6 s, 1.0 g | 3.2 s, 2.3 g | 2.0 s, 5.7 g | 1.4 s, 11.4 g |
| `bowfin` | 1.4 s | 7.0 s, 0.3 g | 4.5 s, 1.1 g | 3.1 s, 2.7 g | 2.0 s, 6.7 g | 1.4 s, 13.4 g |
| `pumpkinseed` | 2.6 s | 6.9 s, 0.3 g | 4.4 s, 1.0 g | 3.1 s, 2.5 g | 1.9 s, 6.3 g | 1.4 s, 12.7 g |
| `heterodon` | -- | 6.8 s, 0.6 g | 4.4 s, 1.6 g | 3.1 s, 3.2 g | 2.0 s, 8.0 g | 1.4 s, 15.9 g |
| `skipjack` | 2.2 s | 6.5 s, 0.9 g | 4.5 s, 2.0 g | 3.2 s, 4.0 g | 2.0 s, 9.9 g | 1.4 s, 19.8 g |
| `sinonatrix` | 3.0 s | 6.3 s, 0.7 g | 3.9 s, 1.7 g | 2.8 s, 3.5 g | 1.8 s, 8.7 g | 1.2 s, 17.4 g |
| `molaramsayi` | 4.1 s | 6.0 s, 0.8 g | 3.8 s, 2.0 g | 2.7 s, 4.0 g | 1.7 s, 10.0 g | 1.2 s, 20.0 g |
| `coronatrix` | 1.9 s | 5.9 s, 0.7 g | 3.4 s, 1.7 g | 2.4 s, 3.6 g | 1.5 s, 9.0 g | 1.1 s, 18.0 g |
| `coronatrix_police` | -- | 5.9 s, 0.7 g | 3.4 s, 1.7 g | 2.4 s, 3.6 g | 1.5 s, 9.0 g | 1.1 s, 18.0 g |
| `sinonatrix_police` | -- | 5.9 s, 0.8 g | 3.6 s, 2.0 g | 2.5 s, 4.0 g | 1.6 s, 10.0 g | 1.1 s, 20.0 g |
| `kanara_civ` | 1.8 s | 5.9 s, 0.3 g | 3.4 s, 0.9 g | 2.1 s, 2.8 g | 1.3 s, 7.6 g | 0.9 s, 15.3 g |
| `kanara` | 1.8 s | 5.8 s, 0.3 g | 3.3 s, 0.9 g | 2.0 s, 2.8 g | 1.3 s, 7.7 g | 0.9 s, 15.5 g |
| `varada` | 2.1 s | 5.4 s, 0.7 g | 2.9 s, 1.5 g | 1.7 s, 3.9 g | 1.0 s, 9.8 g | 0.7 s, 19.6 g |
| `xylophis` | 1.7 s | 5.4 s, 0.7 g | 2.9 s, 1.5 g | 1.6 s, 3.8 g | 1.0 s, 10.0 g | 0.7 s, 20.0 g |

- **Small ships gain too,** which the field alone does not give them. The couch is then the cheaper part that comes first.
- **It has to be measured in fights** before the limit is chosen: at 10% and below, small ships turn faster than before r3.

- **It is strong, not magic.** Before r3 most heavy ships turned in 3 to 6 seconds, and the field alone brings none of them back there (sec. 5.2).
- **It saves fuel too.** To turn half the weight as fast takes half the push.
- **Small ships gain little,** because their crew is the limit. That is what the couch is for.

## 6. The acceleration couch

| | |
| --- | --- |
| **What it does** | The crew stands 3 g for a short time, in place of 1 g. The field moves the ship and does nothing for the people in it |
| **Where** | In the seat, so it takes no slot. It has to be bought for each seat of the crew |
| **Who sells it** | Worlds with high technology. No relic matter |
| **Its price in play** | After a minute at 3 g the crew needs five minutes of rest. Passengers do not have one: with passengers on board the limit stays at 1 g |
| **What it gives** | `coronatrix` 5.9 to 4.4 s, `bowfin` 7.0 to 6.3 s. With one generator in field: 3.4 s and 4.2 s |

The numbers count on up to 12 turns a minute and three times the turning acceleration of today. They need a check against what NASA says about short loads.

## 7. The laws

It follows the laws of relic matter ([concept](2026-12-26-sensors-and-ship-computer.md) sec. 5.3):

| Law | Here |
| --- | --- |
| **It connects, it does not look** | The two halves tie the bow to the stern, so that both ends answer as one. The field connects the ship with itself |
| **Two halves only** | One core for one ship. Taken apart, it is two dead grains, unless both go into the next ship |
| **Every use spends it** | A core lasts for 30 full charges, 10 minutes of turning. Then you need another grain, and those are found, not made |
| **Use makes heat** | The hull glows faintly while it runs, and heats the ship (sec. 3.2) |

**More limits:** no field in thick air, and none beside a station, because the bays do not allow it. It cannot be switched on when the ship already spins faster than its crew allows.

## 8. How the player gets it: open

Chris wants to talk about it first. **Nobody needs the field to play well:** the couch, larger nozzles and lighter loads help too. The core needs relic matter, so the field stays rare in any case.

## 9. The autopilot and the AI copilot

- **The autopilot** reads the turning time from the card of abilities ([issue 310](https://github.com/mrchriswanderson/pioneer/issues/310)). It counts on the field only for as long as the charge lasts, and never switches a shield off by itself.
- **The AI copilot** may suggest it: "Bluenose behind us, field on for the turn?" Whether it may switch without asking is the captain's choice.
- **The enemy** sees the glow. A good pilot attacks in that moment, because a part of your shield is off.
- **Drones have no crew,** so only the hull limits them. They would gain most from a field, and should not get one before the fights have been measured.

## 10. What it takes to build

| Part | Where | Size (a guess) |
| --- | --- | --- |
| The turning weight | One factor in `DynamicBody::GetAngularInertiaAxes`, which the turning, the autopilot's turning time and the limits all use | Small |
| The switch, the charge, and the shield's part that is gone | `Ship::StaticUpdate`, and the shield value that the parts add up to | Medium. Today all generators share one store, so each one's part has to be kept apart |
| Field generators and cores as parts | `data/modules/Equipment/Internal.lua` | Small |
| The couch | The two limits in `src/ship/ShipTurning.cpp`, and rest for the crew | Small, the rest is medium |
| A button, the glow, and the display of the charge | Screens and shaders | Medium |
| Power generators, their fuels, and the heat gauge | Parts, goods, `Ship::StaticUpdate`, one display | Large. Shields and the field only, see sec. 3.3 |

**Order:** the couch first, because it stands alone. Then the field as a part that only tests can get, with fights measured before and after (`measure-fights.sh`).

**Release (Proposed):** the couch in r4. Power generators, heat and the field in r5, where the new goods are.

## 11. Open, for Chris

1. Should the field change only the turning, or the whole weight of the ship (sec. 4)?
2. Shield or field from the same generator, one at a time (sec. 2)?
3. Power and heat: only for shields and the field at first (sec. 3.3)?
4. How does the player get it (sec. 8)?

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version, with power generators, fuels and heat (Chris). |
