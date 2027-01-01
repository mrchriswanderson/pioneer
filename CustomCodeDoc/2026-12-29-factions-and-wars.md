---
name: 2026-12-29-factions-and-wars
description: A draft design for factions with friends and enemies, tension and wars at their borders, peace that pays, NPCs who belong somewhere, and species in factions -- what the game has today, what scripts can do alone, what needs C++, and the first piece to play. Read it before any work on B-195 to B-201.
metadata:
  status: draft -- the wish and the release r7 are Chris's (2026-12-29), the design is a proposal, the choices in sec. 11 are open; nothing is built
  owner: Chris
  written: 2026-12-29
---

# Factions, wars, and people who belong somewhere

> **Since 2026-12-31 (Chris):** the AI captains come in **r7** too, with the factions. Stories, creatures and the living map are in **r6**. The [backlog](backlog.md) is right where a release below differs.

**What this is.** One design for B-195 to B-201 in the [backlog](backlog.md). **What this is not:** code, or a promise. Everything is Claude's proposal, unless it says Chris.
Every number is a first guess, to be tuned in play.

> **What Chris said (2026-12-29):** "there's little ownership of solar systems and areas", "I expect that there might be warring and battling factions", and it might "tie into us having different
> species in the factions". Are NPCs "tied to a faction or to a species"? Do they get "friendship with pirates and other things that we want to store"? "How are ships that move through the
> territories in the solar system handled?" Chris chose r7 for now for all of it.

| Question | Answer |
| --- | --- |
| **What are factions today?** | A name, a color, a home world, laws and police. No friends, no enemies, and a border changes nothing (sec. 1) |
| **Who likes whom?** | A short list, written by hand for the powers near Sol. A rule for all others (sec. 2) |
| **What do you notice first?** | The border: police ask questions, traders stay away, and both sides offer you work (sec. 3) |
| **Can a system change hands?** | Yes, with a change in C++. A war with an occupied system works with scripts alone (sec. 4 and 9) |
| **Is it only about fighting?** | No. Every war can end by talks, and peace work pays as well as war work (sec. 5) |
| **What is an NPC tied to?** | A home first. The faction and the species follow from it (sec. 6) |
| **What do we store?** | Nothing for a ship that passes by. A short card for a person with whom you have a past (sec. 6.3) |
| **What comes first?** | The border at Sirius, 9 light years from Sol (sec. 8) |

## 1. What the game has today

Read in the code at `4d35771c9`. **The game was not run for this document.** Distances are worked out from the positions in the data files.

### 1.1 In short

| Part | Today | Where |
| --- | --- | --- |
| **Factions** | 103 files: *Independent*, and 102 powers with a home world. Each has a color, kinds of government, illegal goods, a police and a military name | `data/factions/` |
| **Territory** | A ball around the home world. Where two balls overlap, the nearer home world wins. A few systems name their owner directly | `GetNearestClaimant`, `src/galaxy/Factions.cpp:596` |
| **Do borders move?** | No. The size of the ball is worked out for the year 3200, whatever the date is | `Radius()` in `src/galaxy/Factions.h` |
| **Relations** | None. No file says who is friend or enemy of whom | |
| **What they think of you** | -100 to 100 for each faction and each pirate band. **A faction's opinion has almost no effect:** only the price for help after a distress call | [cs15](change-sets/cs15-standing.md), `DistressCall.lua:46` |
| **Pirate bands** | Six, each with a rival. You can make deals with them | [cs18](change-sets/cs18-alliances.md) |
| **The military** | A name on some combat missions. No military ship flies | `data/modules/Combat/Combat.lua:233` |

### 1.2 Ships in a territory

