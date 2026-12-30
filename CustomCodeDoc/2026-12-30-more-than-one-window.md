---
name: 2026-12-30-more-than-one-window
description: Draft design for more than one window (B-247, B-248) -- a second screen in a web browser, a split screen, and panels on another monitor. What the code allows today, what each way costs, which data the browser gets, and how it stays safe and fair. Read it before you add a window, a web page or a new reader to the AI bridge.
metadata:
  status: draft -- decided by Chris (2026-12-30) are the browser screen and the pull-out panels, both in the backlog without a release; everything marked (Proposed) waits for Chris; nothing is built or tested
  owner: Chris
  written: 2026-12-30
---

# More than one window

**What this is.** The draft for two items in the [backlog](backlog.md): B-247, a second screen in a browser ([issue 164](https://github.com/mrchriswanderson/pioneer/issues/164)), and B-248, panels that you pull out ([issue 167](https://github.com/mrchriswanderson/pioneer/issues/167)). **What this is not:** code, or a promise. Nothing was run. The code was read at `41bda0963`.

**What Chris asked** (2026-12-30): "Also how do we get more than one window?" It came with the wish that the AI can change the screens, which is B-246: [draft](2026-12-30-ai-pictures-and-screen.md).

| Question | Answer (Proposed) |
| --- | --- |
| **Can the game do it today?** | No. It has one window, and shows one screen at a time (sec. 1) |
| **What are the ways?** | A second screen in a web browser, a split screen in the window, or panels that you pull out (sec. 2) |
| **Which ones do we want?** | The browser screen and the pull-out panels (decided). The browser first, because it leaves the drawing of the game alone. The split screen is only an idea |
| **Does it know more than the ship?** | No. It reads what the AI reads, by the same sensor rule (sec. 3.3) |
| **Can others see it?** | Only this computer, unless you allow more (sec. 3.4) |
| **When?** | In the backlog, no release chosen (decided) |

## 1. What the code has today

| Part | Today | Where |
| --- | --- | --- |
| **Windows** | One. The only call that makes one for the game is there | `SDL_CreateWindow` in `src/graphics/opengl/RendererGL.cpp` |
| **Screens** | One at a time: flight, system map, galaxy map, ship, station | `Pi::SetView`, `Game.SetView` |
| **The window library, Dear ImGui 1.92.8** | It is the version with docking, and has the feature to put panels into windows of their own (`IMGUI_HAS_VIEWPORT`) | `contrib/imgui/imgui.h` |
| **Is that feature used?** | **No.** Nothing sets `ViewportsEnable`, and nothing calls `UpdatePlatformWindows`. Docking alone is on in two editors, not in the game | `src/editor/ModelViewer.cpp`, `src/editor/system/SystemEditor.cpp` |
| **How far is it prepared?** | Half. The part that makes windows is there (`imgui_impl_sdl2.cpp`). The part that draws into them is our game's own, and cannot do it | `src/pigui/PiGuiRenderer.cpp` |
| **The AI bridge** | A small web server for programs on this computer. It answers with JSON, and refuses web browsers on purpose | `src/aibridge/AiBridge.cpp` |

## 2. The three ways (Proposed)

| Way | What you get | What it costs | The catch |
| --- | --- | --- | --- |
| **1. A second screen in a browser** | Data and the chat beside the game, on another monitor, later perhaps a tablet | A web page, a read-only door in the bridge, a few new answers | It draws its own simple maps, not the picture of the game |
| **2. Split screen in the window** | The flight and a map side by side, with the real graphics | The game must draw two screens in each frame, and send the mouse and keys to the right one | Slower, and small on one monitor. Not on two, unless the window spans both |
| **3. Panels pulled out** | The radar, the AI copilot and other panels as windows of their own | Our drawing code has to learn more windows, with a graphics context for each. The game passes none to the library today | Panels only: the flight and the maps are not panels. Full screen on a Mac may be a problem, not checked |

**Decided (Chris, 2026-12-30):** "Like the "Second screen in a browser" idea and so write up, and the "Pull-out panels" would be great." Both go into the backlog. Way 2 stays an idea without an entry. The order, 1 before 3, is **(Proposed)**: way 1 cannot make the game draw wrongly, and if the page has a fault, the flight goes on.

## 3. The browser screen (Proposed)

### 3.1 What it shows

| Panel | Data | From the bridge today? |
| --- | --- | --- |
| **Ship** | Hull, shields, fuel, money, place, target, what the autopilot does | Yes, `status` |
| **Radar list** | Ships, cargo, missiles and clouds with distance and direction, as a list and a simple round radar | Yes, `radar` |
| **Places** | Planets and stations with their distance | Yes, `nearby` |
| **Missions and prices** | The missions you have. Prices only at the station where you are docked | Yes, `station` |
| **Log Book** | The newest entries | Yes, `log` |
| **Chat with the AI** | The last lines | **No.** The AI gets only what is new for it. A reader of its own is needed |
| **A drawn system map** | Orbits of planets and your ship | **No.** The bridge gives distances, not orbits. This is new work, and a second step |

**It only shows.** No buttons that fly, buy, answer Yes or No, or write in the chat. That may come later, as a decision of its own.

### 3.2 How it connects

- **A button in the game, "Second screen",** opens the page in your browser. You move that window to the other monitor. The game serves the page itself, and nothing comes from the internet.
- **A door of its own, with a key of its own.** The bridge already has two keys, one for the copilot and one for the agent that writes missions. The page gets a third, and that one opens only a short list of questions that read.
- **It must not take the AI's place.** Today only one AI can be connected, and a second caller is refused. The page must be a watcher that does not count as an AI, and does not use up its news.
- **Once a second** is enough for the page. What it costs the game has to be measured, because the game answers between two frames.

### 3.3 Fairness

- **No sensor data, no decision.** The page reads the same list as the AI and the radar (`Sensors.seen`). When r4 limits that list (B-168), the page follows by itself.
- **The drawn map** shows planets, stations and your ship. Other ships only if the sensors know them.

### 3.4 Safety

| Danger | Answer |
| --- | --- |
| **Another web page talks to the game.** That is why browsers are refused today | The door for the copilot stays closed to browsers. Only the page's own door accepts one, only from the page that the game served, and it cannot change anything |
| **The key leaks through the address** | The key is not part of the web address. The button gives a code that works once |
| **Other computers in the network** | The server listens on this computer only, as today. **A tablet or a second computer works only when you allow it** with a switch that is off at the start. Then the data goes through your network without encryption, unless we add it, so that step needs a design of its own |
| **You do not want it at all** | The door is open only after you pressed the button, and closes with the game |

## 4. With the AI copilot

- **The best place for "show me".** With a second screen, the AI can put something there without touching the screen on which you fly. The lock of B-246 ([draft](2026-12-30-ai-pictures-and-screen.md) sec. 8.1) counts for it too.
- **The AI's pictures** stay pictures of the game's window. The browser is not in them (decided for B-246).

## 5. The order of the work (Proposed)

| Step | What |
| --- | --- |
| **1** | The button, the door that only reads, and a page with ship, radar list, places and chat |
| **2** | The drawn system map, and "show me" by the AI on the page |
| **3** | A tablet or another computer, with its own design for safety |

These steps are for the browser screen. The panels can be planned alone (sec. 6).

**Step 1 is done when:**

- the page shows the same ships as `pioneer_radar`, and fewer after the radar is taken out;
- the copilot works beside it and misses no message;
- another web page, a wrong key and another computer are refused;
- every order through the page's door is refused;
- the frame rate with and without the page was measured.

## 6. Pull-out panels, B-248 (Proposed)

**What you do:** take a panel by its title and drag it out of the game's window, to another monitor. Drag it back, or close it, and it is in the game again. The game remembers the place.

| Panel | Can it go out? |
| --- | --- |
| **AI copilot** | First. It has a title and can be moved already |
| **Radar, target scanner, ship data** | Later. They are fixed to the screen, so each must become movable first |
| **Flight, system map, galaxy map** | No. They are not panels, but the picture itself |
| **Questions with Yes and No** | They stay with the AI copilot panel, wherever it is |

**What it takes:**

1. Switch the feature on in the window library, and give it the game's graphics context, which it does not get today.
2. Teach `PiGuiRenderer.cpp` to draw into more than one window.
3. Send the mouse and the keys to the right window. Keys that fly the ship must work when a panel has the focus, or the game must say that they do not.
4. Try it with the AI copilot panel alone, before any other.

**To check first:** the full screen mode on a Mac, screens with different pixel sizes, and the frame rate.

**What it means for others:** the AI's pictures hold the game's main window (B-246). Whether a panel that was pulled out is in them has to be decided. The sensor rule changes nothing, because a panel shows the same as before. The lock of B-246 counts for it too.

**Done when:** the AI copilot panel works on a second monitor, with chat, Yes and No, and flying goes on; it is back at its place after a restart, also when that monitor is gone; and the frame rate was measured.

## 7. Decided by Chris, 2026-12-30

| | Question | Choices | Decided |
| --- | --- | --- | --- |
| **1** | Which ways do we want? | The browser, a split screen, panels pulled out | **The browser and the panels** |
| **2** | Which release? | | **In the backlog,** none chosen |

## History

| When | What |
| --- | --- |
| 2026-12-30 | Chris wants the browser screen and the pull-out panels, both in the backlog. New: sec. 6, the panels (B-248). |
| 2026-12-30 | Written, after Chris asked for more than one window. |
