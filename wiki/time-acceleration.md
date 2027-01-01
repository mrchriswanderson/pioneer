---
name: time-acceleration
description: "The time buttons at the bottom left from r3.2 on: the keys, the lit button, the gray box, the colors, every message, and when the game slows time down by itself."
metadata:
  status: current
  title: "Time acceleration"
  source: "https://github.com/mrchriswanderson/pioneer"
  written: 2026-12-30
  license: CC-BY-SA-3.0
---

# Time acceleration

> **From r3.2.** This page is by our fork. It describes release r3.2. In older releases, time does not slow down by itself for the autopilot, and there are no colors.

Space is large, and a flight can take days. Time acceleration, or **warp**, makes the game's clock run faster. The controls are at the bottom left, in flight, in a station and on the maps.

![The time controls: a yellow line that says Autopilot: 100x, Amalthea is 5 minutes away, then the date, the speed 100x, and the words asked for 1000x. Below are six buttons. The 100x button is yellow, and the 1,000x button is gray with a light frame.](images/time-window.png)

**This picture says:** you asked for 1,000x. The autopilot holds time at 100x, because the moon Amalthea is 5 minutes away. When the way is clear, time goes back to 1,000x by itself.

## What you see

| Part | Meaning |
| --- | --- |
| **The line at the top** | Who set the speed, and why. There is none when you set it yourself |
| **The date and time** | The game's clock |
| **The speed beside it** | How fast time really runs, or PAUSED |
| **(asked for 1000x)** | The speed that was asked for. It shows only when time runs slower than that |
| **The lit button** | The real speed |
| **The gray box with a light frame** | The speed that was asked for. Time goes back to it by itself |

**The gray box is not an error.** Something holds time back for now, and the line at the top says what.

## Buttons and keys

| Button | Speed | Key | One hour in the game takes |
| --- | --- | --- | --- |
| Two bars | Pause | **Shift+Esc** | |
| 1 arrow | 1x | **Shift+F1** | 1 hour |
| 2 arrows | 10x | **Shift+F2** | 6 minutes |
| 3 arrows | 100x | **Shift+F3** | 36 seconds |
| 4 arrows | 1,000x | **Shift+F4** | 4 seconds |
| 5 arrows | 10,000x | **Shift+F5** | Less than half a second |

