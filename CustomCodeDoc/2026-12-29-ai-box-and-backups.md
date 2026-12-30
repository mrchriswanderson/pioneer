---
name: 2026-12-29-ai-box-and-backups
description: A draft design for the AI agent as a smart box in the ship -- who does what between the captain, the AI and the ship computer, what the AI remembers and how it starts up from that, backups, the Portable Memory Unit (PMU) for programs, logs and maps, what the box can be plugged into and who allows it, how that maps to MCP, strangers' boxes, and the first piece to play. Read it before any work on B-080 or B-204 to B-208.
metadata:
  status: draft -- the ideas marked Chris are Chris's (2026-12-29), all details, numbers and releases are proposals (sec. 11); nothing is built
  owner: Chris
  written: 2026-12-29
---

# The AI as a smart box, with backups

**What this is.** One design for B-204 to B-208 in the [backlog](backlog.md), and for the memory of B-080 that they build on. **What this is not:** code, or a promise. **Everything is Claude's proposal, unless it says
Chris.** Every number is a first guess.

> **What Chris said (2026-12-29):** "we need to create the idea of the AI Agent as a smart box. And we save the memory and it has ability to start up on memory. And it connects to the ship and the computers, and it can
> connect to other systems as a box." It is "like a Robot", and "can not do realtime as it is today". "We should also have systems we can do backups to like real computers. So if a ship is destroyed the life pod could
> keep the data, if it has a backup port." "For programs we can store on SD cards for moving to new computers." SD is somebody's trademark, so Chris named ours **PMU, Portable Memory Unit**. "Can we use that to store the Ships Logs and maps?"

## 1. Three parts: you, the AI and the ship computer

"So we have Ship Computer, AI Agent, and me", "Me being the captain" (Chris).

| | **You, the captain** | **The AI agent, your first officer, in its box** | **The ship computer** |
| --- | --- | --- | --- |
| **How fast** | At once, with your own eyes and hands | Seconds to minutes for a thought | 1.8 s with the first computer, 0.3 s with the best ([design](2026-12-29-ship-computer-and-sensors.md) sec. 3.2). The autopilot below it works 60 times a second |
| **Its job** | Decides, and flies whenever you like | Plans, talks, remembers, and writes the programs | Runs one program and reacts by its rules |
| **What it knows** | What the screens show, and what you remember | What the game tells it when it asks, and what is in its box | What the sensors report, its `memory`, and the database of ships that you met (B-202) |
| **What it may do** | Everything | What you allow: the button **Let the AI fly**, **AI spends**, and **AI asks about** | Its few orders, inside the limits that you agreed to. No money, no missions |
| **When it is lost** | You are not. The pod saves you, always ([cs29](change-sets/cs29-escape-pod.md)) | The box is gone with the ship. A backup brings the AI back as it was on that day (sec. 5) | It is gone with the ship. A backup fills the next one |
| **When it is only silent** | The AI goes on within its limits, or waits | The program and the standing order go on. Nothing in a fight waits for the AI | The autopilot still flies |

The short answers to the rest:

| Question | Answer |
| --- | --- |
| **What is the box?** | A part of the ship with a place of its own. It moves with you to a ship that you buy (sec. 2) |
| **Is the AI in the ship or in you?** | Perhaps both: the mind in the box, and an implant in you that keeps the bond (sec. 2.1). Not decided |
| **What does it remember?** | Today a page of notes. Then also what it learned, in a space that is limited and can be made larger (sec. 3) |
| **Can another model take over?** | Yes. The memory is plain words, and today it already works like that between AI apps (sec. 4) |
| **Where can a backup go?** | Into a station, or onto a PMU in the escape pod's backup port (sec. 5) |
| **What is a PMU?** | A small memory that you carry from one computer to another, for programs, ship logs, maps, records and backups (sec. 6) |
| **What can the box connect to?** | Your ship first. Then stations, drones, your other ships and friends, each with a key that somebody gives (sec. 7) |
| **Can a stranger's box give our AI orders?** | No. It is read, never obeyed, in the story and in the real program (sec. 9) |
| **What comes first?** | See the memory, and get it back after a lost ship. By scripts only, in r4.1 (Chris, sec. 10) |

