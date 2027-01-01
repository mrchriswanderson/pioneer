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

> **This page is by our fork.** It is not a copy from the official wiki. It describes release r3.2. Please do not report problems with the copilot to the Pioneer team.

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
| A look at the screen | `Take a picture. What is that beside us?` |
| A plan for pirates | `If pirates attack us, fight, but run when the hull is below half.` |
| Ore | `Mine an asteroid until the hold is full.` or `Keep only precious metals.` |
| A way out | `Get us out of here slowly.` |
| Stay in place | `Hold still.` |
| Parts and ships | `Swap our laser for a mining cannon.` or `Which ship here would suit us better?` |
| The story so far | `What have we done so far?` |

**Give a goal, not each step.** `Earn $2,000 with safe jobs` is better than ten small orders.

## What it can and cannot do

| It can | It cannot |
| --- | --- |
| Read the station's jobs, prices, parts and ships | Steer freely by hand. It uses the autopilot, and near a station or the ground also [slow moves](#when-the-ship-is-stuck) |
| Take jobs, buy, sell, refuel, repair | Fly within 50 m of a ship, as some rescue jobs need |
| Fly, dock, jump to other stars | Fire missiles |
| Scan ships and guess your chance to win | Hire a crew |
| See how the ship moves, now and in the last minute | See everything around a stuck ship: a thin pole can be missed |
| Fight with the lasers | Press the buttons of its window, or change what it must ask you |
| Mine, and make deals with pirates | Hear you when it has stopped. Then write to it in its own app |

It can also be wrong. When it names a price or a danger, the game's own screen is the proof.

## What it asks you first

Two boxes in its window decide this:

- **AI spends:** how much money it may use without a question, at each stop.
- **AI asks about:** five steps, from **All: all jobs** to **Nothing: full autonomy**. The [table](https://github.com/mrchriswanderson/pioneer/wiki/Connect-an-AI-copilot#4-choose-what-it-asks-about) shows each one.

**One more is in the settings:** Game Options, AI Copilot control, **The AI may take pictures**. With it, the AI can look at what the game shows, and at nothing else on your screen. It is on at the start, and a line in the window tells you about each picture.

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

- **The flight looks wrong.** The game warns the AI when the ship keeps turning, comes in too fast, or burns fuel without getting nearer. The warning stops nothing. The AI has to act, or you.
- **A radio message.** The AI hears it too, for instance when a port refuses you. It may not believe everything: a pirate can lie.
- **The ship is lost.** While the AI may fly, it can end the wait in the escape pod, and go on from the station.
- **Time slows down.** The autopilot does that before it arrives. The AI may ignore it for one planet, moon or station, and tells you why. It cannot do that for the goal in the last 5 minutes. See [Time acceleration](time-acceleration.md).

## When the ship is stuck

Sometimes a ship touches a wall inside a station, and the autopilot only pushes. Then write: `Get us out of here slowly.`

1. The AI stops the ship and measures how much room there is on each side, **from the hull to the next wall**.
2. The ship looks for a way around the walls to the exit, and flies it, at 20 m/s at most. This takes 2 to 3 minutes.
3. It brakes by itself before something in the way.
4. Outside, the autopilot can fly again.

You can also ask for small moves: `Push us 10 m to the left.`, `Turn the nose to the exit.` or `Hold still.` It works within 20 km of a station in orbit, or low above the ground. It needs fuel. Time stays at 1x, and **Take controls** ends it.

**It does not see everything.** It can miss a thin pole, and it does not know where another ship will be in ten seconds.

## Stop for today

Press **Sleep**, or say that you want to stop. The AI writes notes, and the game saves and pauses. Next time, load the game, write the first sentence again, and press **Let the AI fly**. It can even be another AI: the notes belong to the saved game.

## Copy what it says

Select text in its window with the mouse and press **Cmd+C** (**Ctrl+C** on other computers). **Copy all** takes the last 60 messages. While text is selected, the game's keys do nothing: click elsewhere to go on.

## When it does not work

| You see | Do this |
| --- | --- |
| **AI idle** | Write to it in its own app |
| **No AI connected yet** | Start a new session of the AI app |
| It talks, but does not fly | Press **Let the AI fly** |
| It flies somewhere strange | Look at the line below the circle: it names the goal. **Take controls**, then ask what it wanted |

## What is tested, and what is not

- **Real AI flights** with Claude Code on a Mac: docking, jobs, and long trips, and mining with test versions of r3.2. One also flew a stuck ship out of a station.
- **Only tested by scripts:** swapping parts and ships, the long radar, the distress call, the escape pod together with an AI, and the warnings about the flight.
- **Untested:** Codex.
