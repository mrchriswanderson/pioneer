---
name: cs34-ai-takes-jobs
description: Change set cs34 -- the setting "AI takes jobs", with which the player lets the AI accept any mission without a question. Read it before you change when the AI asks about missions.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs34: the AI may take any job

| | |
| --- | --- |
| **Change set** | cs34 |
| **Work item** | B-163 |
| **Status** | `LIVE-VERIFIED` in a hidden test copy. Not yet flown with a real AI |
| **Touches** | None of upstream's files. Ours: `data/modules/AIBridge/AIBridge.lua`, `copilot/src/server.ts`, `business-brain/captain-brief.md` |
| **Builds on** | [cs03](cs03-ai-bridge.md), whose function `concern` decides when the player is asked |

## 1. Why

In the first test flight of r3, the AI asked about every mission. The rule that fired was the one about open missions (B-086): the player had more than five, so each further one
needed a Yes. Chris asked for a button that lets the AI accept any job (2026-12-29).

## 2. What it does

> **[cs36](cs36-full-autonomy.md) replaced this box** on the same day by **AI asks about**, with five steps. What follows is the first version, which was in test apps only.

**AI takes jobs** is a box in the copilot's window, below **AI spends**.

| Setting | The AI asks before |
| --- | --- |
| **Ask me about risky ones**, at the start | A mission with a danger, about killing or fighting, for pirates, or to a star without a safe route; and the next one when five are open |
| **Any job, even risky or illegal** | None of these |

- **Only the player can change it.** No command of the AI does, so no text in an advert can either. `status` tells the AI the setting in `may_take_missions_alone`.
- **It is saved with the game.** A saved game from before has no value, which means the first setting. A new game starts with the first setting too.
- **While the player has the controls,** the AI asks about every mission, with both settings.
- **Money stays with AI spends.** A client who wants money first has a price, and that counts against the limit.
- **The limit of five does not hold under "any job"** (Claude's choice). It was the rule that Chris ran into. The AI is told to look at the hold, the cabins and the deadlines together.
- **It is not a permission to attack.** `fight` still asks before an attack on a ship that has not attacked.

## 3. Tests

In a hidden copy of the packed game, on 2026-12-29, through the MCP server, with adverts made by a test script:

- First setting: a plain mission was accepted at once. Danger, killing, fighting, pirates, a far star, and a mission when five were open: each was asked, with the right reason.
- Any job: all of these were accepted at once, up to 17 open missions.
- After **Take controls** it asked again. Back at the first setting, it asked as before.
- After saving and loading, the setting was still "any job". An r3 game saved before this change loaded with the first setting.
- With "any job" and a spending limit of nothing, a client who wanted $100 first was still asked about.

**Not tested:** a real AI that chooses among risky jobs.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version (Chris). |