| Ship | Belongs to | What a border means to it | When you leave |
| --- | --- | --- | --- |
| **Trader** | Nobody. One that arrives by hyperspace knows the system it came from | Nothing. It picks its next system by the price of its cargo | Forgotten, except those that have already jumped toward your next system |
| **Police** | The faction that rules here | Nothing. A patrol may scan your hold for illegal goods. It does not ask where you come from | Forgotten |
| **Pirate** | One of six bands, by the place | Nothing | Forgotten. The band remembers |
| **People at a station** | Nobody. A person has a name, a face, skills, an age, and can have an opinion of you | Nothing | Forgotten, unless a script saves them |

### 1.3 The story is ahead of the game

The wiki and the texts of the star systems tell a cold war that the game does not play. **So we do not need to invent the conflict, only to show it.**

- The Federation and the Commonwealth fought the War of Hope. Peace was never signed. Between 3068 and 3105 they agreed on **a border plane** across the line from Sol to Epsilon Eridani ([timeline](../wiki/timeline-of-the-pioneer-universe.md)).
- The game's own rule gives the same plane by accident: whoever is nearer rules. **The border is 5 light years from Sol.**

| Place | From Sol | What it says today | What it is good for |
| --- | --- | --- | --- |
| **Sirius** | 8.6 light years | A rich Commonwealth system, founded on open trade. It worked for the present calm | The first border that you cross |
| **Tau Ceti** | 11.9 | Two planets with a feud of four centuries, now "worst friends forever" | Two groups inside one system |
| **Ayizan** (Lacaille 8760) | 12.9 | Taken by the Federation in the 27th century. A guerrilla "is active to this day" | The first conflict that can end in three ways (sec. 4.4) |
| **Fomalhaut** | 25.1 | A Federation fleet base, closed to most civilians. **It lies on the Commonwealth's side** of the plane: New Hope is nearer, by 1.5 light years | A thorn in every talk about peace |
| **Rondel** | 53 | A hidden listening post of Haber, inside Federation space | A secret, later |

## 2. Relations (B-195)

### 2.1 One number for each pair

**From -100 (war) to 100 (allies).** It has a normal value, and events and people move it. Without a push it goes back, by 1 in 30 days, as standing does.

| Number | Name | At the border |
| --- | --- | --- |
| 50 to 100 | **Allies** | No checks. Help against pirates comes from both |
| 10 to 49 | **Friendly** | Traders pass freely |
| -9 to 9 | **Neutral** | As today |
| -49 to -10 | **Rivals** | Questions, fewer traders, spies |
| -79 to -50 | **Enemies** | No direct trade. Smugglers, border fights that nobody admits |
| -100 to -80 | **War** | Sec. 4 |

### 2.2 The powers near Sol, by hand

One data file holds these pairs, each with a reason that a person can tell you.

| Pair | Normal value | Why |
| --- | --- | --- |
| **Federation, Commonwealth** | -35, rivals | A war without a peace, but trade under close watch since 3105 |
| **Federation, Haber** | -60, enemies | Haber once ruled Sol, and wants it back |
| **Commonwealth, Haber** | -40, rivals | Haber smiles, and nobody believes it |
| **Haber, Tolan Kingdom** | -70, enemies | The Tolans threw back Haber's invasion in 2698 |
| **Federation, Druello Pirates** | -70, enemies | Druello deserted from the Federation's military |
| **Tolan Kingdom, everybody else** | 0, neutral | They want to be left alone |
| **Tolisian Scientific Community, everybody** | 10, friendly | They trade in knowledge. The reason is ours, not from the wiki |

### 2.3 All others, by a rule

- **Only neighbors have an opinion.** Two powers whose balls do not touch are neutral. That leaves 322 pairs of 5,151.
- **The seed decides,** so it is the same in every game: about half neutral, a quarter friendly, a quarter rivals. Few start as enemies.
- **Families by name.** There are nine powers called *United*, nine called *True*, and seven called *Blood*. Powers of one family once belonged together. So they are either close allies or bitter enemies, and never neutral.
- **Saved:** only the pairs that somebody changed.

### 2.4 What it means for you

