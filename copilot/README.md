# Pioneer copilot

An AI copilot for the space game Pioneer. You talk to it in a window on the game screen. It plans, and the game's own
autopilot flies. You can take the controls back at any moment.

**Status:** version 0.8.0, still a first version. A real AI has flown a ship to Los Angeles with it, and docked. An unofficial tool of this fork, written with AI. It is not made or
supported by the Pioneer developers. License: [GPL-3.0](LICENSE), like the game.

| | |
| --- | --- |
| **Needs** | Pioneer from this fork, Node 24 or later, an AI app that speaks MCP. Not on Windows yet |
| **It can** | See the ship and the star system, look up other stars and jump to them, set a target, fly to a place, orbit, dock, undock, change the time acceleration, chat. Ask how the ship moves now and in the last minute. At a station: read the prices and the Bulletin Board, with each mission's details. Accept lawful missions in this star system. Refuel, repair, service the hyperdrive, pay fines, buy equipment and goods, up to the amount you allow, and above it only after your Yes in the window. Sell a part of the ship or swap it for another one, also after your Yes. Trade your ship for another one that is on sale, after your Yes. Check the ship before a launch. Scan other ships, guess how good their pilots are, and estimate the chance of winning. Read and write the Log Book, and leave a memory for the next captain in the saved game. Mine asteroids, use a mask, and make deals with pirates after your Yes |
| **It cannot yet** | Buy ships, fire missiles, or wake up by itself when it has stopped listening |
| **Your ship needs** | An autopilot. The ships of a new game have one |

## 1. Let your AI set it up

Paste this into **Claude Code**. It asks you before it changes anything. Or do it yourself with sec. 2. The prompt also has the steps for **Codex**,
which are **Untested**.

```text
Set up the Pioneer copilot for me. Pioneer is a space game, and the copilot is an MCP server that lets you fly my ship in it.
Work through these steps, tell me before you change something on my computer, and stop at the first step that fails.

1. Check that I am on a Mac or on Linux, and that `node --version` says 24 or later. If not, tell me how to get it, and stop.
2. Look at the newest release on https://github.com/mrchriswanderson/pioneer/releases and download Pioneer-copilot-<release>.zip and its .sha256 file.
   Use no other source. Check the sum.
3. Unpack it into a folder that stays, such as ~/Pioneer-copilot. If that folder exists, ask me first.
4. In the unpacked folder, the one with package.json, run: npm ci --ignore-scripts
5. If there is a folder business-brain/personalities, read its README.md, tell me in one line each who can be my captain, and let me choose.
   The start setting is quill. If there is no such folder, leave out the --env part in step 6.
6. Connect the server under the name pioneer, for all my projects. Use the full path of the unpacked folder for <folder>, and my choice for <captain>.
   Claude Code: claude mcp add --env PIONEER_CAPTAIN=<captain> --scope user pioneer -- node "<folder>/src/server.ts"
   Codex:       codex mcp add pioneer --env PIONEER_CAPTAIN=<captain> -- node "<folder>/src/server.ts"
   For Codex, also set tool_timeout_sec = 1600 under [mcp_servers.pioneer] in its config.toml, or it stops listening to me after a minute.
   If a server named pioneer is there already, show it to me and ask before you replace it.
7. Check that the server is in the list: claude mcp list, or codex mcp list.
8. Tell me what is left for me: start Pioneer and a game, then open a new session of this app, because it finds the new server only at its start, and say:
   Be my copilot in Pioneer. Keep listening for me in the game.
```

## 2. Install it yourself

In this folder:

```bash
npm ci --ignore-scripts
```

The game's side is built into the game, so there is nothing to add to it.

### Connect an AI

**Claude Code**, with the full path of this folder in place of `<folder>`:

```bash
claude mcp add --scope user pioneer -- node <folder>/src/server.ts
```

Check it with `claude mcp list`. `pioneer` must be there. In a new session, `/mcp` shows whether it is connected.

**Codex: Untested.** We expect these steps to work, but nobody has flown with Codex yet. Only the command in step 1 was tried, and Codex put the copilot in its list.

