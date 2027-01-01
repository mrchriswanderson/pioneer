---
name: 2026-12-26-pirates-alliances-and-deception
description: The design for types of pirates, for standing, friends and alliances, and for technology that fakes what a scan shows -- with what the game has today, a small first piece and the later steps. Read it before any work on B-077, B-078 or B-079, or on what a scan reports.
metadata:
  status: draft -- the releases are decided by Chris (sec. 9), the details are for Chris to review
  owner: Chris
  written: 2026-12-26
---

# Pirates, alliances and deception

> **Since 2026-12-31 (Chris):** bounty hunters, the Marauders, smugglers, Lurers and stories with bands are in **r6**, ghost ships in r5 with cloaking, the AI captains in **r7**. The [backlog](backlog.md) is right where a release below differs.

**What this is.** A design for types of pirates (B-078), making friends (B-079) and faking a scan (B-077) in the [backlog](backlog.md). **What this is
not:** code. Chris chose the releases on 2026-12-26 (sec. 9). Every number here is **(Proposed)** by Claude, to be tuned in the practice fights (B-061).

> **The idea in one line: you never know for sure who is out there, and neither do they.** "It is all fair to Deceive, if possible, with
> technology" (Chris, 2026-12-26).

| Question | Answer |
| --- | --- |
| **Does the game have types of pirates today?** | No. All pirates act alike: they attack, and nothing you do ends it but docking, escape or a wreck (sec. 1) |
| **What makes the new types different?** | What they want. So each has a way to end a fight without a wreck (sec. 2) |
| **How do you make friends?** | By what you do for a group. Each group has a standing with you, and an ally keeps a promise you can call on (sec. 3) |
| **What can fake a scan?** | A mask, a false name, a decoy and four more, for you and for them (sec. 5) |
| **How do you see through it?** | A better scanner, a closer or longer look, or a clever check of facts that cannot be faked (sec. 5.3) |
| **What first?** | A pirate who asks for cargo before shooting. It is in r2, with dangerous missions (sec. 8) |

## 1. What the game has today

Read in the code at `eac5356fa` on 2026-12-26. Nothing was run for this document.

| Subject | Today | Where |
| --- | --- | --- |
| **When pirates appear** | On entering a star system. More of them where the law is weak and many people live | `data/modules/Pirates.lua`, `onEnterSystem` |
| **In the Solar System** | **Never.** Its lawlessness is 0, and a new game does not "enter" the system it starts in | `data/systems/custom/00_sol.json`, `src/Game.cpp:692` |
| **Whom they want** | Only the player. The chance grows with how full the hold is. The value of the cargo does not count | `Pirates.lua`, `pirateIsInterested` |
| **When they attack** | Once a minute, each waiting pirate within 15 million km (0.1 AU) attacks. They do not compare strength | `Pirates.lua`, the timer in `onGameStart` |
| **When they stop** | When the player docks. **Dropping cargo changes nothing**, and no pirate flees | `Pirates.lua` has no `onJettison` |
| **Pirates in missions** | Four more scripts make their own: cargo, parcels, taxi, and finding a person. Combat missions against pirates too | `CargoRun.lua:487`, `DeliverPackage.lua:353` |
| **What they say** | One taunt, in missions only | `PIRATE_TAUNTS` in `data/lang/` |
| **How well they fly** | All pilots are equal: skill 0.5, with a note "should come from AI stats". B-075 changes this in r2 | `src/ShipAICmd.cpp:439`, `469` |
| **How strong they are** | Each ship is built to a "threat" number. In lawless places it is 10 to 110 | `data/modules/MissionUtils/ShipBuilder.lua` |
| **Reputation** | **One number for the whole universe**, from missions. Killing pirates adds to the kill count, not to it | `data/libs/Character.lua:277`, `StatsTracking.lua` |
| **Crime** | A record and a fine for each faction | `data/libs/PlayerState.lua` |
| **The police** | They scan for illegal goods, hunt above a $5,500 fine, and attack any ship near them that is attacking | `PolicePatrol.lua`, `CrimeTracking.lua` |
| **Factions** | 103 files. None says who is friend or enemy of whom | `data/factions/` |
| **A pirate power** | The Druello Pirates: one star system, with a homeworld and police of their own. **The pirates you meet have no link to them** | `data/factions/047_Druello_Pirates.lua` |
| **Helpers** | A police escort can join you in a cargo mission and fight your attacker | `CargoRun.lua:533` |
| **Traders** | They flee, jump away, or drop cargo when hit | `data/modules/TradeShips/Events.lua:201` |
| **Scan** | The target scanner shows the true type, mass, cargo mass, drive, hull and shields. **It shows no weapons.** The advanced one shows the same | `data/pigui/modules/flight-ui/target-scanner.lua` |
| **Hiding something** | Shielded cargo holds hide illegal goods from a police scan. **This is the only deception so far** | `PolicePatrol.lua:191` |

