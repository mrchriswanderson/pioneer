---
name: video-02-script
description: Full script of the second video, the setup from download to the first hello, step by step. Read it before recording.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-26
---

# Video 2: Set up your own first officer

**Goal:** somebody who has never opened a terminal gets to "AI is listening". **Length:** 5 to 6 minutes. **Record with:** a fresh user account on the Mac, following the
[setup guide](../set-up-your-captain.md) word for word. A step that fails there is a mistake in the guide: correct it first.

| Time | Picture | You say |
| --- | --- | --- |
| 0:00 | The window says **AI is listening**. The first officer says hello | "At the end of this video, your ship says hello to you. It takes about ten minutes, and most of that is downloading." |
| 0:15 | The list of three things | "You need a Mac with an M1 chip or newer, a program called Node, and an AI app. I use Claude Code. The game is free. The AI app has its own price." |
| 0:35 | The release page, both downloads | "Two downloads: the game, and the copilot. The copilot is the cable between the game and your AI." |
| 0:55 | Open the app. The macOS warning. **Done**, Settings, **Open Anyway** | "The Mac stops it, because this is a hobby project and not signed with Apple. This is how you allow it. Only do this for software whose source you trust." |
| 1:30 | Terminal: `npm ci --ignore-scripts` | "Open the Terminal in the copilot folder and paste this line. It gets the parts that the copilot needs." |
| 2:00 | Terminal: `claude mcp add ...` and `claude mcp list` | "This line tells Claude where the copilot is. And this one checks it. If you see 'pioneer', the cable is plugged in." |
| 2:40 | The two `git` lines. The folder opens | "Now we give it something to know. We call it the Business Brain. It is what you would tell a new intern on the first day: refuel every time, look at the hull, and nobody pays for a lost ship." |
| 3:20 | The six first officers on GitHub | "And you choose who it is. Quill is careful. Brakk is not. For the first flight I take Pip, the intern, because Pip explains everything." |
| 3:50 | Start the AI app in the `business-brain` folder. Type the sentence from the guide | "Start your AI in this folder, and say: be my copilot in Pioneer, as Pip, and keep listening for me in the game." |
| 4:20 | In the game: new game, Mars. The window. The first hello | "There it is. From now on I write in the game." |
| 4:45 | The light: listening, working, idle | "Remember this light. If it says idle, the AI has gone back to its own app. Tell it there to keep listening." |
| 5:10 | Title card with the link to the guide | "All lines are in the guide below. In the next video, we fly." |