- **A part of each deed spreads:** a quarter of what you gain with one power counts for its allies, and against you with its enemies. This is rule 1 of the [pirates design](2026-12-26-pirates-alliances-and-deception.md) sec. 3.1,
  which the factions do not have yet.
- **You always see why.** "The Commonwealth: Known. You brought medicine to Tau Ceti. They have heard that you work for Haber."
- **Neutral is a way to play, not a lack of choice.** Who works for both sides equally becomes known as somebody whom both trust. That opens the work of sec. 5.

## 3. Tension that you can see (B-196, B-200)

### 3.1 What each ship does at a border

| Ship | Rivals | Enemies | War |
| --- | --- | --- | --- |
| **Traders** | Half as many cross | None cross. They go around, by a neutral system | None come near the front |
| **Police** | Ask who comes from the other side: where from, where to, what is in the hold | Scan every time | Turn strangers away. Friends may pass |
| **The navy** | Two ships beside the main station | Patrols that follow you | Fights in which you can take part |
| **Smugglers** (B-102) | A few | Many. They carry what is missing | They carry people too |
| **Pirates** | As today | More, because the police are elsewhere | Some are hired by one side, with a letter that makes them legal there |
| **People who flee** | None | A few | Full ships, and they need fuel, food and an escort |

**Every ship shows its flag:** the faction of its home. You see it in the scan, as "reported". So a false flag is possible, with the false names of B-105.

### 3.2 The border check

You arrive from the other side, and the police call: "Your last port was Mars High. What brings you to Sirius?"

1. **You answer, or your AI does,** with the truth or a lie. The AI asks you before it lies, as it does before a false name.
2. **They compare it** with what they can know: your cargo, your open missions for the other side, and what people here think of you.
3. **The result:** go ahead, a scan, a fine, or a request to leave within 10 minutes.

- **At most one check for each arrival,** and friends are waved through. Otherwise it becomes a chore.
- **It is a talk, so it is made for a first officer.** It can prepare the answer before the jump: "We still have the Federation's parcel on board. Shall we deliver it first?"

### 3.3 Blocked trade

**What does not cross a border gets scarce behind it.** The game's news already does this for one kind of goods: it raises the price and empties the shelf (`NewsEventCommodity.lua`). We use the same calls, for two or three kinds of goods
that the other side makes.

So tension is also a chance to earn, legally by a neutral system, or faster without asking.

### 3.4 Work from both sides

| Work | For whom | Track (B-140) |
| --- | --- | --- |
| **Escort a convoy** | Either side | Military |
| **Watch a border, and count ships** | Either side | Military |
| **Bring goods around a blockade** | Traders | Trade |
| **A sealed box, no questions** | Smugglers, spies | None |
| **Medicine and food for both** | People who live there | Faith and mystery |
| **Carry a letter from one government to the other** | Both. Only for those whom both trust | None. It moves the number of sec. 2.1 |

**The two sides often want the opposite.** Two adverts on two stations: bring the parts for the patrol ships, or tell us when they arrive. Taking one closes the other.

## 4. Wars at the borders (B-197)

### 4.1 The size of a war

**A war is about three to six systems along one border, not about the whole map.**

- **At most one war within 50 light years of Sol,** and a pause of some years after it. The rest of the map may have more, as news.
- **Capitals never fall.** Sol and Epsilon Eridani, the two powers' home systems, are safe, and so is Barnard's Star. These are the three places where a new game can start.
- **It lasts one to three years** in the game, and nobody can sleep it into a surprise: news comes months before.

### 4.2 Steps

```mermaid
flowchart LR
  T[Tension] -->|below -80| F[Fighting]
  F -->|hold falls to 0| O[Occupied]
  O -->|half a year| C[Changes hands]
  O -->|counterattack| F
  F -->|talks| P[Truce]
  O -->|talks| P
  P --> E[Treaty]
```

