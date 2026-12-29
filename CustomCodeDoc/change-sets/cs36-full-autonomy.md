---
name: cs36-full-autonomy
description: Change set cs36 -- the box "AI asks about", with five steps from all jobs to full autonomy, and what counts as an illegal or a risky job. Read it before you add a new question of the AI.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs36: what the AI asks about, up to full autonomy

| | |
| --- | --- |
| **Change set** | cs36 |
| **Work item** | B-165, B-166 |
| **Status** | `LIVE-VERIFIED` in a hidden test copy. Not yet flown with a real AI |
| **Touches** | Upstream's `data/modules/Scoop/Scoop.lua`. Ours: `data/modules/AIBridge/AIBridge.lua`, `copilot/src/server.ts`, `business-brain/` |
| **Builds on** | [cs34](cs34-ai-takes-jobs.md), whose box it replaces |

## 1. The five steps

Chris asked for full autonomy, for names that make sense, and for a step in which the AI asks about every job (2026-12-29). Each step of **AI asks about** asks less than the one before.

| Choice | The AI asks before it takes |
| --- | --- |
| **All: all jobs** | Every mission |
| **Risky and illegal jobs**, at the start | An illegal or a risky mission |
| **Only illegal jobs** | An illegal mission |
| **No jobs, but money and attacks** | No mission |
| **Nothing: full autonomy** | No mission, and it asks about nothing else either |

| Illegal | Risky |
| --- | --- |
| Killing somebody | Fighting |
| Work for a band of pirates | A pirate may wait on the way |
| A tip about illegal goods, and weapons for a dealer | A star without a safe route |
| | The next mission when five are open |

The split is Claude's. **Money, trade, attacks, orders for a fight, deals, dropped cargo, the mask and jumps with no way back are asked in every step but the last,** as before.
The setting is saved with the game. A saved game from before starts with the second step, and "any job" of the first test app becomes the fourth.

## 2. Full autonomy

- **Only the player can choose it.** No command of the AI does.
- **Take controls still stops the AI at once.** The permission to fly does not come back with a saved game, and without it the AI has no autonomy.
- **AI spends has no effect meanwhile,** and the window says so. What is spent does not count against the limit later.
- **The AI says what it did.** The chat shows each deed. The Log Book keeps the big ones: attacks, deals, dropped cargo, the lamb mask, jumps with no way back, and everything at a station from $1,000 on.
- **An open question goes away** when the player chooses it, and the AI decides by itself.
- **Afterwards,** a standing order that is riskier than what the player once agreed to goes back to the agreed one.

**What stays:** the rules of the game, such as the money that is there. The ship's own reflex at the first hit still runs from the police and near a station, where shooting is a crime. The AI may attack there
by an order of its own.

## 3. In the code

`fullAutonomy()` is the one place that decides. Every question goes through `concern` (at a station) or `ask` (everywhere else), and both look there first.
**A new question must use one of the two.** `ask` still shows a question that the player started, such as a deal from the window.

**A client who wants money first** (B-166): the advert for the place of lost cargo had no price in its data, only in the client's words. So the AI paid about $500 to $1,000 without a question. The advert now carries
`price` and `illegal`, two marked lines in `Scoop.lua`, and `deal` counts the price.

## 4. Tests

In hidden copies, on 2026-12-29, through the MCP server:

- **All five steps** with made-up adverts: plain, danger, killing, fighting, for pirates, a far star, a tip about illegal goods, and a client who wants money first. Each was asked or taken as in the tables.
- **Real adverts** for lost cargo now show their price, and are asked above the limit.
- **Full autonomy:** the AI sold the player's cargo, bought goods, fuel, a shield generator and a radar, gave a riskier standing order, and attacked a ship that had done nothing, all without a question.
  The open question went away. After **Take controls** it asked again, and back at the second step the standing order was the old one.
- **Saved games:** full autonomy came back after loading, "any job" of the first test app became the fourth step, and an older game started with the second.

**Not tested:** a real AI in full autonomy, and in this mode a jump with no way back, dropped cargo, and deals with pirates. They go through the same `ask`.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version (Chris). |
