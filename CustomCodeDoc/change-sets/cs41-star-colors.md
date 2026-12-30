---
name: cs41-star-colors
description: Change set cs41 -- the color of a star is computed by code of our own from published physics, in place of code that was copied from a website without a clear license. Read it before you change star colors or merge upstream's src/galaxy/SystemBody.cpp.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs41: star colors of our own

| | |
| --- | --- |
| **Change set** | cs41 |
| **Work item** | B-179 |
| **Release** | r3.1 (Chris, 2026-12-29) |
| **Status** | `LIVE-VERIFIED`: seen by Claude in hidden games, old next to new. Chris has not judged the look yet |
| **Touches** | `src/galaxy/StarColor.h`, `src/galaxy/StarColor.cpp`, `src/galaxy/SystemBody.cpp`, `src/test/TestStarColor.cpp` |

## 1. Why

Upstream's code for the color of a star names a page on Shadertoy as its source, and its author wrote that it was copied from there. We found no license for it that we can rely on.

## 2. What it does now

`StarColor::FromTemperature` computes the light of a black body and what the eye and the screen make of it. Every step is published:

| Step | Source |
| --- | --- |
| Light of a body at a temperature | Planck's law, with the constant hc/k from CODATA 2018 |
| How the eye sees each wavelength | The fit to the CIE 1931 observer by Wyman, Sloan and Shirley, [Journal of Computer Graphics Techniques 2(2), 2013](https://jcgt.org/published/0002/02/01/) |
| Color on the screen | The matrix and the curve of sRGB, IEC 61966-2-1 |

The brightest of red, green and blue is always 255, as before. Below 1000 K the color stays that of 1000 K, so planets and empty data give a valid color too.

**How it was written:** from the formulas above, by an AI agent (Claude). The old function was cut out by its line numbers and its text was not used as a model. The same agent had looked at the old file
earlier on the same day, for the check of the licenses, so this is not a "clean room" in the strict sense.

## 3. What looks different

The old colors were darker and stronger than the light of a real star. The shaders expect sRGB (`toLinear` in `data/shaders/opengl/sRGB.glsl`), and now they get it:

| Star | Temperature | Old | New |
| --- | --- | --- | --- |
| M, red | 3000 K | 255 117 37 | 255 185 110 |
| K, orange | 4000 K | 255 162 94 | 255 212 166 |
| G, the Sun | 5772 K | 255 224 210 | 255 241 234 |
| A, white | 10000 K | 142 175 255 | 205 217 255 |
| O, blue | 30000 K | 69 117 255 | 162 187 255 |

So stars, and the light that they throw on ships and planets, are paler and closer to nature. If Chris likes the strong colors better, a single line can make ours stronger.

**Saved games:** the color is computed again at every load, so old saved games work and show the new colors.

## 4. At an upstream merge

Upstream may change `GenerateStarColor` in `src/galaxy/SystemBody.cpp`. Keep ours, and do not take the old function back.

## 5. Tests

`src/test/TestStarColor.cpp`: the chromaticity at 2856 K (CIE illuminant A), 6500 K and 10000 K against published values; red, white and blue stars; no jump between 1000 K and 200000 K; planets and
empty data.

**In the game** (2026-12-29, hidden windows): one saved game at each of three stars, opened with a build without cs41 and with one with it, and a picture from the same place.

| Star | Old | New |
| --- | --- | --- |
| Barnard's Star, red, 3134 K | A strong orange disk and glow | A pale orange disk and glow |
| The Sun | A white disk, a pink-beige glow | A white disk, an almost white glow |
| Achernar, blue, 17429 K | A white disk, a deep blue glow | A white disk, a pale blue glow |

The light on the ship changes in the same way. The saved games were made with the new build. **Not tested:** landscapes and skies of planets under the new light.

## History

| When | What |
| --- | --- |
| 2026-12-29 | Seen in hidden games, old next to new. |
| 2026-12-29 | cs41 in place of cs40, which the ship parts already use. The branch is still called `cs/40-star-colors`. |
| 2026-12-29 | First version (Chris: our own star colors come in r3.1). |
