---
name: 2026-12-31-navigation-lights
description: A draft design for the red and green navigation lights of ships (B-357) -- on in flight, a switch for the player and the AI, pirates that fly dark, the rule for ship models, and the tests. Read it before any work on the lights of a ship, on a new ship model, or on what the transponder switch does.
metadata:
  status: draft, not decided -- Chris wants ships to have lights, a written design and tests (2026-12-31); the rest is Claude's proposal, and nothing is built
  owner: Chris
  written: 2026-12-31
---

# Navigation lights

**What this is.** A design for B-357, [issue 350](https://github.com/mrchriswanderson/pioneer/issues/350): every ship shows red and green lights in flight.
**What this is not:** code, or a promise. Everything is **(Proposed)** unless it names Chris.

> **What Chris said (2026-12-31):** "How do we document the design to have lights, and we need to test also. Where does the menu ship display fit into the releases?"

| Question | Answer (Proposed) |
| --- | --- |
| **When are the lights on?** | Always, unless somebody switches them off (sec. 2) |
| **Who can switch them off?** | You, your AI copilot, and a program of the ship computer (sec. 3) |
| **Who flies dark?** | Pirates that keep their transponder off (sec. 4) |
| **How do we know they are right?** | Three tests, and one look by Chris (sec. 6) |
| **When?** | r4, after r3.2 is published (sec. 7) |

## 1. What the game does today

Read in the code of master `220c4f1cc`. The places of the lights were read from the model files on 2026-12-31.

- **In flight every ship is dark.** `Ship::TimeStepUpdate` (`src/Ship.cpp:1160`) switches the lights on only while the landing gear is out.
- **Red and green take turns:** each is on for one second, then the other. Lights without a color in their name are blue and stay on (`src/NavLights.cpp`).
- **All 27 ships and the escape pod have red and green lights.** Missiles have none. On 25 of the ships every red light is on the left and every green one on the right. Three models have a mistake:

| Model | Mistake |
| --- | --- |
| **Bowfin** | One of its 8 green lights is on the left (`navlight_green__010`) |
| **Mola Ramsayi** | Two green lights are on the middle line, on top (`navlight_green_006` and `navlight_green_000`) |
| **Escape pod** | Red and green are swapped. A third light, a red one, is on the middle line below |

- **The clock of the lights only counts up** (`m_time`, a `float`). After about 100 days of game time its smallest step is a second, so a light that changes every second no longer does so evenly. Today it runs only while the gear is out. With lights that are always on, it has to start again after each round.

## 2. What the lights do

- **On in flight and in port**, for every ship. The landing gear no longer matters.
- **Steady, not blinking.** Ships and aircraft on Earth do it that way, and both colors together tell which way a ship points: red and green from the front, one color from the side. Lights on stations go on as today.
- **They only show.** No sensor finds a ship better by its lights in r4. A dark ship is harder to see through the window, and that is all.

## 3. The switch

| Who | How |
| --- | --- |
| **The player** | A button beside the transponder switch of cs46, in the corner of the radar screen. It says "Lights on" or "Lights off" when the mouse is on it |
| **The AI copilot** | `lights`, on or off, beside `transponder` in the same tool. It writes a line in the chat, as for the transponder |
| **A program** | `order.lights(true)` and `order.lights(false)` |

- **It is saved with the ship,** in the same way as the transponder switch. A saved game from before has no such value, and its ships have their lights on.
- **A new ship starts with its lights on.**

## 4. The transponder, and who flies dark

The transponder is the radio that says where a ship is ([sensor parts](2026-12-29-sensor-parts.md) sec. 4.2). It works up to 1,000,000 km away, and lights only as far as the eye sees. So they stay **two switches**:

| Ship | Transponder | Lights |
| --- | --- | --- |
| **Traders, police, station traffic** | On (Chris, 2026-12-29) | On |
| **Pirates** | Off (Chris, 2026-12-29) | Off |
| **You** | On at first, your choice | On at first, your choice |

- **Quiet running** (r5) switches off both: `order.quiet(true)`.
- **The law near a station** (sec. 6.2 there) asks for both. cs46 leaves that law for later, so in r4 nobody is warned.
- **A dark ship without a transponder is a warning by itself.** The game doesn't need to say more.

## 5. The rule for every ship model

**Red on the left, green on the right, as the pilot sees it.** In the model file the pilot looks along -z, so left is a negative x.

1. At least one `navlight_red_...` and one `navlight_green_...` on every ship and on the escape pod. Missiles need none.
2. No red light on the right, no green light on the left, and neither of them on the middle line.
3. A light on the middle line gets another name, such as `navlight_blue_...`. Only red, green and blue have a picture of their own here: any other name shines blue.

The Heterodon (B-336, a draft) follows the rule. The skill for new ships already says "red left, green right", but its check does not look at the sides yet. The three models of sec. 1 are corrected by giving their lights the right names.

## 6. The tests

| Test | What it does | What it proves |
| --- | --- | --- |
| **1. All models** | Reads the lights of every ship model and checks the rule of sec. 5. It needs no running game | A new ship with swapped colors is found at once |
| **2. Pictures** | The ship view of the main menu ([PR 307](https://github.com/mrchriswanderson/pioneer/pull/307)) gets a "Lights" button beside legs, door and flames. The test takes a picture of each ship from the front, and somebody looks at them | The lights really shine, in the right color, and none is inside the hull |
| **3. A short flight** | A hidden game: take off, gear in, lights still on. Switch off by button, by the AI and by a program. Save, load, still off. Then a pirate, a trader, and a saved game from before | The switch works and is kept, and the right ships are dark |

- **Test 1 was tried out** while this was written: it found the three mistakes of sec. 1. It has to fail on the models of today, and pass after they are corrected.
- **Test 3 also sets the clock far ahead,** to 1,000 days, and checks that the lights of a station and a ship still work.
- **Chris looks once:** are steady lights right, and are they too large on a small ship? Each light is drawn 2.5 m wide today, on every ship.

## 7. The order of work

1. **After r3.2 is published:** the ship view (PR 307) goes in first, because test 2 needs it.
2. **The lights:** correct the three models, add test 1, then the lights in flight and the "Lights" button.
3. **The switch** comes after cs46 ([PR 115](https://github.com/mrchriswanderson/pioneer/pull/115)), which brings the transponder switch and knows which ships are pirates.

The changes to upstream's files are small: `Ship.cpp`, `NavLights`, `ModelSpinner`, and names in three model files.

**Not known yet:** what the lights of many ships cost in speed (a guess: almost nothing, since a light is one flat picture), and from how far away they can be seen.

## History

| When | What |
| --- | --- |
| 2026-12-31 | First version. |