**So three things are missing:** a reason to talk, a memory of what you did for whom, and a scan that can be wrong.

## 2. Types of pirates

### 2.1 The seven types

"Skill" is the pilot's level from B-075. "The tell" is what a careful captain can notice before the first shot.

| Type | Wants | How it acts | How it ends without a wreck | The tell | Skill |
| --- | --- | --- | --- | --- | --- |
| **Scavenger** | Anything easy | Alone, in a cheap ship. Follows, waits, strikes the weak. **Runs when its shields are gone** | Look strong, or hit it once | Keeps its distance and never answers a call | Low |
| **Toll taker** | A part of your cargo | Calls first and names a price. Shoots only when the time is up | Drop the cargo, or talk it down if they know you | It calls you | Middle |
| **Raider** | All of your cargo | Two to four ships, from more than one side. Breaks off when half of them are lost | Drop everything, or run | Several contacts on converging paths | Middle |
| **Smuggler** | To be left alone | Does not attack. Runs from the police, trades with friends | Look away. Or sell what you saw | A mass that is too high for the cargo it reports | High at flying, low at shooting |
| **Hunter** | You, for the bounty on your head | Alone, well armed, patient. Knows your ship's name | Pay the fine, change your name, or outpay the client | It scans you before anything else | High |
| **Lurer** | A kind captain | Sends a false call for help, or looks like a helpless trader. Turns on you up close | See the trick in time | The trader's story does not fit its acceleration (sec. 5.3) | Middle |
| **Marauder** | Territory, for Captain Druello | In formation, under a flag. Follows orders and asks for papers like a navy | A pass from Druello, or a fight | Flies its true colors, with pride | Middle to high |

- **Hunters are not always criminals.** A legal bounty makes them the law's helpers. They come in the game's stricter places too.
- **The name of the type is never shown as a fact.** The AI captain says "this looks like a toll taker", with its reason. That is a guess, and it may be wrong.
- **They are data, not code.** One table holds for each type: ships, group size, skill, what it asks for, when it breaks off, which devices it carries. A
  mod or a later story can add an eighth.

### 2.2 Before the first shot

Today a pirate just attacks. **(Proposed)** each one decides in this order:

1. **Do I know them?** A friend's standing comes first (sec. 3).
2. **Are they worth it?** What its scan of you says about your cargo.
3. **Can I win?** What its scan of you says about your weapons, shields and hull, against its own. The game's threat number can serve for this.
4. **Then call, follow, attack or leave**, by its type.

**Steps 2 and 3 use what you let them see.** This makes deception useful for the player from the first day, and the same rules hold on both sides.

### 2.3 Bands

A pirate can belong to a **band**, a group with a name, a home area and a few habits. A band has 5 to 20 ships and two or three systems. Druello's
Marauders are one, and the game already has their home.

- **The band remembers, the single pilot does not.** Standing is kept for the group. A pilot who escapes is afterwards one of the band again. This keeps
  the saved game small, and the rule stays simple: what you do to one, you do to all of them. **Do not change this rule without asking Chris.**
- **Bands stay as they are.** Their size, leaders and rank come from the data or from a story, never from the result of your fights with them.

## 3. Standing, friends and enemies

### 3.1 One number for each group

The game's single reputation stays, because its missions use it. **Beside it, each group has a standing with you**, from -100 to 100. Groups are the factions, the
bands, and later guilds such as traders or bounty hunters.