## 2. The box in the game

**The box is your AI copilot** (Chris). It moves with you to another ship and takes no slot (Chris, 2026-12-29). The rest is proposed.

| Question | Proposal |
| --- | --- |
| **What is it?** | A sealed box, about the size of a suitcase, bolted into the cockpit. Its working name is **AI box** |
| **Does it take a slot?** | No. 11 of 27 ships have one computer slot, and the autopilot needs it. A box that competes with it would punish small ships |
| **Is it cargo?** | No. You cannot sell it by mistake, and a toll taker cannot ask for it |
| **What does it cost?** | The first one is in every ship that you fly, free. Larger memory costs money (sec. 3.3) |
| **One or several?** | One box is awake at a time. That is a rule of the game and of the program: one copilot at a time is connected today |

**What happens to it:**

| Event | The box |
| --- | --- |
| **You buy another ship** | Moves over with you, like cargo and crew do today. Nothing is lost. The station does it in the same trade ([cs45](change-sets/cs45-trade-ships.md)) |
| **You store a ship** (B-183, r6) | You choose: it stays and watches that ship, or it comes along |
| **You use the escape pod** | The pod leaves in seconds, and the box stays behind. What was backed up goes on living (sec. 5) |
| **You lose the ship without any backup** | The next ship has an empty box. Your AI starts with its start page if there is an implant (sec. 2.1), and with what the game itself knows: your money, missions and the Log Book. It can read there what you did together, but what it learned is gone |
| **You retire** (B-133) | Your successor inherits it. It is the one on board who knew you |

**The Log Book is yours, not the box's.** It survives every loss today, and stays that way. So nobody ever starts from nothing.

### 2.1 An implant in you?

Chris, 2026-12-29: "AI Box is the AI Copilot. So we need to talk about how it exists. Maybe we can think about an implant in us." **Nothing here is decided.** Three ways:

| | **A. Implant and box** | **B. Only an implant** | **C. Only a box** |
| --- | --- | --- | --- |
| **Where the AI lives** | It thinks in the box. A small implant in you is the link, and keeps a little | In your head, all of it | In the ship |
| **When the ship is lost** | It is still with you: it knows its name, you, and its last notes. What it learned needs a backup | Nothing of it is lost | It is gone. A backup brings it back |
| **What a backup is worth** | Much: all that it learned, the database, the programs | Only the database and the programs | Everything |
| **Between ships** | You sit down in any ship, and it is there | The same | Somebody carries a box |
| **Stolen, copied, tampered with** | The box, yes. The implant, never | Not without hurting you | Yes |
| **A stranger's box in a wreck** | Works | It would be in a dead person | Works |

**Recommended: A.** It answers how the AI exists, and keeps the backups that Chris wants:

- **The implant holds drawers 1 and 3 (sec. 3.2):** the start page of 2,400 characters, and who it is. **The box holds drawer 2,** what it learned. So the pod of r3.1 already behaves as if there were an implant, because the notes survive there.
- **How you hear it:** in the story, a voice that only you hear. On the screen it is the copilot window, with text as today. Pirates and stations cannot listen in.
- **What it changes for a lost ship:** the gap is smaller. The AI still knows the plan and the last talk, but not the people, places and lessons that it learned since the last backup. The line in sec. 4 about leaving Titan is then
  about those.
- **Without a box it is small.** In the pod it can talk and comfort you, but it cannot look up what it learned. *"I know you, Captain. I don't know where we have been."*
- **It has a range.** On your ship and at a station it reaches the box. Far from the box it has only its notes.
- **It never controls you.** It reads no thoughts, and takes no decision. The button **Let the AI fly** stays, and you can switch the implant off.
- **Everybody has a choice.** Some captains in this world refuse implants, and some places distrust them. That gives people something to talk about.
- **When you retire** (B-133), the box goes to your successor with a copy of who the AI is, and the implant does not. The AI remembers you, and has to get to know somebody new.

**For the program almost nothing changes:** the implant is a name for the part of the memory that always survives. An AI in somebody's head is a common idea of science fiction, so we invent our own look and words, and copy no character.
One search on 2026-12-29 found no list of games to compare with, so this is not checked further.

