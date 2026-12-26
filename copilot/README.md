# Pioneer copilot

An AI copilot for the space game Pioneer. You talk to it in a window on the game screen. It plans, and the game's own
autopilot flies. You can take the controls back at any moment.

**Status:** version 0.6.0, still a first version. A real AI has flown a ship to Los Angeles with it, and docked. An unofficial tool of this fork, written with AI. It is not made or
supported by the Pioneer developers. License: [GPL-3.0](LICENSE), like the game.

| | |
| --- | --- |
| **Needs** | Pioneer from this fork, Node 24 or later, an AI app that speaks MCP. Not on Windows yet |
| **It can** | See the ship and the star system, set a target, fly to a place, orbit, dock, undock, change the time acceleration, chat. At a station: read the prices and the Bulletin Board, with each mission's details. Accept missions, refuel, repair, service the hyperdrive, pay fines, buy equipment and goods, each only after your Yes in the window. Check the ship before a launch |
| **It cannot yet** | Jump to another star, buy ships, take equipment out of the ship, fire missiles, or wake up by itself when it has stopped listening |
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
6. At a station, write for instance: `Which mission here suits us best?` The AI then asks
   in the window, with **Yes, do it** and **No**. The same goes for everything that costs money.
7. `Take care of the ship` is one question for fuel, hull, fine and hyperdrive, with one price. `Are we ready to fly to Earth?` checks the
   ship and your missions, and says about how long the trip takes and how much fuel it needs.

### When you are attacked

A fight can be over in half a minute, which is faster than an AI answers. So the ship acts by itself at the first hit, by a
standing order that you or the AI choose before: run to the nearest station (the start setting), fight, or only tell the AI.
It does this only while the AI may fly. Say for instance: `If pirates attack us, fight, but run when the hull is below half.`

- The game's own combat autopilot fights, the one that the pirates use. It fires the lasers, not the missiles.
- Without a radar the AI knows of an attack only when the ship is hit. A target scanner shows it the other ship's hull and shields.
- The AI asks you with **Yes, do it** and **No** before it attacks a ship that has done nothing, the police, or anybody near a station.
- **Take controls** ends the fight program, and you fly.

### Practice fights

**Combat practice** in the main menu starts a game of its own, in orbit around Mars. **Nothing is saved in it, so your own games stay
as they are.** Connect the AI and press **Let the AI fly**, then pick a fight in the AI copilot window, or let the AI pick one:

| Fight | Against you |
| --- | --- |
| One weak pirate | A small ship with a 1 MW laser and no shield |
| One strong pirate | Your kind of ship, with a 2 MW laser and two shields |
| Three weak pirates | The weak pirate, three times |
| A pirate with missiles | The weak pirate with four guided missiles |

Your ship is the one of a new game at Mars, with ECM and a target scanner added. Every fight begins 5 km apart and with full shields, so
that results can be compared. The next fight loads a new practice game and keeps your permission and the standing order.
The fight ends when all pirates are destroyed, when you are 100 km away or docked, or when your ship is lost.

## 4. When the AI hears you

The game cannot wake an AI. The AI hears you only while it waits on the game, and the window shows it:

| The window says | What it means |
| --- | --- |
| AI is listening | It gets your line at once |
| AI is working | It gets your line with its next step |
| AI idle | It has stopped. Your line is kept until you write to it in its own app |

## 5. An AI that writes missions

A second AI can write new missions while you play. They appear on the bulletin boards, and you or your copilot find, accept and fly them like
any other. It cannot fly your ship, and the copilot cannot write missions. Connect it in the same way, under a name of its own:

```bash
claude mcp add --scope user pioneer-missions -- node <folder>/src/missions.ts
```

Then open **another chat** and write: `Be the storyteller for my Pioneer game. Fill the boards, and go on until I say stop.`

- **Story missions** in the AI copilot window picks the kind of story: mystery, intrigue, rescue, exploration, comedy, a surprise, or none.
- The AI writes the words. The game works out the pay and the deadline, and refuses a mission that breaks its rules.
- **Without an AI** the boards still get missions from the files in `data/missions/errands`. A mod can add its own files there.
- For now each mission is an errand to 1 to 3 stations of one star system.

## 6. Safety

- The game listens on `127.0.0.1` only, which other computers cannot reach. It wants a token that is new at every start of the
  game and lies in a file that only your account can read. Requests from a web browser are refused.
- Only the listed commands exist. The AI cannot run scripts in the game, and it cannot press the window's buttons. So nothing is bought, sold or accepted without you.
- One copilot and one storyteller at a time. Another one is refused until the first has gone. Each has a token of its own, and the game refuses
  the storyteller's commands from the copilot, and the copilot's from the storyteller.
- The AI app sees your ship, the star system and what you write in the window. This server sends nothing anywhere else.
- `EnableAIBridge=0` in the game's `config.ini` switches the whole thing off.

## 7. How it works

```
AI app -- MCP over stdio --> src/server.ts or src/missions.ts -- HTTP, 127.0.0.1 --> src/aibridge in the game --> data/modules/AIBridge --> autopilot
```

It speaks MCP 2026-07-28, and the older versions back to 2024-11-05 with an app that asks for them. The design follows
[KSP AI Bridge](https://github.com/IshiakiZ/ksp-ai-bridge), which does the same for Kerbal Space Program. No code was copied from it.
