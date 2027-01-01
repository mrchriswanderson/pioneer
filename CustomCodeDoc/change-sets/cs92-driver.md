---
name: cs92-driver
description: Change set cs92 -- the work of a driver, with short rides inside one star system, and the experience points, ranks and ratings for every kind of work. Read it before you change a number in data/roles/numbers.json, or add another kind of work.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2027-01-01
---

# cs92: the work of a driver, and ranks

| | |
| --- | --- |
| **Change set** | cs92, on top of [cs91](cs91-people-here.md), the list "People here" |
| **Work item** | B-414, for r4.1 |
| **Status** | On its branch. Tested without the game, not in it (sec. 7) |
| **Touches** | Upstream's `data/pigui/modules/info-view/02-personal-info.lua` (two places) |
| **Files of ours** | `data/modules/Roles/Roles.lua`, `data/modules/Roles/Rides.lua`, `data/roles/numbers.json`, `data/lang/module-roles/en.json`. Small changes in `Deeds.lua`, `Here.lua` and `StoryMissions.lua` |

## 1. Why

Chris, 2027-01-01: "Maybe one thing we can create is like a Uber driver role, for transport of people", and "Roles get ranks as they work out, and ranking is based on experience points. We should have a whole system for this."

**Chris decided** (forms Mac-0101-1bd9 and Mac-0101-4c5c):

- The driver comes first, with short rides in one star system and a rating. Several roles at once, each with its own rating.
- Points and ranks are never lost. Only the rating can fall.
- A higher rank gives new work, people and places, but never a stronger ship, and no extra pay.
- Each role has rank names of its own.
- The first rank after about 7 to 10 short rides, the second after about 30 to 40. The points stay as they are, with the last rank after about 20 hours of play (form cloud-0101-902c).

**The rest is Claude's choice,** also all numbers.

## 2. What you see

1. **The work office** stands in the list "People here" of every station. It costs nothing. You need a cabin, and say if you are on duty.
2. **On duty, one to three passengers wait** at each station. Each says where to, by when, for how much, and at most one wish.
3. **You take them there.** They say what they think, and the Log Book keeps it.
4. **From the rank Driver on, somebody calls by radio** while you fly, at most once a day.
5. **The page with your personal information** shows the rank, the points and the rating for each kind of work that you did.

| A wish | It is broken when |
| --- | --- |
| A quiet flight | Somebody shoots at the ship |
| A gentle flight | The hull loses more than 1 percent |
| No stop on the way | You dock somewhere else first |
| In a hurry | You are late. It pays a quarter more, with less time |

## 3. Points

**Only a finished job gives points,** of every mission that has a role in [the record](cs89-deeds.md), not only rides.

| Effort | Points | | The client was | Share |
| --- | --- | --- | --- | --- |
| Short and safe | 10 | | Delighted | Half as many again |
| Long, or to another star | 20 | | Glad | All |
| Dangerous | 30 | | Content or disappointed | Half |
| Far, dangerous and urgent | 50 | | Angry, or the job failed | None |

- **A kept wish delights.** A broken one disappoints. Without a wish, a passenger is glad.
- **From the third ride on the same day between the same two places,** a ride gives half.
- **Late** gives no points, and half of the pay.

## 4. Ranks

| Rank | Points | Driver | Hauler | Fighter | Scout | Rescuer |
| --- | --- | --- | --- | --- | --- | --- |
| 0 | 0 | New driver | Loader | Recruit | Spotter | Helper |
| 1 | 100 | Driver | Hauler | Guard | Scout | Rescuer |
| 2 | 400 | Private driver | Freight pilot | Escort | Surveyor | Lifesaver |
| 3 | 1,200 | Chauffeur | Convoy pilot | Veteran | Pathfinder | Rescue captain |
| 4 | 3,000 | Master driver | Master hauler | Ace | Trailblazer | Guardian |
| 5 | 7,000 | Legend | Legend | Legend | Legend | Legend |

| The driver's rank | What it opens now |
| --- | --- |
| 0 | Rides to the three nearest stations. Some passengers are in a hurry |
| 1 | The six nearest, all wishes, calls by radio |
| 2 | The eight nearest, groups of up to four, and passengers who come back because you delighted them |
| 3 and more | Nothing new yet |

**The other roles collect points from the start,** but have no work of their own yet. Miner and trader come later: mining is not a mission, and the game does not remember what you paid for goods.

## 5. The rating

The average of the last 20 clients, from 1 to 5, after the first five. Under 3 at most one passenger waits at a station, over 4 up to three, else up to two. So there is always a way back.

## 6. The numbers

**All are in `data/roles/numbers.json`,** and no code must be touched to change them. Lists such as `places` and `no_wish` have one value for each rank, and the last one counts for all higher ranks.

## 7. Tests

| Test | Result |
| --- | --- |
| `people`, with the real scripts and stand-ins for the world | 131 checks, no failure, also with 40 different dice |
| `people-here`, in a hidden game, with pictures to look at | Passes on a Mac, 2027-01-01. The work office, a passenger, a ride with its points, the personal page, saving and loading. The ship was put at the end of the ride, it did not fly there |
| Two rides with the autopilot from Cydonia on Mars, as fast as the game allows | 3,019 km took 26 minutes in the game and 4 minutes of play. 5,114 km took 30 and 3 |

**Not tested:** a ride to another planet, calls by radio, groups and regular passengers in a game, and if the pay is right beside parcels. The AI copilot sees accepted rides, but cannot take one before `AIBridge.lua` is split (B-333).

## History

| When | What |
| --- | --- |
| 2027-01-01 | First version. |
