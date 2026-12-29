---
name: cs31-strange-star
description: Change set cs31 -- one strange star, the first research scene. A star dims, the player studies it, picks an explanation with the AI, tests it and decides which world gets the data. Read it before you change StrangeStar.lua or build the rest of research.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs31: one strange star

| | |
| --- | --- |
| **Change set** | cs31 |
| **Work item** | B-138 |
| **Status** | `AWAITING REVIEW`, for r4. A test app comes first, and nothing goes into master before r3 is published |
| **Touches** | none of upstream's files |
| **Files of ours** | `data/modules/StrangeStar/StrangeStar.lua`, `data/modules/StrangeStar/Window.lua`, `data/modules/AIBridge/AIBridge.lua` ([cs03](cs03-ai-bridge.md)), `data/modules/Standing/Standing.lua` and `data/lang/module-standing/en.json` ([cs15](cs15-standing.md)), `copilot/src/server.ts`, `business-brain/work/research.md`, `CustomCodeBuildScripts/tests/strange-star.sh` |
| **Related** | [The design](../2026-12-29-technology-tree.md) sec. 10 |

## 1. Why (Chris, 2026-12-29)

When should research start in the game? Chris chose "A small strange-star scene in r4, the rest from r5".

## 2. The scene

| Step | What happens |
| --- | --- |
| Notice | In flight, a reading does not fit: a star is darker than the star chart says. The window **Research** opens |
| Study | **Study the star** collects 6 hours of dimming. Time may run fast. The window draws the curve |
| Explain | An AI that listens writes two or three explanations in its own words. Without one, the ship shows its own list. The player picks one |
| Test | **Watch in two kinds of light** works from here and takes 2 hours of dimming. **Go there and look** takes 1 hour within 1.5 AU of the star |
| Decide | Two worlds want the data. The player docks at one of them and gives it, or keeps it |
| Later | After 60 days other ships have looked, too. Wrong data costs trust |

**Three causes:** a cloud of dust, a moon that breaks apart, something that was built.

| If it is | Infrared light | Close look |
| --- | --- | --- |
| Dust | Dims less | A warm glow, nothing solid |
| A moon | Dims less | Warm broken rock with dust |
| Built | Dims the same | Flat, even shapes in a row, too cold |

- The test in two kinds of light can rule out, but it cannot tell dust from a moon. Then the explanation is **supported**. The close look makes it **proven**, which pays more.
- **The answer is rolled for each game** and saved. Neither the window nor an answer to the AI shows it. In about a third of the games the curve looks like that of another
  cause, so the shape is only a hint.
- **Light is real.** From 11 light years away the ship sees what happened 11 years ago.

## 3. Choices that Claude made, easy to change

All numbers are at the top of `StrangeStar.lua`.

| Choice | Now |
| --- | --- |
| Which star | One without people and with a single sun, 3 to 14 light years from the start. Nearer than 9 there is none around Sol |
| Who wants the data | The world at the start: it tells everybody, pays $300 or $600, and trusts you more. The nearest world of another power: it keeps the data secret and pays $900 or $1,800, and the first one likes you less |
| How to deliver | Dock there |
| The instrument | A stand-in that every ship has, until the sensors of r4 are built (B-041) |
| What is kept | The star, the cause, how sure, the date and who got it. The technology tree of r8 can use that |

## 4. The AI's part

The tool `pioneer_research` has `look`, `watch`, `stop` and `explain`. The AI cannot choose an explanation and cannot give data away: both are buttons for the player. The game
refuses an explanation that has already failed, and a single one, because then there is no choice.

## 5. Tests (2026-12-29, hidden test copies on a Mac)

| Checked | Result |
| --- | --- |
| `strange-star.sh`: the whole scene without an AI, once for each answer, with wrong first guesses and short hours | Pass |
| From Mars to the star and back, with a script in the place of the AI: noticed, studied, a wrong guess ruled out, a second one proven, docked, paid, trust up, all in the Log Book | Yes |
| Saved and loaded in the middle | The scene goes on |
| Explaining or testing too early, a single explanation | Refused, with the reason |
| A game that was saved with r2.1 | Gets its star after the next launch |

**Not tested:** a person playing it, a real AI app, the scene from the starts at New Hope and at Barnard's Star, flying to the rival world with the data, the types of the copilot
(`npm run check`), and Windows.

**Known limits**

- Nothing of the dust or the pieces can be seen in space. The dimming is only a reading.
- The ship from the start at Barnard's Star has no hyperdrive, so there only the test in two kinds of light is possible at first.
- One star for each game.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version. |