## 3. Its memory

### 3.1 What is kept today

Read in the code at the time of writing:

| Where | Holds | Limit | After a lost ship |
| --- | --- | --- | --- |
| **The AI's notes** (`data/modules/AIBridge/Memory.lua`) | What it was doing, its plan, the next step, open questions, promises, a free note | 2,400 characters together | Kept |
| **The facts**, written by the game at every save | The last flight, the standing order, an open question, the last 6 lines of the talk | 200 characters for each line of the talk | Kept |
| **The fight log** (`AIBridge.lua`) | Who was fought and how it ended | The last fights | Kept |
| **The Log Book** ([cs19](change-sets/cs19-log-book.md)) | Missions, fights, tolls, fines, places, and notes by you and the AI | The AI's newest 200 notes, 500 characters each | Kept |
| **The AI app's own conversation** | Everything said in that chat | The model's context window | Not in the game at all |

- **It is all in the saved game.** An older save brings back an older memory, and that is right: the AI knows what it knew then.
- **AI sleep is the first start from memory.** The game saves and pauses, and the next AI gets the notes with its first answer, whatever it asked.
- **What is missing:** anything that the AI *learned*, a way to lose it or copy it, and a screen where you can read it.

### 3.2 What the box adds

| Drawer | Holds | Example |
| --- | --- | --- |
| **1. The start page** | Today's notes and facts, unchanged. Always handed over, so it stays at 2,400 characters | "On the way to Titan with 12 t of metal ore" |
| **2. What I learned** (B-080) | Short entries: a person, a place, a habit, a lesson. Each has its date, its place, and **how the AI knows it**: seen, told by somebody, or read in another box | "Barnard's docks fill up at the weekend. Seen three times" |
| **3. Who I am** | The name and the personality that you picked, since when, and how many ships it has had | "Wren. Third ship" |

**What never goes in:** files, accounts, keys, or anything else from your computer; the permission to fly, the spending limit and what the AI asks about. Those are yours and stay with you. So no box, also not a stolen or
changed one, can give itself more rights.

| Not the same as | Because |
| --- | --- |
| **The database** (B-202) | It is in the ship computer, made of numbers and words that a program can read in a fight. The box holds the AI's own sentences |
| **The program library** (B-145) | A folder outside the game, with programs only |
| **The Log Book** | It says what happened. The box says what the AI makes of it |

**The AI tidies up at each docking:** it reads the database and the Log Book since the last time, keeps two or three lessons, and drops what is no longer worth its space.

### 3.3 How big

| Memory | Space for drawer 2 | About as many tokens | Entries of 200 characters |
| --- | --- | --- | --- |
| **The first box** | 8 KB | 2,000 | 40 |
| **Larger** | 32 KB | 8,000 | 160 |
| **Largest** | 128 KB | 32,000 | 650 |

At about four characters for each token. **Limited space is the fun of it** (Chris on B-045): the AI has to choose what to keep. It also has a real reason, because a small model on your own computer has a small context window.
So the AI gets only the start page and a list of titles by itself, and looks up the rest when it needs it.

## 4. Starting up from memory

1. The AI app connects. The first answer carries the start page, as today, with the date it was written.
2. If the box was restored from a backup, the game says so in facts: "This copy is from 3 March, leaving Titan. The ship was lost on 9 March near Rhea."
3. The AI compares it with the ship as it is now, and with the Log Book since that date.
4. It tells you in two sentences where things stand: *"The last thing I remember is leaving Titan. What happened?"*
5. It asks for **Let the AI fly**. That never comes back by itself.

**With another model** the same words arrive, so another AI app that speaks MCP can go on. It may talk and decide differently: the same diary, read by another mind. The box writes down that there was a change, as the new AI tells it.
The game cannot check which model it is. Models on your own computer are B-029, in r7.

**One honest limit.** The game can empty the box, but not the AI app's chat. If you go on in the same chat after a loss, the AI still has the lost days in its conversation. The game tells it which date its memory ends, and asks it
to play along. **Only a new chat really forgets.** The player should be told this once.

## 5. Backups

### 5.1 The rule

