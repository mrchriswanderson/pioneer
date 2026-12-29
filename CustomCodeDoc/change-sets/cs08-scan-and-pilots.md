---
name: cs08-scan-and-pilots
description: Change set cs08 -- pilots of different skill, a scan of the ships you meet as one report, the log of your fights, and the chance of winning. Read it before you change what is known about another ship, or how hard a fight is.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-26
---

# cs08: scanning ships, pilots with different skill, and the chance of winning

| | |
| --- | --- |
| **Change set** | cs08 |
| **Work item** | B-072, B-075, B-076 |
| **Status** | `COMMITTED` |
| **Touches** | `src/ShipAICmd.cpp`; new: `data/modules/CombatPilots/CombatPilots.lua`, `data/modules/AIBridge/Scan.lua` |
| **Related** | [cs03](cs03-ai-bridge.md), [cs09](cs09-beam-crash.md), [pirates and deception](../2026-12-26-pirates-alliances-and-deception.md) sec. 4 |

## 1. Why (Chris, 2026-12-26)

"Can we have the AI give the chance of winning based on the size, weapon that they can scan for and the type of pilot they can guess". And: "The same design
will be there for ships we encounter that we can scan to understand there ship specs, unless they have technology to fool us".

## 2. Pilots

The combat autopilot had one fixed skill for everybody, 0.5, for aiming and for dodging. It now reads both from the ship: `pilot_aim_error` and `pilot_dodge_error`.
A ship without them flies as before, also the player's. Lower is better.

| Pilot | Aim | Dodge | In the weakest ships | In the strongest |
| --- | --- | --- | --- | --- |
| Beginner | 1.2 | 1.1 | 50 of 100 | 10 of 100 |
| Regular (upstream's only pilot) | 0.5 | 0.5 | 40 | 40 |
| Veteran | 0.3 | 0.3 | 8 | 35 |
| Ace | 0.12 | 0.1 | 2 | 15 |

- `CombatPilots.lua` wraps the `Make...` functions of `ShipBuilder.lua`, with which every mission and pirate script makes its ships. So no script of upstream changes.
- **The police are regulars.** Traders that do not come from `ShipBuilder` stay regulars too.
- The pilot is saved with the ship.
- **Weak ships are now easier than before on average, and strong ones harder.**

## 3. The scan: one report

`Scan.report` is the only place where the copilot looks at another ship. Everything else reads its report: each value, how sure it is, and when it was seen. A device
that deceives a scanner ([cs14](cs14-mask.md)) changes this one function. Since cs14 the game's own scanner panel on the screen reads it too.

| With | It knows |
| --- | --- |
| No scanner | Name, type, hull and size of that type. Guns and shields are guessed from what fits, 30% sure |
| Target scanner | Also the hull and shields now, the mass, and whether it is armed |
| Advanced target scanner | Also which guns, how strong the shields are, and missiles |

**No scan shows the pilot.** The AI gets a guess, from how many of the seconds within 4 km had a hit. The log of the last 30 fights is in the saved game, with the guess, not the truth.

## 4. The chance of winning

Two sides wear each other down. The player shoots the weakest enemy first, and all that are left shoot back. Hull and shields stand against damage per second, the size of the target
and the pilot. The result is a chance with a range. The range holds the likely pilots, and what is only guessed.

## 5. Tests (2026-12-26, on a Mac)

**176 fights** between ships that the combat autopilot flew, 1 against 1 to 3, with random ships, guns, shields and pilots. The numbers in `Scan.lua` were fitted to them, and
checked on fights that were left out of the fit. Here the true guns, shields and pilots were known. In play some of it is a guess, so the estimate is less exact.

| The estimate said | Fights | Really won |
| --- | --- | --- |
| Below 20% | 102 | 1% |
| 20 to 40% | 13 | 23% |
| 40 to 60% | 9 | 66% |
| 60 to 80% | 7 | 57% |
| 80% and more | 28 | 96% |

17 more fights were not over after 5 or more minutes, 14 of them against beginners. The middle rows have few fights and are rough.

- **Seconds with a hit**, of all seconds within 4 km: beginner 11%, regular 44%, veteran 77%, ace 71%. So a guess tells a beginner from a good pilot, but a veteran hardly from an ace.
- **Beams** did about half of what their numbers promise. We did not look for the reason.
- **In practice fights** through the copilot: four won, one lost. Against three pirates it said 46% before the lost fight and 18% near its end,
  and 43% before the one that was won.
- Pilots and the log's place in the saved game: saved and loaded in the running game. The log was empty then, and a log with fights in it was not saved and loaded.
- **The last 76 fights** ran with cs09, without a crash.
- **Not tested:** the advanced scanner, police in a fight, real pirates after a jump, and a fight with this estimate by a person.

## History

| When | What |
| --- | --- |
| 2026-12-26 | First version. |
