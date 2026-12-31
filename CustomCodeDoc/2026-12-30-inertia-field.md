---
name: 2026-12-30-inertia-field
description: The design of the inertia field, a device that lets a ship turn as if it had 25% or 10% of its weight, and of power generators, their fuels and heat -- how a shield generator runs the field, what it does to shields and cargo weight and its limits. Read it before any work on turning technology or shield generators.
metadata:
  status: draft -- decided by Chris on 2026-12-30: two fields, 25% and 10%, 20 seconds for each charge, no couch. On 2026-12-31: the part is called inertia field dampener, is sold in shops and comes in r4, and a relic focus module makes it 10%. The rest is a proposal, and nothing is built
  owner: Chris
  written: 2026-12-30
---

# The inertia field, and the power behind it

**What this is.** A design for B-339 ([issue 317](https://github.com/mrchriswanderson/pioneer/issues/317)): a device that lets ships turn faster than their thrusters allow. **What this is not:** code. Everything is **(Proposed)** unless it names Chris. All times are calculated, not flown.

> **Chris, 2026-12-30:** "What we need to invent is some technology that make space easier to turn in."
> On the field (form Mac-1230-cb2d): "How do we power the deploy the 'inertia field' for a ship, it would be like the force fields, and maybe we can talk about how work together or maybe only some shield generator can do one at a time on cannot do 'inertia fields'. Also we would just calculate the ship as less weight, even with cargo?"
> On power, the same day: "What we can talk about is different energy sources, as that make sense to find and find special elements. So power generator and heat created is key to talk about."
> And at 8:02 PM: "I not a fin of the couch. We need to keep it simpler. So we have two type of Fields, one at 25% and one at 10%. For now the seconds by a charge for 20 seconds make sense, but as we work out more tech and power sources, we will review this for different devices."
> **On 2026-12-31** (form Mac-1230-27cf), to shops on worlds with high technology, in r4: "A - We have a tech level right, what is that level for the plants we have access to visit right now? And for the 'field' can we call it the 'inertia field dampener' and we have the 25% as the base and 10% when we find the 'relic focus module' to enhance the effects."

## 1. In short

| Question | Answer |
| --- | --- |
| **What does it do?** | The ship turns as if all its weight sat closer to its middle, like a skater who pulls in the arms |
| **Does the ship weigh less?** | For turning, yes, with its cargo and fuel. For everything else no (sec. 4) |
| **What powers it?** | The charge of a shield generator (sec. 2). A power generator fills that charge, and its fuel is something to find (sec. 3) |
| **What limits it?** | Heat. Too much of it, and the field and the shields stop (sec. 3.2) |
| **How strong is it?** | **The inertia field dampener** brings the weight down to 25%. With a **relic focus module** in it, to 10% (Chris). Cargo and fuel count too |
| **And the crew?** | Feels the same percentage of the force. So a turn of 4 g feels like 1 g at 25% (Chris's idea) |
| **How long?** | 20 seconds of turning for each charge (Chris, to be reviewed with new power sources) |
| **Shield and field at once?** | One generator does one or the other. A ship with two can use one for each |
| **Can every generator do it?** | No. A field generator is a part of its own |
| **What does it cost?** | Its part of the shield while it runs, and heat that others see |
| **Who gains?** | Every ship |

## 2. Power: the shield generator

**Shields have a store today:** a charge that hits use up, and that fills again in 250 seconds (`Ship::StaticUpdate` in `src/Ship.cpp`). The field uses that charge. Where the power to fill it comes from is not in the game yet: every part shows "Power draw", but the value is always 0 (B-173). That is sec. 3.

| | Ordinary shield generator | **Inertia field dampener** |
| --- | --- | --- |
| **Slot** | Shield, size 1 to 4 | The largest shield slot of the ship, in place of a shield generator. A second one adds time, not strength |
| **Shield** | Yes | Yes, as strong as an ordinary one of its size |
| **Inertia field** | Never | Yes, after a switch. One at a time |
| **Where it comes from** | Shops | **The dampener, 25%:** shops of tech level 9 and more (sec. 8). **The relic focus module, 10%:** no shop has it, you find it. It goes into the dampener, and holds a relic core: a grain of relic matter that is split in two |

**How it runs:**

1. **You switch a generator to field.** It takes 3 seconds. Its part of the shield is gone during that time and afterwards. The other generators go on as shields.
2. **The field works only while the ship turns,** and only then uses charge. A full charge lasts for 20 seconds of turning: about three half turns of a heavy ship at 25%.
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

- **Relic matter is not a fuel.** The power generator makes the field run. A relic core makes the 10% possible.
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

**How strong it is:** a fixed percentage, 25% or 10%, of everything that the ship weighs right now. So a full ship still turns more slowly than an empty one. The first draft had a formula with the size of the generator, and it is gone, because it was harder to understand.

## 5. What it gives

Seconds for a half turn, the slower way, fully loaded, with the larger side nozzles of r4 ([cs78](https://github.com/mrchriswanderson/pioneer/blob/cs/78-side-nozzles/CustomCodeDoc/change-sets/cs78-side-nozzles.md)). `Before r3` was measured in the game ([cs16](change-sets/cs16-ship-turning.md) sec. 5), the rest is calculated.
Three police ships were not measured then, and the `heterodon` is new. The last two columns are what the turn really makes at the pilot's seat. **The crew never feels more than 1 g.**

| Ship | Before r3 | No field | 25% | 10% | Most g at 25%, real | Most g at 10%, real |
| --- | --- | --- | --- | --- | --- | --- |
| `dsminer` | 12.7 | 30.0 | 15.0 | 9.5 | 0.5 | 1.2 |
| `lodos` | 8.3 | 19.2 | 9.6 | 6.1 | 1.4 | 3.5 |
| `vatakara` | 5.0 | 18.1 | 9.1 | 5.7 | 1.4 | 3.4 |
| `bluenose` | 3.2 | 15.0 | 7.5 | 4.7 | 1.1 | 2.7 |
| `venturestar` | 4.3 | 14.9 | 7.4 | 4.7 | 1.2 | 3.1 |
| `malabar` | 4.0 | 14.7 | 7.3 | 4.6 | 2.1 | 5.3 |
| `ac33` | 3.7 | 13.0 | 6.5 | 4.1 | 1.8 | 4.4 |
| `storeria` | 4.8 | 12.1 | 6.0 | 3.8 | 2.9 | 7.2 |
| `nerodia` | 5.9 | 9.9 | 4.9 | 3.1 | 3.1 | 7.6 |
| `deneb` | 3.2 | 9.6 | 4.8 | 3.0 | 3.0 | 7.5 |
| `natrix` | 4.6 | 8.6 | 4.3 | 2.7 | 3.1 | 7.6 |
| `wave` | 2.8 | 8.3 | 4.1 | 2.6 | 2.4 | 5.9 |
| `molamola` | 3.2 | 8.0 | 3.9 | 2.4 | 1.2 | 2.9 |
| `lunarshuttle` | 2.2 | 7.8 | 3.7 | 2.3 | 2.5 | 6.1 |
| `pumpkinseed_police` | -- | 7.1 | 3.2 | 2.0 | 2.3 | 5.7 |
| `bowfin` | 1.4 | 7.0 | 3.1 | 2.0 | 2.7 | 6.7 |
| `pumpkinseed` | 2.6 | 6.9 | 3.1 | 1.9 | 2.5 | 6.3 |
| `heterodon` | -- | 6.8 | 3.1 | 2.0 | 3.2 | 8.0 |
| `skipjack` | 2.2 | 6.5 | 3.2 | 2.0 | 4.0 | 9.9 |
| `sinonatrix` | 3.0 | 6.3 | 2.8 | 1.8 | 3.5 | 8.7 |
| `molaramsayi` | 4.1 | 6.0 | 2.7 | 1.7 | 4.0 | 10.0 |
| `coronatrix` | 1.9 | 5.9 | 2.4 | 1.5 | 3.6 | 9.0 |
| `coronatrix_police` | -- | 5.9 | 2.4 | 1.5 | 3.6 | 9.0 |
| `sinonatrix_police` | -- | 5.9 | 2.5 | 1.6 | 4.0 | 10.0 |
| `kanara_civ` | 1.8 | 5.9 | 2.1 | 1.3 | 2.8 | 7.6 |
| `kanara` | 1.8 | 5.8 | 2.0 | 1.3 | 2.8 | 7.7 |
| `varada` | 2.1 | 5.4 | 1.7 | 1.0 | 3.9 | 9.8 |
| `xylophis` | 1.7 | 5.4 | 1.6 | 1.0 | 3.8 | 10.0 |

- **25% brings 6 of 24 ships back to their speed before r3 or beyond it, and 10% brings 17.** So the 10% has to stay rare, and the fights have to be measured with both.
- **5% was calculated too,** and is left out: nearly every ship would be faster than ever before.
- **Without the larger nozzles** the heaviest ships stay slow: an `ac33` would need 26 seconds at 25%. The field does not replace them.
- **It saves fuel too.** To turn a quarter of the weight as fast takes a quarter of the push.

## 6. Dropped: the acceleration couch

Chris, 2026-12-30: "We need to keep it simpler." The field protects the crew itself, so a seat for hard turns is not needed.

## 7. The laws

The 10% field follows the laws of relic matter ([concept](2026-12-26-sensors-and-ship-computer.md) sec. 5.3):

| Law | Here |
| --- | --- |
| **It connects, it does not look** | The two halves tie the bow to the stern, so that both ends answer as one. The field connects the ship with itself |
| **Two halves only** | One core for one ship. Taken apart, it is two dead grains, unless both go into the next ship |
| **Every use spends it** | A core lasts for 30 full charges, 10 minutes of turning. Then you need another grain, and those are found, not made |
| **Use makes heat** | The hull glows faintly while it runs, and heats the ship (sec. 3.2) |

**More limits:** no field in thick air, and none beside a station, because the bays do not allow it. It cannot be switched on when the ship already spins faster than its crew allows.

## 8. How the player gets it

**Decided by Chris on 2026-12-31:** the dampener is sold in shops on worlds with high technology, and comes in r4. The relic focus module is found, not bought. **Nobody needs either to play well:** larger nozzles and lighter loads help too.

**Tech level 9 (Proposed).** Each station has a level from 1 to 12, and sells parts up to its own level. For comparison: the small shield needs 5, the mask 8, the largest shield but one 9, the hyperspace cloud analyzer 10.

| Level needed | Stations within 40 light years of Sol | Of the 27 in Sol |
| --- | --- | --- |
| 7 | 51% | 14 |
| 8 | 36% | 12 |
| **9** | **25%** | **7** |
| 10 | 15% | 6 |
| 11 | 8% | 4 |

**Stations with level 9 and more, close to the start:**

| System | Light years | Stations |
| --- | --- | --- |
| Sol | 0 | Torvalds Platform at Earth 12, Mexico City 10, Cydonia on Mars 9, Oasis City and Daniel's Haven on Titan 11, Port Makenzie on Titan 10, Poseidon Station on Triton 11 |
| Proxima Centauri | 4.2 | One of 12, one of 11 |
| Barnard's Star | 5.9 | One of 9 |
| Sirius | 8.6 | One of 12 |
| Epsilon Eridani | 10.0 | Two of 9, both on New Hope |
| Ross 248 | 10.3 | One each of 11, 10 and 9 |

Mars High, where many test flights begin, has 6. So the player has to travel a little. **How this was found:** calculated for all 827 stations within 40 light years with the game's own generator and the formula in `SpaceStation.GetTechLevel`, not looked up in a running game. Mars High came out as the 6 that the game had shown before. A station can be sold out, most often of parts near its own level.

## 9. The autopilot and the AI copilot

- **The autopilot** reads the turning time from the card of abilities ([issue 310](https://github.com/mrchriswanderson/pioneer/issues/310)). It counts on the field only for as long as the charge lasts, and never switches a shield off by itself.
- **The AI copilot** may suggest it: "Bluenose behind us, field on for the turn?" Whether it may switch without asking is the captain's choice.
- **The enemy** sees the glow. A good pilot attacks in that moment, because a part of your shield is off.
- **Drones have no crew,** so only the hull limits them. They would gain most from a field, and should not get one before the fights have been measured.

## 10. What it takes to build

| Part | Where | Size (a guess) |
| --- | --- | --- |
| The turning weight and the limits of the crew | One factor in `DynamicBody::GetAngularInertiaAxes`, which the turning and the autopilot's turning time use, and the same factor on the limits in `src/ship/ShipTurning.cpp` | Small |
| The switch, the charge, and the shield's part that is gone | `Ship::StaticUpdate`, and the shield value that the parts add up to | Medium. Today all generators share one store, so each one's part has to be kept apart |
| The dampener and the module as parts | `data/modules/Equipment/Internal.lua` | Small |
| A button, the glow, and the display of the charge | Screens and shaders | Medium |
| Power generators, their fuels, and the heat gauge | Parts, goods, `Ship::StaticUpdate`, one display | Large. Shields and the field only, see sec. 3.3 |

**Order:** first the dampener, 25%, with the shield charge of today, which needs no power generators, and fights measured before and after (`measure-fights.sh`). Then power generators and heat, then the 10%.

**Release:** the dampener in r4 (Chris). (Proposed) Power generators, heat and the relic focus module in r5, where the new goods are.

## 11. Open, for Chris

1. Is tech level 9 right for the dampener (sec. 8)?
2. Shield or field from the same generator, one at a time (sec. 2)?
3. Power and heat: only for shields and the field at first (sec. 3.3)?

## History

| When | What |
| --- | --- |
| 2026-12-31 | The names: inertia field dampener, and relic focus module. The dampener is sold in shops, in r4 (Chris). Sec. 8 has the tech levels of the stations around Sol. |
| 2026-12-30 | Two fields, 25% and 10%, that protect the crew too. No couch (Chris). The formula by generator size and the tables of other percentages are gone. |
| 2026-12-30 | First version, with power generators, fuels and heat (Chris). |