**Each system in the war has a "hold", from 0 to 100:** how firmly its owner sits there.

| Hold | What you see |
| --- | --- |
| **100 to 60** | Patrols, and nervous people |
| **59 to 20** | Fights near the station, closed shops, ships that flee |
| **19 to 1** | The station is damaged, and asks for help with everything |
| **0** | **Occupied:** ships and rules of the other side. The map still shows the old owner, and people wait |

### 4.3 Who moves it

- **The game, at a fixed pace,** worked out from the seed and the date. Nothing runs far away, as in the [living map](2026-12-29-map-discovery.md) sec. 4.3. So a war goes on while you sleep, and costs nothing.
- **You come on top.** A job for one side moves the hold of that system by 1 to 5 points. **About ten jobs save or lose one system.** That is as many as for a new wing (B-141). You can tip one place, not win a war alone.
- **News takes its time.** You fly to a station that you know as free, and find another flag there.

### 4.4 The first conflict: Ayizan (Proposed)

It has one system, a reason that is written in the game, and three possible ends:

| End | How | What changes |
| --- | --- | --- |
| **The Federation stays** | Patrols and supplies for its side | Quiet and poor. The guerrilla waits |
| **Ayizan becomes independent** | Weapons and people for the guerrilla, or a war that costs the Federation too much | A new owner on the map: *Independent* |
| **A treaty** | Letters, relief for both, and a witness whom both believe | It stays with the Federation, rules itself, and trade grows. **The best end for the people there** |

**Neither side is the villain.** Each has people whom you like, and each does something that you would not tell at home. The game never says who is right.

### 4.5 A station that is damaged