1. Add the copilot:

   ```bash
   codex mcp add pioneer -- node <folder>/src/server.ts
   ```

   Does the Terminal say `command not found: codex`? The ChatGPT app for Mac has the command inside. Then write
   `/Applications/ChatGPT.app/Contents/Resources/codex-cli/bin/codex` in place of `codex`.

2. Codex stops a tool after 60 seconds, which is too short for a copilot that listens. So open `~/.codex/config.toml`, find `[mcp_servers.pioneer]`,
   which step 1 has made, and add this line right below it:

   ```toml
   tool_timeout_sec = 1600
   ```

3. Check that `pioneer` is in the list of `codex mcp list`, then start a new session of Codex.

**Another app:** add a local (stdio) MCP server with the command `node` and the full path of `src/server.ts`.

## 3. The first flight

1. Start Pioneer and a new game. The **AI copilot** window is on the right.
2. In the AI app, write: `Be my copilot in Pioneer. Keep listening for me in the game.`
3. The window says **AI is listening**. Write there from now on, for instance: `Take us into orbit.`
4. Press **Let the AI fly**. The game is saved as `_before_ai` before the AI's first flight.
5. Press **Take controls** when you want the ship back.
   **-** and **+** in the top right corner of the window make its text smaller or bigger, from 80% to 200%. The game remembers the size.
6. At a station, write for instance: `Which mission here suits us best?` or `Find us work.`
7. **AI spends** in the window sets how much the AI may spend without a question, for each stop at a station. At the start it asks you about
   all money, with **Yes, do it** and **No**. It always asks about illegal goods, before it sells cargo that
   you brought, and before it takes a part out of your ship. Below the box you see what it has spent by itself, and a button to count anew.
   **AI asks about** sets which questions it asks. Each step asks less than the one before:

   | Choice | The AI asks before it takes |
   | --- | --- |
   | **All: all jobs** | Every mission |
   | **Risky and illegal jobs**, at the start | Illegal: killing somebody, work for pirates, illegal goods or weapons for a dealer. Risky: fighting, a pirate on the way, a star with no safe route, and the next mission when five are open |
   | **Only illegal jobs** | The illegal ones. No limit of five |
   | **No jobs, but money and attacks** | None |
   | **Nothing: full autonomy** | None, and it asks about nothing else either |

   In every step but the last, a client who wants money first counts against **AI spends**, and the AI asks before an attack on a ship that has not attacked you, a riskier order for a fight, a deal with
   pirates, dropping your cargo, or a jump with no way back. **In full autonomy it can spend all your money, break the law, or lose the ship.** It says what it did, and the Log Book keeps the big things.
   After **Take controls** it can do nothing by itself, in any step, until you let it fly again.
8. `Take care of the ship` is one request for fuel, hull, fine and hyperdrive, with one price. `Are we ready to fly to Earth?` checks the
   ship and your missions, and says about how long the trip takes and how much fuel it needs.

### Stop, and go on another day

1. Press **Sleep** in the AI copilot window, or tell the AI that you want to stop. The AI writes down where things stand, and the game saves and pauses. Then close both.
2. Next time, press **Continue game** in the main menu.
3. Open your AI app and write again: `Be my copilot in Pioneer. Keep listening for me in the game.` It can be another AI than before.

The AI gets its notes, tells you where you are, and asks for **Let the AI fly**. That permission never comes back by itself. The one exception is yours to allow: the box "After an automatic start, the AI may fly at once" in the game options, for a game that a script opens. It starts off.

- **After a crash or a closed window** the same three steps work. While an AI is on board, the game saves about every five minutes, in two saved games of its own. Without an AI it saves every five minutes too, in six others, unless autosave is switched off.
- **The memory belongs to the saved game.** When you load an older one, the AI knows what it knew then.
- It holds the AI's short notes, the last flight, the standing order, the spending and the last six lines of your talk. If you give a saved game to somebody, they get these too.

### The Log Book

**Log Book** on your ship's information screen shows your missions with their end and pay, fights, tolls, damage, fines, who changed their mind about you, and the places you
visited. You and the AI both write notes there. The AI reads it too: ask `What have we done so far?`

### Who your captain is

The AI reads a handbook before its first flight: its job, how to keep a ship and earn money, the law, and the history of this world. It is in the
folder `business-brain`. The handbook also has six personalities: `quill` (the start setting), `brakk`, `ledger`, `pip`, `sable` and `wren`.
Choose one with the setting `PIONEER_CAPTAIN`, a name or the full path of a `.md` file of your own:

