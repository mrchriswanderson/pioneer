---
name: ksp-ai-bridge-features
description: What KSP AI Bridge and its API can do, and what we map to our Pioneer copilot -- feature by feature, with what works today, what is planned and what does not apply. Read it when you choose the next tool of the copilot.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-26
---

# KSP AI Bridge: its features, and what we map to Pioneer

**What this is.** A list of what KSP AI Bridge offers an AI, read in its source, and the Pioneer counterpart of each feature.
**What this is not:** the plan of our copilot. That is [2026-12-25-ai-ships-and-copilot.md](2026-12-25-ai-ships-and-copilot.md), and it wins
where the two differ.

| | |
| --- | --- |
| **The model** | KSP AI Bridge by Ishiaki, a mod that lets an AI play Kerbal Space Program 1 |
| **Upstream project** | https://github.com/IshiakiZ/ksp-ai-bridge |
| **Our fork of it** | https://github.com/mrchriswanderson/ksp-ai-bridge |
| **Our Pioneer** | https://github.com/mrchriswanderson/pioneer, a fork of https://github.com/pioneerspacesim/pioneer |
| **Versions read** | Upstream 0.12.0 (`45d04f7`), our fork r4 (`bc5bd9c`), our copilot 0.1.0 (not published yet) |

> **Credit.** Our Pioneer copilot is modeled on **KSP AI Bridge by Ishiaki**, which is under
> [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). We take the design and write our own code and texts, because the
> game, the languages and the license differ. Neither Ishiaki nor the Pioneer developers made or support our copilot.

## 1. Does the API give detailed information about the game?

**Yes.** Most of what the AI knows comes as numbers from the game, not from pictures. One call returns JSON about one subject:

| Subject | What an AI can read |
| --- | --- |
| **The game** | Scene, save, game time, the active ship, open dialogs |
| **The ship in flight** | Situation, altitude, position, four speeds, attitude, g-force, mass, thrust, fuel and other resources, delta-v for each stage, switches |
| **Its path** | Orbit (high and low point, inclination, period, times) and the next encounters, target, planned burns |
| **Its parts** | State of every part, its buttons and readouts, the load on each joint, heat |
| **Surroundings** | Planets and moons (radius, gravity, atmosphere, orbit), other ships, the ground at a spot, the air, the radio link, weather with a mod |
| **What happened** | Events since the last look, and a recording of the flight controls |
| **The craft being built** | The parts catalog, mass, cost, delta-v, an estimate of its strength |
| **Only in our fork** | Contracts, research, crew, buildings, milestones, every craft in the save, whole flights as data, the game's log |

**In our copilot the same idea holds, with less detail so far:** the ship, its orbit, the target, the running program, and the places of the
star system. Sec. 5 has what comes next.

## 2. How the API works

```
AI app  -- MCP over stdio -->  MCP server (Python)  -- HTTP on 127.0.0.1 -->  mod inside the game (C#)
```

The AI sees **tools** (`ksp_...`). The MCP server turns each into one or more **commands** of the game's API.

| | Tools for the AI | Commands of the API |
| --- | --- | --- |
| **Upstream 0.12.0** | 43 | 126, of which 37 (`dev_...`) exist only in development builds |
| **Our fork r4** | 56 | 179, of which the same 37 |

| Part of the API | How it is in KSP AI Bridge | In Pioneer | State |
| --- | --- | --- | --- |
| **Address** | `127.0.0.1` only, port 5770 or one of the nine after it | The same idea, with a port of its own | Being built |
| **Is it there?** | `GET /health` gives name and version, without a token | The same | Being built |
| **A command** | `POST /rpc` with `method`, `params` and `timeout` | The same | Being built |
| **Token** | New at each game start, in the file `bridge.json` with the port, sent in a header | The same, in a file that only the user can read | Being built |
| **Web pages** | A request with an `Origin` header or a foreign `Host` is refused | The same | Being built |
| **Answer** | `ok` with a `result`, or an `error` in plain words | The same | Being built |
| **What exists?** | The command `help` lists every command | To decide | Idea |
| **Only listed commands** | Yes, and `ksp_raw` lets the AI call any of them | Yes. No raw tool: each command gets a tool that checks its arguments | Today |

