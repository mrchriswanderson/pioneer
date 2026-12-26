---
name: how-missions-work
description: How Pioneer's code makes missions and story lines today -- the scripts, the Bulletin Board, texts, numbers, pay, saving, and the places closest to a story. Read it before you add or change a mission.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-26
---

# How missions and story lines work today

**What this is.** A description of the code as it is, for people and AIs who want to add missions or stories. **What this is not:** a plan. What we want to
change is in [the plan for the mission agent](2026-12-26-mission-and-story-agent.md).

| Question | Answer |
| --- | --- |
| **Where do missions live?** | In nine Lua scripts in `data/modules/`, one for each kind (sec. 2) |
| **What did our fork add?** | A tenth kind, the errand, whose words come from JSON files or from an AI: [cs07](change-sets/cs07-story-missions.md). The rest of this page is about the nine of upstream |
| **Is there a mission database?** | No. Each script keeps its own adverts and missions, and saves them with the game (sec. 6) |
| **Can I add one without changing code?** | Only new wording for what exists, and in three scripts more variants of it. The numbers and rules are in the scripts (sec. 4) |
| **Is there a story line?** | No. There is no story engine. A few scripts come close (sec. 7) |
| **Does the game read other things from data files?** | Yes: ships, industries, trade and star systems (sec. 8) |

Read in the source at `9b4f792fd` on 2026-12-26. Nothing was run for this document.

## 1. The path of a mission

| Step | What happens | Where |
| --- | --- | --- |
| **1. The board opens** | At the first docking at a station, the game sends the event `onCreateBB`. After that, `onUpdateBB` every hour of game time | `data/libs/SpaceStation.lua:819` and `:904` |
| **2. Adverts appear** | Each script rolls dice for place, client, urgency and risk, and calls `station:AddAdvert` | for instance `makeAdvert`, `data/modules/DeliverPackage/DeliverPackage.lua:256` |
| **3. The player asks** | The script's `onChat` answers with a text and choices, such as "How much time do I have?" | `DeliverPackage.lua:132` |
| **4. It is a mission** | At "OK, agreed" the advert goes away, and `Mission.New` puts the mission into the player's list | `data/libs/Mission.lua` |
| **5. Something happens** | On entering the star system, a script may create pirates or a target, by the mission's risk | `DeliverPackage.lua:353` |
| **6. It ends** | At each docking the script looks whether this is the right station and in time. It pays, changes the reputation and removes the mission | `DeliverPackage.lua:397` |

**The scripts find each other through events, not through a central part.** `Event.Register("onPlayerDocked", ...)` is all it takes. The game loads every script in
`data/modules/`, so a new kind of mission needs no change to an existing file.

## 2. The nine kinds

| Script | Lines | Texts | How far | What the player does |
| --- | --- | --- | --- | --- |
| `DeliverPackage` | 509 | 96 | 30 light years | Carries a parcel, also inside a star system |
| `Taxi` | 519 | 160 | 40 light years | Carries passengers. Needs cabins |
| `CargoRun` | 900 | 187 | 15 light years | Carries cargo. Needs cargo space |
| `FindPerson` | 595 | 158 | 20 light years | Looks for a person, and brings them back or delivers a message |
| `Assassination` | 542 | 90 | 30 light years | Destroys one ship |
| `Combat` | 572 | 98 | 10 to 20 light years | Fights for a client |
| `Scout` | 828 | 114 | 30 light years | Maps a place |
| `Scoop` | 886 | 52 | 20 AU | Collects gas from a planet |
| `SearchRescue` | 2,218 | 184 | 30 light years | Finds a ship in trouble and helps |

"Texts" counts the entries in `data/lang/module-*/en.json`. Eleven more scripts put adverts on the board that are not missions, such as `GoodsTrader`, `CrewContracts`,
`BreakdownServicing` and `SecondHand`.

## 3. The Bulletin Board and the mission list

- **An advert** is a title, an icon and functions: `onChat`, `onDelete` and sometimes `isEnabled`. The board does not know what kind of mission it is.
- **A mission** is a table with `type`, `client`, `location`, `due`, `reward` and whatever the script adds. The list is `Character.persistent.player.missions`.
- **`Mission.RegisterType`** gives a kind its name and the function that draws its details on the mission screen (`data/pigui/modules/info-view/04-missions.lua`).
- **The list only shows missions.** It never ends or pays one. A mission without its script would stay there forever.
- **`data/modules/MissionUtils.lua`** has shared helpers: stations nearby, travel time, overdue missions, and building enemy ships.

## 4. Words, numbers and rules are in three places

Parcel deliveries come in ten variants, which the code calls flavours.