```bash
claude mcp add --env PIONEER_CAPTAIN=wren --scope user pioneer -- node <folder>/src/server.ts
```

### When you are attacked

A fight can be over in half a minute, which is faster than an AI answers. So the ship acts by itself at the first hit, by a
standing order that you or the AI choose before: run to the nearest station (the start setting), jump to another star, fight, or only tell the AI. The AI asks you before it makes that order riskier.
It does this only while the AI may fly. Say for instance: `If pirates attack us, fight, but run when the hull is below half.`

- The game's own combat autopilot fights, the one that the pirates use. It fires the lasers, not the missiles.
- Without a radar the AI knows of an attack only when the ship is hit. A target scanner shows it the other ship's hull and shields.
- The AI asks you with **Yes, do it** and **No** before it attacks a ship that has done nothing, the police, or anybody near a station.
- **Take controls** ends the fight program, and you fly.

### When an unknown ship comes near

In fast time, an unknown ship in open space brings time down to 1x, and the AI looks at it and tells you what it thinks. Then it speeds time up again, or gets you
away. This needs a radar in your ship and a connected AI. When you have the controls, you speed time up again yourself.

### Ships on your radar

The AI sees what your radar screen shows, up to 1,000,000 km. Ask for instance: `What is that ship at 5,000 km?` It can scan a ship only within 100 km. Without a radar it sees
ships up to 1,000 km, like the labels that you see in space.

### Pictures of the game

The AI can look at the screen: `What is that on my screen?` It gets a picture of what the game shows in its own window, and never anything outside it. The chat says when it takes one.

- **To switch it off:** Options, Game options, AI Copilot control, "The AI may take pictures".
- **It gets no picture of the system map while ships are shown on it,** because the map shows more than your sensors know, and none while the settings or the saved games are open.
- **You take one with F12.** On a MacBook, press fn and F12, unless your function keys work without fn. A message names the file.
- **The files** are in the folder `screenshots` beside the saved games. Of the AI's pictures the game keeps the newest 40.

### When a pirate asks first

Some pirates name a part of your cargo and give you two minutes. The AI copilot window shows what they want and the time left. The AI hears it too, and tells you
your choices with the chance to win.

- **Pay:** press **Drop it**, or let the AI do it. The AI asks you first, unless it bought that cargo by itself. The ship then leaves you alone for good.
- **Run, jump away or fight:** all of these mean no, and so does waiting too long.
- Missions with **"Danger on the way"** in the advert can bring such a pirate, or one that shoots at once. They pay more, and the AI asks you before it takes one.
  If you give away the cargo of the mission, the mission fails.

### How strong are they?

Ask `Can we win this?` The AI scans the ships around you and says how likely it is that you win, and why.

- **Without a scanner** it knows the type of ship, and guesses the rest from it. A **target scanner** measures hull and shields and shows whether
  there are guns. An **advanced target scanner** shows which guns and shields.
- **Pilots differ**, from a beginner to an ace. No scanner shows it. The AI guesses it from how often they hit, and a log of your fights is in your saved game.
- It is an estimate. It was measured in fights between ships that the game's combat autopilot flies, and it leaves out missiles.

### What they think of you

Pirates belong to bands, and each band and each faction has its own opinion of you. **What they think of you** in the AI copilot window lists them with the reasons.
Pay a toll or let a beaten pirate go, and that band asks for less. Destroy its ships, and it asks for more, and at last attacks on sight.

A band that knows you makes **deals**: free passage for a month, mutual help when one of you is attacked, or a bounty on their rivals. The same list has the buttons, or
ask `Can we make a deal with the pirates here?` Each deal shows its terms first, and the AI always asks you. Breaking a deal costs you their trust and some of everyone else's.

### Mining

With a **mining cannon** and a **cargo scoop** on board, tell your copilot: `Mine an asteroid until the hold is full.` The ship flies there, shoots pieces out of the ground and
catches them. Only asteroids break, and not near a station, where weapons are a crime. **Take controls** ends it at any time.

### Stuck at a station

