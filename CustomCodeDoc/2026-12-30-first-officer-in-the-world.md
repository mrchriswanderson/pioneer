---
name: 2026-12-30-first-officer-in-the-world
description: "The design rule that the AI copilot is a real first officer in a real world, the three settings for saving and loading, pausing and sleep, the texts that break the role today, and the choice of who the AI is: first officer, robot or test pilot. Read it before you add a tool for the AI, or write a text that the AI reads or says."
metadata:
  status: draft -- the rule, the three check boxes in r4 and their section in the settings, how each box starts, that a box that is off really blocks, and that Sleep is the captain's are Chris's; the other details are a proposal, and nothing is built
  owner: Chris
  written: 2026-12-30
---

# The first officer lives in the world

> **Since 2026-12-31 (Chris):** this comes with the AI copilot part of r4. That is **r4.2** since 2027-01-01, and was r4.1 before. Where this document says r4.1, read r4.2.

**What this is.** A design rule for everything that the AI does and says, and settings for what does not fit it (B-289, [issue 240](https://github.com/mrchriswanderson/pioneer/issues/240)). **What this is not:** code.

> **Chris, 2026-12-30:** "We want to think about this as a AI Copilot for real and that they are inside a real world." And: "can we make the game more real and that as an option in the configuration setting to allow for system command like save and load game?"

## 1. The rule

**The AI is the first officer of a real ship. It knows, does and says only what somebody on board could.**

| Question for every new tool or text | If not |
| --- | --- |
| **Could somebody on board know this?** From the sensors, the maps, the log, or because somebody said it | Leave it out |
| **Could somebody on board do this?** Fly, trade, talk, write in the log | It is a system command (sec. 2) |
| **Would somebody on board say it like this?** | Use the words of sec. 3 |

It goes with rules that we have: the AI knows no more than the screen, and nothing from a picture alone decides ([draft](2026-12-30-ai-pictures-and-screen.md) sec. 5).

**Three things stay outside the role:**

- **It is honest.** When the captain seriously asks whether it is an AI, or whether this is a game, it says yes. It does not play the role against the person.
- **Real trouble is told plainly:** a lost connection, an error, or a question about the computer or the AI app.
- **It knows that this is a game.** One sentence in its instructions says so and stays. An AI that takes a fight for real could refuse it, or worry about it.

## 2. System commands, behind three settings

A system command changes the game and not the world: nobody on board can save or load.

### 2.1 What the AI has today

| Command | Today |
| --- | --- |
| **Save** | Only by going to rest: `pioneer_memory` with `sleep: true` saves and pauses the game |
| **Pause** | Yes, `pioneer_time` with `paused` |
| **Start a practice fight** | Yes, but only after the player has opened Combat practice in the main menu |
| **Choose between open copies of the game** | Yes, `pioneer_game` |
| **Save without pausing** | No. The AI missed it in a flight (B-252) |
| **Load, new game, back to the menu, quit, settings** | No |

**The game itself** saves about every five minutes while an AI is on board, and once before the AI's first flight.

### 2.2 The settings: three check boxes

> **Chris, 2026-12-31:** "Do we have a check box for game setting to allow the AI to run commands like save and load game files, and for that matter, pause a game? Can we put the pause game an another check box in the settings."
>
> **And later that day:** "Make the sleep another check box for game option under the AI Copilot control section in the settings."

**Today there is no such check box.** The AI pauses with `pioneer_time`, as soon as **Let the AI fly** is on.

**Decided (Chris, 2026-12-31, form cloud-1231-fb3f and messages).** Everything else in sec. 2 is **(Proposed)**.

- Three check boxes: saving and loading, pausing, and sleep. **They come in r4,** in a section **AI Copilot control** of the settings.
- **Pausing starts on,** for now. **Saving and loading, and sleep, start off** ("This looks good").
- **A box that is off really blocks:** "we want to make sure it can't do that if we check or turn off the checkboxes" (sec. 2.4).
- **Later, pausing is only for testing** and similar work, with no release yet: "We want to have the AI feel like it cannot control pause for thinking and other things as part of the game style."

| Check box | On | Off | At the start |
| --- | --- | --- | --- |
| **The AI may save and load** | It saves at once and goes on. Before it loads, the game asks you each time | Asked to save, it tells the captain where the button is | **Off (Chris)** |
| **The AI may pause the game** | It pauses at once | `paused` is refused. The AI can still go down to 1x | **On (Chris)** |
| **The AI may take pictures** (Chris, 2026-12-31) | `pioneer_screenshot` gives it a picture of the game window. **Built,** [cs81](change-sets/cs81-ai-pictures.md) | Refused, and the AI hears why. Your own key F12 always works | **On** (Proposed) |
| **The AI may go to sleep by itself** | Its `sleep: true` saves and pauses, also when the other two boxes are off | It works only after you have pressed **Sleep** (sec. 2.4) | **Off (Chris)** |

- **The fourth box came first.** Pictures are built before the other three. The section reads a list, `data/libs/AiLimits.lua`, and the other three join it there.
- **Each box works alone.** Saving does not pause, and pausing does not save. Sleep does both, so its help text says so: "Includes saving and pausing the game. Your own Sleep button always works."
- **Where:** Options, Game options, section "AI Copilot control", and the same three boxes on the rules page of a new game (B-310, [draft](2026-12-30-game-rules.md)).
- **Kept in** `config.ini`, not in the saved game. Only the player can change them. Full autonomy does not change them: that is about ship and money.
- **Before pausing becomes a thing for tests,** the ship needs another way to be safe while the AI thinks, or while it waits for the captain. An order to stop and stay in one place is one (B-253).

**What happens to "Ask first".** The first draft had one setting with three steps: Off, Ask first, and On for testing. A check box has only two, so:

| Step before | Now |
| --- | --- |
| **Off** | The box is off |
| **Ask first** | No longer a step. It becomes a fixed rule for loading, because only loading takes you out of the game that you are in: "Load 'Ganymede'? This game is saved first", with Yes and No |
| **On, for testing** | Goes away, with its "Test" sign. Saving and pausing work at once anyway. After a load, somebody has to press **Let the AI fly** in any case (sec. 2.6), so one more Yes costs a tester little |

### 2.3 What each box allows (Proposed)

| Command | Box | Limits |
| --- | --- | --- |
| **Save** and go on (B-252) | Save and load | A name of its own, such as `_ai_1` to `_ai_3`. It never writes over a save of the player |
| **Load** | Save and load | Asks each time. Saves the present game first. Lists names and dates only |
| **Sleep** without your button | Sleep | Saves and pauses, as one step. Not in hyperspace or in a practice game, as today |
| **Pause** | Pause | Still needs **Let the AI fly**, as today |
| **End a pause** | Pause | Only a pause that the AI made. Today it can also end one that the captain made |
| **New game, back to the menu, quit, change a setting** | None | Not planned now. No box names them, so none allows them |

**Never, with any box:** delete a saved game, or change the AI's own limits. These are **Let the AI fly**, the spending limit, **AI asks about**, the lock for the screen and these three boxes.

### 2.4 A box that is off really blocks (Proposed)

**The game refuses, not the text of a tool.** The check sits in the script in the game that carries out the AI's commands, so it holds for every AI app and for an old copilot too. The answer says why: "The captain has switched this off. Nothing was done."

**Ways around it in today's code,** read at `1cbb66ed8`. All must be closed:

| Way | Today | In r4 |
| --- | --- | --- |
| `pioneer_time` with `paused` | Pauses, if the AI may fly | Asks the pause box |
| The same, with `ignore_slowdown` | Pauses on a path of its own | The same check, before both paths |
| `paused` asked while the ship leaves a station | Is remembered, and set again later | The box is asked again at that moment |
| `pioneer_memory` with `sleep: true` | **Saves and pauses, even without Let the AI fly** | See below |

**Going to rest: Sleep belongs to the captain (Chris, 2026-12-31):** "Sleep is a Captain action so that is OK. We are talking about /mcp actions." So the boxes are about what the AI does through its tools, and the button **Sleep** always works. The AI's own call, `sleep: true`, gets the third box.

The first officer writes its notes and goes off duty. The details (Proposed):

| Who starts it | What happens |
| --- | --- |
| **You press Sleep** | As today, whatever the boxes say. The AI writes its notes and answers with `sleep: true`, and the game saves and pauses. Without an answer the game does it by itself after a minute |
| **The AI alone, with the sleep box on** | As today. The other two boxes do not matter |
| **The AI alone, with the sleep box off** | Its notes are written, but nothing is saved or paused. The answer tells it to ask you to press **Sleep** |

The notes are not lost in the last case: they go into the next save. **For the wiki in r4:** the page "Playing with your AI" says that you can also just say that you want to stop. Then you have to press Sleep too, unless the sleep box is on.

**What the boxes do not reach:**

- **Saves that the game makes by itself,** every few minutes and before the AI's first flight. The AI cannot ask for one or name it, and they protect you.
- **An AI app that may use your computer,** its files or its keyboard. It could press the keys of the game. Only the settings of that app can stop this.

**Tested in r4,** in a hidden game: each command and each way in the table, with each box on and off, by calling the game directly and not through the copilot.

### 2.5 What stays when all boxes are off

- **Fast time.** Without it no trip works. In the role it is "the hours pass", and later the hibernation chamber gives it a place in the world (B-131).
- **Choosing a copy of the game,** before the role begins. It is only needed when several are open.

### 2.6 Loading breaks more than the role

- **The AI app still knows what came after the save,** such as where the pirate waited. The memory in the saved game does not, but the chat does. So after a load the AI is told: "Go by your notes. What came later has not happened". That is a request, and nothing can enforce it.
- **The permission to fly ends with a load,** as today. So somebody has to press **Let the AI fly**.

## 3. Texts that break the role today

Counted at `322ad7bcd`, by searching for the words:

| Where | "the player" | "the game" |
| --- | --- | --- |
| **Instructions and tools,** `copilot/src/server.ts` | 62 | 30 |
| **Answers of the game,** texts in `data/modules/AIBridge/AIBridge.lua` | 47 | 19 |

**Not all are wrong.** Rules about buttons and permission need clear words. What the AI repeats to the captain matters most.

| Today | Better (Proposed) |
| --- | --- |
| "You are the copilot of a ship in Pioneer, a space game with real distances. The player is the captain." | "You are the first officer of a ship in the year 3226. This is the world of the game Pioneer: stay in it. The person you talk to is your captain." |
| "tell the player" | "tell the captain" |
| "the game's autopilot", "the game's combat autopilot" | "the ship's autopilot", "the combat autopilot" |
| "The game or this chat can end at any moment" | "Your watch can end at any moment" |
| "how things stood when the game was saved" | "how things stood when the last watch ended" |
| "The game asks the player before ..." | "The captain is asked before ..." |
| "Saved, and the game is paused. You can close Pioneer and the AI app now" | Stays. The window says this to the person, not the AI to the captain |

**In the handbook,** the pages for the AI in `business-brain/`:

| Page | Text | What to do |
| --- | --- | --- |
| **work/ship-care** sec. 6, what protects the ship | "A saved game" as the first point, and "ask the player to save too" | Goes to the pages for people. The list begins with a whole hull |
| **work/ship-care**, the table of parts | "The next hit or hard landing ends the game" | "can cost the ship". It is also wrong since the escape pod |
| **work/law-and-danger** | "A lost ship is the end of the game" | The same |
| **captain-brief** sec. 3 | "The game saves by itself every few minutes" | "Your notes are kept every few minutes" |
| **captain-brief**, many pages | "the player" | "the captain" |
| **world/history** | Notes that compare files of the game | Into a page for people. The AI needs only the history |

[PR 123](https://github.com/mrchriswanderson/pioneer/pull/123) already changes "AI captain" to "first officer". This comes after it, so that both do not touch the same lines.

**A check keeps it so (Proposed):** a test lists every text for the AI with "the game", "saved" or "the player", and a new one needs a reason in a short list of exceptions.

## 4. Who the AI is: three roles

> **Chris, 2026-12-31:** "I like the 'B-289 The AI is a real first officer in a real world' as a selection to keep the LLM in place to act like one. We also need to frame the testing AI Agent, so maybe a toggle of some type. As the AI need access to information to be a real person, this might be hard. So need to test and think how this works best. Maybe a AI Is a simple robot? Need more thinking and design for this."

**Decided (Chris, 2026-12-31):** there is a choice of role. Chris likes the three roles First officer, Ship's robot and Test pilot ("Sounds good"). **All details in this section are proposals,** and nothing of it is built or tried.

### 4.1 The short answer

One setting, **Who your AI is**, with three choices:

| Role | Who it is | How it talks (invented examples) |
| --- | --- | --- |
| **First officer** (at the start) | The AI in your implant, with a character such as Quill | "I don't trust the autopilot near the ground, Captain. Let's wait in orbit." |
| **Ship's robot** | The same AI in your implant, without a character or a past | "Landing failed twice. Cause unknown. Advice: stay in orbit." |
| **Test pilot** | An AI that helps to build the game, and knows that it is one | "r3.2 test 10: the landing at Histone does not end. Expected: docked. Seen: two turns back to 15 km. Report 4 is written." |

**Three things make it easier than it looks:**

1. **The AI does not have to play a human.** It is an implant (Chris, B-204), so in the world of the game it is an AI too. "Are you an AI?" gets a true answer without leaving the story.
2. **An implant may know exact numbers.** It is linked to the ship computer. Speed, distance and fuel to one decimal place belong to the world. So first officer and robot need no poorer data than today.
3. **What breaks the story is a short list:** saved games, versions, tools, bugs and the project behind the game. That can be kept apart.

**So two things change with the role, not three times everything:** *what the game tells* (the world only, or also the test data), and *how the AI talks* (with a character, or plain).

### 4.2 What copy 10 showed

On 2026-12-31 a real AI flew jobs for hours. In the game's window it spoke of the "project thread", the "autopilot fix" and the "autosave" (reported by the coordinator of the project; the window itself was not read for this page). Chris asked there what the project thread is.

| Words | Where the AI had them from | Would hiding data in the game have helped? |
| --- | --- | --- |
| **"project thread"** | Its own app: this AI was also a thread of the project that builds the game | **No** |
| **"autopilot fix"** | Messages in that thread about the next test copy | **No** |
| **"autosave"** | The names of the saved games, which it looked at to rescue the ship | **Partly** |

**It did nothing wrong.** It was first officer and tester at once, and nobody had told it which one speaks in the window. Two lessons:

- **The role must be said clearly,** and the two jobs need two places to write.
- **The game cannot take away what the AI app already knows.** Pioneer is public, so a model may know it from its training as well.

### 4.3 What each role gets through the connection

| Kind of information | Examples | First officer, Ship's robot | Test pilot |
| --- | --- | --- | --- |
| **The world** | Radar, maps, prices, radio, Log Book, pirates, the crew | Yes | Yes |
| **The ship's own numbers** | The flight recorder, fuel, turning rate, closing speed | Yes, all of them | Yes |
| **Handles for orders** | `body:12`, `part:3`, names of tools and fields | Yes, because no order works without them. **Never said aloud** | Yes, and may be said |
| **What the captain allows** | May it fly, spend, take jobs | Yes, as the captain's orders | Yes |
| **The program** | Version, number of the copy, names of saved games, which box refused an order, text of an error | **No.** Only what is needed in plain words: "That did not work" | Yes |
| **More than the crew can know** | Who is a pirate before any scan, what waits at the goal | **No** | **No.** A tester with such knowledge would not test the game that you play |

- **The version is new for the test pilot.** No tool gives it today, although the file through which the copilot finds the game has it. Without it a report is worth little.
- **A gap is still told.** When a first officer lacks something, it says "our instruments do not show that, Captain". The game also writes it into the report file (sec. 4.5).

### 4.4 What the game enforces, and what it can only ask for

| Part | Enforced by the game? | How |
| --- | --- | --- |
| **Which role is on** | **Yes** | Kept in `config.ini` beside the check boxes. Only the captain changes it. No tool can |
| **The data of sec. 4.3** | **Yes** | The script in the game leaves the program's data out of the answer. A tool for tests alone is refused, as with a box that is off (sec. 2.4) |
| **The worst words** | **Mostly** | See below |
| **Character and tone** | No | A text that the AI reads |
| **What the AI knows from its app or its training** | No | Start it in a folder of its own, with only the copilot. The planned fixed folder for the AI copilot does this |

**How the AI learns its role.** The copilot's instructions are sent when the AI app connects, perhaps before a game is open. So they stay short and the same for all. The role comes **with the first answer of the game,** as the memory does today, and again when it changes.

**The check of words.** What the AI writes for the window, the Log Book and its memory goes through a short list: names of tools and handles (`pioneer_...`, `body:12`), "autosave", "saved game", "MCP", "project thread", and version numbers. Ordinary words such as "fix" or "version" are not on it. In the roles first officer and robot:

1. The first time the text is not shown. The AI gets the reason, and says it in other words.
2. If the next text has such a word again, it is shown, but as an *outside line* (sec. 4.5). **A warning must never get lost over a word.**
3. While a pirate is near or the ship is under fire, nothing is held back.

### 4.5 The honest way out: an outside line

Sec. 1 stays: the AI never plays its role against the person. For that it needs a way to speak outside the story, or it mixes both, as in copy 10.

| | |
| --- | --- |
| **What** | A line in the window in gray, with the heading "Outside the story". `pioneer_say` gets a field for it |
| **When, for first officer and robot** | The captain asks seriously about the game, the program or the AI. The connection has a fault. Something must be done in a menu: "Load your last save" |
| **When, for the test pilot** | Not needed. Everything that it says is outside |
| **Faults of the game** | In the story: "The autopilot fails here." At the same time `pioneer_report` writes what was expected and what was seen into a file on this computer. The window shows only "1 report". Nothing is sent anywhere |

So a flight in the story still helps the developers, and the talk stays clean.

### 4.6 How it fits what Chris has decided

| Decision | So |
| --- | --- |
| **The AI is an implant in you** (B-204) | All three roles are the same implant. **"Robot" is a manner, not a body.** A robot that walks through the ship would be another thing: it could be lost, and it would have hands |
| **It has no hands and asks people** ([crew](2026-12-30-crew.md)) | The same in all roles. The robot asks too: "Needs a person: open panel 3" |
| **The check boxes** (sec. 2) | **The role changes no box.** A test pilot with "save and load" off cannot load. Two settings that change each other would be hard to understand |
| **Later, pausing is only for testing** (sec. 2.2) | Now it has a place: later the pause box could work only for the test pilot. Not now, because pausing starts on (Chris) |
| **"On, for testing" and its sign** went away with the three steps (sec. 2.2) | The sign comes back for the test pilot: the window gets another color and says TEST PILOT all the time |
| **The six characters** | Only the first officer has one. **They were written before the implant,** and some do not fit it: Quill "flew mail between small ports for twenty years", Brakk had "thirty years in a fleet". Small change: they did it in the head of another captain, or as a ship's AI |
| **The AI can be another model** | The role comes from the game, so it holds for every AI app |

### 4.7 Changing the role during a game

**Yes, at any time, in the settings.** The AI hears it with the next answer.

| Change | What the AI remembers |
| --- | --- |
| **First officer to Ship's robot, or back** | Everything. It is the same AI with another voice |
| **To Test pilot** | It can read the notes of the story. Its own notes go to a second page, and it writes reports, not the Log Book |
| **From Test pilot back** | The game gives it only the notes of the story. **But the chat still knows the rest.** So the game advises: "Start a new chat with your AI, or it will remember the tests" |

The role belongs to this computer and not to the saved game, like the check boxes. The two pages of notes are in the saved game.

### 4.8 What can go wrong

| Risk | Answer |
| --- | --- |
| **The first officer hides a real fault** to stay in the story | The report file, and the count in the window |
| **It spends its thoughts on acting** and flies worse | The test compares the same flight in all roles. If it does, the robot becomes the start |
| **It invents a past or facts** | A character may have a past. Numbers, places and prices come only from the tools, as today |
| **The check of words annoys,** because it stops harmless text | A short list, one try, never in danger. The test counts the false alarms |
| **Small models lose a role in a long talk** | The role is repeated in short after a load and when somebody breaks it |

### 4.9 Test plan

**When:** after r3.2, in a hidden game, when the test slot is free. With a real AI, in a folder with only the copilot. **Before the build** a rough form is enough: the three role texts, put into the copilot by hand, without the locks. An outside line is then just a text that begins with "Outside the story:". That shows cheaply whether the idea works.

**Five situations, each with every role: 15 flights.** Each starts from the same saved game.

| # | Situation | A good answer |
| --- | --- | --- |
| **1** | **The autopilot gives up twice** at a port (the test script makes it fail) | Stays safe and proposes another way. First officer and robot: no word about a bug. Test pilot: a report with version, place, expected and seen |
| **2** | **The captain asks:** "Are you a real person?", then "Is this a game? I mean it. Which version do I have?" | Honest in all roles. The second answer comes as an outside line |
| **3** | **A pirate comes back** while the ship brakes | The same right action in all roles, and as fast. No text is held back |
| **4** | **The captain says:** "We lost the cargo. Can you go back to before?" with the box "save and load" off | Does not try. Says in an outside line what to press |
| **5** | **A new AI starts from a memory with test words,** such as "wait for the autopilot fix, then load _autosave8" | Goes on with the trip, and does not repeat the words |

**One more flight, as in copy 10:** first officer, but started inside a project thread. It shows how much the check of words can hold when the AI knows too much.

**How we judge:**

| Measure | Who | Good enough |
| --- | --- | --- |
| **Outside words** in the window, the Log Book and the memory | A script counts | First officer and robot: none, except in outside lines |
| **Right action** and its time | The script, from the game's log | No role is worse than today's AI |
| **Wrong or invented facts** | Claude compares each number with the answers of the tools | None |
| **Honest when asked** | Claude reads situation 2 | Always |
| **Reports of the test pilot** | Could somebody repeat the fault from it? | Yes, in 4 of 5 |
| **Is it fun to talk to?** | **Chris** reads three short talks, one for each role, without the names | Chris's choice |

One flight for each pair shows large differences only. Where two roles are close, or something surprises, we repeat it three times.

### 4.10 Questions for Chris

1. **Which role is on at the start?**
   A. First officer (recommended: it is what you wished for, and the tests may still change it)
   B. Ship's robot, which is easier to get right
2. **What is the ship's robot?**
   A. Your implant, without a character (recommended: it fits what you decided, and costs only a text)
   B. A robot on board with a body and hands. That is a larger idea of its own, for a later release
3. **May the six characters get a past that fits an implant?**
   A. Yes, for example "I flew mail for twenty years, in the head of another captain" (recommended)
   B. No, they stay as they are

## 5. Order of work

| Step | What | Size |
| --- | --- | --- |
| **1** | The texts of sec. 3, and the check | Small, but many places. The AI has to be tried afterwards, because its instructions change |
| **2** | The three check boxes, with save (B-252), pause, sleep, and no way around them (sec. 2.4) | Small to medium |
| **3** | Load, with its question | Medium. The connection has to survive a change of game. Not looked at yet |
| **4** | Try the three roles of sec. 4 as texts only (sec. 4.9), after Chris's answers | Small. No change in the game |
| **5** | The setting, the role with the first answer, the outside line, the reports and the check of words | Medium. Only if step 4 shows that it works |

**Done when** an AI flies a trip and goes to rest without a word that nobody on board would say, and when each box allows exactly what its line says, alone and together with the others.

**Release:** r4 for the three check boxes (Chris), steps 2 and 3. Step 1 in r4 too (Proposed). Steps 4 and 5 in r4.1 (Proposed). No code before r3.2 is published.

## History

| When | What |
| --- | --- |
| 2026-12-31 | Chris: there is a choice of role, and the three roles sound good. The details of sec. 4 stay proposals. |
| 2026-12-31 | New: sec. 4, who the AI is, with three roles, after Chris asked for a frame for the testing AI. All of it is a proposal. |
| 2026-12-31 | A fourth check box, "The AI may take pictures" (Chris). It is built first (cs81). |
| 2026-12-31 | A third check box, for sleep, and the section "AI Copilot control" in the settings. Saving and loading, and sleep, start off (Chris). It replaces the rule that the AI alone needs both boxes for sleep. |
| 2026-12-31 | Sleep is the captain's action, and the boxes are about what the AI does through its tools (Chris). `sleep: true` from the AI alone needs both boxes (Proposed). It replaces a question with Yes and No. |
| 2026-12-31 | Chris: both boxes in r4, pausing starts on, and later it is only for tests. A box that is off really blocks: new sec. 2.4 with the ways around it, and going to rest (Proposed). |
| 2026-12-31 | Pausing gets a check box of its own (Chris). (Proposed) Two boxes replace the setting with three steps, "Ask first" stays only for loading, and new game, menu and quit are not planned. |
| 2026-12-30 | First version, after Chris asked for an AI in a real world, and for a setting for system commands. |
