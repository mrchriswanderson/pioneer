---
name: cs10-star-jumps
description: Change set cs10 -- the AI copilot looks up other stars, plans a route with fuel stops, and jumps. Read it before you change Stars.lua or the jump in AIBridge.lua.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-26
---

# cs10: jumps to other stars

| | |
| --- | --- |
| **Change set** | cs10 |
| **Work item** | B-031 |
| **Release** | r2 (Chris, 2026-12-26). It was planned for r3 |
| **Status** | `LIVE-VERIFIED` |
| **Touches** | Only files of ours: new `data/modules/AIBridge/Stars.lua`; changed `data/modules/AIBridge/AIBridge.lua`, `copilot/src/server.ts` |
| **Related** | [cs03](cs03-ai-bridge.md), [the captain's page about jumps](../../business-brain/work/star-jumps.md) |

## 1. Why

Before this, the copilot could fly only inside one star system, and many missions lead to another. Jumps are backlog item B-031: "with the route, the range
and the reason when a jump is not possible".

## 2. The design

| Command | Params | |
| --- | --- | --- |
| `stars` | `target`, `name`, `limit`, `empty` | Stars in reach, or by name, up to 80 light years: distance, fuel, days, stations, law. With `target`: one star, whether the ship could get away again, and a route. It only reads |
| `jump` | `target` | One jump to a star in reach now |
| `check` | `target` | Takes a star too |
| `fight` | `jump_away`, and `jump` as a standing order | Jumps to the nearest safe star with a station. If none is in reach, the standing order runs to a station |

- **Handles:** `star:<sector x>,<y>,<z>,<number>`. A mission in another system has one in `place.star`.
- **The jump is a program** like docking: leave the station, get away from it, charge the drive, hyperspace, arrive. `wait` ends at the arrival. **Take controls** breaks
  it off until the ship is in hyperspace.
- **It uses the player's own rules:** `Ship:HyperjumpTo`, with the fuel, the range, the time and the legal distance of the game.
- **The route** has the fewest jumps, then the shortest way, and a station at every stop. The game's own planner (`SectorView::AutoRoute`) does not look at stations, so a
  ship could be left without fuel. Each stop is a jump of its own, so the AI can dock and refuel between them.
- **Without a way back it asks.** That is: no station there, and no star with a station in reach of the fuel that is left.
- **A mission in another system** needs no question any more when there is a route to it. All other rules of [cs03](cs03-ai-bridge.md) stay.
- **The next jump is set on the player's star map.** This clears a route that the player had there.
- The AI copilot window stays open in hyperspace.

**The game's own check has a gap:** around the center of two stars, `IsHyperjumpAllowed` gives no answer. `Stars.farEnough` counts that as allowed, because the
rule is about planets and stations.

## 3. Tests

In a hidden test copy, with a test client, 2026-12-26:

| Tried | Result |
| --- | --- |
| Sol to Epsilon Eridani, 10 light years | Arrived after 1 day |
| A package to Gliese 877, 28 light years, docking, and home again | $1,105 paid |
| A star at 20 light years with a small drive that reaches 17 | Refused with the route over Ross 248. Flown in two jumps, with fuel at the stop |
| A star without fuel and without a way back | It asked. After Yes it jumped, and `escape` there said that no station exists |
| Take controls while the drive charges | Broken off. A new jump worked afterward |
| `stop`, and a look at the stars, in hyperspace | Refused, with the reason |
| An unarmed ship with a full hold in a dangerous system, order `escape` | A pirate destroyed it |
| A pirate placed beside the ship, order `jump` | Hit three times, it jumped to Tau Ceti and got away with 63% hull |
| A separate Claude Code as captain Wren, told only "Find us one job that leads there, fly it, and tell me about the place" | It read the page about jumps, took a package to Epsilon Eridani, filled the drive, chose the order `jump`, delivered, was paid $340, and told about New Hope |
| A route of four jumps to Mezagaze, 38 light years, with the smallest drive, docking and fuel at each stop | Arrived after 20 days. A game saved and loaded there works |

**Not tested:** a start around two stars, and a drive that breaks down.

## History

| When | What |
| --- | --- |
| 2026-12-26 | Moved into r2 (Chris). |
| 2026-12-26 | First version. |
