---
name: cs37-ai-sees-radar
description: Change set cs37 -- the AI copilot sees every ship that the player's radar screen shows. What the screen shows, the tool pioneer_radar, and what stays at the old distances. Read it before you change what the AI or the player sees.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs37: the AI sees what the radar screen shows

| | |
| --- | --- |
| **Change set** | cs37 |
| **Work item** | B-167 |
| **Status** | `LIVE-VERIFIED` in a hidden game, for r3.1. Not yet tried with a real AI |
| **Touches** | Nothing of upstream's |
| **Files of ours** | `data/modules/AIBridge/Sensors.lua` (new), `data/modules/AIBridge/AIBridge.lua`, `copilot/src/server.ts`, `CustomCodeBuildScripts/tests/ai-radar.sh` |

## 1. Why

Chris saw ships on the radar that the AI did not know. The AI got ships up to 100 km away, and the ten nearest at most. Chris chose the same picture for both, in r3.1 (2026-12-29, form cloud-1229-2eb2).

## 2. What the player's screen shows

Read in the code, 2026-12-29:

| Where | With a radar | Without one |
| --- | --- | --- |
| **The radar, 3D and 2D** | Everything up to 1,000,000 km, when zoomed out: ships, also docked ones, cargo, missiles, hyperspace clouds, planets and stations | It is not there |
| **Labels in space** | Ships, cargo and clouds up to 1,000 km, in the direction in which the player looks. Missiles, planets and stations at any distance | The same |
| **The system map** | Every ship of the star system, with name and type | The same |

The AI now has the first two. **It does not have the system map**, which shows ships beyond 1,000,000 km, and without a radar.

## 3. What the AI sees now

- **`pioneer_radar`**, a new tool: ships, cargo, missiles and clouds, nearest first, up to 1,000,000 km, and up to 1,000 km without a radar. Each has its distance, its direction from the ship's nose
  and whether the player has selected it.
- **"That ship at 5,000 km":** `distance_km` puts the best match first. The AI can also ask by name, type, kind or handle, or only for ships in flight.
- **Short lists:** ten entries, at most 40. A count tells how much there is, and `next_skip` how to read on.
- **`pioneer_status` with `all`** gives the ten nearest ships of the same picture, and the count.

## 4. What stays as it was

- **Warnings:** an unknown ship slows time down at 100 km, and only with a radar.
- **Scans** reach 100 km with a radar and 10 km without. A far ship is only a name, a type and a place. The AI is told how far away it is.
- **Fights:** the AI cannot attack a ship that was never near enough for a scan.

## 5. In the code

**`Sensors.seen` is the only place that decides what the AI sees.** When real sensors limit the AI and the player, in r4, it changes there, and the player's radar can read the same list.

The two distances are copies of numbers in upstream's `radar.lua` and `views/game.lua`. `verify-fork.sh` fails when upstream changes them.

After loading, the game's radar list is empty until time runs. The AI then gets the ships without their direction.

## 6. Tests

**2026-12-29, without the game:**

- The real functions ran in the game's own Lua, with stand-ins for the engine: 15 checks of distances, names, direction, paging, a ship at 5,000 km, a loaded game, and no radar. All passed.
- `lua-names`, `verify-fork.sh` and the copilot's own tests pass.

**2026-12-29, in a hidden game near Mars:** `CustomCodeBuildScripts/tests/ai-radar.sh` asks over the game's web server, as the copilot does. It passes:

- The AI got as many ships as the game's radar list holds: 8, four of them docked.
- It found the ships at 5,000 km and 900,000 km, and could not scan the one at 5,000 km.
- With the radar taken out, it saw only the ship at 50 km.

**Not tried:** a real AI, and cargo, missiles and hyperspace clouds in a game. The radar picture itself was not compared by eye.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version. |
