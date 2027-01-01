---
name: whats-new-in-r3.2
description: "What a player meets in release r3.2 of this fork: rocks with real weight, an autopilot that brakes in time for moons, time that slows down by itself, a clear target, slow moves out of a station, and the arrow keys."
metadata:
  status: current
  title: "What is new in r3.2"
  source: "https://github.com/mrchriswanderson/pioneer"
  written: 2026-12-31
  license: CC-BY-SA-3.0
---

# What is new in r3.2

> **This page is about our fork, from release r3.2 on,** not about the original Pioneer. It is not a copy from the official wiki. Please do not report problems with
> these parts to the Pioneer team.

Release r3.2 comes after [r3.1](whats-new-in-r3.1.md). It began with better mining. Then the autopilot learned to arrive safely.

## Real rocks

- **Mined pieces look like rocks,** with a stone of its own for each kind. They were boxes before.
- **They have real weight.** Most have 2 to 5 t. Big ones fly slowly, small ones fast.
- **Catch them gently.** The scoop takes only what touches the ship below 20 m/s. Faster, the rock hits your hull.
- **Shoot a big rock** and it breaks into smaller ones. Shoot rubbish and it turns to dust. Rarely, something of value is inside.
- **Ore that you leave waits for you** at the asteroid, until you leave the star system. The AI copilot collects it.

All about it: [Mining asteroids](mining-asteroids.md).

## An autopilot that arrives

- **It brakes in time for moons.** In r3.1 it could fly into one.
- **It no longer sinks into a planet** while it follows a station around it, or a moon that it leaves.
- **It flies straight out of a station** before it turns, with every order.
- **It keeps clear of the largest stations.** Before, it could strike one while it docked.
- **It burns much less fuel for turning.**
- **Time slows down by itself** before the ship arrives, and speeds up again when the way is clear. 10,000x ends one hour before the arrival, and the last 30 seconds run at 1x.

More: [How the autopilot flies and brakes](how-the-autopilot-flies.md).

## Stations let you out

- **A closed exit opens again.** When a ship was destroyed during its takeoff, its exit stayed closed, and ships behind it could never leave. An old saved game frees itself too.
- **A new ship stands on its pad.** After the escape pod, it could stand far beside it.

## See how fast time runs

The speed now stands beside the date. The lit button has a color that shows who set the speed: you, the AI copilot, the autopilot or the game. A line above says why. More: [Time acceleration](time-acceleration.md).

## See where the ship goes

- **A line below the circle** names the goal, the distance, and how fast you get closer: *Autopilot to Thebe, 13,450 km, 6 km/s*. The maps show it too.
- **The target has one clear color:** yellow for the autopilot, light blue for the AI copilot, near white for you.
- **The messages on the left** say what was targeted.
- **Only the rocks that matter show their names.** The others are dots, and their name shows under the mouse.

## Out of a tight place

Is the ship stuck in a station? Tell your AI: `Get us out of here slowly.` It finds the way around the walls and flies it slowly, without the autopilot. See [Playing with your AI](playing-with-your-ai.md#when-the-ship-is-stuck).

## On the maps

- **The arrow keys turn the view** on the system map, on the galaxy map, and when you look at your ship from outside. With **Shift** or **Ctrl**, up and down zoom. On a Mac, take Shift: macOS uses Ctrl with the arrows itself.
- **Shift with the right or left arrow key** goes to the next or the previous view: cockpit, outside, station, maps and round again.
- **Show in System Map:** right click on a planet, moon or station in the flat overview (**F7**).
- **Repaired:** the panel on the left of the [system map](system-map.md) no longer goes blank when a ship arrives.

## Pictures

**F12 saves a picture** of the game, on every screen, and a message names the file. On a MacBook it may need the **fn** key.

## Saved games

A game that was saved while a beam laser fired can be opened again, also an old one. **Games of r3.1 open in r3.2.** Do not go back: a game of r3.2 may not open in r3.1.

**Start in your saved game,** from the Terminal: `open -n Pioneer.app --args -g ContinueGame=1` does what the button **Continue** does, and `-g "LoadSave=my trip"` loads that saved game. The game then waits for you. With `RunAfterLoad=1` after it, it runs at once.

**For test runs:** the box **After an automatic start, the AI may fly at once** in the settings lets the AI fly in a game that was started this way. It is off, and only you should switch it on.

## For the AI copilot

- **It can look at the screen.** Ask for instance `Take a picture. What do you see?` It gets a picture of the game only, and a line in the window tells you. To forbid it, open the settings, **Game Options**, **AI Copilot control**, and switch off **The AI may take pictures**.
- **You can select and copy text** in its window with the mouse, and **Copy all** takes everything. What you write is green now, and it can be much longer.
- **It hears the radio.** It gets the messages that you see on the left, such as the number of your docking bay, and it is told at once when the autopilot gives up.
- **It goes on after a lost ship.** While it may fly, it can end the wait in the [escape pod](whats-new-in-r3.1.md#the-escape-pod) and choose **Go to the station now**.
- It can ask **how the ship moves**, now and in the last minute, and gets a warning when the ship keeps turning, comes in too fast, or burns fuel for nothing.
- It can overrule the slowdown for one planet, moon or station, and tells you why.

## Known faults

Corrections are planned for r4. Save before a long flight.

- **A full DSMiner can be lost on autopilot** at a station in a low orbit around a planet like Earth. It is too weak to hold itself there. Fly the last part by hand, or go to another station ([issue 436](https://github.com/mrchriswanderson/pioneer/issues/436)).
- **A station behind its planet:** the autopilot can come in low, miss the station, or need a lot of fuel. If the ship sinks, stop the order and choose a high orbit ([issue 436](https://github.com/mrchriswanderson/pioneer/issues/436)).
- **While docking at 10x, a ship can touch the edge of its bay,** mostly with little damage. In our tests, one ship of 60 was lost there ([issue 437](https://github.com/mrchriswanderson/pioneer/issues/437)).
- **With less than 25% fuel,** the autopilot can creep for hours on the last way to a station ([issue 445](https://github.com/mrchriswanderson/pioneer/issues/445)).
- **Before a landing at a port on the ground,** a message can say that time goes back to 10,000x. That is wrong: time stays slow until the ship has landed ([issue 454](https://github.com/mrchriswanderson/pioneer/issues/454)).

r3.1 has all of these too, except the last.

## Not tried yet

Most of this was tested by scripts in hidden games on one Mac, and a real AI has flown and mined with it. **Not tried:** with a real AI, going on after a lost ship. Also a docking clearance that runs out on the way, Codex as the copilot, and any other Mac. If something goes wrong, please
[tell us](https://github.com/mrchriswanderson/pioneer/issues/new/choose).
