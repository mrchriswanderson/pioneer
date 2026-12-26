---
name: cs03-ai-bridge
description: Change set cs03 -- the local web API inside the game, through which an AI copilot flies the player's ship. Read it before you change src/aibridge, the AIBridge module or the MCP server.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-26
---

# cs03: the AI bridge

| | |
| --- | --- |
| **Change set** | cs03 |
| **Work item** | none yet |
| **Release** | r1 |
| **Status** | `LIVE-VERIFIED` |
| **Touches** | `src/Pi.cpp`, `CMakeLists.txt`; new: `src/aibridge/AiBridge.cpp`, `src/aibridge/AiBridge.h`, `src/aibridge/LuaAiBridge.cpp`, `src/aibridge/LuaAiBridge.h`, `data/modules/AIBridge/AIBridge.lua`, `src/test/TestAiBridge.cpp`, and in `copilot/`: `copilot/.gitignore`, `copilot/LICENSE`, `copilot/README.md`, `copilot/package-lock.json`, `copilot/package.json`, `copilot/src/game.ts`, `copilot/src/server.ts`, `copilot/test/game.test.ts` |
| **Related** | [copilot/README.md](../../copilot/README.md) |

## 1. Why (Chris, 2026-12-26)

"We want to align with the design that the KSP AI Bridge uses, as we do not want to use files." A first version was a mod
that exchanged two files with the MCP server. A mod cannot open a port, so this needs C++.

## 2. The design

| Part | Does |
| --- | --- |
| `src/aibridge/AiBridge.cpp` | The web server, on threads of its own. It checks each request and puts it in a queue. It never touches the game |
| `src/aibridge/LuaAiBridge.cpp` | `AIBridge.Next`, `Reply`, `IsWaiting` and `Port` for the game's scripts. Mods cannot use them |
| `data/modules/AIBridge/AIBridge.lua` | The commands, the chat window, the program that watches the autopilot |
| `src/Pi.cpp` | Starts the bridge after Lua, and stops it first when the game closes |
| `copilot/` | The MCP server, a program of its own |

**The interface.** `GET /health` needs no token. `POST /rpc` wants the header `X-Pioneer-Token` and this body:

```json
{"method": "status", "params": {"all": true}, "timeout": 10, "client": "<any id>", "game": "<from the last answer>", "seen": 7}
```

| Method | Params | |
| --- | --- | --- |
| `status` | `all` | Ship, place, controls, time, program. With `all`: also places, ships within 100 km, cargo |
| `nearby` | `name`, `kind`, `limit` | Places in this system, with handles |
| `target` | `target` | Set the navigation target |
| `fly` | `action`, `target`, `orbit` | `fly_to`, `orbit`, `dock` or `stop` |
| `time` | `acceleration` | `paused`, `1x` to `10000x` |
| `say` | `text` | A line in the chat window |
| `wait` | `max_s` | Answered when the player writes, when something happens, or after at most 60 s |
| `bye` | | Lets another AI connect at once |

- Each answer has `ok`, `result` or `error`, `game`, `busy`, and the `player_messages` and `events` that the AI has not confirmed
  with `seen`. So nothing is lost when an answer does not arrive.
- The port is the first free one from 5780 to 5789. Port and token are in `ai-bridge/bridge.json` in the user folder, readable
  by the user only. This is the only file, and it is written once per start.
- Refused: a wrong token, `Origin` or `Sec-Fetch-Site` (a browser), a foreign `Host`, more than 256 KB, more than 16 connections.
- **A flight starts with the autopilot, then undocks.** Without a running program the game takes the pilot for a human and leaves the
  ship inside the station.
- `EnableAIBridge=0` in `config.ini` switches it off. It does not run without a window (`-s`), and on Windows it is not written yet.

## 3. Tests (2026-12-26)

- `src/test/TestAiBridge.cpp`: the token file, eight kinds of refusal, an answer, no flight, closing during a call. 36 checks.
- `copilot/test/`: 4 tests of the MCP server's link to the game, with `npm test`.
- In the running game, in a hidden window, with an MCP test client: orbit around Mars, docked at Mars High, orbit around Earth, chat,
  Take controls, a second AI refused, the game closed during a wait. The flight to Earth was with the packed app.
- **The first flight with a real AI** (Chris, 2026-12-26): to Los Angeles on Earth, and docked.
- **Not tested:** Linux, Codex. Windows has no bridge yet.

## History

| When | What |
| --- | --- |
| 2026-12-26 | First version. |