| Standing | Name | What it means |
| --- | --- | --- |
| -100 to -50 | **Enemy** | They attack on sight, and hire hunters |
| -49 to -10 | **Unwelcome** | Higher prices, higher tolls, no second chance |
| -9 to 9 | **Stranger** | As today |
| 10 to 39 | **Known** | A toll taker asks for half. They answer your calls |
| 40 to 100 | **Friend** | They let you pass, warn you, and sell what others do not get. **From here an alliance is possible** |

| You do this | Standing with them |
| --- | --- |
| Pay the toll as asked | +2, up to 15 this way |
| Finish a mission for them | +3 to +8, by its risk |
| Come to help when they call | +10 |
| Let a beaten one go | +5 |
| Fire first on one of them | -15 |
| Destroy one of them | -25. Their enemies: +5 |
| Break an agreement | -40, and every group that trades with them hears of it: -5 |
| Caught with a false name (sec. 5) | -10 with those you fooled |
| Nothing for a long time | Moves back toward 0, by 1 in 30 days |

**Rules (Proposed):**

1. **You cannot be everybody's friend.** Each group lists its friends and enemies, and a part of each change spreads to them. Helping the Federation's police costs you with the smugglers.
2. **News travels by ship.** There is no radio between stars ([history](../business-brain/world/history.md) sec. 3). What you did is known at once in the
   same star system, and elsewhere after some days. So you can outrun a bad name for a while.
3. **The player always sees the reason.** "Druello's Marauders: Unwelcome. You destroyed one of theirs on 4 March."
4. **Money alone never makes a friend.** Tolls stop counting at 15.

### 3.2 Alliances

A friend likes you. **An ally has made a deal, with terms that the game checks.** One side offers, the other accepts.

| Deal | They give | You give |
| --- | --- | --- |
| **Free passage** | No toll and no attack in their systems | A payment each month, or a favor |
| **Mutual help** | A ship within reach comes when you are attacked | You come when they call, or the deal ends |
| **A shared enemy** | A share of every bounty | You do not trade with that enemy |
| **Safe harbor** | Repairs and fuel, and no questions, at a hidden base | Nobody learns where it is |

- **A deal has an end date and a price for breaking it.** Both are shown before you accept.
- **Help is real and limited.** One to three ships, only if they can be there in time, and they leave when they are losing. The escort of the cargo missions shows that the
  game can do this already.
- **A deal with pirates is a secret, not a crime.** When the police find out, by a scan or a witness, the standing with that faction falls. This is a good use for a false name.
- **They can betray you too**, but never without a sign. A band whose standing with your enemy rises, or that asks where you will be, is a warning that an AI captain can notice.

### 3.3 Who has a standing

| Who | How it works |
| --- | --- |
| **The player and the copilot** | One ship, one standing. The copilot flies for the player and shares the good and the bad name |
| **AI captains with ships of their own** (B-036) | Each has its own. So two captains can be on opposite sides, or make a deal with each other |
| **Other ships** | They have the standing of their group. Traders remember nothing by themselves |

**What the copilot does by itself.** Chris wants it to act alone and to ask when something is concerning (B-064). **(Proposed)** it may answer a call, name what it
suspects, and drop cargo of little value to save the ship. **It asks the player** before it makes or breaks a deal, uses a false name, helps against the police, or drops the
cargo of a mission. Personalities differ here: Sable enjoys a false name, and Quill would rather pay.

## 4. What a scan shows

B-076 brings a scan of the ships you meet, in r2. **(Proposed)** what each level shows, so that every scanner is worth buying:

| Look | Shows |
| --- | --- |
| **No scanner** | Name, type of ship, distance, speed. The same as on the radar today |
| **Target scanner** (900 credits) | Also hull, shields, mass, cargo mass and drive, as today. **New:** whether it has weapons at all |
| **Advanced target scanner** (1,200 credits, military) | **New:** which weapons and shields, and how strong. Today it shows no more than the basic one |
| **Deep scanner** (new) | **New:** other devices on board, and what kind of cargo |

- **The advanced scanner needs a place of size 2.** The Coronatrix, the ship of the easy start, has only places of size 1. So a beginner lives with the basic one, and the clever checks of sec. 5.3 matter most to them.
- **A scan is noticed**, as in the [sensor concept](2026-12-26-sensors-and-ship-computer.md) sec. 2.3. A toll taker takes it calmly. A smuggler runs.
- **No scan shows the pilot's skill.** The AI learns to guess it from how they fly (B-075).

