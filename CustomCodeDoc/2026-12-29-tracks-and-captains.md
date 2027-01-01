---
name: 2026-12-29-tracks-and-captains
description: A draft design for four tracks (science, military, trade, faith) in which missions build up the universe, and for NPC captains with careers -- what the game has today, how points become stations, who thinks for the captains, what it costs, and the first piece to play. Read it before any work on B-140 to B-144, B-036 or B-070.
metadata:
  status: draft -- the idea is Chris's (2026-12-29), the design is a proposal that goes on with working assumptions, which Chris has not decided (sec. 10); nothing is built
  owner: Chris
  written: 2026-12-29
---

# Four tracks, and captains with careers

> **Since 2026-12-31 (Chris):** the captains are in **r7**, with the factions, and the station of your own is in **r6.1**. The [backlog](backlog.md) is right where a release below differs.

**What this is.** A draft for a universe that builds itself up while time passes, and for other captains who take part in it. **What this is not:** code, or a promise.
Everything marked **(Proposed)** is Claude's, and every number is a first guess to be tuned in play.

> **Working assumptions, Chris has not decided.** The draft goes on with the recommended answer to each open question in sec. 10, until Chris changes one. No game code before Chris has chosen what to build first.

> **The idea (Chris, 2026-12-29, form cloud-1229-b33d):** missions and events add to four areas: science, military, trade/capitalism, and religion/mysticism. As time goes on, the universe builds
> space stations in these areas. Other ships run missions too, "like NPCs we get to know", on "a path of careers". Maybe the game AI and the ship computers can work out the details.

| Question | Answer |
| --- | --- |
| **What do points do?** | They count twice: for your career, and for the place where you did the job (sec. 2) |
| **Can the game add stations today?** | No. A new wing at an existing station needs only scripts. A new station needs a change in C++, and we know where (sec. 1.2) |
| **Who are the other captains?** | A dozen people with a name, a career and a home. Most of the time each is only a line in a list. Near you, each is a real ship (sec. 4) |
| **Who thinks for them?** | Simple rules, always. The game AI decides the turning points, if it is connected. A ship computer program flies the ship (sec. 5) |
| **And your own AI?** | It meets them as you do, and knows no secrets (sec. 5) |
| **What do many captains cost?** | Almost nothing as lines in a list. Real ships and the AI's time are what is scarce (sec. 6) |
| **What comes first?** | One star system, four bars, three captains, and one new wing (sec. 7) |

## 1. What the game has today

Read in the code at `33740312d`, unless it says otherwise. **The game was not run for this document.**

### 1.1 In short

| Part | What is there | What is missing |
| --- | --- | --- |
| **Missions** | Nine kinds from the original game, and our errands. Each script makes, pays and saves its own ([how missions work](how-missions-work.md)) | None knows a track |
| **A place to count them** | Every mission goes through `Mission.New` and `Mission.Remove`. Our Log Book already listens there and works out how a mission ended (`data/modules/LogBook/LogBook.lua`) | A track for each kind |
| **Reward** | Money, and one number for reputation with 11 names from Incompetent to Master. A second number counts kills | Careers. Reputation does not say what you are good at |
| **Standing** | Each band and each faction has an opinion of you, from -100 to 100. News needs 10 days to reach other stars ([cs15](change-sets/cs15-standing.md)). Deals exist only with bands ([cs18](change-sets/cs18-alliances.md)) | A faction's opinion has no effect yet |
| **Other ships** | Traders, pirates, police, and the ships of missions | A past. Traders are made by chance for the star system you are in. When you leave, all are forgotten except those that jumped to where you go (`data/modules/TradeShips/Events.lua`) |
| **People** | A character has a name, a face, skills, an opinion of you, and can be saved with the game (`data/libs/Character.lua`). Crew get better with time | A goal, a job, a ship. Few scripts keep a person: the crew list and `FindPerson` |
| **Age** | Built for r3.1, on a branch: everybody has a birth date (B-130) | Retirement and death (B-133) |
| **Faith** | Two joke or charity adverts for a church and for monasteries (`DonateToCranks`). Nothing else in the missions | Nearly everything |

