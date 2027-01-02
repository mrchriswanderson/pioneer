---
name: cs87-autopilot-says
description: Change set cs87 -- the autopilot says in the comms log what it does, such as asking a station for permission to land. Read it before you add a line of the autopilot to that log, or change how AICmdDock asks for clearance.
metadata:
  status: draft -- for Chris to review; the words and the steps are a proposal
  owner: Chris
  written: 2026-12-31
---

# cs87: the autopilot says what it does

| | |
| --- | --- |
| **Change set** | cs87 |
| **Work item** | B-385, [issue 398](https://github.com/mrchriswanderson/pioneer/issues/398). For r4 |
| **Status** | `COMMITTED`, three lines. Not tested in a game yet |
| **Needs** | [cs57](cs57-destination.md) and [cs72](cs72-clear-target.md), whose lines and colors it continues |

Chris, 2026-12-31: "We also need to have the autopilot display message like requested permission to land in the left area of the window." And later: "Make sure to add the Autopilot to display docking request in the Comms and let the AI Pilot know it has comms message."

**Decided (Chris, 2026-12-31):**

- The docking request stands in the Comms list, and the AI copilot is told of it.
- It reads like real radio, with the ship and its pilot as the sender: "Maybe we treat comms like comms and we use the "VD-2135 autopilot: Asking for clearance to dock?"" The station's name in front is a proposal, so that it is clear who is called.

The other steps and their words are a proposal.

## 1. The lines (Proposed)

One line for each step, once, in the color of the pilot: yellow for the autopilot, blue for the AI copilot.

| Step | Line | State |
| --- | --- | --- |
| **It asks a station,** directly before the answer | "VD-2135 autopilot: Kaliurip, asking for clearance to land.", or "to dock" at a station in orbit. When the AI copilot flies: "VD-2135 AI copilot: ..." | Written |
| **The last part of the approach begins** | "Autopilot begins to land at Kaliurip" | Written |
| **It has arrived** at a planet, a moon or near a station | "Autopilot has reached Pontianak" | Written |
| **It brakes** for the approach | "Autopilot brakes for Kaliurip" | Not built: the ship also brakes for small corrections, and the slowed time already says what the ship comes near to ([cs53](cs53-autopilot-arrival.md)) |
| **It waits** after a refusal | "Autopilot waits near Kaliurip and asks again", once and not at each try | Comes with B-384 ([issue 397](https://github.com/mrchriswanderson/pioneer/issues/397)), which makes the ship wait |

**Only what is said to a station is radio.** The other lines are notices of the ship itself, without a sender. Since [cs95](cs95-radio-and-notices.md) they float outside Comms ([design](../2026-12-31-radio-and-notices.md)).

**What it does not say:**

- **What others say already:** the station's answer, its welcome after docking, and why the autopilot gives up (`AIWarning.lua`: "Autopilot: ...").
- **That it asks, when the ship has a bay already,** because the player asked before. Then it does not ask.
- **Ships, rocks and loose cargo.** In mining that would be a line every few seconds. The same place reached again within 10 minutes is no news either.

## 2. How it works

- **C++ sends the event `onAutopilotStep`** (ship, step, body), only for the player's ship: "asks" and "begins" from `AICmdDock::TimeStepUpdate`, "reached" from `Ship::AITimeStep` when an order ends without an error. Events keep their order, so the question stands before the answer.
- **`data/pigui/modules/flight-ui/autopilot-log.lua`** makes the line, and `Destination.logColor` gives it the color. `Destination.radioName` makes the sender from the ship's label and the pilot.
- **The lines stay in the Comms list.** `Comms.Message` writes them into the same log as the station's answers. At the left they go away after two minutes, as all messages do. In the full list they stay, and they are saved with the game.
- **The AI copilot hears them** by its radio (B-381, [PR 394](https://github.com/mrchriswanderson/pioneer/pull/394)), with the time and the place, also when it flies itself. They do not wake it from a wait: the station's answer and an arrival have their own ways.
- **Plain target lines stay out of its radio,** because its status has the target already. So does "AI copilot has reached ...", because the AI hears of the end of its own flight in another way. `Destination.knownToAI` tells them apart, and `Radio.lua` asks it.

## 3. Tests

**Written, not run yet:** `autopilot-says`. A hidden game has to land at a port and dock at a station in orbit, once with the autopilot and once with the AI copilot, and fly to a moon. It checks each line, its color, that the question comes before the answer, and that no line comes twice. It also checks that the question is still in the Comms list after the landing, that the AI's radio got the question and the answer in this order, and that it got no line about a target.

## History

| When | What |
| --- | --- |
| 2027-01-01 | Brought up to date with the split of `AIBridge.lua` (cs93). |
| 2026-12-31 | `Radio.lua` asks `knownToAI`, and the test `autopilot-says` is written. |
| 2026-12-31 | The request reads like radio, with the ship and the pilot as the sender (Chris). |
| 2026-12-31 | The request stays in the Comms list, and the AI copilot is told of it (Chris). |
| 2026-12-31 | First version (Chris). |
