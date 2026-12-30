---
name: cs30-age
description: Change set cs30 -- every character has a birth date and a count of the time awake, and the game shows the age. Read it before you use or change ages, or add hibernation.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs30: everybody has an age

| | |
| --- | --- |
| **Change set** | cs30 |
| **Work item** | B-130, its first part, for r3.1 |
| **Status** | `LIVE-VERIFIED` in test copies |
| **Touches** | `data/libs/Character.lua`, `data/modules/CrewContracts/CrewContracts.lua`, `data/pigui/modules/info-view/02-personal-info.lua`, `data/pigui/modules/info-view/05-crew.lua` |
| **Files of ours** | `data/libs/CharacterAge.lua`, `data/lang/module-age/en.json`, `CustomCodeBuildScripts/tests/age.sh`. One line each in `Practice.lua` and `AIBridge.lua` ([cs03](cs03-ai-bridge.md)) |

## 1. Why (Chris, 2026-12-29)

"Right now let us track age, do we do that today?" The game did not. The stories around age come in r5, and hibernation in r6 (B-131), with very long sleeps in r8 (B-194).
**Age changes nothing else yet:** no skills, wages, retirement or death.

## 2. Two clocks

| Kept for each character | Means |
| --- | --- |
| `birthDate` | A game time in seconds, usually negative: before the year 3200 |
| `timeAsleep` | Seconds spent in hibernation. It is 0, and nothing sets it yet. **B-131 only has to add to it** |

Everything else follows from these and the game's clock. So no script counts, and a jump of 60 days needs no care.

| Method | Gives |
| --- | --- |
| `GetAge()` | Full years, by the time awake. **This is the age that the game shows** |
| `GetCalendarAge()` | Full years since birth |
| `GetAwakeTime()` | The time awake since birth, in seconds |
| `GetBirthday()` | The day, such as "27 Oct 3201" |
| `SetAge(years)` | Sets a new birth date. Without a number: the age of a new player |

They return `nil` only while no game runs, in the window for a new game.

## 3. Who is how old

- **The player starts at 25** (Claude's choice): old enough to have a license and a ship, and young enough for a long career and a retirement much later.
- **Everybody else is 20 to 64,** most often about 42. The age comes from the character's own `seed`, so the random numbers of other scripts stay the same.
- **Age and skill do not know each other.** A young veteran is possible.
- **Older saved games:** who has no birth date gets one when the game is loaded, and it is saved with the next save. The player is 25 at that moment. Loading the same old
  save again gives the same ages.

## 4. Where it shows

Press F3 for the ship's information. **Personal Information** shows age and date of birth. **Crew Roster** has a column for the age, and **More info** shows both. The advert **Crew for hire** shows
the age of each candidate. The AI finds everybody on board with `pioneer_status` and `all`. The words are in English only.

## 5. Tests (2026-12-29, hidden test copies)

`age.sh` plays these with a script:

| Checked | Result |
| --- | --- |
| A game started with the window for a new game: the player is 25 | Yes |
| A crew member hired from the advert, which showed the age | Yes |
| The AI bridge gives the name, age and birthday of both people on board | Yes |
| Three days before and after a birthday; ten years asleep: body 30, calendar 40 | Yes |
| Of 2000 new people, all were 20 to 64 years old | Yes |
| Saved and loaded: the same birth dates | Yes |
| A save without birth dates: everybody gets a plausible age, and keeps it after the next save | Yes |
| Two days in hyperspace: the awake time grew by two days, and a birthday on the way counted | Yes |

Also, by hand with `AGE_SAVE`: test saves from r1, r2, r2.1 and a build of r3 load, everybody gets an age, and keeps it after the next save. The three pages were seen in screenshots.

**Not tested:** a flight by a person, a real AI that reads the ages, the picture of the hiring advert (only its text was checked), "Recover" for a damaged saved game, and a trip of months. Such a trip
uses the same clock as the two days.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version. |