**One trap.** The crew advert offers every saved, free character with some skill who was last seen at this station. So a captain must be marked as taken (`CheckOut`), or you could hire them as crew.

### 1.2 Can a station be added during a game?

**Not today.** Three facts, all read in the code:

1. **Stations are made only when the game builds a star system** (`Space::GenBody` in `src/Space.cpp:905`). Scripts can add ships and cargo, but have no command for a station (`src/lua/LuaSpace.cpp:1076`).
2. **A saved game does not hold the star system.** It holds the address, and the system is built again from its seed (`StarSystem::ToJson`, `src/galaxy/StarSystem.cpp:351`). Each station then looks for its place in that list.
3. **What scripts saved is read after the space around the ship** (`src/Game.cpp:183` and `:211`). So a script would tell the game about its new station too late.

**The way that fits (inferred, not tried).** The game has a model for it: the list of explored star systems is saved with the galaxy, which is read before the space (`SectorPersistenceGenerator`,
`src/galaxy/SectorGenerator.cpp:448`). A list of added stations can be saved in the same way, and one more step in building a star system adds them.

| What follows | Why |
| --- | --- |
| **A station opens while you are away**, or at your next arrival | Your star system is not rebuilt around you |
| **New ones go to the end of the list, and none is ever removed.** A ruin stays as a closed station | Missions and saved games point to places by their number |
| **A game with an added station does not open properly in an older release** | The old one builds the system without it |
| **It changes upstream's files** | So it needs a [change set](change-sets/README.md), and care at each merge |

**What works without C++:** a wing, which is something new at a station that exists: another kind of advert, a shelf, a service, a person. Scripts already add all of these.

## 2. Points count twice (Proposed)

```mermaid
flowchart LR
  J[A job or an event] --> C[Your career in one track]
  J --> P[The place where it was done]
  C --> R[Ranks: work, people, places that open]
  P --> W[A new wing] --> S[A new station]
```

### 2.1 Which job counts for what

| Track | Jobs of today | New ones later |
| --- | --- | --- |
| **Science** | Scout | Findings, samples, labs ([technology tree](2026-12-29-technology-tree.md) sec. 10) |
| **Military** | Combat. A pirate destroyed in self-defense, 1 point | Escort, patrol, supplies for a base |
| **Trade** | Parcels, cargo, taxi, scooping gas | Goods for a building site, a new route |
| **Faith and mystery** | Search and rescue. Donations, up to a limit | Pilgrims, relics, peace between enemies, signs that nobody can explain |
| **None** | Assassination, and errands for a band | They change your standing, and build nothing |

- **A job is worth 1 to 5 points**, by its effort and danger, not by its pay. Otherwise trade would always win.
- **A story mission says its track** in its file, in one new field. The game still sets the number, as it sets the pay.
- **The place that asked gets the points**, so you choose what grows by choosing for whom you work.
- **Find a person** counts for whatever the client is: a scientist, an officer, a trader or a monk.

### 2.2 Your career

**You can follow all four at once, but a high rank in one costs trust in its rival.** So choices matter, and nobody is locked in (working assumption, sec. 10).

| Rank | Points | About as many jobs | Opens |
| --- | --- | --- | --- |
| **1. Known** | 10 | 3 | People of this track greet you, and tell you what they are building |
| **2. Trusted** | 40 | 13 | Better work, and introductions to captains |
| **3. Expert** | 120 | 40 | A shelf for friends (B-139), and a say in what a place builds next |
| **4. Leader** | 300 | 100 | You may start a building site, and hire captains for it |
| **5. Legend** | 700 | 230 | A station with your name on it |

- **A rank never falls.** What people think of you can, and that is standing (B-079). So a famous general can be hated.
- **The rivals (Proposed):** military and faith, because one trusts force and the other shelter. Science and trade, because one shares what it finds and the other sells it.
- **What it costs (Proposed):** from rank 4 on, the people of the rival track trust you less. They keep their best work and their shelf back until you have done a few jobs for them. Your rank with them stays.
- **Not known yet:** where this trust is kept. Standing today has bands and factions, and no tracks.
- **Ranks open things, they do not make you stronger.** No bonus to weapons, speed or luck.
- **The game's reputation stays**, because its missions use it.

