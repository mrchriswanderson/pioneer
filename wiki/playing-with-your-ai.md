---
name: playing-with-your-ai
description: "What to say to the AI copilot, what it can and cannot do, what it asks you first, and how to stop it."
metadata:
  status: current
  title: "Playing with your AI"
  source: "https://github.com/mrchriswanderson/pioneer"
  written: 2026-12-30
  license: CC-BY-SA-3.0
---

# Playing with your AI

> **This page is by our fork.** It is not a copy from the official wiki. It describes release r3.1. Please do not report problems with the copilot to the Pioneer team.

You are the captain. The AI is your first officer: it plans, talks to you in the game, and tells the autopilot where to fly. This page is about playing with it. To set it up, see [Connect an AI copilot](https://github.com/mrchriswanderson/pioneer/wiki/Connect-an-AI-copilot).

## The first five minutes

1. Start a game. In your AI app, write: `Be my copilot in Pioneer. Keep listening for me in the game.`
2. The **AI copilot** window in the game says **AI is listening**. Talk to it there.
3. Press **Let the AI fly** when it may use the ship. Without that, it can look and talk, but not fly.
4. Press **Take controls** at any moment to get the ship back.

## What to say

Use normal words. These work well as a start:

| You want | Say for instance |
| --- | --- |
| Work | `Which mission here suits us best?` or `Find us work.` |
| A flight | `Take us to Mars High and dock.` |
| A check before a trip | `Are we ready to fly to Earth?` |
| Fuel, repair, fines | `Take care of the ship.` |
| A look around | `What is that ship at 5,000 km?` |
| Help in danger | `Can we win this?` |
| A plan for pirates | `If pirates attack us, fight, but run when the hull is below half.` |
| Ore | `Mine an asteroid until the hold is full.` |
| Parts and ships | `Swap our laser for a mining cannon.` or `Which ship here would suit us better?` |
| The story so far | `What have we done so far?` |

**Give a goal, not each step.** `Earn $2,000 with safe jobs` is better than ten small orders.

## What it can and cannot do

| It can | It cannot |
| --- | --- |
| Read the station's jobs, prices, parts and ships | Steer by hand. It uses the autopilot, so it has the same [problem with moons](autopilot-and-warp.md#the-moon-problem) |
| Take jobs, buy, sell, refuel, repair | Fly within 50 m of a ship, as some rescue jobs need |
| Fly, dock, jump to other stars | Fire missiles |
| Scan ships and guess your chance to win | Hire a crew |
| Fight with the lasers | Press the buttons of its window, or change what it must ask you |
| Mine, and make deals with pirates | Hear you when it has stopped. Then write to it in its own app |

It can also be wrong. When it names a price or a danger, the game's own screen is the proof.

## What it asks you first

Two boxes in its window decide this:

- **AI spends:** how much money it may use without a question, at each stop.
- **The AI may take pictures:** a check box in the game options, under AI Copilot control. It lets the AI look at what the game shows. It is on at the start.
- **AI asks about:** five steps, from **All: all jobs** to **Nothing: full autonomy**. The [table](https://github.com/mrchriswanderson/pioneer/wiki/Connect-an-AI-copilot#4-choose-what-it-asks-about) shows each one.

| Style | AI asks about | AI spends |
| --- | --- | --- |
| **First evening** | The start setting, risky and illegal jobs | A small amount |
| **You decide everything** | All jobs | Nothing |
| **You sit back** | Only illegal jobs | Enough for fuel and repairs |
| **You only watch** | Full autonomy | Has no effect |

**In full autonomy it can spend all your money, break the law, or lose the ship.** Save first, under a name of your own.

## When something happens

- **An attack.** A fight can be over in half a minute, faster than an AI answers. So choose the standing order before: run to a station (the start setting), jump away, fight, or only tell the AI. It works only while the AI may fly.
- **An unknown ship.** With a radar and a connected AI, time goes down to 1x and the AI looks at the ship.
- **A pirate who wants cargo.** The AI tells you what it wants and your chance to win. See [Pirates](pirates.md).

## Stop for today

Press **Sleep**, or say that you want to stop. The AI writes notes, and the game saves and pauses. Next time, load the game, write the first sentence again, and press **Let the AI fly**. It can even be another AI: the notes belong to the saved game.

## When it does not work

| You see | Do this |
| --- | --- |
| **AI idle** | Write to it in its own app |
| **No AI connected yet** | Start a new session of the AI app |
| It talks, but does not fly | Press **Let the AI fly** |
| It flies somewhere strange | **Take controls**, then ask what it wanted |

## What is tested, and what is not

- **Real AI flights** with Claude Code on a Mac: docking, jobs, and long trips, with the releases before r3.1.
- **Only tested by scripts:** swapping parts and ships, the long radar, the distress call, and the escape pod together with an AI.
- **Untested:** Codex.