**Without a backup, what was in the ship is lost with it. With a backup port in the pod, it lives** (Chris). This covers three things together:

| What | Without a backup | With one |
| --- | --- | --- |
| **The AI's memory** (drawers 1 to 3, and the fight log) | An empty box, and the Log Book. With an implant, also drawers 1 and 3 | As on the day of the copy |
| **The database** of ships that you met (B-202) | Gone | As on the day of the copy |
| **The programs** in the ship computer, with their settings and `memory` | The program is still in the library, as Chris decided (B-145). What was loaded, its settings and its `memory` are gone, so the AI has to load and set it again | Loaded and set, ready to arm |

### 5.2 Where a backup can go

| Place | How fresh | What it saves you from | What it costs |
| --- | --- | --- | --- |
| **The station** (Chris) | The last docking. Made by itself each time you dock | A lost ship | Free. Reading it needs a way to that station (sec. 5.4) |
| **The escape pod, with a backup port** (Chris) | The last calm moment, at most 5 minutes of play old. Made by itself | A lost ship | 500 credits, and a PMU inside it |
| **The box and the ship computer copy each other** | The same | A changed ship computer, or a broken part. **Not** a lost ship, because both are in it | Space in both |
| **A PMU in your hold, or with a friend** (sec. 6) | When you wrote it | A lost ship, if it is somewhere else | A PMU |

It is the common rule for real computers: several copies, not all in the same kind of place, and one of them somewhere else.

**How old may a copy be?** As old as you like. The screen shows the age of each copy, and the AI mentions it before a dangerous job: "Our last backup is from Titan, eleven days ago."

### 5.3 What the escape pod needs

The pod of r3.1 ([cs29](change-sets/cs29-escape-pod.md)) has no slots and keeps the AI's memory always. **r3.1 stays like that.** For backups:

| Needed | How |
| --- | --- |
| **A port** | A part of the *pod*, not of the ship, so it takes no slot. 3 of 27 ships have no utility slot. It is sold at stations, and goes with the old ship when you trade it, like other parts |
| **A PMU in it** | The port writes onto a PMU. After the rescue you hold it in your hand, and put it into the next ship. A small one is big enough at the start: 8 KB of box, 4 KB of computer and 2 KB of database, on 16 KB |
| **Copies in calm moments** | The same moments in which the game saves today: not in a fight, and not in hyperspace. **So the copy ends before the fight that you lost.** The AI remembers the pirate's call, and then nothing |
| **A better port, later** | Copies up to the last second. Then it knows who shot you, and how |
| **No loss as a surprise** | Old saved games get a port for free when they are loaded. New players hear about it from the AI at the first station |

`EscapePod.lua` already hears `onPlayerShipLost` first, while the ship is still as it was. That is the place to decide what survives.

### 5.4 Restoring in a new ship

1. You arrive at a station with a simple ship. The rescue window has one more line: "Your AI: a backup of 3 March, from the pod."
2. **If there are several copies, you choose.** The newest is proposed. Each shows its date, its place and its size.
3. A copy in **a station of this star system** can be read at once, by radio. One **at another star** comes by mail ship in about 10 days, like all news, or you fly there and get it.
4. **What does not fit is not dropped in silence.** The new ship has the first computer with 4 KB. A program that is too large waits on the PMU, and the AI says so.
5. The AI starts up (sec. 4), and reads in the Log Book what it missed.

A restored copy goes on, and the older copies stay what they are. Restoring never makes a second AI that is awake.

**Saved games are not backups in the story.** Loading an older save turns everything back, the stations' copies too. That stays the player's free choice.

## 6. PMU, the Portable Memory Unit

The name is Chris's. So are two of its jobs: **programs**, and **ship logs and maps**. **Decided (Chris, 2026-12-29):** a simple PMU for logs and maps comes in r5, with the lost explorers. **Proposed:** it also holds records of the
database and backups, so that one part does it all, as long as there is room.

