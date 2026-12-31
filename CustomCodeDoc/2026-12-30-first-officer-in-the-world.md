---
name: 2026-12-30-first-officer-in-the-world
description: The design rule that the AI copilot is a real first officer in a real world, the setting for system commands such as saving and loading, and the texts that break the role today. Read it before you add a tool for the AI, or write a text that the AI reads or says.
metadata:
  status: draft -- the rule is Chris's; the setting and all details are a proposal, and nothing is built
  owner: Chris
  written: 2026-12-30
---

# The first officer lives in the world

**What this is.** A design rule for everything that the AI does and says, and a setting for what does not fit it (B-289, [issue 240](https://github.com/mrchriswanderson/pioneer/issues/240)). **What this is not:** code.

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

## 2. System commands, behind a setting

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

### 2.2 The setting (Proposed)

**AI and system commands,** in the window of the AI copilot, and also on the rules page of a new game (B-310, [draft](2026-12-30-game-rules.md)). It is kept in `config.ini`, not in the saved game, and only the player can change it. Full autonomy does not change it either: that is about ship and money.

| Step | What happens |
| --- | --- |
| **Off** (at the start) | The AI has none of the commands in sec. 2.3. Asked to save, it tells the captain where the button is |
| **Ask first** | The game asks with Yes and No, and says what would be lost: "Load 'Ganymede'? 14 minutes since the last save are lost" |
| **On, for testing** | It does them at once. The window shows "Test" all the time, so nobody forgets it |

### 2.3 What it could have (Proposed)

| Command | Limits |
| --- | --- |
| **Save** and go on | A name of its own, such as `_ai_1` to `_ai_3`. It never writes over a save of the player |
| **Pause** | Moves here from `pioneer_time` |
| **Load** | Saves the present game first. Lists names and dates only |
| **New game, practice fight** | Saves the present game first |
| **Back to the menu, quit** | Saves first |
| **Change a setting** | Only from a short list, such as text size or automatic saves |

**Never, in any step:** delete a saved game, or change the AI's own limits. These are **Let the AI fly**, the spending limit, **AI asks about**, the lock for the screen and this setting.

### 2.4 What stays with "Off"

- **Going to rest.** It is part of the role: the first officer writes its notes and goes off duty. The game saves and pauses with it, or the memory would be lost.
- **Fast time.** Without it no trip works. In the role it is "the hours pass", and later the hibernation chamber gives it a place in the world (B-131).
- **Choosing a copy of the game,** before the role begins. It is only needed when several are open.

### 2.5 Loading breaks more than the role

- **The AI app still knows what came after the save,** such as where the pirate waited. The memory in the saved game does not, but the chat does. So after a load the AI is told: "Go by your notes. What came later has not happened". That is a request, and nothing can enforce it.
- **The permission to fly ends with a load,** as today. So also in test mode somebody has to press **Let the AI fly**.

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
| **2** | The setting, with save (B-252) and pause | Small |
| **3** | Load, new game, menu and quit | Medium. The connection has to survive a change of game. Not looked at yet |

**Done when** an AI flies a trip and goes to rest without a word that nobody on board would say, and when each step of the setting allows exactly what its line says.

**Release:** open, Chris is asked.

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version, after Chris asked for an AI in a real world, and for a setting for system commands. |
