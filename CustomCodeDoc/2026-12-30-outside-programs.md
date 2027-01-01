---
name: 2026-12-30-outside-programs
description: The design for programs outside the game that read the ship's data, such as gauges on a second screen or a Python script -- how they connect, what they may see, and how the player keeps control. Read it before you open the game's local web server to anything but the copilot.
metadata:
  status: draft -- the idea is Chris's; all details are a proposal, and nothing is built
  owner: Chris
  written: 2026-12-30
---

# Programs outside the game

**What this is.** How another program on the same computer can read what the ship does (B-331, [issue 292](https://github.com/mrchriswanderson/pioneer/issues/292)). For r5 (Chris, 2026-12-31). **What this is not:** code, and not the programs of the ship computer. Those run inside the game, from r4.

> **Chris, 2026-12-30:** "We might even want to think about this as a API that could be used by attached programs a long with the MCP code."

## 1. In short

- **One source, three readers:** the copilot, programs of the ship computer, and outside programs. All read `data/libs/ShipData.lua` ([issue 289](https://github.com/mrchriswanderson/pioneer/issues/289)), with the same names, units and version number.
- **Off at the start.** The player switches it on, and gives each program a key of its own.
- **It only reads.** Orders to the ship come later, if at all, and only with the player's yes.
- **This computer only.**

**What for:** gauges on a second screen, a flight log for a spreadsheet, a small Python script that beeps when the fuel gets low.

## 2. What is there today

| | The AI bridge |
| --- | --- |
| **Connection** | A small web server in the game, on `127.0.0.1`: one request `POST /rpc` with JSON, one answer |
| **Key** | New at each start, in a file that only the user can read. One for the copilot, another for the storyteller |
| **Refused** | Web pages in a browser, and requests that name another computer |
| **At most** | 16 connections |
| **One at a time** | Only one AI: a second one would undo the orders of the first |

**Could it simply be opened? The server yes, the key no.** The copilot's key also gives orders, and a program that uses it takes the place of the AI. So outside programs need a key of their own that can only read. The storyteller shows that a second key with other rights works.

## 3. The proposal

| | |
| --- | --- |
| **Switch** | "Programs may read the ship's data", in the window of the AI copilot. Off at the start. A setting, not part of the saved game |
| **Keys** | One for each program, with a name that the player types. The list shows when each was used last, and takes one back at once |
| **Single question** | `telemetry` (now, or the last seconds), `radar` and `object` (one thing by its id, B-330) |
| **Data stream** | One line of JSON after the other on a connection that stays open, 1 to 10 a second. The program chooses the rate and the values |
| **Version** | Each answer has the version of the names. New names may come at any time. A name that changes means a new version |
| **When it is too much** | The game leaves samples out, and says so. It never waits for a program |

```python
# Proposed. This does not work yet
import json, urllib.request
ask = urllib.request.Request('http://127.0.0.1:5781/rpc', json.dumps({'method': 'telemetry', 'params': {'last_s': 0}}).encode(),
                             {'X-Pioneer-Token': open('my-gauges.key').read().strip(), 'Content-Type': 'application/json'})
print(json.load(urllib.request.urlopen(ask))['result']['now']['ship']['speed'])
```

## 4. What a program may not see

- **Nothing that the ship's sensors do not know.** `Sensors.lua` decides, as for the AI. An unknown ship is `UNKNOWN` ([ids](2026-12-30-ids-for-everything.md) sec. 4).
- **Not the chat with the AI,** the AI's memory, or the missions, unless the player allows it.
- **No files,** and no other data of the computer.

**An honest limit:** a program that runs as the same user can read the user's files, and so also the key of the copilot. The switch keeps order among programs that the player trusts. It does not stop a harmful program.

## 5. Models

| Project | What we learn | License |
| --- | --- | --- |
| [kRPC](https://github.com/krpc/krpc), for Kerbal Space Program | A server in the game, with ready-made libraries for several languages | LGPL 3 for the server and most of the rest, GPL 3 for some services, MIT for some libraries ([its LICENSE](https://github.com/krpc/krpc/blob/main/LICENSE), read on 2026-12-30) |
| [KSP AI Bridge](https://github.com/IshiakiZ/ksp-ai-bridge) by Ishiaki | The model of our copilot: [what we took](ksp-ai-bridge-features.md) | CC BY 4.0 |

We take ideas and copy no code. JSON over the web server that we have is enough for the start: any language can use it without a library of ours.

## 6. Open

1. **The release.** The programs of the ship computer are in r5 (Chris, 2026-12-31). Outside programs are in r5 too (Chris, 2026-12-31).
2. **Windows.** The AI bridge does not run there yet, so this would not either.
3. **A web page as a second screen** (B-247) needs another way in, because the server refuses browsers for safety.

## History

| When | What |
| --- | --- |
| 2026-12-30 | First version, after Chris's idea. |
