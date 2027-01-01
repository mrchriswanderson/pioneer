---
name: 2026-12-30-first-officer-in-the-world
description: The design rule that the AI copilot is a real first officer in a real world, the three settings for saving and loading, pausing and sleep, and the texts that break the role today. Read it before you add a tool for the AI, or write a text that the AI reads or says.
metadata:
  status: draft -- the rule, the three check boxes in r4 and their section in the settings, how each box starts, that a box that is off really blocks, and that Sleep is the captain's are Chris's; the other details are a proposal, and nothing is built
  owner: Chris
  written: 2026-12-30
---

# The first officer lives in the world

> **Since 2026-12-31 (Chris):** this comes in **r4.1**, the AI copilot part of r4.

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

## 4. Order of work

| Step | What | Size |
| --- | --- | --- |
| **1** | The texts of sec. 3, and the check | Small, but many places. The AI has to be tried afterwards, because its instructions change |
| **2** | The three check boxes, with save (B-252), pause, sleep, and no way around them (sec. 2.4) | Small to medium |
| **3** | Load, with its question | Medium. The connection has to survive a change of game. Not looked at yet |

**Done when** an AI flies a trip and goes to rest without a word that nobody on board would say, and when each box allows exactly what its line says, alone and together with the others.

**Release:** r4 for the three check boxes (Chris), steps 2 and 3. Step 1 in r4 too (Proposed). No code before r3.2 is published.

## History

| When | What |
| --- | --- |
| 2026-12-31 | A fourth check box, "The AI may take pictures" (Chris). It is built first (cs81). |
| 2026-12-31 | A third check box, for sleep, and the section "AI Copilot control" in the settings. Saving and loading, and sleep, start off (Chris). It replaces the rule that the AI alone needs both boxes for sleep. |
| 2026-12-31 | Sleep is the captain's action, and the boxes are about what the AI does through its tools (Chris). `sleep: true` from the AI alone needs both boxes (Proposed). It replaces a question with Yes and No. |
| 2026-12-31 | Chris: both boxes in r4, pausing starts on, and later it is only for tests. A box that is off really blocks: new sec. 2.4 with the ways around it, and going to rest (Proposed). |
| 2026-12-31 | Pausing gets a check box of its own (Chris). (Proposed) Two boxes replace the setting with three steps, "Ask first" stays only for loading, and new game, menu and quit are not planned. |
| 2026-12-30 | First version, after Chris asked for an AI in a real world, and for a setting for system commands. |