If the ship is stuck in a station, or the autopilot does not find the way out, tell your copilot: `Get us out of here slowly.` It looks how far the walls are from the hull, pushes the
ship away, turns it to the exit and flies out from point to point, at 20 m/s at most. The ship stops by itself before a wall. `Hold still` keeps it in one place. **Take controls** ends it at any time.

### A mask

Some stations sell a **mask**, which takes one utility place. Set it in the AI copilot window, or let the AI do it. **Lion** makes your ship look stronger to other
captains, and your shields fill at half speed. **Lamb** makes it look weak until your first hit, and the AI asks you before it uses it. Some pirates wear a mask too.
Come closer than 10 km, watch for 20 seconds, or buy an advanced scanner to see through one.

### Practice fights

**Combat practice** in the main menu starts a game of its own, in orbit around Mars. **Nothing is saved in it, so your own games stay
as they are.** Connect the AI and press **Let the AI fly**, then pick a fight in the AI copilot window, or let the AI pick one:

| Fight | Against you |
| --- | --- |
| One weak pirate | A small ship with a 1 MW laser and no shield |
| One strong pirate | Your kind of ship, with a 2 MW laser and two shields |
| Three weak pirates | The weak pirate, three times |
| A pirate with missiles | The weak pirate with four guided missiles |
| A toll taker | The strong pirate, who first asks for a part of your cargo. Paying ends it too |
| A scavenger | A small ship that follows you and waits. Your hull is at 50%, so you look weak. It runs when its shields are gone |
| Three raiders | Three small ships from several sides, who want all of your cargo. They leave when they have it, or when two are destroyed |
| A ship that may bluff | Your kind of ship. What it reports may be true or false. A close and patient look tells |
| A scavenger, and you have a mask | The scavenger again. A mask takes the place of your ECM: make it believe that you are strong |

Your ship is the one of a new game at Mars, with ECM and a target scanner added. The first five fights begin 5 km apart, the scavenger at 20 km,
the raiders at 8 km and the ship that may bluff at 14 km. All begin with full shields, so that results can be compared. Only the pilots differ, and at the end you learn who you fought. The next fight loads a new practice game and keeps your permission and the standing order.
The fight ends when all pirates are destroyed or driven off, when you are 100 km away or docked, or when your ship is lost.

## 4. When the AI hears you

The game cannot wake an AI. The AI hears you only while it waits on the game, and the window shows it:

| The window says | What it means |
| --- | --- |
| AI is listening | It gets your line at once |
| AI is working | It gets your line with its next step |
| AI idle | It has stopped. Your line is kept until you write to it in its own app |

### When several copies of Pioneer are open

Each copy has a number, and the AI copilot window shows it. The AI stays with the copy that it talks to, also when you open or close another one. When it does not
know which one you mean, it asks you in its own app. You can always say: `Go to game number 5781.`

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
- Each mission is an errand to 1 to 3 stations, perhaps at another star. It can have cargo, the client as a passenger, or a band of pirates as the client. On some of them a pirate may wait.

## 6. Safety

- The game listens on `127.0.0.1` only, which other computers cannot reach. It wants a token that is new at every start of the
  game and lies in a file that only your account can read. Requests from a web browser are refused.
- Only the listed commands exist. The AI cannot run scripts in the game, and it cannot press the window's buttons. So, unless you choose full autonomy, it never spends more at a stop than you have set. It cannot change **AI asks about**. The game keeps both, not the AI.
- One copilot and one storyteller at a time. Another one is refused until the first has gone. Each has a token of its own, and the game refuses
  the storyteller's commands from the copilot, and the copilot's from the storyteller.
- The AI app sees your ship, the star system, what you write in the window, and pictures of the game's window unless you switch them off. It may keep copies of the pictures. This server sends nothing anywhere else.
- `EnableAIBridge=0` in the game's `config.ini` switches the whole thing off.

## 7. How it works

```
AI app -- MCP over stdio --> src/server.ts or src/missions.ts -- HTTP, 127.0.0.1 --> src/aibridge in the game --> data/modules/AIBridge --> autopilot
```

It speaks MCP 2026-07-28, and the older versions back to 2024-11-05 with an app that asks for them. The design follows
[KSP AI Bridge](https://github.com/IshiakiZ/ksp-ai-bridge), which does the same for Kerbal Space Program. No code was copied from it.
