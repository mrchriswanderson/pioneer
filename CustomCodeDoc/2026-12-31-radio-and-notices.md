---
name: 2026-12-31-radio-and-notices
description: Design for r4 (B-387) -- Comms holds only what somebody says over the radio, notices of the ship float on the flight screen, and the Log Book keeps both. Read it before you add a message with Comms.Message, or change the Comms list or the Log Book.
metadata:
  status: draft -- the split and the Log Book are decided by Chris (2026-12-31); where each message goes, the look and the numbers are a proposal; built as cs95 and tested in hidden games (2027-01-01)
  owner: Chris
  written: 2026-12-31
---

# Comms for the radio, and notices beside it

**What this is.** The design for B-387 in the [backlog](backlog.md), [issue 402](https://github.com/mrchriswanderson/pioneer/issues/402). It is built as [cs95](change-sets/cs95-radio-and-notices.md). The messages were read in the code at `227e76b0e`.

**What Chris asked** (2026-12-31): "Maybe we treat comms like comms." Then: "If we want notification message we can float those outside the comms." And: "Yes a Log Book will be helpful for floating message and even history of comms."

## 1. Today

- **Everything is one list.** `Game.AddCommsLogLine` in `data/libs/Game.lua` takes a text, a sender and a priority. Scripts call it directly or by `Comms.Message` and `Comms.ImportantMessage`, and C++ by `GameLog::Add`.
- **A saved game keeps the last 200.** An important message also sets time to 1x.
- **The Log Book** ([cs19](change-sets/cs19-log-book.md)) has missions, events, the captain's notes and travel. It has no messages.

## 2. Which message goes where (Proposed)

| Radio, in Comms | Notice of the ship, floats |
| --- | --- |
| Stations: clearance, launch, welcome, fees | Autopilot: "begins to land", "has reached", why it gave up |
| Our own calls to a station (B-385) | "AI copilot targets ...", "You target ..." |
| Police, pirates, traders, escorts | Ship detected, shots, missile, alert cancelled |
| Clients of missions | Scoop, cargo, life support, fuel, landing gear, hyperdrive |
| Our crew, when somebody speaks | Exploring a system, the mapping computer, steps of a rescue or a combat mission |
| | Game saved, no autopilot installed |

**How the code tells them apart:** a message with a sender is radio, one without is a notice. That is right for most of them, also in old saved games. The exceptions:

- **Said by somebody, but without a sender today:** "you are entering our space" and the welcome of a station, the fines of the police at docking, one warning of the Rondel patrol, a greeting about scarce goods, and what the client says at the end of a rescue mission. They get their sender.
- **With a sender, but a notice:** "Autopilot" and the mapping "Computer".

## 3. The floating notices (place and times decided by Chris, 2027-01-01)

- They float at the left of the flight screen, below the short Comms, in smaller letters and without a box. At most four at a time.
- A normal one fades after 20 seconds, an important one after 60. The colors stay: red and yellow for warnings, blue and yellow for the pilots.
- Important ones still set time to 1x.

**Why at the left, below Comms:** Chris asked for the autopilot's messages "in the left area of the window", and there they hide no ship and no target. Whether they fit there on a small window has to be tried.

## 4. The Log Book (Proposed, except that it keeps both)

- Two more kinds beside missions, events, notes and travel: **Comms** and **Ship notices**. Each can be shown or hidden, like the others. Ship notices start hidden, because there are many.
- Each entry has the date, the time and the place.
- The last 500 of Comms and the last 200 notices are kept, so that a saved game stays small. Lines about targets are left out.
- **The AI copilot** reads both with its log tool (`pioneer_log`). In flight it gets the important notices and the steps of the autopilot as data, marked as notices and not as radio.

## 5. How to build it

1. **One place decides:** `Game.AddCommsLogLine` looks at the sender and marks the line as a notice. The scripts of upstream stay as they are, and a new message of upstream lands on the right side by itself, if it has a sender.
2. **The exceptions** get their sender where they are sent. These are small changes in upstream's scripts, each with a marker.
3. **Two lists** for the Log Book, not entries of the flight log: that one keeps 3,000 entries of all kinds together, except notes, so many messages would push out old missions and travel.
4. **With others:** B-383 brings date, time and place. The AI's radio (B-381, `Radio.lua`) has to read the mark, and `Destination.knownToAI` still leaves out what the AI knows.
5. **cs72 and cs87:** their lines become notices. Only the docking request of cs87 is radio.

**Done when:** in a hidden game with a flight, a docking, a scoop and a fight, no line without a speaker is in Comms, and no spoken line floats. Both kinds are in the Log Book after the game is saved and loaded, also from a game that was saved with r3.2.

## History

| When | What |
| --- | --- |
| 2027-01-01 | Chris decided: at the left below Comms, for 20 and 60 seconds. |
| 2027-01-01 | Built as [cs95](change-sets/cs95-radio-and-notices.md). Two things are different: the AI copilot gets all notices and not only the important ones, and the kind is read from the sender, without a mark. |
| 2026-12-31 | First version (Chris). |
