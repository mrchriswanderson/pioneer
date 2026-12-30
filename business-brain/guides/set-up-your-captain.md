---
name: set-up-your-captain
description: Steps from nothing to a first flight with an AI as your first officer -- the game, the copilot, the knowledge, the personality, and things to say. For players.
metadata:
  status: draft -- the steps for the knowledge and personality have not been tried by a player yet
  owner: Chris
  written: 2026-12-26
---

# Set up your first officer

**What this is.** The way from nothing to your first flight. You are the captain, and your AI is the first officer. **What this is not:** a manual of the game, which is in the [wiki](../../wiki/manual.md).

| You need | |
| --- | --- |
| **A Mac** | Apple Silicon (M1 or newer), macOS 26 or newer, 1.3 GB of space |
| **Node** | Version 24 or later, from [nodejs.org](https://nodejs.org) |
| **An AI app** | One that speaks MCP. These steps are for Claude Code. Codex is not tested |

## 1. Get the game

1. Download `Pioneer-r1-mac-arm64.zip` from the [release page](https://github.com/mrchriswanderson/pioneer/releases/tag/r1), unpack it, and move `Pioneer.app` to Applications.
2. Open it. macOS stops it the first time, because it is not signed by Apple. Click **Done**.
3. In **System Settings > Privacy & Security**, scroll down to **Security**, and click **Open Anyway** beside the message about Pioneer.

Expected: the main menu of Pioneer.

## 2. Connect your AI

**The quick way:** paste the prompt in sec. 1 of the [copilot's guide](https://github.com/mrchriswanderson/pioneer/blob/master/copilot/README.md) into Claude Code or Codex, and it does this step for you. By hand:

1. Download `Pioneer-copilot-r1.zip` from the same page and unpack it to a folder that stays.
2. In a terminal, go into that folder and run:
   ```bash
   npm ci --ignore-scripts
   ```
3. Tell Claude Code about it, with the full path of that folder in place of `<folder>`:
   ```bash
   claude mcp add --scope user pioneer -- node <folder>/src/server.ts
   ```

Expected: `claude mcp list` shows `pioneer`.

## 3. Give it the knowledge

From r2 on, the copilot has the knowledge inside, and you can skip this step. The download of r1 does not contain the Business Brain yet. Get it with these commands:

```bash
git clone --depth 1 --filter=blob:none --sparse https://github.com/mrchriswanderson/pioneer.git pioneer-brain
```

```bash
git -C pioneer-brain sparse-checkout set business-brain wiki licenses
```

**Without Git,** open [captain-brief.md](../captain-brief.md) and one [personality](../personalities/README.md) on GitHub, and paste both into your AI app at the start.

## 4. Choose who flies with you

Pick one of the [six first officers](../personalities/README.md), or let your AI write one with you. Start your AI app **in the folder** `pioneer-brain/business-brain`, so that it
reads the brief by itself, and say:

```text
Interview me with five questions, one at a time, and write my first officer to personalities/my-captain.md from _template.md.
```

## 5. Fly

1. Start Pioneer and a new game. **Start on Mars** is the easy one.
2. In your AI app, in the folder of step 4, say:
   ```text
   Be my copilot in Pioneer, as Pip. Keep listening for me in the game.
   ```
3. The **AI copilot** window in the game says **AI is listening**. From now on, write there.
4. Press **Let the AI fly**. The game is saved first.
5. Press **Take controls** whenever you want the ship back.

| Say this first | What you see |
| --- | --- |
| "Who are you, and what ship is this?" | It knows the ship, and stays in character |
| "Take us into orbit, and tell me what I am looking at." | It undocks, flies, and talks |
| "What happened here in the past?" | The history of the place |
| "Take us to Mars High and dock." | A whole trip |

**For r2, not in r1 yet:** "Which job here suits us?", "Get the ship ready for the next trip."

## 6. When something is wrong

| You see | Do |
| --- | --- |
| **AI idle** in the window | The AI has stopped listening. Tell it in its own app: `Keep listening for me in the game.` |
| The AI says that Pioneer is not running | Start or load a flight, then ask again |
| It does not know the brief or its character | It was started in another folder. Say: `Read captain-brief.md and personalities/pip.md`, with the full path |
| It does something you do not want | **Take controls** |

What the AI app does with your words is up to that app. The game itself can be reached only from your own computer. More is in the [copilot's README](../../copilot/README.md).