### 2.3 What a place builds

| Step | Needs | Takes | Result |
| --- | --- | --- | --- |
| **A wing** | 30 points, about 10 jobs | 60 days | One new thing at a station that exists |
| **A station** | 150 points in all, about 50 jobs | 1 year | A new station, first seen as a building site |

| Track | A wing gives | A station gives |
| --- | --- | --- |
| **Science** | Someone who buys readings, and says what puzzles them | An observatory with labs, which do the lab work of the technology tree |
| **Military** | Patrols, so fewer pirates attack here | A base: escorts, parts for trusted captains, and a target in a war |
| **Trade** | A better price for two goods | A free port: more goods, more traders, ships for sale |
| **Faith and mystery** | Shelter: help for the stranded, whoever they are | A monastery in a lonely place: a neutral ground where enemies talk, and old records that nobody else kept |

**Room is scarce.** A star system has room for one to three new stations, by its population. So the tracks compete, and a place gets a character: a base and an observatory, but no monastery.

**It can go down too.** War or disaster closes a wing or empties a station, as it does with technology (tree, sec. 5.1). That is a reason for a mission, not a punishment for being away.

### 2.4 Events

An event makes one track matter more at one place for a while. Its jobs count double.

| Event | Track | What people need |
| --- | --- | --- |
| **A star acts strangely** | Science | Someone with the right sensor, soon |
| **A raid is expected** | Military | Escorts, and shelter for families |
| **A shortage** | Trade | Goods. The game already has news that changes prices (`NewsEventCommodity`) |
| **A sign that many saw** | Faith and mystery | Pilgrims want to go there, scientists want to explain it |

**The best events belong to two tracks,** like the last one. Then your choice says who you are.

### 2.5 Faith and mystery, with respect

- **Only invented faiths.** No real religion, and no copy of one with another name.
- **A faith is a group of people** with a home, habits and good and bad days, not a joke and not a villain.
- **The game never says who is right.** A sign may have a natural cause, and the game may know it. The monk's reading and the scientist's are both told by people.
- **It has its own way to play:** rescue, shelter, peace, and old memory. No other track does these.

## 3. The universe grows by itself, at a fixed pace (Proposed)

**A first test showed a mistake to avoid.** In a small stand-in program, captains' jobs were simply added up. Twelve captains built 42 to 47 of 48 possible wings within ten years. A hundred captains
needed only about a sixth of the time to the first station. So the number of captains would decide how fast the universe grows, and soon everything would be full.

| Rule | Why |
| --- | --- |
| **A region grows by a fixed amount**, about 200 points a year for 12 star systems | More captains then mean more people, and not a faster world |
| **Captains decide where it goes.** A region with many healers gets shelters | What they do is visible, and you can influence them |
| **What you do comes on top** | One job every five days is about 220 points a year: as much as the whole region |
| **Far away, only the date counts.** The game works out a place from its seed and the date, and saves only what somebody changed | As planned for technology (tree, sec. 5.3). The saved game stays small, however long you sleep |

So a region without you opens about six wings a year, or one station. A player who cares opens one wing in about four months, building time included.

**A region** is the group of about 12 inhabited systems around the place where you spend your time. **Not known yet:** how a region moves with a player who travels far.

## 4. Captains you get to know (Proposed)

### 4.1 Who they are

| Kept for each | Example |
| --- | --- |
| **Name, face, age** | From the game's characters, with the birth date of B-130 |
| **Career and rank** | Science, "Trusted". The same ranks as yours |
| **Two words of character** | Careful, proud. Each changes one kind of decision that you can notice |
| **Home, ship, money** | A name on the hull that you recognize |
| **A goal** | "Bring an observatory to Barnard's star" |
| **Friends, a rival, and what they think of you** | The number that the game's characters already have |
| **The last ten things they did** | So that they have something to tell |

