---
name: business-brain-for-developers
description: How agents get the Business Brain -- what works now, what is proposed for the copilot's MCP server and its download, and how the story engine can use the same pages. Read it before you change either.
metadata:
  status: draft -- of sec. 2 all but row 5 is built, of sec. 3 nothing
  owner: Chris
  written: 2026-12-26
---

# How agents get the Business Brain

**What this is.** The contract between these pages and the programs that use them. **What this is not:** the design of the story engine, which has a plan of its own.

## 1. Now

An AI app that is started in `business-brain/` reads `CLAUDE.md` or `AGENTS.md`, and those point to the brief and the personality. It needs no code. It does need
the player to start in the right folder, and an app that can read files.

## 2. For the copilot

**Rows 1 to 4 and 6 are built, in r2.** Row 5 is proposed.

| # | Change | Why |
| --- | --- | --- |
| 1 | **Pack `business-brain/` into the copilot's zip.** `make_copilot_zip` in [package-mac-app.sh](../../CustomCodeBuildScripts/package-mac-app.sh) packs only `copilot/` now | The player has one download, and the text fits the version |
| 2 | **A tool `pioneer_handbook`** that only reads: without arguments the list of pages with their descriptions, with `page` one page | Works in every app that has tools. Not every app shows MCP resources to the model |
| 3 | **One line at the top of the server's instructions:** "Before your first flight, read the page captain-brief and the player's personality with pioneer_handbook." | The instructions have to stay short: Claude Code cuts them at 4,096 characters |
| 4 | **A setting for the first officer:** `PIONEER_CAPTAIN=wren`, or the path of a file. Default `quill` | The choice stays from one session to the next |
| 5 | **Later: choose the first officer in the game's window** | No file and no setting to edit |
| 6 | **Spending limits kept by the game** | A personality is only a request. Only the game can hold a limit (B-064 in the [backlog](../../CustomCodeDoc/backlog.md)) |

**Rules for the tool:** it reads only `.md` files inside the folder and the player's one personality file. It refuses any other path. The player's file is the player's words,
and all other pages are ours. No mission text or ship name ever goes in there.

## 3. For the story engine

| It needs | It takes |
| --- | --- |
| **What is true in this world** | [world/history.md](../world/history.md). The timeline wins. Sec. 4 there lists the contradictions |
| **What it may invent** | Sec. 5 of the same page: the open questions, and the small factions of whom little is known |
| **How each power speaks** | [world/factions-and-places.md](../world/factions-and-places.md) sec. 1 |
| **What a mission can be** | [work/money-and-missions.md](../work/money-and-missions.md): the nine kinds and what they need |
| **What is dangerous or a crime** | [work/law-and-danger.md](../work/law-and-danger.md) |

**Proposed:**

- What the engine invents is **stored with the player's game**, never in these files. These pages are the same for everyone.
- **Checks before a story goes into the game.** The game checks that the place exists and that it can carry out the mission. It cannot check a story against the
  timeline: the agent does that itself, and a person reads the ready-made catalog.
- **A first officer does not get to see the engine's plans.** It learns of a story the way a pilot would: from the Bulletin Board, from messages and from people.
- **The license travels.** Text taken from `world/` stays under CC BY-SA 3.0, with credit.

## 4. When you change a page

- Keep the front matter. `description` is what an agent sees in a list, so it has to say when to read the page.
- Keep `captain-brief.md` under 6,000 characters. Every AI pays for it in every session.
- A rule about the game needs a source in the code, listed at the end of its page. After an upstream merge, check the pages in `work/` again.
- No file name with the word that Git ignores here: `pioneer`, `build`, `compile` and `lib` are lost silently.
