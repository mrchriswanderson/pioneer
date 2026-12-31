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
| **Status** | Three lines are written on the branch `cs/87-autopilot-says`. Merged only after r3.2 is published |
| **Needs** | [cs57](cs57-destination.md) and [cs72](cs72-clear-target.md), whose lines and colors it continues |

Chris, 2026-12-31: "We also need to have the autopilot display message like requested permission to land in the left area of the window."

## 1. The lines (Proposed)

One line for each step, once, in the color of the pilot: yellow for the autopilot, blue for the AI copilot.

| Step | Line | State |
| --- | --- | --- |
| **It asks a station,** directly before the answer | "Autopilot asks Kaliurip for permission to land", or "to dock" at a station in orbit | Written |
| **The last part of the approach begins** | "Autopilot begins to land at Kaliurip" | Written |
| **It has arrived** at a planet, a moon or near a station | "Autopilot has reached Pontianak" | Written |
| **It brakes** for the approach | "Autopilot brakes for Kaliurip" | Open: the ship also brakes for small corrections, so a test flight must show when it is the approach |
| **It waits** after a refusal | "Autopilot waits near Kaliurip and asks again", once and not at each try | Comes with B-384 ([issue 397](https://github.com/mrchriswanderson/pioneer/issues/397)), which makes the ship wait |

**What it does not say:**

- **What others say already:** the station's answer, its welcome after docking, and why the autopilot gives up (`AIWarning.lua`: "Autopilot: ...").
- **That it asks, when the ship has a bay already,** because the player asked before. Then it does not ask.
- **Ships, rocks and loose cargo.** In mining that would be a line every few seconds. The same place reached again within 10 minutes is no news either.

## 2. How it works

- **C++ sends the event `onAutopilotStep`** (ship, step, body), only for the player's ship: "asks" and "begins" from `AICmdDock::TimeStepUpdate`, "reached" from `Ship::AITimeStep` when an order ends without an error. Events keep their order, so the question stands before the answer.
- **`data/pigui/modules/flight-ui/autopilot-log.lua`** makes the line, and `Destination.logColor` gives it the color.
- **The AI copilot's own radio (B-381)** leaves out all lines that `logColor` knows. So the AI does not hear itself, and learns the same from its status.

## 3. Tests

A hidden game has to land at a port and dock at a station in orbit, once with the autopilot and once with the AI copilot, and fly to a moon. It checks each line, its color, that the question comes before the answer, and that no line comes twice.

## History

| When | What |
| --- | --- |
| 2026-12-31 | First version (Chris). |