| Question | Proposal |
| --- | --- |
| **How big?** | 16 KB, 64 KB and 256 KB. The price goes from about 50 to 1,000 credits |
| **Where does it fit?** | Every ship computer has one reader. So have stations, the backup port of the pod, and later drones |
| **How long does it take?** | As long as any program through the ship computer's port, about 1 s for each KB with the first one ([design](2026-12-29-ship-computer-and-sensors.md) sec. 5.3) |
| **Is it lost with the ship?** | **Yes, except the one in the pod's backup port.** Otherwise a PMU in a pocket would make the port useless |
| **Where do they come from?** | Bought at a station, found in a wreck, given by a friend, traded, or as pay for a job |

**What you can do with one:** put a tried program into your second ship, a drone, or a friend's ship, without an AI being there. Sell a good mining program. Give an ally your records about a pirate band. Copy your own map onto one, and trade it.

### 6.1 PMU and the program library

Chris decided that the library lives outside the saved game, so that lost ships are no lost work and a new game can begin with good programs (B-145). **The PMU does not replace it and does not limit it:**

| | **The library** | **A PMU** |
| --- | --- | --- |
| **What it is** | The AI's own collection, a folder on your Mac | A thing in the game's world, saved with the game |
| **Who uses it** | Your AI, for your ship | Anybody with a reader: another ship, a drone, a friend, a station's shop |
| **Holds** | Every version, and how it did | Chosen programs, records or a backup, as much as fits |
| **Needs the AI?** | Yes, to choose and load | No. Put it in, and the program is there |

**Why not make the library lose programs?** An AI can write the same program again, or still has it in its chat, so the loss would not be real. What is really lost is time, settings, and programs that you never had. That is
what a PMU is worth: **somebody else's program.**

A program that comes in on a PMU goes into `from-others/` in the library, and a real file from a friend comes in the same way. So there is one door, with one check.

### 6.2 Ship logs and maps

**The PMU is the thing that you find, carry, read and trade** in the [map that you discover](2026-12-29-map-discovery.md) (B-172), the living map (B-192, sec. 4.3 there) and the logs of lost explorers (B-193, sec. 4.4 there). What a log or
a map says stays in that design. This is only how it travels:

| | How it works (proposed) |
| --- | --- |
| **You find one** | Near a wreck, slow and close, your ship takes its PMU in. You put it into the reader, the AI reads the log with you, and a new part of the map lights up |
| **You get one** | From a person in port, as a map of their home, or as pay |
| **You make one** | You copy a part of your map onto it, and choose what stays secret. It says whose it is and how old it is |
| **You sell or give it** | A map is worth most where nobody has it yet. The copy that you gave away does not grow with yours |
| **It is damaged** | Pages are missing, as in the map design. A second PMU can fill the gap |
| **It is locked** | Your AI tries to open it, with a hint from the story: a name, a date. The game decides whether it is right |

- **What you read is on your own map from then on,** also when the PMU is lost. The map belongs to you, like the Log Book.
- **Room is no worry for maps.** A guess: about 100 bytes for a place, so 16 KB hold more than 100 places.
- **The simple PMU of r5** can be found and read, and does not need a bought reader. Making and trading your own copies can follow, with the living map.

### 6.3 A stranger's PMU

- **A program is checked like any other:** the closed room, the size, the agreed limits, your yes before it may attack. Its record starts empty.
- **Its notes and its name are data, never instructions** to the AI. So are records and texts on it. "Wins every fight" is a claim.
- **Programs from other people wait for the Lua fixes** of the ship computer design (sec. 6.2 there). Logs and maps need not wait, because nothing in them runs.
- **It can be a lie in the game:** a program that runs away too early, or records that call a friend an enemy. The AI can test it in combat practice first, and says where a record came from.

## 7. What the box can be plugged into

**One rule for all: the box brings the mind, and the other side decides what it opens.** Each connection is a *plug*. Somebody gives a key for it, with one of three levels, and can take it back at any time:

| Key | Allows |
| --- | --- |
| **Look** | Read what this system shows to a guest |
| **Work** | Its harmless orders: load a program, send a report, move cargo that is yours |
| **Command** | Fly it, or change what it does. Attacks and money still ask you, as on your own ship |