**"Being built"**: Chris decided on 2026-12-26 that the copilot changes to this design. Version 0.1.0 exchanges two files in the game's user
folder instead, and has no port and no token.

An example of a call and its answer. The names are the API's, the values are invented:

```text
POST /rpc
X-AIBridge-Token: <token>

{"method": "vessel", "params": {}, "timeout": 30}
```

```json
{"ok": true, "result": {
  "name": "Test Ship", "situation": "ORBITING", "body": "Kerbin", "altitude_m": 100250,
  "speed": {"surface": 2070.1, "orbital": 2245.8, "vertical": 0.4, "horizontal": 2070.1},
  "orbit": {"apoapsis_m": 100900, "periapsis_m": 99800, "inclination_deg": 0.1, "period_s": 1958.0},
  "resources": {"LiquidFuel": "120.0/360.0"}
}}
```

## 3. How to read the tables

| State | Means |
| --- | --- |
| **Today** | In the code of our copilot 0.1.0. Orbit, dock, chat, wait and Take controls were seen working in the game on one Mac, with a test program giving the orders and not yet an AI |
| **Step 1, 2, 3...** | Planned. The number is the step in [the plan](2026-12-25-ai-ships-and-copilot.md), sec. 7 |
| **Idea** | Pioneer could do it, but it is not in the plan. Chris decides |
| **No** | Does not apply: Pioneer has no such thing, or we do not want it |

## 4. The way of working

These are features of the whole, not single tools. They are the main reason to follow this model.

