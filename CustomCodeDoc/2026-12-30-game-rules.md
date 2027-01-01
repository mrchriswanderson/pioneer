---
name: 2026-12-30-game-rules
description: A draft design for one small page "Rules" in the New Game window (B-310) -- how hard life support is, which parts can fail, and what the AI may do with the game itself; where each choice is kept, how to change it later, and what an old saved game gets. Read it before you add a setting that changes how hard the game is.
metadata:
  status: draft -- Chris asked for the option in the game setup and chose what life support and failing parts start with (2026-12-30); the rest is Claude's proposal, and nothing is built
  owner: Chris
  written: 2026-12-30
---

# The rules of your game

> **Since 2026-12-31 (Chris):** the page is in **r6**, with life support. The three boxes for the AI copilot (B-289) are in **r4.2**, which was r4.1 until 2027-01-01. The [backlog](backlog.md) is right where a release below differs.

**What this is.** One page in the New Game window for the choices that make a game easy or hard: B-310, [issue 264](https://github.com/mrchriswanderson/pioneer/issues/264).
**What this is not:** code, or a promise. Everything is **(Proposed)** unless it names Chris.

> **What Chris said (2026-12-30),** when he chose *Full* life support for the start: "but maybe we make this a config option in the game setup?"
>
> **Decided (form cloud-1230-b0cd):** "Parts that fail" starts with *Hits and crashes*.

| Question | Answer (Proposed) |
| --- | --- |
| **Where is it?** | A new tab "Rules" in the New Game window, beside Summary, crew, ship, location and flight log |
| **What is on it?** | Two lines with three choices each, and three check boxes for the AI (sec. 2) |
| **Where is it kept?** | The first two in the saved game. The one about the AI on this computer (sec. 3) |
| **Can I change it later?** | Yes, at any time, in Options. The AI cannot (sec. 4) |
| **What does an old saved game get?** | Everything off, and one message that says where to switch it on (sec. 5) |
| **When?** | r5, with life support, the first rule that needs it |

## 1. What the window can hold today

Read in the code at `5ac92c9a0`. **Nothing was run in the game.**

| Today | Where | So |
| --- | --- | --- |
| **The window has five tabs** and a list of starts, such as Mars. Each tab is a file of its own | `data/pigui/modules/new-game-window/`, the list in `layout.lua` | A sixth tab is a new file of ours and a few lines in two upstream files, so a [change set](change-sets/README.md) |
| **Many fields are locked** in a normal start. Money and equipment open only with Ctrl held on "New Game", as a custom start | `class.lua`, `ship.lua`, `crew.lua` | The rules must be open for everybody, so they do not follow that lock |
| **Each field can say what a start gives it** | `fromStartVariant` in `game-param.lua` | A start can bring rules of its own later, such as "Stranded" |
| **"Start" makes the game first, then fills it.** Scripts hear `onGameStart` after that | `startGame` in `class.lua`, `src/Pi.cpp:946` | Rules set there are ready when the first script asks |
| **The same window repairs broken saved games** | `class.lua`, `restoreSaveGame` | The tab needs a reader for old saves too, or the repair stops with an error |
| **A script can keep a table in the saved game.** In a save from before the script it may get an empty table | `Serializer:Register`, B-107 | The table needs a version number. Without one, the save is old |
| **Options has a "Game options" page** with autosave and others. Its choices belong to the computer, not to one game | `data/pigui/modules/settings-window.lua` | The place to change rules later, shown only while a game is open |

**Two ways into a game skip the window:** combat practice, and a start from the command line for tests. Both get everything off.

## 2. The page

```
 Summary | Crew | Ship | Location | Flight log | RULES

 Life support        ( ) Off   ( ) Simple   (o) Full
   Food, water and air cost money, and you can run out.
   The escape pod always saves everybody.

 Parts that fail     ( ) Off   (o) Hits and crashes   ( ) Everything
   A hit or a crash can break an engine or the recycler.

 AI Copilot control  [ ] The AI may save and load
                     [x] The AI may pause the game
                     [ ] The AI may go to sleep by itself
   For all games on this computer.

 You can change all of this later: Options, Game options.
```

**Only one sentence stands below each line,** for the choice that is selected. The Summary tab repeats the rules in one line.

| Rule | Choices | At the start | Comes with |
| --- | --- | --- | --- |
| **Life support** ([design](2026-12-30-life-support.md)) | Off, Simple, Full | **Full (Chris)** | r5, B-303 |
| **Parts that fail** ([design](2026-12-30-damage-and-towing.md) sec. 8) | Off, Hits and crashes, Everything | **Hits and crashes (Chris)** | r7, B-290 |
| **AI Copilot control** ([design](2026-12-30-first-officer-in-the-world.md) sec. 2) | Three check boxes (Chris): "The AI may save and load", "The AI may pause the game", and "The AI may go to sleep by itself". **A fourth since 2026-12-31 (Chris):** "The AI may take pictures", built in [cs81](change-sets/cs81-ai-pictures.md) | Pictures: on (Proposed). Pause: on. Save and load, and sleep: off. **All decided (Chris)** | B-289, r4 (Chris). Until this page comes, the boxes are only in Options |

- **A line appears only when its feature is in the game.** In r5 the page may have one or two lines. That is fine.
- **Life support and failing parts meet at the recycler.** One rule each, so that nobody has to guess: **"Parts that fail" decides whether anything breaks,** and from what. "Full" life support adds the recycler and leaks to the things that can break. With failing parts off, the recycler never breaks, also in Full.
- **Not on this page:** anything about pictures, sound, keys or autosave. The rule for a new line: it changes how hard or how strict this game is.

## 3. Where each choice is kept

| Rule | Kept in | Why |
| --- | --- | --- |
| **Life support, parts that fail** | The saved game | Two games can have different rules |
| **AI Copilot control** | `config.ini`, on this computer, as B-289 already proposes | It is about your computer and your saves, not about the world. **If it were in the saved game, a save from somebody else could switch it on** |

**In the code:** one small module of ours, for example `data/modules/GameRules/`, with `GameRules.get('life_support')`. Every script asks it, and nobody keeps a copy. It also tells scripts when a rule changes.

## 4. Changing it later

**Yes, at any time, in both directions.** It is one player's own game, and a choice made before the first flight is a guess.

- **Where:** Options, Game options, under "Rules of this game", only while a game is open.
- **Softer** works at once: *Off* and *Simple* repair the recycler, and *Off* makes the engines fine.
- **Harder** starts fair: with full stores and whole parts.
- **The AI can read the rules but never change them.** It joins the list of things that stay with the player (first officer design, sec. 2.3).
- **In combat practice** the lines are not shown.

## 5. Old saved games

**A rule that a saved game does not know is off.** Nobody loads an old game and finds a clock running.

1. The first time, one message says: "This game was started before life support. You can switch it on in Options, Game options."
2. It comes once, not at each load.
3. The same holds for every later rule: a game started in r5 has "Parts that fail" off when r7 comes, with a message.

**The other choice** is *Simple* for old games: it costs nothing and breaks nothing, but the number can still reach 0 on a long trip. So *Off* is safer.

## 6. Steps

| Step | What | Release (Proposed) | Size |
| --- | --- | --- | --- |
| **1** | The module, the tab with life support, the line in Options, the message for old games | r5, together with B-303 step 1 | Small, scripts only (not tried) |
| **2** | The line for the AI. The boxes are in Options since r4 (B-289) | r5, with step 1 | Small |
| **3** | The line for failing parts | r7, with B-290 | Small |

**Step 1 is done when,** in hidden games: a new game keeps its choice after saving and loading, two games keep different choices, a change in Options works at once, a game saved in r3.1 loads with life support off and shows the message once, and a broken save can still be repaired in the window.

## 7. Decided and still open

| # | Question | Answer |
| --- | --- | --- |
| 1 | **When does the page come?** | **Working assumption, not decided:** r5, with life support |
| 2 | **What do failing parts start with?** | ***Hits and crashes*** (Chris, 2026-12-30, form cloud-1230-b0cd): you always see why something broke |
| 3 | **What do old saved games get?** | **Working assumption, not decided:** *Off*, with one message |

**Not checked:** whether six tabs fit in the window at every text size. A picture from the running game will show it.

## History

| When | What |
| --- | --- |
| 2026-12-31 | A fourth box for the AI: pictures (Chris). |
| 2026-12-31 | The three boxes for the AI come in r4, in Options under "AI Copilot control", and pausing starts on (Chris). This page shows them from r5 (Proposed). |
| 2026-12-31 | The line for the AI becomes two check boxes, one of them for pausing (Chris). |
| 2026-12-30 | Chris: failing parts start with *Hits and crashes*. The release and old saved games are marked as working assumptions. |
| 2026-12-30 | First version, after Chris's answer about life support. |