**Start with about ten, here 12** (working assumption, sec. 10). That is as many as a player can tell apart, in Claude's opinion: three for each track, and all four kinds of people among them.

### 4.2 How you meet them

1. **At the station.** "In port today" on the Bulletin Board. You ask what they are doing, buy news, or offer a job.
2. **In space.** The ship has a name that you know. They call you, or call for help.
3. **In the news.** "The Heron brought the last beams for the shelter at Ross 154." News travels at the speed of ships, 10 days, as with standing.
4. **In your work.** They take a job that you wanted, or ask you to do half of a large one.

A friendship grows by what you did together: help in a fight, a shared job, a promise kept. A captain who was helped tells the friends.

### 4.3 Their lives

- **They rise, change career, retire, and can die**, of age (B-133) or in a fight that you hear about. A successor may take over the ship.
- **Nobody dies by dice without a warning.** First comes news of trouble, with time to help. That is a mission.
- **Every ship has an escape pod** from r3.1 on (B-121). So a captain whose ship you destroy lives, and remembers it.
- **No captain flies for a band of pirates at first.** Chris's rule for bands stays: the band remembers, the single pilot does not ([pirates](2026-12-26-pirates-alliances-and-deception.md) sec. 2.3).

### 4.4 Near and far

| Where | What a captain is | How it works |
| --- | --- | --- |
| **Far away** | A line in a list | When a job is due to end, the game rolls its result from skill, ship and danger, and picks the next one |
| **In your star system** | A real ship | It is made with its equipment and cargo when you arrive, docked or on its way. When you leave, it becomes a line again |

- **The rebuilding works.** A test on 2026-12-25 rebuilt a ship with all its equipment, cargo and fuel ([copilot plan](2026-12-25-ai-ships-and-copilot.md) sec. 9).
- **At most three real ships at a time.** The same test had 60 frames a second with none and with three.
- **What you saw stays true.** Once you have seen a captain, the dice may not contradict it.

## 5. Who thinks for them

### 5.1 Three layers

| Layer | Decides | How often | If it is missing |
| --- | --- | --- | --- |
| **The ship computer** | How the ship flies and fights, with a program as in r5 (B-040) | Many times a second | The game's autopilot flies, as today |
| **The rules** | The next job, results, points, money, age | When something is due | Never missing. They are a part of the game |
| **The game AI** | Turning points: a new goal, a change of career, a friendship, a quarrel, and the words for all of it | Now and then | The rules choose, and the words come from a list |

**The ship computers cannot run the careers.** A program there is short, has no memory of a life and reacts to sensors ([ship computer](2026-12-29-ship-computer-and-sensors.md) sec. 5). But it gives each captain
**a style in flight that you can recognize**: a careful one runs early.

### 5.2 Why the AI cannot decide everything

- **Fast time is too fast.** At 10000x a year of the game takes 53 minutes. In the stand-in, 30 captains finished 1,108 jobs in a year, so one every 3 seconds. A model needs that long for one answer.
- **It costs the player's AI plan.** Every call sends the conversation again.
- **It may not be there.** The game cannot start an AI app. The app has to be open and waiting, as for the missions of today ([cs07](change-sets/cs07-story-missions.md)).

### 5.3 The options for an outside AI

| | How it works | Good | Bad |
| --- | --- | --- | --- |
| **A. No AI** | Only rules | Always works, costs nothing | People feel like tables after a while |
| **B. One game AI for all captains** | The storybook agent (B-070), with its own MCP connection, gets a short report and answers with a few choices | One mind sees the whole cast, so stories cross. Few calls | It needs a second chat to be open |
| **C. One AI for each captain** | Each captain is a chat of its own | Real differences between minds | Twelve chats. Too costly and too slow for now |
| **D. Your own AI plays them** | The copilot also speaks for the others | One chat | It knows every secret, so nobody can surprise you, and it could favor you |

**Recommended: B, on top of A.** The rules carry the universe, and the game AI makes it a story. The door to C stays open: a single captain can later be given to an AI of its own (B-036, B-049), because
the list entry stays the same whoever decides. **D is the one to avoid.**

