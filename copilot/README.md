# Pioneer copilot

An AI copilot for the space game Pioneer. You talk to it in a window on the game screen. It plans, and the game's own
autopilot flies. You can take the controls back at any moment.

**Status:** version 0.2.0, a first version. A real AI has flown a ship to Los Angeles with it, and docked. An unofficial tool of this fork, written with AI. It is not made or
supported by the Pioneer developers. License: [GPL-3.0](LICENSE), like the game.

| | |
| --- | --- |
| **Needs** | Pioneer from this fork, Node 24 or later, an AI app that speaks MCP. Not on Windows yet |
| **It can** | See the ship and the star system, set a target, fly to a place, orbit, dock, undock, change the time acceleration, chat |
| **It cannot yet** | Jump to another star, trade, fight, or wake up by itself when it has stopped listening |
| **Your ship needs** | An autopilot. The ships of a new game have one |

## 1. Install

In this folder:

```bash
npm ci --ignore-scripts
```

The game's side is built into the game, so there is nothing to add to it.

## 2. Connect an AI

**Claude Code**, with the full path of this folder in place of `<folder>`:

```bash
claude mcp add --scope user pioneer -- node <folder>/src/server.ts
```

**Another app:** add a local (stdio) MCP server with the command `node` and the full path of `src/server.ts`. Codex stops a tool
after 60 seconds unless `tool_timeout_sec` in its settings says otherwise; `1600` is enough for this server. Codex is not tested.

## 3. The first flight

1. Start Pioneer and a new game. The **AI copilot** window is on the right.
2. In the AI app, write: `Be my copilot in Pioneer. Keep listening for me in the game.`
3. The window says **AI is listening**. Write there from now on, for instance: `Take us into orbit.`
4. Press **Let the AI fly**. The game is saved as `_before_ai` before the AI's first flight.
5. Press **Take controls** when you want the ship back.

## 4. When the AI hears you

The game cannot wake an AI. The AI hears you only while it waits on the game, and the window shows it:

| The window says | What it means |
| --- | --- |
| AI is listening | It gets your line at once |
| AI is working | It gets your line with its next step |
| AI idle | It has stopped. Your line is kept until you write to it in its own app |

## 5. Safety

- The game listens on `127.0.0.1` only, which other computers cannot reach. It wants a token that is new at every start of the
  game and lies in a file that only your account can read. Requests from a web browser are refused.
- Only the listed commands exist. The AI cannot run scripts in the game, and it cannot press the window's buttons.
- One AI at a time. A second one is refused until the first has gone.
- The AI app sees your ship, the star system and what you write in the window. This server sends nothing anywhere else.
- `EnableAIBridge=0` in the game's `config.ini` switches the whole thing off.

## 6. How it works

```
AI app -- MCP over stdio --> src/server.ts -- HTTP, 127.0.0.1 --> src/aibridge in the game --> data/modules/AIBridge --> autopilot
```

It speaks MCP 2026-07-28, and the older versions back to 2024-11-05 with an app that asks for them. The design follows
[KSP AI Bridge](https://github.com/IshiakiZ/ksp-ai-bridge), which does the same for Kerbal Space Program. No code was copied from it.
