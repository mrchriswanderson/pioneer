---
name: cs91-people-here
description: Change set cs91 -- the list "People here" in the lobby of a station, strangers to talk to, and the search for a person from station to station. Read it before you change Here.lua or Search.lua, or write another search.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2027-01-01
---

# cs91: people here, and a search for somebody

| | |
| --- | --- |
| **Change set** | cs91, on top of [cs90](cs90-people.md), people who remember you |
| **Work item** | B-416, for r4.1 |
| **Status** | On its branch. Tested without the game, not in it (sec. 6) |
| **Touches** | Upstream's `data/pigui/modules/station-view/01-lobby.lua` (3 lines), `data/pigui/libs/chat-form.lua` and `data/pigui/modules/info-view/04-missions.lua` (1 line each, with a comment) |
| **Files of ours** | `data/modules/People/Here.lua`, `data/modules/People/Search.lua`, `data/pigui/libs/people-here.lua`, `data/missions/searches/the-pilot-who-turned-back.json`. More in `People.lua` and its texts, and in the test `people` |

## 1. Why

Chris, 2027-01-01: "start thinking about finding people on stations we need to seek out". **Chris decided** (form Mac-0101-1bd9): a list "People here" in the station's lobby, and you choose whom to talk to.
**The rest is Claude's choice,** also the story of the first search.

## 2. What you see

In the lobby, under the facts about the station, with a button "Talk" before each:

```text
People here
  Amara Osei, Doctor          wants to ask you something
  Ilse Kovar, Dock foreman    may know something
  Viktor Lindqvist, ...       friendly: you came in time
  A stranger, Welder          you have not met
```

- **At most five:** people of a search first, then those who remember you, then two or three strangers.
- **Strangers stay for a week,** then there are others. They say a sentence. The first one names goods that are really cheap here, if there are any.
- **The window is that of the adverts,** and ends with "Goodbye" instead of "Hang up".

## 3. The search

1. **Somebody who trusts you asks,** face to face, never on a board. You decide if you listen.
2. **They name a first station.** There somebody "may know something" and sends you on.
3. **The third station at most has the person.** You talk, and choose what to do about it.
4. **You go back and tell.** Both remember what you chose.

**It is fair:** all stations are in one star system, there is no deadline, no fight and no pay. Every stranger can tell you again where to ask next, and the search stands in the list of missions with all that you heard.
One other station in reach is enough. Without any, the client does not begin.

**The first search is "The pilot who turned back".** Doctor Amara Osei asks it, 3 days or more after you brought her "Medicine for ward four" in time.

## 4. A file with a search

In `data/missions/searches`. An example is `the-pilot-who-turned-back.json`. A bad file is named in the log and left out.

| Field | What it holds |
| --- | --- |
| `after` | The id of the story mission that must have gone well, for the same client |
| `client`, `person` | Name, job and gender |
| `request` | What the client says. It must have `{next}`, the first place |
| `tips` | One for each place before the last: `who` is there, and the `message`, with `{next}` |
| `found` | What the person says when you find them |
| `choices` | 1 to 4: `say` (you), `answer` (the person), `report` (the client, when you come back), `later` (the person, when you meet again), and `trust` from -20 to 20 |
| `thanks` | What the client says last |

**The author writes who and why. The game decides where.** Other gaps are `{person}`, `{client}` and `{home}`.

## 5. In the record

A search is a mission of the type `Search`. Its deed ([cs89](cs89-deeds.md)) has the id of the file in `story` and what you chose in `choice`. The client is glad, which counts 8 points, and the person gets the `trust` of your choice.

**The AI copilot** sees the search in the list of missions, with all that you heard. It cannot see the list "People here" or talk to people before `AIBridge.lua` is split (B-333).

## 6. Tests

| Test | Result |
| --- | --- |
| `people`, with the real scripts and files, and stand-ins for the world | 85 checks, no failure. 37 of them are for this |
| In a running game | The list, a talk, the start of the search and the list of missions were opened in a hidden game, with the test `people-here` of [cs92](https://github.com/mrchriswanderson/pioneer/blob/cs/92-driver/CustomCodeDoc/change-sets/cs92-driver.md). It found two faults, now repaired: the buttons of a talk did nothing, and a search showed a deadline in the past |

The list has room in a window of 1280 x 720, with five people. **Not tested:** eight people, and a search from start to end.

## History

| When | What |
| --- | --- |
| 2027-01-01 | First version. |