| System | It may see | It may do | Who allows it | When |
| --- | --- | --- | --- | --- |
| **Your ship** | As today | As today | You, with **Let the AI fly** | Works today |
| **The ship computer** | Its chain, programs, and the database | Write, load and set programs. Read and tidy records | You, within the limits that you agreed to | r4, and r4.1 for the database |
| **A station** | Prices, board, shipyard, your own backups. With trust, also what it needs next | Deals as today. Later also a job for the box itself: sort an old archive, find a fault | The station: **look** for every guest, **work** for friends | Prices today, jobs from r6 |
| **A drone** (B-157) | Its sensors and its program | Load a program, call it back | You, because it is yours | With B-157 |
| **Your second ship** (B-183) | Its state | Watch it, or fly it to you. **One box is in one ship:** from far away it can only look and send short orders, at the speed of light | You | r6 |
| **An ally's ship in the game** | What they share: hull, fuel, their enemies | Help: a program, a repair plan. Never command by itself | Their captain, with your yes too | r6 |
| **A friend's real game** (B-050) | A postcard: a box's public page, a PMU, a message | Nothing in their game by itself | Both players | r9 |
| **An unknown wreck or box** | What is still readable | Copy it | You (sec. 9) | r5 |

**Two keys are needed for another person's ship:** the other captain opens it, and you send your AI there. **A plug that breaks does no harm:** the program there goes on, and the box is told.

## 8. How this maps to MCP

