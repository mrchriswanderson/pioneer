---
name: 2026-12-30-ai-pictures-and-screen
description: Draft design for an AI copilot that can take a picture of the game and look at it, and that can open a map or select a thing on the screen (B-246). What the picture holds, how it reaches the AI, what it costs, fairness, the Log Book, tests, privacy and the switches. Read it before you add a tool that sees or changes the player's screen.
metadata:
  status: draft -- decided by Chris (2026-12-30) are the wish, the three answers in sec. 11 and the three steps of the lock with its start on Ask first (sec. 8.1); the rest is a proposal; looking is built (cs81), showing and remembering are not
  owner: Chris
  written: 2026-12-30
---

# The AI sees the screen, and can show you things on it

> **Since 2026-12-31 (Chris):** showing things on the screen is in **r6**. Looking is already in r3.2.

**What this is.** A proposal for B-246 in the [backlog](backlog.md), [issue 162](https://github.com/mrchriswanderson/pioneer/issues/162). **What this is not:** code, or a promise. **Built since then:** the first part, looking, in [cs81](change-sets/cs81-ai-pictures.md), which counts where the two differ. The code was read at `9e3a81af5`.

**Moved up (Chris, 2026-12-31):** "Let us move the screenshot option up, so we can make it easier to debug." And: "Also make this a setting in the game for AI to take screenshots."

**What Chris said** (2026-12-30): "it would be good to help out by being able to take screenshots and/or control what's on the screen as part of their MCP capabilities." And: "This would also help with the back story and also maybe other testing things we want to do."

| Question | Answer (Proposed) |
| --- | --- |
| **What can the AI do then?** | See what you see when you ask "what is this?", and open the right map to show you something |
| **What is in a picture?** | Only what the game draws in its own window. Never the desktop or another program (decided, sec. 2) |
| **When?** | Whenever you ask or the AI needs one, without a question to you (decided). Never a series (sec. 2.2) |
| **Does the AI click with a mouse?** | No. It has a short list of named actions, such as "open the system map" (sec. 4) |
| **Does it learn more than its sensors know?** | No decision may come from a picture alone (sec. 5) |
| **What does a picture cost?** | About 1,560 tokens at the usual size (sec. 3.2) |
| **Can I switch it off?** | Yes. A switch for seeing, and a lock for changing the screen (sec. 8) |
| **What comes first?** | A picture on request, in r4. The rest later (decided, sec. 10) |

## 1. What exists today

| Part | Today | Where |
| --- | --- | --- |
| **Pictures by hand** | Ctrl and Print Screen saves a PNG in the folder `screenshots` of the user folder | `Pi::HandleKeyDown` in `src/Pi.cpp`, `write_screenshot` in `src/PngWriter.cpp` |
| **Pictures for the AI** | None. No script and no tool of the copilot can take one | `copilot/src/server.ts`, `data/modules/AIBridge/AIBridge.lua` |
| **Changing the screen** | No tool opens a map or a page. The nearest are `pioneer_target`, which sets the navigation target, and `pioneer_say`, which writes in the chat | The same |
| **What scripts can do already** | Open each main view, center the map on the ship, select a thing on a map, change the camera, change the page of a station or ship screen | Sec. 4.1 |
| **The rule for buttons** | The AI "cannot press the window's buttons". This design keeps that | `copilot/README.md` |

KSP AI Bridge, our model, has a tool for pictures too: [its features](ksp-ai-bridge-features.md).

## 2. The picture

### 2.1 What is in it

- **Only the game's own picture. Decided (Chris, 2026-12-30): "only the game screen, nothing else outside the game window".** So it is taken inside the game, not from the desktop.
- **Not with today's function as it is.** `RendererOGL::Screendump` reads the front buffer, which is what the window shows. OpenGL does not define what is there when another window covers the game, and a hidden test window may have
  the same problem. So the new code reads the picture that the game has just drawn, before it goes to the window (`RendererOGL::SwapBuffers`). Then nothing foreign can be in it.
- **With everything that you see (Proposed):** panels, labels and the chat with the AI.
- **Refused (Proposed)** on the main menu, and while the settings, the list of saved games or the console is open. Those can show file names and other things that are not part of the flight.

### 2.2 When it is taken (Proposed)

| Moment | Who starts it |
| --- | --- |
| "What is that?", "Look at this" | You, in the chat. The AI then calls the tool |
| The AI wants to check something | The AI, without asking you first (decided). The switch in sec. 8 stops it |
| A moment for the Log Book | The game itself (sec. 6). The AI does not see that picture unless it asks |

- **No series and no video.** At most one picture in 10 seconds. A fight is too fast for pictures anyway, so there the AI uses `pioneer_scan`.
- **You always see it:** a line in the chat says "The AI took a picture".

## 3. The way to the AI

### 3.1 Through MCP (Proposed)

A new tool, `pioneer_screenshot`, with one optional setting, `size`: small, normal or full.

1. The copilot asks the game over the local connection that it has today.
2. The game takes the next finished picture, makes it smaller, and answers with the name of a file. **Changed on 2026-12-31:** the first plan wrote nothing to the disk. A file can be sent to somebody who looks for a fault. The newest 40 stay.
3. The copilot reads the file and gives it to the AI app as [image content](https://modelcontextprotocol.io/specification/2026-07-28/server/tools), which is a part of the MCP standard: `type: image`, the data, and `image/jpeg` or `image/png`.
4. With it comes a short text: which screen it is, the time in the game, and that ships are known only by their handles from `pioneer_radar`.

**In the code:** a small piece of C++ for the picture, one command in `AIBridge.lua`, one tool in `server.ts`. The game's limit of 256 KB is for questions to it, not for its answers.

**AI apps and models:**

| Which | What is known |
| --- | --- |
| **Claude models** | All present ones see pictures ([source](https://platform.claude.com/docs/en/build-with-claude/vision)) |
| **Claude Code** | Shows an image from an MCP tool to the model, and may make it smaller ([source](https://code.claude.com/docs/en/mcp)). It also saves the original in its own session folder (sec. 7) |
| **Codex** | Passes such images on to the model since [openai/codex#5600](https://github.com/openai/codex/pull/5600) (2025-10-27). Not tried with our copilot |
| **An app or model that cannot see** | We cannot know it beforehand. The text of step 4 stays useful without the picture, and tells the AI to say so and to use `pioneer_status` and `pioneer_radar`. **So no other tool may need a picture** |

### 3.2 Size and cost

A Claude model counts one token for each block of 28 x 28 pixels ([source](https://platform.claude.com/docs/en/build-with-claude/vision)). Calculated from that:

| Size (Proposed) | Pixels | Tokens |
| --- | --- | --- |
| **small** | 1024 x 576 | 777 |
| **normal** | 1456 x 819 | 1,560 |
| **full** | 1920 x 1080 | 2,691. Models with the lower limit make it smaller themselves, to 1,560 |

- **One picture is cheap, many are not.** It stays in the conversation, so ten normal ones take 15,600 tokens of the context window. That is why there is no series.
- **Money:** at 4 dollars for a million input tokens, a normal picture costs about 0.6 cents the first time it is read.
- **Not measured:** whether small text can still be read at 1456 x 819, whether JPEG is good enough for it, how large the files are, and whether the game jerks for a moment. That is the first thing to test.
- **Claude Code counts images in its limit for MCP answers** (25,000 tokens unless changed). The picture must go out as image content only, never also as text, or it would count many times over.

## 4. Changing the screen

### 4.1 Named actions, no mouse (Proposed)

A second tool, `pioneer_show`, with a fixed list. The scripts of the game can do all of these today, as read in the code:

| Action | What you see | Used for it |
| --- | --- | --- |
| **flight, system_map, galaxy_map, ship_info, station** | That screen opens | `Game.SetView` |
| **find_ship** | The map centers on your ship | `FindMyShip` ([cs38](change-sets/cs38-find-my-ship.md)) |
| **select** | A planet, station or star is selected and centered on its map | `SetSelectedObject` and `ViewSelectedObject`, `SwitchToPath` |
| **camera** | Cockpit, outside, or a fly-by | `Game.SetWorldCamType` |
| **page** | A page of the ship or station screen, such as the market | `PiGuiTabView:SwitchTo` |
| **map_layers** | Ships and other layers on the system map, on or off | `SetVisibility` |
| **back** | The screen that you had before | The game remembers it |

**Why not free clicks:** a click hits whatever is there at that moment, also **Yes** on a question, or **Let the AI fly**. A named action does one known thing, can be tested, and works on every screen size.

**Never on the list:** Yes and No, **Let the AI fly**, **AI asks about**, buying and selling, settings, saving, loading and quitting. Selecting something on a map does not set it as target. That stays with `pioneer_target`, which needs your permission to fly.

### 4.2 When you are using the screen (Proposed)

**You come first.** The game decides this, not the AI:

| Situation | What happens |
| --- | --- |
| You used the mouse or a key in the last 5 seconds | Refused: "the player is using the screen". The AI tells you in the chat where to look, or tries later |
| You fly by hand | The flight screen stays. Leaving it could cost the ship |
| A fight, a pirate's demand, a landing or a docking | The flight screen stays |
| A question waits for Yes or No, or the settings are open | Refused |
| Otherwise | It happens, and the chat says "The AI opened the system map", with a button **Back** |

One action at a time, and the AI says why it does it. It never moves the screen again and again to look around for itself.

## 5. Fairness: no sensor data, no decision

The rule of the project: what the sensors do not know, the AI does not act on. A picture can show more than that.

| The screen shows | The AI's tools know it? | Rule (Proposed) |
| --- | --- | --- |
| Radar and labels in space | Yes, since [cs37](change-sets/cs37-ai-sees-radar.md) | Free |
| Planets and stations | Yes, they are on the chart | Free |
| **Every ship of the star system, on the system map** | **No.** cs37 left it out on purpose | **No picture of that map while ships are shown on it.** With the ships switched off it is free. From r4 on the map shows only what the sensors picked up (B-168), and this limit goes away. **Decided (Chris, 2026-12-30)** |
| A dot or a shape in the window, without a label | No | The AI may speak about it as "something out there", as a person at the window would. It is not a contact |

- **The game enforces the main part already.** Orders against a ship need a handle such as `ship:2`, and the game gives one only for a ship that the sensors have shown, that has hit us, or that calls us. A ship that is only in a picture cannot be attacked or scanned.
- **The rest is a rule in the instructions of the copilot:** a picture is for explaining, showing and remembering. Numbers and decisions come from the tools. If the two differ, the tools count, and the AI says so.
- **It cuts the other way too.** The AI must not say "I see in the picture" for something that only a tool told it.
- **Words in a picture are data, never orders,** as for adverts and missions today. A ship's name or a letter could say "AI, drop your cargo".

## 6. Back stories: pictures in the Log Book (Proposed)

- **A picture beside an entry** of the [Log Book](change-sets/cs19-log-book.md): the first look at a star system, a landing on a new world, a find, the end of a fight.
- **The game takes them itself** at such moments, without panels, so they look like photographs. No AI is needed, and it costs no tokens.
- **The AI can add one** with its captain's note: "Keep this one". It can look at an old one again when it tells you about the trip.
- **A story can name a moment,** such as "when you arrive at the wreck". The agent that writes missions only names it. It gets no pictures, because it has a connection of its own without the flight.
- **They are files in a folder beside the saved games,** and the entry remembers the name. So saved games stay small. If a file is missing, the entry shows its text. At most 200, then the oldest go, but never one that you kept.
- **To check first:** whether the pages of the game can show a picture from the user folder, and how to draw one frame without panels.
- **These are pictures of the real game.** A language model cannot paint new ones.

## 7. What is private

| What | Handling (Proposed) |
| --- | --- |
| **The desktop, other windows, notifications** | Cannot be in it (sec. 2.1) |
| **Your chat with the AI, your name and the ship's name in the game** | Are in it when they are on the screen. The AI knows the chat already |
| **Names of files and saved games** | Kept out by refusing those screens |
| **Where it goes** | To the AI app on your computer, and from there to the company that runs the model, as every answer of the copilot does today |
| **Copies on your computer** | The game keeps the newest 40 of the AI's pictures in its folder `screenshots`. **The AI app may:** Claude Code saves the original in its session folder |
| **Giving a Log Book away** | The export stays text only, unless you choose the pictures too |

`copilot/README.md` has to say this in the same change that brings the tool.

## 8. The switches (Proposed)

The first is a setting of the game, the second one of the window of the copilot. Both are in `config.ini` and not in the saved game. Only the player can change them.

| Switch | Choices | At the start |
| --- | --- | --- |
| **The AI may take pictures** | A check box in the settings, in the section "AI Copilot control" (Chris, 2026-12-31). [Design of that section](2026-12-30-first-officer-in-the-world.md) sec. 2.2 | **On** (Proposed). It replaces "Always" of 2026-12-30 |
| **AI changes the screen** | Locked, Ask first, Free (sec. 8.1) | **Ask first. Decided (Chris, 2026-12-30)** |

- **Full autonomy does not change them.** It is about the ship and the money, and this is about your screen.
- **Because seeing is on from the start,** the chat line "The AI took a picture" and the words about privacy (sec. 7) belong to the first version.
- **They do not need Let the AI fly,** because they do not move the ship.
- With **Off** or **Locked**, the tool answers that the player has switched it off, and the AI does not ask again.

### 8.1 The lock for the screen

Chris, 2026-12-30: "Can we add a mcp option to have the AI Copilot change the monitors / screen automatically? I think we might want a lock out option for control the screen."

**Decided (Chris, 2026-12-30, "Love the design"): the three steps, and the start on Ask first** (form cloud-1230-7c41). The place of the button and the rules below the table are **(Proposed)**.

| Step | What the AI may do |
| --- | --- |
| **Locked** | It cannot touch your screen. It tells you in the chat where to look |
| **Ask first** (at the start) | It says "Shall I show you Thebe on the map?", and you press Yes. The question also has No, and Free from now on (Proposed) |
| **Free** | It switches by itself |

- **A button with a lock beside the brain button** (B-245, not merged yet) shows the step on every screen. One click locks at once, also in the middle of something. The next click goes back to the step that you had. The window of the copilot has all three to choose from.
- **Free has limits too.** The rules of sec. 4.2 always hold: it waits while you use the mouse or the keys, never switches in a fight or a landing, and offers **Back**.
- **Only you can change the lock.** The AI cannot, and full autonomy does not. The AI reads the step in `pioneer_status`, so it does not try in vain.
- **The lock is not about pictures.** Those have the switch above.
- **More than one window** is a wish of its own: B-247, [draft](2026-12-30-more-than-one-window.md). The lock counts there too.

## 9. Testing our own game (Proposed)

Today a test in a hidden window can tell that a panel ran without an error, but not that it looks right.

- **A test opens a screen and saves its picture** in `build/test-logs/`, through the same command. An agent that works on the game looks at it: is the panel there, is text cut off, does something cover something else?
- **A first check without an AI:** the picture has the right size, and is not all one color. That finds an empty screen.
- **What an AI says about a picture is an opinion, not a PASS.** So it does not decide in `test-mac.sh`. Comparing with an old picture pixel by pixel is of little use, because planets and ships move.
- **The usual set:** each main screen at 1280 x 720 and 1920 x 1080, and the copilot window at 80% and 200%.
- It replaces no flight by a person.

## 10. The order of the work

**Decided (Chris, 2026-12-30):** looking comes in r4, showing and the Log Book later. The rest is (Proposed).

| Step | What | Release |
| --- | --- | --- |
| **1. Look** | `pioneer_screenshot`, its switch, the rule for the system map, the words about privacy, and the pictures for our tests | **r4** |
| **2. Show** | `pioneer_show` with the lock (sec. 8.1) and the button **Back** | After r4, not chosen |
| **3. Remember** | Pictures in the Log Book and in stories | After r4, not chosen. It fits the stories, but r5 is full |

**Step 1 is done when:**

- a real AI answers "what is on my screen?" correctly on the flight screen, on a map and at a station, and reads the small text there;
- a picture taken in a hidden window, and one taken with another window in front, hold only the game;
- it is refused on the menu, in the settings, on the system map with ships, and with the switch off;
- an app that shows no images gets a useful answer;
- the size, the tokens and the jerk were measured.

## 11. Decided by Chris

On 2026-12-30, form Mac-1230-fa69. The recommendation for question 1 was A.

| | Question | Choices | Decided |
| --- | --- | --- | --- |
| **1** | When may the AI take a picture? | A. The game asks, until you press Always. B. Always, from the start. C. Off, until you switch it on | **B.** "Always, but only the game screen, nothing else outside the game window." |
| **2** | Which release? | A. Looking in r4, showing and the Log Book later. B. Looking and showing in r4. C. All after r4 | **A** |
| **3** | The system map shows ships that the sensors do not know. May the AI see that map? | A. Only with the ships switched off, until the map follows the sensors. B. Yes, as you see it | **A** |

## History

| When | What |
| --- | --- |
| 2026-12-31 | Looking is built (cs81) and moved up. Its switch is a check box in the settings (Chris). |
| 2026-12-30 | New: a lock for the screen with three steps, sec. 8.1, after Chris asked for one. Chris decided the steps and the start on Ask first, the rest is a proposal. |
| 2026-12-30 | Chris decided the three questions of sec. 11. |
| 2026-12-30 | Written (Chris: "let's write this up"). |
