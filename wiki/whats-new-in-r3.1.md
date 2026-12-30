---
name: whats-new-in-r3.1
description: "What a player meets in release r3.1 of this fork: an escape pod, a distress call, a button to find the ship, ages, and an AI that sees the radar and trades ships."
metadata:
  status: current
  title: "What is new in r3.1"
  source: "https://github.com/mrchriswanderson/pioneer"
  written: 2026-12-30
  license: CC-BY-SA-3.0
---

# What is new in r3.1

> **This page is about our fork, from release r3.1 on,** not about the original Pioneer. It is not a copy from the official wiki. Please do not report problems with
> these parts to the Pioneer team.

Release r3.1 is a small one after [r3](whats-new-in-r3.md). Losing the ship, or running out of fuel, is no longer the end.

## The escape pod

Every ship has one. When the hull gives out, the pod saves everybody on board. After a moment a ship picks it up, and you are at a station with a simple ship.

| You keep | You lose |
| --- | --- |
| Your money, your reputation and your fines | The ship and its equipment |
| The Log Book, and the AI's memory | The cargo |
| Missions that did not need the old ship | Missions with cargo or passengers on board |

- **The new ship** is a Lunar Shuttle with full tanks, an autopilot and a radar, but no weapon. If you lost a cheaper ship, you get that type again.
- **Your crew** is saved too, but leaves at the station, because the simple ship holds one person.
- **Without a station nearby,** the rescue goes to another star, and that takes days. Deadlines go on.
- **In combat practice** there is no pod.
- **A game that was saved inside the pod does not open in r3.**

There is no insurance for the ship yet.

## A distress call when the fuel is gone

With less than 5% in the main tank, or stranded without a star in reach, the ship can call for help. A small window offers it.

1. A station, a passing trader or a friendly band of pirates answers, with a price and a time.
2. You choose one, or none. Help takes hours or days, and you can speed up time.
3. The ship comes alongside and fills the main tank to half. You pay then. Who has too little money pays what they have.

**Pirates may hear the call too.** The window says how large that danger is.

## Find my ship

The last button on the bar at the top of the screen opens the system map with your ship in the middle, and rings that close in on it. On the maps, the key **H** does the same.

## Everybody has an age

You start at 25. **F3** shows your age and your crew's, and so does the advert for a new crew member. It changes nothing else yet.

## Paler stars

The colors of the stars come from published physics now, so they are paler and closer to nature. So is their light on ships and planets.

## The AI copilot

- **It sees what your radar screen shows,** up to 1,000,000 km. Ask for instance: `What is that ship at 5,000 km?`
- **It buys and sells ships,** at a station: `Which ship here would suit us better?` You have one ship at a time, so the old one is a part of the price. A cheaper ship brings money back. All
  parts go with the old ship. It always asks you first, unless you chose full autonomy.
- **It helps with the distress call,** and asks you before it calls and before it accepts an offer, unless you chose full autonomy.

How to connect one: [Connect an AI copilot](https://github.com/mrchriswanderson/pioneer/wiki/Connect-an-AI-copilot).

## Not tried yet

Scripts have tested all of this in hidden games on one Mac. **No real AI has used the new parts yet.** If something goes wrong, please
[tell us](https://github.com/mrchriswanderson/pioneer/issues/new/choose).
