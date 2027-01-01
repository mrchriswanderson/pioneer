---
name: cs90-people
description: Change set cs90 -- clients of story missions remember the player, greet them by what happened last, and a mission file can follow another one. Read it before you change People.lua, or write a mission with a second chapter.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2027-01-01
---

# cs90: people remember you

| | |
| --- | --- |
| **Change set** | cs90, on top of [cs89](cs89-deeds.md), the record of what you did |
| **Work item** | B-415, for r4.1 |
| **Status** | On its branch. Tested without the game, not in it (sec. 6) |
| **Touches** | Nothing of upstream's |
| **Files of ours** | `data/modules/People/People.lua`, `data/lang/module-people/en.json`, `data/missions/errands/chess-rematch.json`, `CustomCodeBuildScripts/tests/people.sh` and `people.lua`. Changes in `StoryMissions.lua` and `Check.lua` ([cs07](cs07-story-missions.md)) |

## 1. Why

Chris, 2027-01-01: "if they where happy with our work play across the storyline and missions". **Chris decided** (form Mac-0101-1bd9): what people remember goes back with an older saved game,
and what they think is shown in words with the reason. **The rest is Claude's choice:** the numbers, the texts and the first second chapter.

## 2. What you see

- **Somebody you worked for greets you** when you dock where they live: "There you are again! Last time you came 2 days early. I have told everybody here about it." Somebody you let down says that too.
- **They look the same** when they have work again, and they begin with what happened last.
- **A mission can follow another one.** Some days later the same client has more work, and begins as the first one ended. The first is "The pawn of the fourth year", after "Chess by freighter".

## 3. Who is remembered

- **The client of every story mission,** also of one that an AI wrote. The clients of the original missions are strangers with a new face each time, so they are not.
- **They live where the advert hung.** A passenger whom you brought to a place lives there from then on.
- **They are not in the game's own list of characters,** because the crew adverts would offer them as crew.

## 4. What they think

One number from -100 to 100, which only the scripts see. Words and reason come from [the record](cs89-deeds.md).

| How happy the client was | Counts | | The number | In words |
| --- | --- | --- | --- | --- |
| Delighted | +15 | | 50 and more | devoted |
| Glad | +8 | | 20 to 49 | glad |
| Content, or nobody judged it | 0 | | 5 to 19 | friendly |
| Disappointed | -8 | | -9 to 4 | unsure |
| Angry | -20 | | -10 and less | cold |

- **Time heals:** one point back toward 0 in 30 days, and above 30 points in 60 days.
- **Nobody blames you for a lost ship.** They are glad that you live.
- **A greeting comes** at most once in 20 days from one person, from one person each time you dock, not in the first half day after the mission, and not while you work for them.

## 5. A mission that follows another one

New fields of a mission file. An AI cannot send them, because it does not know what is in the record.

| Field | What it does |
| --- | --- |
| `after` | The id of the mission before. The client must be the same person |
| `request` | What the client says when the first one went well |
| `if_unhappy` | Instead, when they were disappointed or angry. It needs `{stop1}`, as the request does |
| `if_lost` | Instead, when the ship was lost |
| A first stop with `"place": "station:before"` | The station where the mission before ended. Not for one that ended where its advert hung, because that is where the next one hangs |

- **It hangs only where the client lives,** 3 days after the first one ended or later, and once. When nobody takes it, it comes back after a while.
- **Without the first mission it never shows.** It is not among the missions that the boards take by chance.

## 6. Tests

| Test | Result |
| --- | --- |
| `people`, with the real scripts and mission files, and stand-ins for the world | 48 checks, no failure |
| In a running game | A person who remembers was met in a hidden game, with the test `people-here` of [cs92](https://github.com/mrchriswanderson/pioneer/blob/cs/92-driver/CustomCodeDoc/change-sets/cs92-driver.md). **The second chapter of a story was not played** |

The test found one mistake in cs89: a deed knew only the star system where it ended, not the station.

The C++ test of the mission files passes too (`unit`, 2027-01-01).

## History

| When | What |
| --- | --- |
| 2027-01-01 | First version. |