- **Page Up** and **Page Down** go one step faster or slower, counted from the speed that was asked for. They do not end a pause: use a button or **Shift+F1** for that.
- **Hold Ctrl** while you click a button, or with its key, to **force** a speed. See [below](#force-a-speed).
- **Double-click the pause button** to open the settings.

## The colors

The color of the lit button, and of the line, shows **who set the speed**.

| Color | Who |
| --- | --- |
| **Near white** | You |
| **Light blue** | The AI copilot |
| **Yellow** | The autopilot. It slows down for something on the way |
| **Orange** | The game. One of its own limits is at work |

No color means danger. The line says the same in words, so you do not need to tell the colors apart.

**The lit button pulses softly**, once in two seconds, while time runs faster than 1x. To stop that, open the settings, choose **Game Options**, and switch off **Pulse the time button**.

## The messages

At 1x and in a pause, the line goes away after 15 seconds, unless something still holds time back. The speeds and names below are examples.

### The autopilot, yellow

| Message | Meaning |
| --- | --- |
| Autopilot: 100x, Amalthea is 5 minutes away | The ship could reach Amalthea in about 5 minutes of **game time**, so time slows down. It speeds up again when the way is clear |
| Autopilot: 10x, Thebe is 900 km away | The same, by distance: the ship is close to Thebe |

It can name your goal, or another planet, moon or station near the way.

### The AI copilot, light blue

| Message | Meaning |
| --- | --- |
| AI copilot set 100x | Your AI chose this speed. You can choose another one at any time |
| AI copilot paused the game | Your AI paused. Press a speed to go on |

### The game, orange

| Message | Meaning | What to do |
| --- | --- | --- |
| Game: 10x at most this close to Mars | You are near something large | Nothing. The limit rises with the distance |
| Game: 10x at most with a ship this close | Another ship is within 100 km | See who it is |
| Game: 1x at most after shots | A ship near you has fired | Defend yourself or leave. The limit ends about a minute after the last shot |
| Game: 10x at most while the ship turns | You steer by hand, and the ship spins too fast for more | Stop the turn |
| Game: 10x at most here | One of the limits is at work, but the game cannot name the cause | Nothing |
| Game: 10x at the station | You are docking or taking off | Choose the speed again when you are out |
| Game: 10x before the jump | The jump to another star is starting | Wait |
| Game: 1x because an unknown ship is near | The radar found a ship, and a connected AI can look at it | Look, then choose the speed again |

**"At most" is the word to look for.** With it, time speeds up again by itself. Without it, the slower speed is the new choice, and you have to ask for more.

### Longer messages

With the AI copilot switched on, the autopilot's slowdown is also told in a longer message, with the distance. It is in the copilot's window while the AI flies, and otherwise among the messages of the flight view.

| Message | Meaning |
| --- | --- |
| The autopilot slowed time from 1000x to 100x: Amalthea is ... km away ... | The slowdown began, or went one step further. For the goal itself, it says that time stays slow until the ship is there. **In r3.2 it can be wrong before a landing at a port on the ground:** it says that time goes back to 10000x, but time stays slow |
| Amalthea is no longer in the way. Time goes at 1000x again | The way is clear |
| The AI does not slow down for Amalthea: ... | Your AI overruled the slowdown for this one body, and gives its reason. It cannot do that for the goal in the last 5 minutes |
| The AI has not answered. Time goes on at 1000x | After an unknown ship, the AI said nothing for 90 seconds |

## When the autopilot slows time down

*Why it does this, and how it brakes: [How the autopilot flies and brakes](how-the-autopilot-flies.md).*

While the autopilot flies, the game looks at how long the ship needs to the next planet, moon or station on its way:

| Time left, in the game | Fastest |
| --- | --- |
| More than 1 hour | 10,000x |
| 10 minutes to 1 hour | 1,000x |
| 2 to 10 minutes | 100x |
| 30 seconds to 2 minutes | 10x |
| The last 30 seconds | 1x |

- **Time speeds up again by itself**, a little later than these numbers say, and at least 3 seconds after it slowed down. So it does not jump up and down.
- **A slow ship may dock at 10x.** Near the goal, a ship that hardly moves does not need 1x.
- **If you choose another speed on the way**, that is the one that comes back.
- **After shots or a missile**, time stays at 1x while the autopilot flies, until you or your AI asks for more.
- **At the end of the flight** time goes to 1x and stays there.
- **It does not steer.** It gives you time to act when something is in the way.
- **By hand there is no such help.** Then only the limits of the next section count.

## The limits of the game

These count with and without the autopilot. The slowest limit wins.

| Where you are | Fastest |
| --- | --- |
| A ship near you has fired | 1x |
| Less than 1 km from something | 1x |
| Another ship is within 100 km | 10x |
| Docking, taking off, or jumping | 10x |
| Close to a planet, up to a tenth of its radius high | 10x |
| Up to 1.5 times its radius high | 100x |
| Up to 4 times its radius high | 1,000x |
| Farther out | 10,000x |

Around large planets and stars the limits end earlier. During the flight between two stars the game sets the time itself, and the buttons do nothing.

## Force a speed

With **Ctrl** you go past the limits, **and past the slowdown for the autopilot**. It lasts until you choose another speed.

It does not work after shots, or while you dock, take off or jump.

**Use it rarely.** At 10,000x the ship moves in very large steps, and can fly into a station or a planet before anybody can react.

## Questions

**Why is it so slow? I asked for more.** Read the line at the top. In most cases you only have to wait.

**Why does it not speed up again?** Look for the gray box. If there is none, the slower speed is the present choice. Press the speed that you want.

**Can I leave it at 10,000x for the whole trip?** With the autopilot, that is what the slowdown is for. A trip from Mercury to Earth at up to 10,000x went well. A flight close past another planet at that speed has not been tried yet. It does **not** help enough against other ships: when they come fast, the limit of 10x comes too late.

*The words, colors and numbers were read in the code of r3.2 on 2026-12-31. The colors, the gray box, the pause and the autopilot's line were seen in the game. The orange lines for ships, shots, turning, the station, the jump and an unknown ship were not seen yet.*