> **The rule that makes deception possible later: everything that wants to know something about another ship asks one place in the code, and gets a report.** The
> report has the values, their age and how sure they are. The screen, the copilot, the chance of winning (B-072) and the pirates all read it. Nobody reads the other ship itself.

If B-076 is built this way in r2, deception later changes one function. If not, it changes every place that looks at a ship.

## 5. Deception

### 5.1 The devices

Labels as in the [sensor concept](2026-12-26-sensors-and-ship-computer.md) sec. 2: **REAL** works today, **PLAUSIBLE** breaks no known law, **FICTION** is invented.

| Device | Makes a scan believe | Good for | What gives it away | Label |
| --- | --- | --- | --- | --- |
| **Mask, "lion"** | Stronger shields and weapons than you have | Being left alone | It costs power: your real shields fill more slowly | PLAUSIBLE |
| **Mask, "lamb"** | Weaker ones, or no weapons | Luring pirates, or a hunter's trap | The first shot | PLAUSIBLE |
| **False name** | Another ship's name and registration | Passing a bad name, or a hunter | Two ships with one name. The police can ask for papers | REAL |
| **False cargo papers** | Another cargo, or an empty hold | Not being worth it | Your mass (sec. 5.3) | REAL |
| **Echo booster** | A bigger ship on the radar | Being avoided from far away | Any scan up close | REAL |
| **Ghost ships** | Two or three escorts beside you | Scaring off a group | They cast no heat, and they never shoot | REAL |
| **Playing dead** | A wreck: no engine, no shields, no answer | Letting a patrol pass. The Lurer uses it too | Heat. And a wreck does not steer | REAL |