| KSP AI Bridge | Pioneer copilot | State |
| --- | --- | --- |
| **The AI decides, autopilots in the game fly** | The same, with the autopilots that Pioneer already has | Today |
| **One wait tool** that ends on a condition, an event or the player's words | `pioneer_wait` ends on the player's words, the end of a program or an event | Today |
| ... with conditions such as "altitude above" or "fuel below" | The same for Pioneer's values | Step 1 |
| **The player's words ride on every tool result** | The same | Today |
| **Events ride along too** | The same: docked, hit, alert, new system | Today |
| **A chat panel in the game** | The AI copilot window | Today |
| **Ask and Tell**: a question changes nothing, an order does | The AI is told the difference. Ask as a choice in the panel | Step 1 |
| **Take controls** | The same, and the AI may fly only after the player pressed "Let the AI fly" | Today |
| **Pause AI** refuses every further command | The same | Step 1 |
| **Never silent**: the AI is asked to speak while it works | The same | Planned, no step named |
| **A light** shows whether an AI is there | The window says listening, working or idle | Today |
| **Flight plans**: a list of steps that the game runs alone, with `require`, `until` and `abort_if` | `pioneer_plan` | Step 3 |
| **A safe stop** when a plan fails | The same, with rules for space without staging (the plan, sec. 4.3) | Step 3 |
| **AI Freeze** (our fork): the game waits while the AI thinks | The same, for the copilot only | Step 2 |
| **An unknown argument is refused** (the tools' schemas; in our fork some commands check too) | The game refuses it for every command, before anything runs | Today |
| **A result says what was measured** | `reached`, `ended`, `stopped` or `failed`, with values | Today |
| **Voice edition**: the ship's computer speaks, and takes spoken orders | Not planned | Idea |
| **A model on your own computer** instead of the Claude app | Any AI app that speaks MCP should be able to connect. Not tried | Idea |

## 5. The tools of upstream, one by one

### 5.1 Looking

| KSP tool | Gives the AI | In Pioneer | State |
| --- | --- | --- | --- |
| `ksp_status` | Where the game is, save, time, ship, open dialogs | `pioneer_status`: date, star system, ship, place, target, program | Today |
| `ksp_vessel` | Telemetry of the ship: speeds, orbit, engines, fuel, controls | Partly in `pioneer_status`: hull, fuel, altitude, orbit, speed to the target, money, alert | Today |
| | | `pioneer_ship`: shields, cargo, equipment, jump range | Step 1 |
| `ksp_vessel_parts` | Every part and its state | Pioneer's ships have equipment, not parts: `pioneer_ship` | Step 1 |
| `ksp_bodies` | Planets and moons with the numbers for planning | `pioneer_nearby`: name, kind, distance and a handle | Today |
| | | Gravity, atmosphere, temperature, life. The game's scripts can read them | Idea |
| `ksp_vessels` | Other ships; set the target; switch ship | `pioneer_target` for the target | Today |
| | | Ships in reach, in `pioneer_nearby` | Step 1 |
| | | Switching to another ship: the player has one ship | No |
| `ksp_events` | What happened since the last look | Events in every answer | Today |
| | | `pioneer_log`, the whole flight | Step 3 |
| `ksp_screenshot` | A picture of the game, with a free camera | Useful for telling the player about a view | Idea, B-246: [draft](2026-12-30-ai-pictures-and-screen.md) |
| `ksp_terrain` | Height, slope and buildings at a spot | Only useful with a landing autopilot | Idea |
| `ksp_structure` | The load on each joint, heat, g-force | Pioneer's ships do not break apart at joints. The hull is in the status | No |
| `ksp_air` | Drag, lift, stability | Not needed: the AI does not steer | No |
| `ksp_weather` | Weather, from another mod | No weather found in the source | No |
| `ksp_comms` | Radio range and signal | No such limit for ships found | No |

### 5.2 Flying

| KSP tool | Does | In Pioneer | State |
| --- | --- | --- | --- |
| `ksp_ascent` | Flies from the ground to an orbit | `pioneer_fly` with `orbit`: leaves the port or the ground first | Today |
| `ksp_plan`, `ksp_node`, `ksp_execute_node` | Plan and fly burns, to change an orbit or reach another world | `pioneer_fly` with `fly_to`, `orbit` and `dock`: the game's autopilot plans the way | Today |
| `ksp_dock` | Docks two ships | `pioneer_fly` with `dock`, at a station | Today |
| `ksp_autopilot` | Shows, stops or releases the autopilot | `pioneer_fly` with `stop`; `pioneer_status` shows the program | Today |
| `ksp_land` | Lands at a chosen spot | Landing at a **ground station** is docking | Today |
| | | Landing in the open: Pioneer has no autopilot for it | Idea |
| `ksp_fly` | Flies aircraft | No aircraft | No |
| `ksp_drive` | Drives rovers | No rovers | No |
| `ksp_attitude`, `ksp_control` | Point the ship; throttle, stage, gear, stick | Left out on purpose: the AI never steers | No |
| `ksp_flight_plan` | A list of steps that the game runs alone | `pioneer_plan` | Step 3 |
| *(none)* | | **Jump to another star:** `pioneer_route` finds the way (step 1), `pioneer_jump` jumps | Step 2 |

### 5.3 Time

| KSP tool | Does | In Pioneer | State |
| --- | --- | --- | --- |
| `ksp_wait` | Waits in real time for a condition, an event or the player | `pioneer_wait` | Today |
| `ksp_warp` | Speeds up time until a moment or an event | `pioneer_time`: paused, 1x to 10000x. Back to 1x when a program ends | Today |
| | | "Until this moment" | Idea |
| `ksp_call_limit` | Measures how long the AI app lets one call run | A fixed setting and progress messages | Today |

### 5.4 Talking and running the game

| KSP tool | Does | In Pioneer | State |
| --- | --- | --- | --- |
| `ksp_chat`, `ksp_message` | Answer the player, listen, show a line on the screen | `pioneer_say`, and `pioneer_wait` to listen | Today |
| `ksp_flight_save` | Save, load, undo or end a flight | The game is saved once, before the AI's first flight | Today |
| | | Loading a save stays with the player | No |
| `ksp_start_game`, `ksp_saves`, `ksp_goto` | Start the game, open a save, change the scene | The player does this. The explorer (step 5) may need it | Idea |
| `ksp_ui` | Reads dialogs and presses buttons on the screen | Left out on purpose: the player's yes must come from the player | No |
| `ksp_raw` | Calls any command of the API | Left out on purpose (sec. 2) | No |

### 5.5 Building and science

| KSP tool | Does | In Pioneer | State |
| --- | --- | --- | --- |
| `ksp_parts`, `ksp_part_info`, `ksp_build`, `ksp_craft`, `ksp_launch` | Design a rocket, save it, put it on the pad | Pioneer buys ships and equipment at a station | No |
| *(none)* | | Read what a station sells: goods, equipment, ships | Step 3 for goods |
| `ksp_part_action` | Presses a part's buttons | Nothing like it | No |
| `ksp_eva` | A kerbal outside the ship | Nobody leaves the ship | No |
| `ksp_science` | Runs experiments, sends data home | The nearest thing is a scout mission from the bulletin board | Idea |

## 6. What our fork of KSP AI Bridge adds

| KSP tool | Does | In Pioneer | State |
| --- | --- | --- | --- |
| `ksp_contracts` | Read, accept, decline and cancel contracts | The bulletin board, in `pioneer_station` | Step 3 |
| `ksp_resources` | Totals and tanks; refuel from another ship | Refuel at a station, in `pioneer_station` | Step 3 |
| `ksp_flight_data` | Every flight recorded as data | `pioneer_log`, simpler | Step 3 |
| `ksp_time` | Pause and slow motion | Pause, in `pioneer_time` | Today |
| | | Slow motion: Pioneer has none | No |
| `ksp_auto_pause` | How the game waits while the AI thinks | AI Freeze for the copilot; the player chooses | Step 2 |
| `ksp_universe` | Every craft in the save, and what changed | The record of the AI captains across star systems | Step 4 |
| `ksp_crew` | The roster, hiring | Pioneer has crew and crew contracts | Idea |
| `ksp_milestones` | The firsts reached so far | A logbook for the explorer | Step 5 |
| `ksp_sim` | Puts a craft into a test situation | For our tests only, never for players | Idea |
| `ksp_debug` | The game's log and input locks | For our tests only | Idea |
| `ksp_research` | The tech tree | Pioneer has none | No |
| `ksp_space_center` | The space center's buildings | Pioneer has none | No |
| `ksp_multiplayer` | Several players on one server | Pioneer has one player | No |

## 7. What Pioneer needs that KSP AI Bridge does not have

| Feature | Why | State |
| --- | --- | --- |
| **Jumps between stars** | The way to other systems: range, fuel, reasons why not | Steps 1 and 2 |
| **Trade** | Prices, cargo, refuel and repair at a station | Step 3 |
| **A spending limit, and a yes from the player** for spending above it, crimes and attacks | Pioneer has money, laws and weapons | Named in the plan, needed from step 3 |
| **Game text marked as game text** | A mission or another ship's message must not give the AI orders | Named in the plan |
| **AI captains** with ships of their own | The larger goal of this project | Step 4 |
| **An explorer** | The AI travels from system to system by itself and keeps a logbook | Step 5 |
| **Facts about a star system** | Government, population, laws, faction. The game's scripts can read them | Idea |

## 8. In short

| | |
| --- | --- |
| **We have today** | Status, places, target, fly to, orbit, dock, stop, time, chat, wait, Take controls |
| **We map next** | The local API with a token, ship details, routes, Pause AI, jumps, AI Freeze |
| **Then** | Flight plans with a safe stop, the station and its bulletin board, the log |
| **We leave out** | Rocket building, science, rovers, aircraft, walks outside, research, steering by hand, pressing buttons on the screen |
| **To decide** | The rows marked "Idea". Two of them look most useful to me (Claude): more facts about planets and star systems, and a screenshot |

## 9. All commands of the API

For looking something up. The mod's own `help` command describes each one. The 37 `dev_...` commands are left out.

| Group | Upstream | Added by our fork |
| --- | --- | --- |
| **The game, saves and screen** | `activity`, `camera`, `dialog_click`, `dialogs`, `frame_times`, `goto`, `help`, `list_saves`, `load_save`, `message`, `navball`, `new_save`, `panel`, `pause`, `quit`, `screenshot`, `status`, `ui_buttons`, `ui_click` | `chat_here`, `frame_state`, `game_log`, `input_locks`, `input_locks_clear`, `panel_look`, `ui_windows` |
| **Talking** | `chat_next`, `chat_reply`, `chat_send`, `chat_talk`, `chat_work` | -- |
| **Voice** | `voice_config`, `voice_feed`, `voice_heard`, `voice_key`, `voice_next`, `voice_play`, `voice_status`, `voice_stop` | -- |
| **Building** | `build_craft`, `craft_info`, `launch`, `list_crafts`, `list_parts`, `load_craft`, `part_info` | -- |
| **Ship and controls** | `air`, `attitude`, `autostage`, `comms`, `control`, `events`, `part_do`, `part_menu`, `part_set`, `pilot_status`, `quickload`, `quicksave`, `recover`, `release`, `revert`, `structure`, `trace`, `vessel`, `vessel_parts`, `weather` | `part_menu_open`, `part_menu_press`, `rename_vessel`, `resource_flow`, `resource_stop`, `resource_transfer`, `resources`, `vessel_recover`, `vessel_terminate` |
| **Orbits, autopilots, waiting and time** | `abort_program`, `add_node`, `ascent`, `bodies`, `dock`, `drive`, `edit_node`, `execute_node`, `fly`, `land`, `nodes`, `plan`, `ports`, `remove_nodes`, `set_target`, `set_time`, `switch_vessel`, `terrain`, `undock`, `vessels`, `wait`, `warp` | `auto_pause`, `dock_abort`, `realtime_ai`, `time_control`, `warp_check` |
| **Flight plans** | `sequence_abort`, `sequence_start`, `sequence_status` | -- |
| **Outside the ship and science** | `eva`, `science`, `science_reset`, `science_run`, `science_transmit` | `eva_place_probe`, `rocks`, `science_archive`, `science_collect`, `science_deployed`, `science_restore`, `science_survey`, `science_survey_stop` |
| **Career** | -- | `building_upgrade`, `buildings`, `contract_accept`, `contract_cancel`, `contract_decline`, `contracts`, `crew`, `crew_hire`, `milestones`, `research`, `research_buy`, `research_unlock`, `strategies`, `strategy_activate`, `strategy_end` |
| **The universe and records** | -- | `flight_data`, `show_vessel`, `space_object_track`, `space_objects`, `universe`, `universe_server` |
| **Multiplayer and tests** | -- | `multiplayer`, `multiplayer_connect`, `sim` |

## 10. How this list was made

- The tools and commands were read from the source of both projects on 2026-12-26, and counted with a script. No game was
  started for it.
- "Today" was read in the source of our copilot 0.1.0. What flew is in [the plan](2026-12-25-ai-ships-and-copilot.md), sec. 9.
- **When something changes:** update the state here when a step of the plan is done. After a new KSP AI Bridge version,
  compare sec. 5, 6 and 9.

## History

| When | What |
| --- | --- |
| 2026-12-26 | First version (Chris: "list for me the feature in KSP AI Bridge and the API and the ones we will map to Pioneer"). |
