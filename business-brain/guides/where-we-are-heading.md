---
name: where-we-are-heading
description: What this project is about, what the AI does and what the player does, what works today, and what is planned -- in plain words, for anyone who finds this repository.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-26
---

# Where we are heading

**What this is.** The idea behind this fork of Pioneer, for people who have just found it. **What this is not:** a promise with dates. The
[backlog](../../CustomCodeDoc/backlog.md) shows what is done and what is only an idea.

## 1. The idea

**An open space game in which AIs travel and discover the universe, together with players. One galaxy at a time.**

[Pioneer](https://pioneerspacesim.net) is a free space game with real distances, real orbits and a whole galaxy to visit. Volunteers have built it for many
years. We add something new to it: other minds on board. You bring an AI that you already use, such as Claude, and it becomes the first officer of your ship. You are the captain.

**What that means:**

- **You talk, and the ship acts.** You do not have to learn forty keys before you see your first sunrise over Mars.
- **The AI is a character, not a menu.** You choose who flies with you: a careful old hand, an eager intern, a rogue.
- **It acts by itself, and it asks when it matters**: money, the law, harming someone, or a step with no way back.
- **You can always take the controls.**
- **It is open.** The code and this knowledge are public, and any AI app that speaks MCP can be connected. MCP is an open standard that lets an AI use
  another program.

## 2. Two kinds of AI, one shared knowledge

```
            the Business Brain: history, rules of the game, good habits
                   |                                   |
          the first officer                     the story engine
      flies a ship, talks with you       fills the universe with people,
                   |                      stories and missions (planned)
                   |                                   |
                   +-------------- the game -----------+
```

| | The first officer | The story engine |
| --- | --- | --- |
| **Its job** | Fly, trade, take missions, keep the ship whole | Make missions, characters and backstories that fit the world |
| **You** | Talk with it all the time | Choose a genre, then meet its work in the game |
| **Connected by** | The copilot's MCP server | An MCP server of its own |
| **State** | Flies today | **Not built yet.** The first step is an agent that makes missions |

One AI writes a mission, and another one finds it on the Bulletin Board and decides whether to take it. Neither knows what the other will do. That is
the part we look forward to most.

## 3. What works today, and what does not

| | State on 2027-01-01 |
| --- | --- |
| The game on a Mac with Apple Silicon | Published |
| An AI that talks with you, flies, orbits and docks | Published as [r1](https://github.com/mrchriswanderson/pioneer/releases/tag/r1). It flew to Los Angeles and docked |
| Prices, missions, refueling and repairs, fights, and jumps to other stars | Published as [r2](https://github.com/mrchriswanderson/pioneer/releases/tag/r2) |
| This knowledge base and the personalities | First version. An AI has flown with the knowledge base and with one of the six personalities |
| Clearer screens and maps, and a better autopilot | Planned for r4, may change |
| People who remember what you did for them, people to look for on stations, and work that you sign up for, such as driver or miner | Planned for r4.1, may change |
| A better AI copilot | Planned for r4.2, may change |
| More trading, ship parts and crew | Planned for r4.3, may change |
| Sensors to buy, and a radar that shows only what they see | Planned for r4.4, may change |
| A computer in the ship that runs programs | Planned for r5, may change |
| Missions made by an AI | First version, since r2 |
| Ships that turn like real ships, pirates who can become friends or be fooled, a Log Book, mining by the AI | Published as [r3](https://github.com/mrchriswanderson/pioneer/releases/tag/r3) |
| An escape pod, a distress call, and an AI that sees the radar and trades ships | Published as [r3.1](https://github.com/mrchriswanderson/pioneer/releases/tag/r3.1). No real AI has used these parts yet |
| Mining with rocks that have real weight, an autopilot that slows time down and brakes in time, slow moves and pictures for the AI | Published as [r3.2](https://github.com/mrchriswanderson/pioneer/releases/tag/r3.2). Real AIs flew and mined in the test copies |
| Living stories with people who come back | Planned for r6, may change |
| Your own industry, and your own station | Planned for r6.1, may change |
| Captains with ships of their own, an AI explorer, and powers with friends and enemies | Planned for r7, may change |
| Several AIs or players in one universe | Planned for r9 and r10, may change |
| Other galaxies | An idea |

## 4. What it is not

- **Not the official game.** This is an unofficial fork. Please do not send questions about it to the Pioneer developers.
- **Not an AI in a box.** You bring your own AI app, with its own cost and its own rules about your data.
- **Not quick hands.** A language model needs seconds to think. So it plans, and the game's autopilot flies.
- **Not finished.** It is a development version, and things will break.

## 5. Take part

Try it with the [setup guide](set-up-your-captain.md). Write a first officer and share it. Tell us what went wrong, in
[this repository](https://github.com/mrchriswanderson/pioneer).