**Real models:** modern jammers record a radar's own pulse and send it back changed, which makes false targets. Escort ships have made themselves
look as large as much bigger ones this way ([overview](https://en.wikipedia.org/wiki/Radar_jamming_and_deception)).

**What cannot be faked, at any price:** the shape of the ship through the window, how fast it accelerates, the light of its shots, and what a hit does to it.

### 5.2 Scanner against mask

Both sides have a number, and the higher one wins. **There are no dice**, so a captain can learn from the result.

```text
look  = level of the scanner (1 to 3)
        + 1 if closer than 10 km
        + 1 if it was watched for 20 seconds

look higher than the mask      the truth, and "this ship wears a mask"
look equal to the mask         the false values, and "something does not add up"
look lower than the mask       the false values, and no warning
```

| Mask | Strength | Basic scanner | Advanced scanner | Deep scanner |
| --- | --- | --- | --- | --- |
| **Simple** | 2 | Sees through it when close **and** patient. Suspects it when close **or** patient | Always at least suspects it | Always sees through it |
| **Good** | 3 | At best suspects it | Sees through it when close and patient | Always at least suspects it |
| **Military** | 4 | Never notices | At best suspects it | Sees through it when close and patient |

**So a cheap scanner is not useless, but the truth costs courage:** you must go near, and wait there. That is where a pirate wants you. Above these stand the relic
devices of the sensor concept, for a much later release.

**Both sides keep improving.** A band that lost ships to your "lamb" does not fall for it again soon: its ships come closer and look longer. A
new scanner in the shops makes old masks weak. This gives a reason to earn money, to make friends with those who sell better devices, and to explore.

### 5.3 Clever beats expensive

Some facts betray a mask without any better scanner. **An AI captain is good at exactly this**, and it is fun to hear it explain:

| It reports | But you see | So |
| --- | --- | --- |
| An empty hold | It accelerates like a loaded ship. Its type and thrust are known, so the real mass can be worked out | False papers |
| Four lasers | Its type has room for one | A mask, badly set |
| A helpless trader | It turned toward you before you answered | A Lurer |
| Three escorts | None of them shows heat | Ghosts |
| A Varada or a civilian Kanara with a mask | These have no place for such a device | It is no mask. What you see is true |

**(Proposed)** the game gives the AI the raw facts, such as reported mass and measured acceleration. **It never says "this does not fit".** Finding that is the captain's part.

### 5.4 What it costs

- **Place.** A mask, a scanner and an ECM all need a utility place. The Coronatrix has two. So you choose what kind of captain you are.
- **Law.** A mask is legal, like a painted hull. **A false name is a crime** in most places. Posing as the police is a serious one. Ghost ships near a station are fined like ECM.
- **Friends.** Those you fooled are offended when they find out (sec. 3.1).

### 5.5 What stays fair

1. **The same rules for all.** The player, the copilot, AI captains and pirates see only their scan. No pirate knows the truth behind your mask.
2. **The game never lies about your own ship.** Your hull, your fuel and your money are always true.
3. **The screen says "reported"**, not "is", beside every value of another ship. This way nobody was lied to by the game itself, only by the other captain.
4. **After a fight you learn the truth:** "It reported two shields. It had none." So the player and the AI learn, and defeats feel fair.
5. **Deceiving is a move in the game, never against the person.** The copilot always tells its player the truth as it sees it. What another ship says is part of the game and
   never an order to the AI.

## 6. The chance of winning

B-072 counts ships, weapons, shields and hull, and works from the report, not from the truth. With masks it becomes a range:

> "On paper we lose this one, 30%. But they report four lasers on a ship with room for one. If that is a bluff, it is 80%. I would go closer and look."

- **Uncertainty is part of the answer.** A short look from far away gives a wide range.
- **The pirates make the same sum about you**, so your "lion" lowers their number and they may leave.
- **The practice fights measure it.** Add one enemy that bluffs. A good captain is right more often after a closer look.

## 7. Missions and stories

| Idea | Uses | Needs from the [mission agent](2026-12-26-mission-and-story-agent.md) |
| --- | --- | --- |
| **The messenger.** Carry an offer from a band to a station that does not trust them | Standing on both sides | Nothing new: it is an errand with two stops |
| **The false flag.** Somebody robs traders in Druello's colors. Find out who | A mask, seen through by scan | Fights with a story, after r2 |
| **Bait.** Fly as a "lamb" until the raiders come. The police wait | A mask for the player | Fights |
| **The amnesty.** A faction forgives a band, if someone brings the terms | A choice that changes two standings | Stories with choices (B-070) |
| **Old debt.** A captain you let go last year now holds the station's only fuel | "Let a beaten one go", as a fact in the story | Characters that come back (B-070). A person in a story, not a pilot from the fights: sec. 2.3 |

- **The core rule of that plan holds:** the agent writes the words, and the game decides the facts. The agent may ask that a mission counts for a group, and the game sets by how much.
- **A chapter of a story can wait for a standing**, with the `needs` of that plan, such as "Known to the Marauders".
- **The agent may invent small bands**, and stores them in the player's own game. Druello and the great powers stay as the [world pages](../business-brain/world/factions-and-places.md)
  describe them.
- **The copilot does not see who is lying.** The story's secrets stay with the story agent.

## 8. What to build, in which order

### 8.1 A small first piece: the toll taker

**One pirate who talks before shooting.** You carry cargo, and a ship calls: "Twenty tonnes of that, and we never met. You have two minutes." You drop the cargo, run, or
fight. If you drop it, the ship leaves you alone, for good.

| Part | Work |
| --- | --- |
| **The call, the count and the leaving** | A new script of ours. It listens for dropped cargo (`onJettison`), which the game reports already |
| **A hook in `Pirates.lua`** | So that a waiting pirate can become a toll taker in place of attacking. This is upstream's file, so it needs a [change set](change-sets/README.md) |
| **The copilot** | It must see the demand, and get a command to drop cargo. It has neither today |
| **A practice fight** | "A toll taker", so that we can test it again and again |

**Where you meet it.** The Solar System has no pirates of its own (sec. 1). So you meet a toll taker in the practice fight, on a dangerous mission (sec. 8.2), or after
a jump to a less lawful system with cargo. Chris moved the copilot's jumps to r2 (B-031), so the last one is open to the copilot too.

**Done when** a real AI, called by a toll taker, tells the player the choices, and the ship leaves after the cargo is dropped.

**Effort:** about an hour of Claude's working time, without test flights by a person. This is an estimate from the r2 work so far, not a promise. **Why this one:** it is the smallest
change that turns a fight into a decision, it needs neither standing nor masks, and dropping legal cargo is no crime in the game.

**One more thing in r2 costs almost nothing:** build the scan of B-076 as a report (sec. 4). No player sees it, and it saves the most work later.

### 8.2 Dangerous missions inside a star system

Decided by Chris for r2 (B-090): a pirate may wait on the way, the mission says so, and it pays more. **You choose the danger.** The details are **(Proposed)**:

- **The mission brings its own pirate.** Otherwise nothing would happen in the Solar System, whose lawlessness is 0.
- **"May wait" is meant.** The text gives the danger as low, middle or high, and the pirate does not always come.
- **The game sets the danger, the pay and the pirate.** A mission agent may ask for a dangerous mission, and only writes its words.
- **The pirate can be a toll taker.** If the mission's own cargo is dropped, the mission fails, so paying has a price here.
- **The copilot names the danger**, and what it thinks of the chance to win (sec. 6), before the mission is accepted.

### 8.3 Afterwards

| Step | What | Needs | Release |
| --- | --- | --- | --- |
| **1** | The toll taker (B-089) and dangerous missions (B-090) | Nothing | **r2** |
| **2** | Scavenger and raider. Pirates that judge your strength, flee, and give up | Skill levels (B-075), step 1 | r3 |
| **3** | The mask, "lion" and "lamb", for you and for pirates. The advanced scanner shows more. The truth after a fight | The scan as a report. Fits the later sensors | r3 |
| **4** | Standing for each group, its page on the screen, bands with a home | Jumps to other stars, which come in r2 | r3 |
| **5** | Alliances and calls for help | Step 4 | r3 |
| **6** | Hunters and Druello's Marauders (B-100, B-101) | Step 4 | r5, planned |
| **7** | Lurers and smugglers (B-102, B-103), ghost ships (B-099), false names (B-105) | Steps 3 and 4 | Planned: r5 for the first two and the ghost ships, r6 with the captains for false names |
| **8** | Stories with bands (B-104), betrayal, a hidden base | The story engine (B-070) | r5, planned |

### 8.4 Risks and traps

| Risk | What we do |
| --- | --- |
| **Too many calls become a chore** | At most one toll taker for each arrival. Known captains are asked less |
| **Being fooled feels unfair** | "Reported" on the screen, facts that betray it, and the truth afterwards (sec. 5.5) |
| **Everybody wears a mask**, so nobody believes a scan | At most one ship in five **(Proposed)**, more where the law is weak |
| **Mission pirates come from four other scripts** | They stay as they are at first. Later one shared part makes all pirates |
| **The combat autopilot knows the true position** | A mask changes what is reported, not where the ship is. Ghosts and playing dead have to wait for tracks ([sensor concept](2026-12-26-sensors-and-ship-computer.md) sec. 9) |
| **The police know their own by the type of ship** (`PolicePatrol.lua:81`) | Posing as the police would work too well. Give police ships a mark first |
| **`GetLegalStatus` ignores the faction it is asked for** (`PlayerState.lua:322`) | Harmless today, since nobody passes one. Correct it before standing uses it |
| **An upstream merge changes `Pirates.lua`** | A small hook, a guard, and a practice fight that would fail |

**Not known yet:** how pirates that flee change the difficulty; whether a pirate can pick up dropped cargo by itself, so at first it only counts as taken; and whether a real
model finds the contradictions of sec. 5.3 without help.

## 9. Decided

By Chris on 2026-12-26, form cloud-1226-26ed.

| # | Question | Decision |
| --- | --- | --- |
| 1 | **Does the toll taker go into r2?** | **Yes** |
| 2 | **Does r2 get dangerous missions inside a star system?** | **Yes** |
| 3 | **Do the first mask, the scavenger and the raider go into r3?** | **Yes** |
| 4 | **When do standing and alliances come?** | **In r3**, not in the release after it: "let us do jumps in r2" |

## History

| When | What |
| --- | --- |
| 2026-12-26 | Sec. 9: the releases, decided by Chris. Sec. 8.2: dangerous missions in r2. |
| 2026-12-26 | First version (Chris: "a whole subsystem of pirate types and alliances that we need to look at"). |
