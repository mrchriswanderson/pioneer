---
name: readme
description: Start here for our own work in this fork of Pioneer -- what the fork is, what we carry, which document to open and the project's conventions.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-25
---

# Our fork of pioneerspacesim/pioneer

**What this is.** The index of our own documents in this fork. Everything else in the repository is upstream's, except
the `CustomCode*` folders, `wiki/` and `business-brain/`. **What this is not:** upstream's documentation. That starts at [README.md](../README.md).

| | |
| --- | --- |
| **Our repository** | GitHub, `mrchriswanderson/pioneer`, **public**. Remote `origin`, branch `master` |
| **Upstream** | https://github.com/pioneerspacesim/pioneer, branch `master`. Remote `oss`, fetch only |
| **License** | GPL-3.0 for the code; `licenses/` has the rest. These files stay exactly as upstream has them |
| **Started from** | `5aa96504b9c53cd2d27684506f6bbc3e896ef10c` (2026-12-18), upstream's `master` on 2026-12-25 |
| **Carried now** | `UPSTREAM_NOW` in [fork-settings.sh](../CustomCodeBuildScripts/fork-settings.sh) |
| **Our changes to upstream's files** | [change-sets/README.md](change-sets/README.md) |

> **RULE 0 in this fork: agents may commit, push and merge into this repository** (Chris, 2026-12-26: "Going forward feel free to merge as
> you like"). Each change goes through a pull request, and is merged after its checks pass. What stays with Chris is in sec. 3.

## 1. Which document to open

| To... | Open |
| --- | --- |
| See the backlog and the checklist of each release | [backlog.md](backlog.md) |
| Know what your AI, the first officer, is told, pick a personality, or read where the project is heading | [business-brain/README.md](../business-brain/README.md) |
| Read the plan for the AI copilot and AI-flown ships | [2026-12-25-ai-ships-and-copilot.md](2026-12-25-ai-ships-and-copilot.md) |
| Know what an AI needs access to in the game, area by area | [ai-agent-options.md](ai-agent-options.md) |
| Compare our copilot with KSP AI Bridge, its model | [ksp-ai-bridge-features.md](ksp-ai-bridge-features.md) |
| Read the design for r4: the ship computer, its sensors and programs in Lua. A draft, partly decided | [2026-12-29-ship-computer-and-sensors.md](2026-12-29-ship-computer-and-sensors.md) |
| Read the catalog of sensors and upgrade modules for r4, the ping scanner, cloaking, and what the radar screen shows. A draft, partly decided | [2026-12-29-sensor-parts.md](2026-12-29-sensor-parts.md) |
| Read the physics of sensors, the list of sensors and relic matter. A draft, not decided | [2026-12-26-sensors-and-ship-computer.md](2026-12-26-sensors-and-ship-computer.md) |
| Read the older design of the ship computer. Replaced | [2026-12-26-ship-computer-design.md](2026-12-26-ship-computer-design.md) |
| Read the design for pirates, alliances and faking a scan. The releases are decided, the details are a draft | [2026-12-26-pirates-alliances-and-deception.md](2026-12-26-pirates-alliances-and-deception.md) |
| Read the draft of the technology tree: what exists, what can come, how it spreads, ten mixed ideas, and a proposal for research. Partly decided | [2026-12-29-technology-tree.md](2026-12-29-technology-tree.md) |
| Read the draft for four tracks (science, military, trade, faith) that build up the universe, and for NPC captains with careers. Not decided | [2026-12-29-tracks-and-captains.md](2026-12-29-tracks-and-captains.md) |
| Read the draft for industry: refining, fuel from planets, making parts, and plants that you build or buy, up to a station of your own. Partly decided | [2026-12-29-industry.md](2026-12-29-industry.md) |
| Read the draft of four ways to send a message between stars, and what a second galaxy needs in the code. Partly decided | [2026-12-29-messages-between-stars.md](2026-12-29-messages-between-stars.md) |
| Read the draft of a map that you discover: what is hidden, how planets are found, maps to trade, who names things and who found them, the living map, explorers and their logs, trails read with the Hypercloud Analyzer, finds that help you travel. Partly decided | [2026-12-29-map-discovery.md](2026-12-29-map-discovery.md) |
| Read the draft for r7: factions with friends and enemies, wars at the borders, peace that pays, and people who belong somewhere. Not decided | [2026-12-29-factions-and-wars.md](2026-12-29-factions-and-wars.md) |
| Read the draft of the file that describes a creature or plant: its body, which planet it can live on, life codes, and three examples. Partly decided | [2026-12-29-species-file.md](2026-12-29-species-file.md) |
| Read the draft for ships of each species: what the game can do with ship models, rules from the body to the ship, no mixing without a shared history, hybrid parts, and the first three ships. Partly decided | [2026-12-29-species-ships.md](2026-12-29-species-ships.md) |
| Read the draft for the AI agent as an implant in the captain: its memory, backups of the ship computer, the Portable Memory Unit (PMU), and what it can connect to. Partly decided | [2026-12-29-ai-box-and-backups.md](2026-12-29-ai-box-and-backups.md) |
| Read the draft for ship computer programs that are made of modules, for the Computer panel, or for a mining program. Decided by Chris | [2026-12-30-program-modules.md](2026-12-30-program-modules.md) |
| Read the draft for a unique id for every ship, person, part, rock and moon, before you store a record about one. Partly decided by Chris | [2026-12-30-ids-for-everything.md](2026-12-30-ids-for-everything.md) |
| Read the draft for programs outside the game that read the ship's data | [2026-12-30-outside-programs.md](2026-12-30-outside-programs.md) |
| Read the draft for an AI that is a real first officer in a real world: the rule for new tools and texts, the setting for saving and loading, and texts that break the role | [2026-12-30-first-officer-in-the-world.md](2026-12-30-first-officer-in-the-world.md) |
| Read the draft for an AI that takes a picture of the game and shows you things on the screen: fairness, privacy, the Log Book, tests. Partly decided | [2026-12-30-ai-pictures-and-screen.md](2026-12-30-ai-pictures-and-screen.md) |
| Read the draft for more than one window: a second screen in a browser, a split screen, panels on another monitor. Partly decided | [2026-12-30-more-than-one-window.md](2026-12-30-more-than-one-window.md) |
| Read the draft for stray clouds, hyperspace clouds that lead to a random place, and for fuel, parts and technology that may not fit far from home. Partly decided | [2026-12-30-stray-clouds.md](2026-12-30-stray-clouds.md) |
| Read the draft for engines that fail and a tow when the ship cannot move: which ships still fly, repair, the autopilot. Partly decided | [2026-12-30-damage-and-towing.md](2026-12-30-damage-and-towing.md) |
| Read the draft for the crew: why to manage one, hiring by the AI, a job for each skill, repair times, tuned sensors, variables with reasons, cabins, and what happens after the escape pod. Partly decided | [2026-12-30-crew.md](2026-12-30-crew.md) |
| Read the draft for a trading network: goods, parts, ships and missions at other stations with light delay, networks that differ by faction, and a trading computer. Partly decided | [2026-12-30-trading-network.md](2026-12-30-trading-network.md) |
| Read the draft for life support: air, water and food for the people on board, one number, what can fail, the ways out. Partly decided | [2026-12-30-life-support.md](2026-12-30-life-support.md) |
| Read the draft for the rules page of a new game: how hard life support and failing parts are, where the choices are kept, old saved games. Partly decided | [2026-12-30-game-rules.md](2026-12-30-game-rules.md) |
| Read the draft for spare parts in the hold: the space they take, tech levels for fitting and repairing, and what the crew can do. Partly decided | [2026-12-30-spare-parts.md](2026-12-30-spare-parts.md) |
| Read the draft of the inertia field that lets ships turn faster, the power generators and fuels behind it, and heat. Partly decided | [2026-12-30-inertia-field.md](2026-12-30-inertia-field.md) |
| Read the draft for the red and green lights of ships: on in flight, a switch, pirates that fly dark, the rule for ship models, and the tests. Not decided | [2026-12-31-navigation-lights.md](2026-12-31-navigation-lights.md) |
| Read the draft for Comms and the notices of the ship: what is radio and what floats, and what the Log Book keeps. The split is decided | [2026-12-31-radio-and-notices.md](2026-12-31-radio-and-notices.md) |
| Read the draft for the radar's filter and the panel at the left for the object you click. How they work is not decided | [2026-12-31-radar-filter-and-target-panel.md](2026-12-31-radar-filter-and-target-panel.md) |
| See what the 293 open issues of the original Pioneer mean for our game: problems we share, wishes worth taking, and the ten best. Nothing decided | [2026-12-30-pioneer-open-issues.md](2026-12-30-pioneer-open-issues.md) |
| Switch on head tracking, or read what a later release could add | [head-tracking.md](head-tracking.md) |
| Know how the game makes missions and stories today | [how-missions-work.md](how-missions-work.md) |
| Read the plan for an AI that makes missions and stories | [2026-12-26-mission-and-story-agent.md](2026-12-26-mission-and-story-agent.md) |
| Compile the game on a Mac | [mac-build.md](mac-build.md) |
| Run the tests, or add one | [testing.md](testing.md) |
| See which tests a release has passed | [test-results.md](test-results.md) |
| Know what Pioneer's other repositories are, whether we use them, and their licenses | [other-repositories.md](other-repositories.md) |
| Read the draft plan for a name and a look of our own. Not decided | [2026-12-29-own-identity.md](2026-12-29-own-identity.md) |
| Take a new upstream version, or see what upstream did | [upstream-merge-and-review.md](upstream-merge-and-review.md) |
| Change one of upstream's files, or see what we changed | [change-sets/README.md](change-sets/README.md) |
| See our history | [CHANGELOG.md](CHANGELOG.md) |
| See what is not decided or done yet | [open-points.md](open-points.md) |
| Run or change our scripts | [CustomCodeBuildScripts/README.md](../CustomCodeBuildScripts/README.md) |

**The rules that all projects share are not copied here.** The operator gives them to an agent separately.

## 2. Conventions of this fork

- **Upstream stays upstream.** Never propose, push or post anything to pioneerspacesim/pioneer unless the operator asks.
- **Do not edit an upstream file when a file of ours can do the job.** That includes its `.github/`.
- **Write an upstream number in full**, `pioneerspacesim/pioneer#123`.
- **This repository is public.** Put nothing in `CustomCodeDoc/` that should not be read by everyone.
- **The Mac build runs on the Mac, not in Docker.** A container runs Linux and cannot make a Mac program. The build still
  installs nothing on the Mac: it stays in `out/` and `build/`, which Git ignores.
- Upstream's `.gitignore` ignores `lib/`, `bin/`, `build/`, `Makefile`, `compile` and `*.sgm` anywhere. A file of ours with such
  a name would silently not be committed.

## 3. How we work

Chris is the project manager and designer. The agents (Claude) are the developer and coordinator, and also suggest new ideas (Chris, 2026-12-26).

| Who | Decides or does |
| --- | --- |
| **Chris** | The timeline, what goes into each release, and the design |
| **Agents** | The code, tests and documents, small choices on the way, and commits and merges into this repository |
| **Together** | Which bugs and new features go into which release, from the [backlog](backlog.md) |

**An agent still asks Chris first** before it publishes a release, contacts the upstream project, or does something that cannot be undone. The
steps marked **(operator)** in [upstream-merge-and-review.md](upstream-merge-and-review.md) stay with Chris too.

**Before a merge:**

1. Run the checks that fit the change: `verify-fork.sh` always, and `test-mac.sh` when code or scripts of the game change.
2. Look for anything that should not be public.
3. Tick or add the items in the [backlog](backlog.md) in the same pull request.

**Bugs, features and ideas** are logged in the backlog when they come up, also when nobody works on them yet.

**Each real bug also gets an [issue on GitHub](https://github.com/mrchriswanderson/pioneer/issues)** as soon as it is found (Chris, 2026-12-30). It holds:

- what happens, what should happen, and how to repeat it
- **the version where it was found** (Chris): the release or test build, and the version text of the load screen with its commit
- which other releases have it, and how we know. Write "not checked" where that is so
- the version of the copilot and whether it was connected, the Mac and the macOS version
- the cause, when it is known, and how to avoid the bug until the fix is out

**The fields of an issue** (Chris, 2026-12-30):

- **Labels:** `bug`, one for the area (`autopilot`, `map`, `sensors`, or a new one), and `in a published release` where that is confirmed
- **Type:** `Bug`, for reports later. Only if GitHub offers types for this repository
- **Milestone:** the release that should fix it
- **Assignee, fields and projects** stay empty (Proposed)

The backlog entry links to the issue, and the pull request with the fix closes it (`Fixes #<number>`). Issues are public: no names, no paths of a computer, and no saved games.

| Bug | What happens |
| --- | --- |
| **It stops the game or makes it unplayable** | Fixed as quickly as possible, in the current release |
| **Simple** | The agent uses its own judgment, and tries to get the fix into the current release |
| **Anything else** | Logged, and Chris and the agents choose the release together |

## History

| When | What |
| --- | --- |
| 2026-12-31 | The draft for navigation lights joins the index. |
| 2026-12-30 | Each bug gets an issue on GitHub: sec. 3 (Chris). |
| 2026-12-30 | The draft of the inertia field joins the index. |
| 2026-12-30 | The draft for the crew joins the index. |
| 2026-12-30 | The draft for a trading network and a trading computer joins the index. |
| 2026-12-30 | The draft for the rules of a game joins the index. |
| 2026-12-30 | The draft for life support joins the index. |
| 2026-12-30 | The draft for failing engines and a tow joins the index. |
| 2026-12-30 | The draft for more than one window joins the index. |
| 2026-12-30 | The draft for stray clouds and living far from home joins the index. |
| 2026-12-30 | The list of Pioneer's 293 open issues joins the index. |
| 2026-12-30 | The draft for pictures and screen control by the AI joins the index. |
| 2026-12-29 | The draft for ships of each species joins the index. |
| 2026-12-29 | The draft for the species file joins the index. |
| 2026-12-29 | The draft for the AI as a smart box joins the index. |
| 2026-12-29 | The draft for factions and wars joins the index. |
| 2026-12-29 | The draft for industry joins the index. |
| 2026-12-29 | The draft plan for our own identity joins the index. |
| 2026-12-29 | The page about Pioneer's other repositories joins the index. |
| 2026-12-29 | The draft of the map that you discover joins the index. |
| 2026-12-29 | The catalog of sensor parts joins the index. |
| 2026-12-29 | The draft of [messages between the stars](2026-12-29-messages-between-stars.md) joins the index. |
| 2026-12-29 | The draft for four tracks and NPC captains joins the index. |
| 2026-12-29 | The draft of the technology tree joins the index. |
| 2026-12-26 | Four documents join the index: the copilot plan, what an AI needs, KSP AI Bridge's features, and the sensor concept. |
| 2026-12-26 | How we work: sec. 3. RULE 0 lets agents merge here (Chris). |
| 2026-12-26 | The folder `business-brain/` for AI captains and their players (Chris). |
| 2026-12-25 | First version (Chris: "create the needed folders for the CustomCodeDoc as we have done with other forked projects"). |
