---
name: cs95-radio-and-notices
description: Change set cs95 -- Comms holds only what somebody says over the radio, the notices of the ship float beside it and fade, and the Log Book keeps both. Read it before you send a message with Comms.Message, or change the Comms list, the notices or the Log Book.
metadata:
  status: draft -- the split and the Log Book are decided by Chris (2026-12-31); the place and the times of the notices too (2027-01-01); the look and the other numbers are a proposal
  owner: Chris
  written: 2027-01-01
---

# cs95: Comms for the radio, and notices beside it

| | |
| --- | --- |
| **Change set** | cs95 |
| **Work item** | B-387, [issue 402](https://github.com/mrchriswanderson/pioneer/issues/402). For r4 |
| **Design** | [2026-12-31-radio-and-notices.md](../2026-12-31-radio-and-notices.md) |
| **Status** | `LIVE-VERIFIED` in hidden games, 2027-01-01. Not tested by hand |
| **Needs** | [cs94](cs94-message-list.md), [cs87](cs87-autopilot-says.md), [cs19](cs19-log-book.md) |
| **Touches** | `data/libs/Game.lua`, `data/pigui/modules/comms.lua`, `data/pigui/modules/info-view/06-flightlog.lua`, `data/modules/StationTrafficControl/StationTrafficControl.lua`, `data/modules/StationRefuelling/StationRefuelling.lua`, `data/modules/PolicePatrol/PolicePatrol.lua`, `data/modules/Rondel/Rondel.lua`, `data/modules/NewsEventCommodity/NewsEventCommodity.lua`, `data/modules/SearchRescue/SearchRescue.lua` |
| **Files of ours** | `data/pigui/modules/flight-ui/notices.lua`, `data/modules/LogBook/Messages.lua`, `data/pigui/modules/message-list.lua`, `data/pigui/modules/destination.lua`, `data/modules/AIBridge/Radio.lua`, `data/lang/module-logbook/en.json`, `CustomCodeBuildScripts/tests/radio-and-notices.sh` |

Chris, 2026-12-31: "Maybe we treat comms like comms." Then: "If we want notification message we can float those outside the comms." And: "Yes a Log Book will be helpful for floating message and even history of comms."

## 1. What the player sees

- **Comms has only what somebody says:** stations, police, pirates, clients, and our own calls to a station.
- **What the ship reports floats** at the left of the flight screen, below the short Comms: at most four notices, without a box. One goes away after 20 seconds, an important one after 60, in the player's own time and not the game's. With a panel open at the left they stand beside it, so that a warning is never hidden. Chris decided the place and the times.
- **The Log Book has two more kinds,** Comms and Ship notices, with date, place, sender and words. Ship notices start hidden. (Proposed)

## 2. How the game tells them apart

**A message with a sender is radio, one without is a notice.** `MessageList.isNotice` decides it from the sender each time, without a mark in the message. So it is right in old saved games too, except for the messages in the next list that they hold already.

- **They had no sender and have one now:** the welcome and the warning of a station, its fees, a fine of the police, one warning of the Rondel patrol, a greeting about scarce goods, and the client at the end of a rescue.
- **They have a sender and are still notices:** "Autopilot" (why it gave up) and the mapping "Computer".
- **A new script** that lets somebody speak must give the sender, or its message floats.

## 3. What is kept

- **In the saved game:** the newest 500 of the radio, 200 notices and 50 lines about targets. Before, it was the last 200 of all together.
- **The Log Book reads these messages** and does not copy them. The flight log keeps 3,000 entries of all kinds together, so many messages would push out old missions. Lines about targets are left out.

## 4. The AI copilot

- **It still gets every notice,** not only the important ones and the autopilot's, as the design proposed. Otherwise it would lose, without a word, something that it gets today. Lines about targets are left out, as before.
- **Each is marked** "(ship notice)" or "(important ship notice)", so that the AI does not take it for somebody who talks.
- `pioneer_log` has `radio` for what was said, `notices` for the ship, and `radio_all` for both with the targets.

## 5. What an upstream merge could break

- A new message of upstream lands on the right side by itself, if it has a sender.
- `FlightLog:GetLogEntries` is wrapped. If upstream changes its arguments, `Messages.lua` has to follow.
- `_serialize` in `Game.lua` returns our list before upstream's own limit.

## 6. Tests

`radio-and-notices`, in a hidden game: both kinds at their places, the time, at most four, the Log Book, and the same after a load. `ai-radio` checks the marks and the lists for the AI. `message-list` checks the list of Comms.

Checked once, without a test of its own: a game that was saved with r3.2 loads, its old messages are in the Log Book as the right kind, and none counts as not read.

## History

| When | What |
| --- | --- |
| 2027-01-01 | The notices stay twice as long: 20 and 60 seconds (Chris). |
| 2027-01-01 | First version. |