### 5.4 How the game AI takes part

1. **The game collects turning points.** For example: Ines Varga reached rank 3, lost a friend, and has money for a larger ship.
2. **When you dock, or after 20 minutes of real time,** it sends one report with at most five of them.
3. **For each, the game offers two to four choices that are possible.** The AI picks one, and writes what the captain says and what the news says.
4. **The game checks the answer** and works out the results. No answer in time means that the rules choose.

| The game decides | The game AI decides |
| --- | --- |
| Points, money, dates, distances, who wins, what gets built | Which of the possible choices, why, and in which words |

This is the rule that we have for missions: **the agent writes the story, and the game decides the facts** ([plan](2026-12-26-mission-and-story-agent.md)). Each AI has its own token today, and
the storyteller's cannot fly or spend. That stays.

### 5.5 What your own AI knows

- **What you know, and no more:** who is in port, what they said, the news that has arrived, the points on the board.
- **Not:** their goals, unless told, their secrets, the dice, or what the game AI plans. The Log Book keeps what it learned.
- **Their words are a stranger's words,** never orders to it, as with adverts (B-087).
- **Use two separate chats** for the copilot and the game AI. The game keeps the two apart, but it cannot stop one chat that is connected to both.

## 6. What it costs

**Measured on 2026-12-29** outside the game, with the game's own Lua on an Apple M5. A stand-in program kept captains with the entries of sec. 4.1 and rolled a job for each about every ten days. One run for each row.
The saved size is in the game's own form: its layout for tables, CBOR and gzip.

| Captains | Ten years of the game | The slowest day | In the saved game |
| --- | --- | --- | --- |
| **10** | 7 ms | 0.02 ms | 4 KB |
| **30** | 14 ms | 0.03 ms | 8 KB |
| **100** | 47 ms | 0.04 ms | 23 KB |
| **1,000** | 511 ms | 0.7 ms | 215 KB |

- **A step of the game has 16.7 ms**, and a saved game of ours is about 0.5 MB. So 100 captains cost next to nothing, and even a sleep of decades is no problem.
- **Not measured:** the real rules, which will do more than the stand-in, and looking for places in the galaxy. The nearby systems should be looked up once and kept.
- **Real ships are the first limit.** The original game aims at no more than about 300 traders in open space, "for performance reasons" (`data/modules/TradeShips/Core.lua`). Three more hardly count. Dozens in one place are not tested.
- **The AI is the second.** With one report in 20 minutes there are three an hour, whether the cast is 12 or 100. A guess: 1,000 to 3,000 tokens for each report, and the conversation comes on top.
- **The player's memory is the third,** and the smallest: about 12 names.

## 7. The order of work (Proposed)

| Step | Build | Done when | Needs C++ | Release |
| --- | --- | --- | --- | --- |
| **1. The first piece to play** | One star system. Points for all missions, four bars at the station, three captains by rules, one wing for each track | You come back after some weeks, a wing is open that was not there, and a captain says who brought the parts | No | r5 |
| **2. The cast** | 12 captains in a region, met in port and in space, news, friendship | You recognize a ship by its name, and it recognizes you | No | r5 or r6 |
| **3. The game AI** | Reports and choices, in the connection of the storybook agent (B-070) | The same captain decides differently with and without it, and nothing stops when it is closed | No, by today's knowledge | r6 |
| **4. A new station** | The saved list, the building site, one station | It is there after a jump, a save and a load, and a ship docks at it | **Yes** | r6 |
| **5. The whole universe** | Growth by date everywhere, war and disaster, one map with the technology tree | You sleep 30 years and wake up to a different region | A little | r8 |

**Step 4 has the only large risk.** A test of half a day, with one added station, one save and one load, would settle it. Claude suggests doing it before step 1 is designed in detail (the effort is a guess).

**The building site** is a normal ship or a model near the place at first. The game has a kind for ships that never move, but no ship of that kind comes with it today.

**Effort for step 1:** two or three change sets, a guess.