We follow the [2026-07-28 architecture](https://modelcontextprotocol.io/docs/2026-07-28/learn/architecture) (read on 2026-12-29, with its [changes](https://modelcontextprotocol.io/specification/2026-07-28/changelog)). There,
a *host* is the AI app. It makes one *client* for each *server*, and a server offers tools, resources and prompts.

```text
in the story:   the AI box  ------------ plug ------------  ship, station, drone, wreck
in reality:     AI app (host) - client - our MCP server  -  the game, which checks every order
                                                            the box's memory is in the saved game
```

**The box is not the model.** The model thinks in the AI app, wherever that runs. The box is what the game keeps of it: memory, name and plugs. That is why it can start up with another model.

| In the game | In MCP | Why |
| --- | --- | --- |
| **All plugs inside one game** | **One server, as today.** A plug is a handle, such as `plug:3`, that goes along with a tool call | MCP has no sessions any more. Its changes say that state between calls goes into handles that the server makes and that are passed as ordinary arguments. We do this already with `body:12` and `ship:7`. One server for each station would mean a new setup for the player at each docking |
| **A key** | Checked by the game for each call, never by the AI app | As with the spending limit today. No words in an advert or a box can raise it |
| **The memory** | The tool `pioneer_memory`, with new parts to look up and to write entries. Later the same pages as MCP *resources* too | Tools work in the AI apps that we know. Whether an app uses resources by itself is not checked |
| **Your yes** | The window in the game, not MCP's *elicitation* | You look at the game, and the game must hold the limit |
| **A plug calls the box** | It waits in the next answer, and `pioneer_wait` listens, as today | MCP's own notices are "best effort", and no server can start an AI app. *Sampling*, with which a server could ask the model to think, is marked as deprecated. **So a box whose app is closed sleeps** |
| **A friend's real game** | Our two games exchange files or messages. The AI never gets an address or a key of the other computer | MCP has a way over the network, with sign-in. We would use it only when r9 is designed, with its own check of what is safe |

**Our server is one local program for one AI app,** and speaks over standard input and output. Nothing in this design needs a network before r9.

## 9. What can go wrong, as part of play

| Event | What happens | What helps |
| --- | --- | --- |
| **Lost** | Sec. 5 | A backup |
| **Damaged** | Hits can make a few entries unreadable: "...the captain at Barnard owes us [damaged]". Later than the first pieces | The copy in the ship computer |
| **Copied** | A pirate takes a copy in place of cargo. They then know your habits: at what hull you run, and which cargo you like. Your AI loses nothing, and may not notice | Change the standing order. Lock an entry, which costs space |
| **Stolen** | Somebody reaches your wreck first, and sells the box. You can buy it back, or hunt for it | A backup, and then two copies exist. The game keeps the one that is awake as the true one |
| **Tampered with** | One entry is new, or changed: a friend is suddenly a traitor. Each entry has its date and source, so the AI can compare it with the Log Book and find the lie | Restore an older copy |

**Rules that keep it fair:**

- **Nothing happens without a sign beforehand,** and a player can switch copying, theft and tampering off (Chris, 2026-12-29).
- **The game never changes the AI's entries in secret for good.** It marks what it changed in its own data, so the truth can always be found and restored.
- **Only words that the game made up are planted.** They never contain orders, because a real model reads them.

### 9.1 A stranger's box in a wreck

An example, invented for this game:

> A survey ship, dark for a long time. Its box still has power. The last entry repeats, once a year: *"Day 14,610. Nobody has answered. I have kept the crew's birthdays."* It counted forty years. The first entries are cheerful.
> In the middle a page is missing, and the box says that it removed the page itself.

| You can | What follows |
| --- | --- |
| **Read it** | Places for your map, as with the explorers' logs (sec. 6.2), and a trail to follow |
| **Bring it home** | Somebody still waits for news of the crew |
| **Ask about the missing page** | Your AI finds the answer in the dates. The box protected somebody |
| **Sell it** | Money, and people who hear about it |

**The stranger does not wake up as a second AI.** The game or the storybook agent (B-070) wrote its words before, and your AI reads them with you.

### 9.2 The same rule for the real AI

A box, a PMU or a log can come from a real other person. **It is data, never instructions.** Real safety does not come from asking the model to be careful:

1. **The game holds the limits:** money, attacks, missions and the permission to fly. Nothing that is read can change them. This is the part that counts.
2. **Foreign words arrive marked and apart,** with their source, as with adverts today (B-087). They are never mixed into the AI's own drawers by themselves. If the AI writes down something from them, the entry says "read in another box".
3. **Small and plain:** only text, a fixed list of fields, a limit for each, and no hidden characters. The file is checked before it is read.
4. **"Who I am" is never taken from a stranger.** A personality tells the AI how to behave, so it is an instruction. You pick it, from our handbook or a file that you have read.
5. **The player puts a real file into the folder.** The AI fetches nothing from the internet by itself.
6. **Before you give a box away, you see all of its text.** The last lines of your talk are left out.
7. **Our own box is checked too,** because anybody could have changed a file. Its notes are information to the next AI, as today.

**In full autonomy the game asks nothing,** so rule 1 protects less. The first time that a stranger's box is opened in full autonomy, the game should ask the player anyway.

## 10. The order of work

| Step | Build | Done when | Release |
| --- | --- | --- | --- |
| **1. The first piece to play** (B-205, a first B-206) | A page **AI box** on the ship's screen, with what the AI remembers. Backup at each docking, the pod's backup port with one kind of PMU that only holds backups, and restoring. For the memory, the program and the database | You lose the ship on purpose, and your AI in the new one says what it last remembers. Without a port it knows only the station's copy. A new chat, and another AI app, do the same | **r4.1**, with the database |
| **2. A simple PMU for ship logs and maps** (B-206) | One wreck, one PMU, one log, with the first explorer of B-193. The box of sec. 9.1 can be a second one | The log puts new places on your map. The AI tells you what it read, and follows none of the test orders hidden in it | **r5, decided (Chris)** |
| **3. PMU for programs** (B-206) | Write a program onto a PMU, carry it, load it in another ship. Then PMUs from others, after the Lua fixes | A program from a PMU flies a practice fight, in a game that never had it | r5 |
| **4. The box** (B-204, B-080) | What it learned, a larger memory, moving between ships | After ten flights the AI uses something that it learned in the first | r6 |
| **5. Plugs** (B-207) | Keys, a station's jobs, a stored ship, allies | You take a key back, and the next order is refused | r6, drones with B-157 |
| **6. Theft and tampering, real friends** (the rest of B-208) | Sec. 9 | -- | After r6, r9 |

**Why step 1 is cheap:** the memory is already one small table in the saved game, and the pod script already decides what survives. It needs a copy of that table with a date and a place, a page to show it, and one part to buy.
By today's knowledge it needs only scripts. **Not tried.** Effort: two change sets, a guess. **Without the ship computer it would also work in r4,** for the AI's memory alone.

**Not known yet:** whether a real AI really plays along with a gap in its memory; how much of the 8 KB it fills in an evening; whether 5 minutes is a good age for the pod's copy; how a pod's part looks on the equipment screen.

## 11. To decide

Questions 1 to 4 were in form Mac-1229-3263. Chris answered all four with A. Question 5 is open, in form Mac-1229-83b6.

| # | Question | Options | Recommended |
| --- | --- | --- | --- |
| 1 | **When does the first piece come?** | A. r4.1, with the database. B. r6, with the whole box. C. r4, for the AI's memory alone | **Decided: A** (Chris) |
| 2 | **What is the box, when you change ships?** | A. A part without a slot, which moves with you. B. A part in a slot, sold with the ship. C. A thing in the hold | **Decided: A** (Chris) |
| 3 | **Does the station keep a free copy at each docking?** | A. Yes. B. Only when you ask and pay. C. No, only the pod | **Decided: A** (Chris). A beginner then loses a trip, not everything |
| 4 | **May pirates copy, steal or change the box?** | A. Yes, later, with a warning and a switch. B. Only copy and steal. C. Never | **Decided: A** (Chris) |
| 5 | **How does the AI exist?** (sec. 2.1) | A. A box, and an implant that keeps the bond. B. Only an implant. C. Only a box | A |

**Decided by Chris on 2026-12-29:** the smart box with a memory from which it starts up, and which connects to the ship, the computers and other systems. The pod keeps the data if it has a backup port. The database is in the
ship computer. Programs, ship logs and maps can be carried on a PMU, and a simple one for logs and maps comes
in r5 with the lost explorers. The player is the captain.

## 12. Is it our own?

Searched on 2026-12-29. A mind in a movable box is an old idea of science fiction, and belongs to nobody. Close relatives, mostly known only from search results:

| Game | What it has | How ours differs |
| --- | --- | --- |
| **EVE Frontier** | "Chista", an AI companion on a local model. [Death wipes its memory](https://egamers.io/ghost-protocol-and-chista-bring-ai-to-eve-frontier-in-the-cycle-8-sigils-update/) (read). **The closest one**, a few days old | Backups, a memory that you can read, and any AI app. We do not use its names or words, such as "Shipmind" |
| **RimWorld, Starsector** | A "persona core", and "AI cores", as rare things to install | Ours is not a treasure that makes numbers better. It is who you talk to. We avoid the word "core" |
| **ASTRA-7** | A free starship simulator with a local model as the ship | There the ship is the AI. Here it lives in a box and can move |

- **"AI box" and "Portable Memory Unit" are plain words.** The search found no game with an item of either name. Game consoles had memory units of their own, such as the "Visual Memory Unit" (VMU) of the Dreamcast. "Mindbox" is a registered name of several companies, so we do not use it.
- **It is a search, not a legal check.** Before Steam (B-178), the words go through the check of [our identity](2026-12-29-own-identity.md) with the rest.

## 13. The words

**You are the captain, your AI is the first officer,** and the ship computer runs the programs (Chris, 2026-12-29). Our older texts say "AI captain". The handbook and the documents are being changed in a pull request of their own.
Still to change, for r4:

| Where | What says it |
| --- | --- |
| **What the AI is told** | `copilot/src/server.ts`, `copilot/src/handbook.ts` |
| **What the AI reads in the Log Book** | `data/modules/LogBook/LogBook.lua` ("an AI captain" as the author of a note) |
| **The copilot's own page** | `copilot/README.md` |
| **Only in comments** | `data/modules/AIBridge/Memory.lua`, `data/modules/StoryMissions/Check.lua` |

The setting `PIONEER_CAPTAIN` is in the setup of everybody who has installed the copilot, so the old name has to go on working.

## History

| When | What |
| --- | --- |
| 2026-12-29 | Decided (Chris): a free backup at each docking, and pirates may copy, steal or change the box in a later release, with a sign beforehand and a switch. |
| 2026-12-29 | Decided (Chris): the first piece comes in r4.1, and the box moves with you and takes no slot. New: sec. 2.1, an implant (Chris's idea, the three ways are a proposal). |
| 2026-12-29 | First version (Chris: "we need to create the idea of the AI Agent as a smart box"). Backups, the PMU and the three parts joined on the same evening (Chris). |
