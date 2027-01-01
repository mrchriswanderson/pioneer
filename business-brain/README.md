---
name: business-brain-readme
description: Start page of the Business Brain, the knowledge that an AI reads before it flies in Pioneer -- what is in it, how an AI gets it, which source wins, and who may reuse it.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-26
---

# The Business Brain

**What this is.** What an AI has to know before it flies a ship in Pioneer, written the way you would brief a new intern: the job, the
world, the good habits, and who it is. It is plain text, so it works with any AI model. **What this is not:** the program that connects an
AI to the game. That is the [copilot](../copilot/README.md).

The language model comes from outside the game, and we do not control it. What we can give it is knowledge, habits and a character. This is
an unofficial project of this fork. The Pioneer developers have no part in it.

**Who is who on board** (Chris, 2026-12-29): you, the player, are the **captain** and give the orders. Your AI is the **first officer**: it plans, flies and talks with you.
From r5 on there is also the **ship computer**, the machine that runs programs. Other ships have captains of their own, and later some of those are AIs. Some file names and
the setting `PIONEER_CAPTAIN` still say "captain" for your AI, so that links and settings go on working.

| You are... | Open |
| --- | --- |
| **A player** who wants to start | [Set up your first officer](guides/set-up-your-captain.md) |
| **A player** who wants a first officer with character | [Personalities](personalities/README.md) |
| **Curious** what this project is about | [Where we are heading](guides/where-we-are-heading.md) |
| **An AI** that is about to fly | [The first officer's brief](captain-brief.md) |
| **An AI** that writes missions | [The storyteller's brief](storyteller-brief.md) |
| **Making videos** | [Video plan and scripts](guides/videos/README.md) |
| **A developer** of the copilot or of the story engine | [How agents get this](guides/for-developers.md) |

## 1. What is in it

| Folder | Holds | Read it |
| --- | --- | --- |
| [captain-brief.md](captain-brief.md) | The job on one page | **Always, first** |
| [personalities/](personalities/README.md) | Six first officers, and a blank one to fill in | One of them, second |
| [work/ship-care.md](work/ship-care.md) | Fuel, repairs, hyperdrive service, crew, and what happens when the ship is lost | At a station |
| [work/money-and-missions.md](work/money-and-missions.md) | Jobs, reputation, trade | Before choosing a job |
| [work/law-and-danger.md](work/law-and-danger.md) | Crimes, fines, pirates, fights | Before carrying cargo or shooting |
| [work/pirates-with-a-weak-ship.md](work/pirates-with-a-weak-ship.md) | Which dangerous jobs to leave, when to jump away, what to buy | Before a job with a danger warning |
| [work/flying.md](work/flying.md) | How the autopilot brakes, the warp, an approach that is too fast | Before the first long flight |
| [work/mining.md](work/mining.md) | What the ship needs, which asteroid, what comes out, when to stop | Before the first mining |
| [work/star-jumps.md](work/star-jumps.md) | Range, fuel stops, arriving, and the jump as an escape | Before the first jump |
| [work/getting-unstuck.md](work/getting-unstuck.md) | Slow moves without the autopilot: free from a wall, out of a station | When the autopilot fails beside a station |
| [world/history.md](world/history.md) | From the first satellite to the year 3226 | For the story |
| [world/factions-and-places.md](world/factions-and-places.md) | Who rules where, and what the first ports are like | For the story, and on arrival |

## 2. How an AI gets it today

**Open your AI app in this folder.** Claude Code reads [CLAUDE.md](CLAUDE.md) and Codex reads [AGENTS.md](AGENTS.md) by themselves, and both files
point to the brief. In any other app, attach or paste `captain-brief.md` and one personality. No program is needed for this. The steps
are in [the setup guide](guides/set-up-your-captain.md).

The copilot does not hand these pages out by itself yet. The proposal for that is in [for-developers.md](guides/for-developers.md).

## 3. Which source wins

1. **What the game shows now**, through the copilot's tools or on the screen.
2. **The game's code.** The pages in `work/` were read from it, at `c559ef780`. They were not tried one by one in a running game.
3. **For the story, the timeline** in the [wiki copy](../wiki/timeline-of-the-pioneer-universe.md). It is the most recent of the lore pages.
4. Other wiki pages. Several describe plans that were never built.

A page here that disagrees with the game is wrong. Correct the page.

## 4. License and credit

- **`world/` is under [CC BY-SA 3.0](../licenses/CC-BY-SA-3.0.txt).** It is a shortened and reworded version of pages by the authors of the
  [Pioneer wiki](https://wiki.pioneerspacesim.net), and each page lists its sources. If you share it, keep the credit and the license.
- **Everything else here is under [GPL-3.0](../licenses/GPL-3.txt)**, like the game's code.

## History

| When | What |
| --- | --- |
| 2026-12-26 | First version (Chris: "a Business Brain Wiki idea for the people who set up the AI"). |