| Part | Where | Example |
| --- | --- | --- |
| **Words** | `data/lang/module-deliverpackage/en.json`, by key | `FLAVOUR_3_ADTITLE`, `FLAVOUR_3_INTROTEXT`, `FLAVOUR_3_SUCCESSMSG` |
| **Numbers** | A table at the top of the script | `urgency = 0.4, risk = 0.75, localdelivery = false` |
| **Rules** | Functions of the script | Who may take it, what it pays, what counts as done |

- **Texts have gaps** that the script fills: `{name}`, `{cash}`, `{starport}`, `{system}`, `{dist}`.
- **So the words are already data, but a new variant is not.** An eleventh parcel needs new texts and a new line in the script.
- `CargoRun`, `Combat` and `FindPerson` count the variants of some texts with `MissionUtils.getNumberOfFlavours`. There, more texts are enough for more variety.

## 5. Pay, deadline and reputation

For a parcel inside one star system (`DeliverPackage.lua:256`):

```text
pay       = 25 + max(sqrt(distance in m) / 15000, 8) * (1.5 + urgency)      rounded to 5
deadline  = (18 hours + travel time) * (1.5 - urgency) * (0.9 to 1.1)       rounded to 15 minutes
stations  = 1,000 m to 20 AU away
advert    = goes away after half of that time
```

Each script has its own sums. `Scout` uses a shared one, `MissionUtils.Calculator`.

| Mission | Reputation won or lost |
| --- | --- |
| Parcel in the same star system | 0.5 |
| Parcel to another one, Scoop, Scout | 1 |
| Taxi, FindPerson | 2 |
| Combat | 2.5 |
| Assassination | 8 |

**Reputation opens better work.** Parcels with more urgency or risk are offered from a reputation of 4 or 8.

## 6. Saving

- **Each script saves for itself.** `Serializer:Register("DeliverPackage", serialize, unserialize)` stores its adverts and missions in the saved game. After
  loading, the script puts its adverts back on the board.
- **Only data can be saved**, not functions.
- **An old saved game works with a new script.** The script finds nothing of its own and starts empty.
- **The other way round it does not.** The mission screen has an error when a mission's script is missing (`Mission:GetClick`).

## 7. The closest things to a story line

Upstream does not want a story that is played from start to finish; its [design scope](../wiki/design-scope.md) says so. These parts still tell one:

| Part | What it does | What we can learn |
| --- | --- | --- |
| **`Rondel`** | A forbidden star system. Seven patrol ships warn you and attack after some minutes. If you beat them, an advert later offers a large prize | The only story with a cause and a later effect. It remembers two facts, `rondel_victory` and `rondel_prize`, in the saved game |
| **`FindPerson`** | Three steps: hear where the person was, meet them, go back. Other people give hints | A mission can have stages, here in `mission.status` |
| **`NewsEventCommodity`** | Rare news in 24 variants that change prices somewhere | The world changes, and the player reads about it |
| **`EasterEgg/Message`** | Strange messages at about 1 station in 50, always the same ones at the same place | A place can have a secret without saving anything |
| **Characters** | Clients have a name, a face and skills. `Character:Save` can keep one | A person could come back. Few scripts use it |
| **The flight log** | Notes where the ship has been | A record a story could build on |

**In short, a story line today is a script with a few saved facts.** Nothing links one mission to the next, and nothing knows what the player did for whom.

## 8. What the game already reads from data files

| Thing | Folder | Read by |
| --- | --- | --- |
| Ships, stations, many star systems | `data/ships/`, `data/stations/`, `data/systems/` | C++ |
| Industries and trade conditions | `data/economy/industries/`, `data/economy/conditions/` | **Lua**, which reads every JSON file in the folder (`data/libs/Economy/Conditions.lua:228`) |
| Texts | `data/lang/` | C++, for Lua |

- **Mods:** a folder or zip file in `mods/` in the player's own Pioneer folder is laid over `data/` when the game starts (`src/ModManager.cpp`). A new file is added, and a file with
  the same path replaces the game's.
- **Small changes:** a file `name.json.patch` changes single values of `name.json`.
- **There is no SQL database** in the game or its libraries. A saved game is one file.

## 9. Traps found in the source

1. **An advert added before the first docking is lost.** The board is emptied when it is created. So a new part must wait for `onCreateBB`.
2. **All adverts vanish when the ship leaves the star system.** Accepted missions stay.
3. **An open board does not show a new advert** until the player opens it again or searches. No screen listens to `onAdvertAdded`.
4. **Time runs fast.** At 10000x, an hour of game time takes a third of a second.
5. **An unknown kind of mission breaks the mission screen** (sec. 6).
6. **Adverts do nothing while the game is paused.**
7. **A bad data file stops the script that reads it.** `Json.LoadJson` raises an error, so the reader has to catch it with `pcall`.

## History

| When | What |
| --- | --- |
| 2026-12-26 | First version (Chris: "Can we document how the code today does the mission and the story line"). |