**Shots do nothing to a station today,** and its model cannot look broken. So "damaged" is a state that a script keeps: empty shelves, no repairs, few adverts, and police that do not come. Real damage from hits and shots is a separate entry for r9, B-352 ([issue 336](https://github.com/mrchriswanderson/pioneer/issues/336)).

**It can be repaired by bringing goods:** metal alloys, machinery, medicine. That joins industry ([draft](2026-12-29-industry.md)), and it is work for months after the last shot. No station is ever removed, because saved games point to places by their number.

### 4.6 What a war does to the rest

- **Technology:** a struck world loses levels ([tree](2026-12-29-technology-tree.md) sec. 5.1). This war is the reason that the tree needs.
- **Your own things:** a plant or a station of yours (B-148, B-187) is not taken away. The new owner may ask for a tax, or close the market to you.
- **Your open missions:** a system does not change hands while you have a mission there. Some missions pay only where the old faction rules, for example the combat missions, and could never be finished.

## 5. Peace pays too (B-198)

**Chris's rule: the game should not be only about fighting.** So each step toward war has a way back, and that way is work:

| Work | What it moves | Pay |
| --- | --- | --- |
| **Letters between governments** | The relation, +3 each | Good, from both. A pirate or a spy may want the letter |
| **Bring the talkers to a neutral place,** and home again | A truce for 60 days | Very good. Needs "Known" with both |
| **Exchange prisoners** | The relation, +5 | Small. Both sides think better of you |
| **Relief:** food, medicine, people who flee | The hold falls no further for 10 days | Costs paid, and standing with the people there |
| **Find out who shot first** | The relation, up to +10. Or -10, if you publish the wrong name | A mission for a captain who thinks (deception, B-077) |
| **The first convoy after a truce** | Opens the trade again | The best trading of all: both sides lack everything |

- **Rule: peace work pays as much for an hour of play as war work.** We measure it with a stand-in program before the release, as for the captains.
- **Peace is visible.** Traders come back, prices fall, and a name stands in the treaty. It can be yours.
- **A neutral place** can be a monastery of the faith track ([tracks](2026-12-29-tracks-and-captains.md) sec. 2.3), or Sirius, whose text says that it has done this before.
- **A first officer is good at this:** it remembers who promised what, and it can say it kindly.

## 6. Every NPC belongs somewhere (B-199)

### 6.1 Home first

**Chris asked: to a faction, or to a species? To a home, and the rest follows from it.**

| | Comes from | Example |
| --- | --- | --- |
| **Home** | A star system, better a station | Tau Ceti |
| **Faction** | Who rules the home. A person may leave it, and that is a story | The Commonwealth |
| **Species** | The shares of the home (sec. 7). Today always human | Human |
| **Work** | What they do. Pirates have a band here | Trader |
| **Friends and enemies** | Their faction's, their band's, and what happened to themselves | "My brother flies for Ayizan" |

**When the home changes hands, the person does not.** A Federation trader from an occupied station is suddenly a stranger at home. So a person keeps the faction that they had.

### 6.2 What they do with it

- **A trader** avoids the enemies of its flag, and tells you why it came the long way.
- **A person at a station** talks about home, warns you about the other side, and is colder to somebody who works for it.
- **A friend's cousin:** when you have a friend from Tau Ceti, somebody in a nearby system may have the same family name, and has heard of you. The game picks that from the seed.
- **A captain** (B-143) has all of this and a career too. The card below is the start of a captain's entry.

### 6.3 What we store

| Who | What is kept | Where it comes from otherwise |
| --- | --- | --- |
| **A ship that passes by** | Nothing | Home from the system that it came from, or from the ones nearby. It is gone when you leave, as today |
| **A person with whom something happened:** a deed, a promise, a debt | **A card:** name, face, age, home, faction, species, work, what they think of you, and up to three reasons | At most about 100 cards. The oldest stranger goes first, friends stay |
| **A captain** | The entry of B-143 | |
| **A faction, a pair of factions, a band** | One number and the last reasons | The normal value |

- **It stays small.** In an earlier test 100 captains took 23 KB in the saved game, with more on each than a card has ([tracks](2026-12-29-tracks-and-captains.md) sec. 6).
- **Pirates stay as they are:** the band remembers you, the single pilot does not. Chris's yes to people who remember could be read as a change of this rule, so it is question 3 in sec. 11.
- **They know only what they can know.** News travels by ship. Somebody far away has not heard yet what you did.

## 7. Species in factions (B-201)

**A faction file gets one more line: which species live there, and how many of each.** For all 102 powers of today that is "human, 100%".

| Kind of power | Example | What it is good for |
| --- | --- | --- |
| **One species** | All powers today | |
| **Mixed** | A free port where two species trade | They need each other, and argue about the temperature |
| **An alien power** | A slow people based on silicon, as proposed in B-159 | They do not want what we want |

**An alien power has a reason that is not ours.** Each gets three answers in its file, and everything else follows from them: what do they need, what do they fear, and how long is "soon" for them?

| Idea | They need | They fear | So they |
| --- | --- | --- | --- |
| **The slow ones** | Quiet, hot worlds that nobody uses | Haste | Answer a letter after ten years. A war with them is over before they notice, or lasts for centuries |
| **The keepers** | That relics stay where they are | What the relics did once | Trade in anything else, and shoot without a word when you take one |
| **The guests** | Ice, far from any star | Being counted | Hide. You find an empty camp, and your fuel is gone, but it was paid for |

These three are ideas, not decisions. **What must be there first:**

1. **Aliens who talk** (B-159). Claude proposed that for r6, and Chris has confirmed only creatures and traces, for r5.
2. **Faces and ships of their own** were proposed for r8. In r7 an alien power would have a voice and a name, but ships that look like ours.
3. **A new power is a data file, loaded when the game starts.** Scripts cannot add one during play. A new file also takes systems from its neighbors, in old saved games too. So alien powers belong far outside the known 50 light years, and their
   files go to the end of the list, because crimes are saved by the number of the faction.
4. **The [storyteller's brief](../business-brain/storyteller-brief.md) says today that everybody is human,** and that wars and treaties are not the storyteller's to invent. Both rules change with the release, not before.

**Species never decides who is good.** No species is an enemy by birth. Powers have quarrels, and people have reasons.

## 8. The first piece to play: the border at Sirius

**One border, one number, and both sides see you.** Sol and Sirius, 9 light years apart, one jump for many ships.

1. You take a cargo from Mars to Sirius. The police there ask where you come from.
2. The board at Sirius has a request that you will not find at home, and the board at Mars has the opposite one.
3. You do two or three jobs for one side. The page "What they think of you" shows a new line: **Federation and Commonwealth: rivals, -41, getting worse.**
4. On the next flight there are fewer traders at Sirius, two navy ships beside the station, and computers cost more.
5. Then somebody in port asks whether you would carry a letter.

| | |
| --- | --- |
| **Done when** | The same flight, once at -20 and once at -60, looks different: number of traders, the check, prices and adverts. A letter moves the number back |
| **Needs first** | Nothing that is not in r3.1 |
| **C++** | None, by today's knowledge |
| **Size** | Three change sets, a guess: the relations and the page; the check and the traders; the adverts from both sides |
| **Practice** | A test command sets the number, so that we can try each level at once |

**Why not a war first?** A war needs all of this to be felt. And the border shows whether tension is fun before we build the expensive part.

## 9. What scripts can do, and what needs C++

| Thing | C++? | Why |
| --- | --- | --- |
| **Relations, spreading, the page** | No | Our own `Standing.lua` and a data file |
| **Flag and home of a ship** | No | A property on the ship, as the band is today. It is saved with the ship |
| **Traders avoid enemies** | No | A filter in `data/modules/TradeShips/`, in `Flow.lua` (where they come from) and `Trader.lua` (where they go). Upstream's files, so a [change set](change-sets/README.md) |
| **The border check, navy ships, adverts, prices** | No | Our own script. It knows the system that you left |
| **War, hold, occupied, damaged** | No | A list of our own. Ships, rules and adverts follow it. The color on the map and the law in the game's data stay with the old owner |
| **A closed station** | Partly | A script can empty it and send police. **It cannot refuse the docking itself:** scripts can only ask for clearance (`src/lua/LuaSpaceStation.cpp`), and C++ decides |
| **A system changes hands,** with color, laws and government | **Yes** | Sec. 9.1 |

**So a whole war can be played with scripts, up to "occupied".** Only the last step needs the engine.

### 9.1 How a border can move (read in the code, not tried)

**The place is small and clear.** One function answers "who rules this system?", `GetNearestClaimant`. The map and the star system both ask it. A short list of exceptions, looked at first, is enough: *this system belongs to that power*. The new government, the
laws and the illegal goods then follow by themselves, because they are worked out from the faction. **Planets, stations and their number do not ask for the faction,** so nothing moves or disappears.

**What must be done right:**

| Trap | What to do |
| --- | --- |
| **Scripts load too late.** The star system is built before the data of scripts is read, as with new stations | Save the list with the galaxy, as the explored systems are (`SectorPersistenceGenerator`) |
| **Old saved games do not have the list.** The game reads the parts of the galaxy by their order, so an extra part would break them | Put the list under a name of its own, and treat "not there" as empty |
| **The galaxy is used again for the next game** without being made new (`GalaxyGenerator::Create`) | Empty the list at each new game and each load. Otherwise one game's war appears in another |
| **The map and the star systems remember their owner** | Forget them after a change. Your own system changes only after you have left it |
| **The home system of a power** also gets more people when the galaxy is made | Capitals never change hands. That was the rule anyway |
| **Systems made by hand have texts.** Sirius says that it is a founder of the Commonwealth, and Ayizan that the Federation rules it | At first only systems without such a text change hands, and Ayizan, with a second text |
| **Fines are kept for each faction** | A fine from the old owner stays with the old owner. That is a nice detail, not a bug |

**It is the same kind of change as a new station** (B-142, [tracks](2026-12-29-tracks-and-captains.md) sec. 1.2). **Do both tests together:** half a day, a guess, with one system that changes hands, one added station, one save, one load, and an old saved game.

## 10. The order

| Step | What | Number | Needs C++ | Release |
| --- | --- | --- | --- | --- |
| **0** | People and ships have a home and a faction. Only the fields, and one line in their talk | B-199, a part | No | **Proposal: r5.** Chris chose r7 |
| **0** | The half-day test for borders and stations | B-197, B-142 | Yes | **Proposal: before r6** |
| **1** | The border at Sirius (sec. 8) | B-195, B-196, B-200 | No | r7 |
| **2** | Cards, friends of friends, traders with an opinion | B-199 | No | r7 |
| **3** | Ayizan: fighting, relief, letters, a treaty | B-197, B-198 | No, up to "occupied" | r7 |
| **4** | Systems change hands | B-197 | **Yes** | r7 |
| **5** | Species in the faction files, and one alien power | B-201 | No, by today's knowledge | r7, if B-159 has come so far |

**Why step 0 should come earlier.** The living map (B-192, proposed for r5) needs people who have a home, and the captains (B-143, proposed for r5 or r6) need a home and a faction. If they are built without it, we build them twice. It is a small
piece, and everything that one can see of it stays in r7.

**r7 has two parts now.** It is also the release for any AI on any computer. The two do not need each other, so r7 can be published in two steps, r7 and r7.1.

## 11. Open choices

| # | Question | Options | Recommended |
| --- | --- | --- | --- |
| 1 | **When do people get a home and a faction?** | A. Already in r5, only the fields, the rest in r7. B. All of it in r7 | A |
| 2 | **Where is the first conflict?** | A. Ayizan, one system with three ends. B. An open war between the Federation and the Commonwealth, at Sirius. C. Two small powers far away | A |
| 3 | **Who remembers you among the pirates?** | A. The band, as decided on 2026-12-26. People and captains remember for themselves. B. Single pirate pilots too | A |
| 4 | **Can you rule a system yourself?** | A. Not at first: you have influence, a station of your own (B-148) and your name in a treaty. B. Yes, with a power of your own. That needs more C++, because no faction can be added during play | A |

## 12. What can go wrong

| Risk | What we do |
| --- | --- |
| **Every border is a chore** | One check for each arrival, and none for friends |
| **You lose a home while you are away** | News months before, and never a capital or a place where a game starts |
| **War is the best business** | Peace work pays the same for an hour of play, and we measure it |
| **An endless grind for one number** | Fixed pace, and what you do is limited to one place |
| **Real wars come to mind** | Invented powers with reasons on both sides, no real ones. People who flee are people, not cargo |
| **Traders cost time.** Looking for systems nearby is slow. Today it runs when you arrive, and again for each trader that picks its next system | The filter reads the list that the search has made, and starts no search of its own. **Not measured** |
| **Many warships at once** | At most six real ones near you. Our fights had up to four enemies so far, and larger ones are not tested |

## 13. How sure is this?

| | |
| --- | --- |
| **Read** | Sec. 1, 9 and 9.1, with the files named |
| **Calculated** | The distances, the border at 5 light years, and the 322 pairs, from the data files. The pairs count two balls that touch, not shared borders |
| **Inferred** | That steps 1 to 3 and 5 need no C++, and that the list of exceptions is enough for step 4 |
| **Guessed** | All other numbers, sizes and times, and what is fun |
| **Not looked at** | How the galaxy map could show a front, and how many people live in the systems along the border |

## History

| When | What |
| --- | --- |
| 2026-12-31 | Sec. 4.5: real damage to stations is B-352, for r9 (Chris). |
| 2026-12-29 | First version (Chris: "Yes let us put that into the backlog", with r7 for now). |