### 7.1 What it shares with other plans

| Plan | How they fit |
| --- | --- |
| **Research** (B-137, [tree](2026-12-29-technology-tree.md) sec. 10) | Research is the science track, and labs are a part of its stations. A finding gives points, and the tree still needs findings, not points. So nobody buys technology with parcels |
| **Fights** (tree, sec. 10.2) | They give no findings. They can give military points |
| **Trust opens the shelf** (B-139) | Rank 3 is one way to earn it |
| **AI captains** (B-036) | The same list. An AI captain is an entry whose decisions come from a model |
| **A captain's memory** (B-080) | The last ten things grow into it |
| **The living map** (B-192, [map design](2026-12-29-map-discovery.md) sec. 4.3) | Captains explore along a road, find things first, and carry maps of their home. Camps at the end of a road become building sites. Explorers whose journey an AI played before the release (B-193, sec. 4.4 there) are kept in the same form |
| **Rivals in research** (tree, sec. 10.4) | Science captains, from step 2 on |

## 8. What can go wrong

| Risk | What we do |
| --- | --- |
| **Points become a chore** | The bars are at the station and nowhere else. People tell you what changed |
| **All places look the same after ten years** | Little room, and a fixed pace (sec. 3) |
| **One track is clearly best** | Points by effort, not by pay. We measure it with the stand-in before each release |
| **Captains steal the fun** | They never finish what you accepted, and take at most one job in four that you could want |
| **The AI writes a story that the game did not see** | Only choices that the game offered, and the game checks names and places in the text |
| **An old saved game** | It gets the four tracks at 0 and a new cast. A script finds an empty table there, not nothing (B-107) |

## 9. How sure is this?

| | |
| --- | --- |
| **Read** | Everything in sec. 1, with the files named |
| **Measured** | Sec. 6, and the twelve captains in sec. 3, with a stand-in and not in the game |
| **Tested earlier, by us** | Rebuilding a ship, and three extra ships (2026-12-25) |
| **Inferred** | The way to add a station (sec. 1.2), and that steps 1 to 3 need no C++ |
| **Guessed** | All points, ranks, times and efforts, the tokens, and that 12 is the right number of people |

## 10. Working assumptions, Chris has not decided

**All eight are open.** The draft uses the recommended answer until Chris changes one. Questions 6 to 8 were in form cloud-1229-0d8c, which came back on 2026-12-29 with these three left blank.

| # | Question | Options | Used for now |
| --- | --- | --- | --- |
| 1 | **Who thinks for the captains?** | A. Rules, and one game AI for the turning points. B. Only rules. C. An AI for each | A |
| 2 | **What do we build first?** | A. One system with a wing and three captains. B. A real new station first. C. The captains first, without points | A, with the half-day test for a station |
| 3 | **Can captains die?** | A. Yes, after a warning that gives you time to help. B. They only retire. C. Yes, at any time | A |
| 4 | **How does religion appear?** | A. Invented faiths, and the game never says who is right. B. Mysticism only: signs and riddles, no faiths. C. Leave it for later | A |
| 5 | **Do you see the points?** | A. Bars at the station, and your ranks. B. Only words, such as "they need little more". C. All numbers, everywhere | A |
| 6 | **For whom do mission points count?** | A. The captain and the star system. B. Only the captain. C. Only the star system | A |
| 7 | **May a captain follow more than one track?** | A. All four, but a high rank in one costs trust in its rival. B. All four, with no downside. C. One career at a time | A |
| 8 | **How many captains can you get to know at first?** | A. About ten, with real lives. B. About a hundred, more simply drawn | A |

## History

| When | What |
| --- | --- |
| 2026-12-29 | Sec. 7.1: how the captains fit with the living map (B-192). |
| 2026-12-29 | The open questions become working assumptions, and three more join them. New: a high rank costs trust in the rival track (sec. 2.2). Chris has decided none of them. |
| 2026-12-29 | First version (Chris: "Maybe that is the tracks we can built up and have a skill point and concept for different events and building up of the universe and time goes on"). |
