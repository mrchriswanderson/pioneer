---
name: testing
description: How to run all tests on a Mac with one command, what each one checks, and how to add one.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-25
---

# The test suite

**What this is.** One command that builds the game on a Mac and runs all tests. **What this is not:** a replacement for playing. A green
run does not say that the game looks right.

## 1. Run it

```bash
CustomCodeBuildScripts/test-mac.sh
```

Expected at the end: `Total: 0 FAIL, 52 PASS`, with one PASS for each script in `CustomCodeBuildScripts/tests/`. For one test, name it:
`CustomCodeBuildScripts/test-mac.sh --no-build renderer`.

**The tests run one after the other**, so that somebody can play meanwhile. All of them take about one and a half hours, and each result shows as soon as it is known.
`--jobs 4` runs up to four at the same time. Use it only on a Mac that nobody is using: slow games can reach their limits, and then a test fails only because of the load.

| Test | Checks | Limit |
| --- | --- | --- |
| `unit` | The unit tests in `src/test/`, ten times, because an error between threads shows only now and then | 120 s |
| `renderer` | Near objects cover far objects, drawn by the Mac's graphics driver | 30 s |
| `game` | The game starts at Cydonia, runs ten seconds and quits, without an unknown error, and the log of the game before is kept | 90 s |
| `fork` | Our changes to upstream's files are all there: `verify-fork.sh` | 30 s |
| `quit-in-jump` | The game quits in the middle of a jump to another star, without an error | 90 s |
| `autosave` | The game saves at docking, on the way and at the end when nobody chose, and saves nothing when autosave is off | 90 s |
| `escape-pod` | A lost ship ends in the escape pod and at a station: in a fight, in a crash, without a station, from old saves. The AI copilot can go on from a paused pod, when it may fly. Combat practice has no pod | 300 s |
| `distress-call` | A ship without fuel gets help and pays: from a station, without a station, with too little money, after loading. A pirate may come. The call ends when the ship is lost. Not in combat practice | 300 s |
| `age` | Everybody has an age, also from a saved game without ages, and keeps it. The screens, the hiring advert and the AI show it. A trip through hyperspace counts | 150 s |
| `mining` | The starter ship with a mining cannon mines a ton on an asteroid without damage, and stops above the ground. A planet and an asteroid with a station are refused | 180 s |
| `mining-ship` | The Heterodon has its name, price, hold and seats, takes the 17 MW mining cannon only on its mount, and mines 10 t on an asteroid without damage | 300 s |
| `loose-ore` | Ore that a miner leaves is remembered, also in a saved game, and the visits take turns: a hold of ore without a shot, then the best goods | 600 s |
| `rock-names` | In a cloud of rocks only the target, the 5 nearest and the 5 nearest valuable ones show their names | 300 s |
| `real-rocks` | Rocks of a mining cannon have the size and the speed that fit their tons, a shot gives several, and the ship fills its hold without damage. `ROCKS_CANNON=17` takes the big cannon | 420 s |
| `rubbish` | Rubbish turns into dust or breaks, what was inside comes out with the right tons, also after loading, the chances are right, and the mining program leaves the place clean | 420 s |
| `mining-height` | Above the uneven ground of Amalthea, the ship keeps its height while it goes after rocks, and leaves one that lies too low | 700 s |
| `ai-rocks` | The AI sees the rocks with tons, size and speed, breaks one and catches one. Wrong requests are refused | 300 s |
| `mined-rocks` | Mined pieces are rocks, one stone for each kind. Cargo from a hold is a box. Both stay the same after saving and loading | 240 s |
| `find-my-ship` | The system map centers on the ship: docked, in orbit, in the flat atlas, when it showed another star, and with the button on the bar at the top of the screen | 90 s |
| `ai-button` | The button with the brain hides and shows the window of the AI copilot on six screens, folded or not, has a mark when the AI has written or asks, and the choice is kept | 90 s |
| `ship-parts` | The AI copilot's orders to sell, buy and swap parts of the ship: the prices, the questions, what is refused, and that the old part comes back when the new one does not go in. The same for a trade of the whole ship. It starts no game: the station and the money are stand-ins | 60 s |
| `ai-radar` | The AI finds ships 50, 5,000 and 900,000 km away, as many as the radar draws, and only near ones without a radar. A far ship cannot be scanned | 120 s |
| `ai-radio` | The AI copilot gets each radio message once, an important one at once, and none about the target. Its list has date, time and place, also after a load. A refused docking ends its wait at once | 240 s |
| `autopilot-says` | The autopilot and the AI copilot land at a port, dock at a station in orbit and fly to a moon. Each asks the station before it answers, and says once what it does, in its own color. The AI hears it, without the lines about a target. `FLIGHTS=1,4` flies only these. Not run yet | 900 s |
| `message-list` | The list of messages shows the date, the place and the time of each message, and its button the number that is not read, also after loading. Opening the list takes the number away | 120 s |
| `data-panel` | A click on each kind of object, on the radar and through the window, shows its lines, with each level of scanner. The system map shows the same. A moved panel keeps its place after a restart | 200 s |
| `calm-map` | The system map shows the path of the clicked ship only, and a clicked ship keeps its icon in front of a planet. With the map's clock stopped while the autopilot flies, the map says so and does not jump, and the button brings it back to now | 120 s |
| `arrival-time` | The autopilot flies to a moon, into an orbit, to a station and to another planet. The time until arrival on the screen is compared with the real one, and the AI reads the same | 240 s |
| `abandon-ship` | The player leaves the ship in the escape pod, in flight and on the ground. The question names what is lost, the AI can only suggest it, the empty ship stays behind with its cargo, and the game saved before has the ship | 300 s |
| `black-box` | A bump, shots, a missile and a crash each have an entry with speed, side, damage and who was flying. They are in the Log Book, and still there after the loss of the ship and after loading | 300 s |
| `radio-and-notices` | Comms has only what somebody says. The notices of the ship float beside it, at most four, and go away. The Log Book has both, also after a load | 150 s |
| `ai-pictures` | The AI gets a picture in flight and of the system map without ships, in the right size. It gets none too soon, with ships on the map, with the settings open, or when the player has switched it off. F12 works, and only the newest 40 stay | 150 s |
| `flight-recorder` | The AI asks how the ship moves: docked, on a trip, and while the ship turns on and on. The warning wakes a call that waits, another call is answered meanwhile, and after damage the last minute is in the log | 150 s |
| `slow-moves` | A heavy ship moves slowly without the autopilot: it holds still in a station that turns, stops before a wall, turns beside it, and leaves through the exit from point to point. The AI does the same over the web server, and wrong orders are refused. Above the ground, and after loading a game that was saved during a move | 600 s |
| `time-back` | The autopilot slows time from 10000x to 1000x, something sets it to 1x, and then 1000x is asked for. It comes back in less than 2 seconds | 400 s |
| `fight-follow` | A Sinonatrix fights a Pumpkinseed that flies off and brakes harder than it can. It follows, and never thrusts backward. When the two come together too fast, it brakes | 240 s |
| `police-after-fight` | A police patrol leaves the player alone after both fought pirates, also when the autopilot still has the order to attack. It attacks a player who shoots at a peaceful ship | 900 s |
| `first-shot` | Whoever destroys a pirate that attacked loses points for the kill only. A first shot at a peaceful one counts once, also when it destroys the ship | 240 s |
| `gone-ships` | Ships that disappear are taken off the lists of our scripts: no warning at saving, and the game loads. A saved game that was damaged before cs47 loads too | 180 s |
| `autopilot-arrival` | The autopilot flies from Amalthea to Thebe at 100x and brakes in time. Time slows down and comes back, and the AI hears it and overrules it | 800 s |
| `leave-station` | The autopilot takes a ship out of the largest kind of station in orbit, through its middle, with 13 kinds of orders, and the hull stays at 100% | 600 s |
| `leave-by-back` | A ship leaves the largest kind of station in orbit at the back of its bay, first with a slow move, and gets an order at once: dock, orbit, fly to, and a second slow move. The hull stays at 100% | 900 s |
| `leave-and-load` | A game that is saved while a ship leaves the largest kind of station in orbit, in the bay, inside, and behind the bay, loads, and the ship still gets out or docks with 100% hull | 400 s |
| `land-from-above` | A ship high above a port comes down and docks with 100% hull: strong gravity for its size without air, hardly any gravity, thin air, about 1 g with air, and a station in orbit. From sideways flight and from an orbit | 1500 s |
| `dock-large-station` | 60 ships of five kinds come from all sides to the two largest stations in orbit and dock by autopilot, one at a time. None strikes the station from outside, and at least 58 dock | 900 s |
| `closed-exit` | A ship is destroyed during its takeoff, and the next one still gets out. A saved game whose exits are all closed frees itself. While a ship really takes off, the next one waits, also after loading. A ship that appears in a used bay stands on its pad | 120 s |
| `gone-cloud` | A hyperspace cloud that is selected on the system map becomes empty, or goes away: the game goes on, and nothing stays selected. The cloud of a ship that left shows its details for two days | 120 s |
| `time-speed` | The speed stands beside the date, its button is light and pulses, both speeds show when time runs slower than asked, and the color and a line say who set it: docked, paused, on the system map and in flight | 90 s |
| `destination` | The flight screen, the system map and the atlas show where the ship goes and who flies: the autopilot to a moon, a port, a station and an orbit, the AI copilot, another target picked in flight, and no target. The speed beside the distance is how fast the distance really changes | 120 s |
| `ship-view` | "Ships and parts" in the main menu draws every ship with each slot chosen, all engines, the landing gear and the tour, and every weapon slot has a place on the hull | 90 s |
| `beam-saves` | A game that is saved while a beam laser fires, with a shot, a missile, an explosion, a loose piece and hyperspace clouds, loads with all of them. One without the values that cs58 added loads too | 180 s |
| `show-in-system-map` | The menu of the system overview shows a planet, a moon, a station and the star in the system map, each with its own icon in the middle, and leaves the target alone | 90 s |
| `copilot-copy` | In the AI copilot window the player's words are green, an order of 4,000 letters reaches the AI whole, "Copy all" copies every message, and the newest one is in sight, but nothing scrolls while text is selected. The clipboard is a stand-in | 90 s |
| `arrow-keys` | The arrow keys turn the outside view and both maps and move the flat overview, as the mouse does. With Shift or Ctrl they zoom. Nothing happens in the cockpit or while the player types. Shift with right or left goes through the views, docked and in flight | 300 s |
| `automatic-run` | After an automatic start the AI may fly only when the box for it is on in the settings. No option of the start switches it on, and a game loaded by hand needs the button again | 150 s |
| `start-options` | The game starts with a saved game by name, or with the newest one, and only once. With a wrong name, a broken or empty file, or no saved game, the main menu stays and says why | 300 s |
| `pioneer-repairs` | The five repairs from Pioneer (cs88): ships stop rolling, leave through the entrance of a station unhurt, keep their guns silent while they only turn, scoop the main tank full, and do not hang above a pad | 2400 s |
| `lua-names` | Our game scripts use no name that nothing defines. The game would close at that line. And none of them has more than 180 local names at once, because Lua allows 200 | 60 s |

- **A test that hangs is stopped at its limit and fails.** So is everything it started.
- **Your own game is safe.** Each test has an empty home folder, so it never sees your settings or saved games. It does not close a
  game that is open.
- **No window and no message box opens.** What a box would say is a line in the log that starts with `BOX`.

## 2. Add a test

- **C++:** add a file `src/test/Test<Name>.cpp`. The next build finds it, and `unit` runs it. Name the file in its change set.
- **Anything else:** add `CustomCodeBuildScripts/tests/<name>.sh`. Copy a short one, such as `tests/renderer.sh`. It must:
  1. have the line `#   Limit: <number> seconds` in its `Notes:`, and be executable;
  2. end with status 0 only when it passed;
  3. use `$ROOT` for the repository, and `$HOME`, an empty folder of its own, for files;
  4. start the game with `HiddenWindow=1`, as `tests/game.sh` does;
  5. not need another test: with `--jobs` they run at the same time, and they can run in any order;
  6. have a line in the table above. A test without a line is not in the catalog.

## 3. When a test fails

The end of its output is shown, and all of it is in `build/test-logs/<test>.log`.

## 4. The runner itself

Tried on 2026-12-25 with stand-ins:

- **The runner:** a test that passes, one that fails, and one that hangs with a second program in the background. The hanging one was
  stopped at its limit, and nothing was left running.
- **The runner again, on 2027-01-01:** the same one after the other, and with `--jobs 3`. A test that failed while its second program still ran: that was stopped too. So was everything after Ctrl-C.
- **`tests/game.sh`:** a game that stops while loading, crashes later, ends with an error status, or reports an unknown OpenGL
  error or a shader error. Each one failed, and a good one passed.

## 5. The full run before a release

1. Take the commit that becomes the release, and build it. Nothing is merged between this run and the release.
2. Run every test of the table: `CustomCodeBuildScripts/test-mac.sh --no-build`

3. **What has to pass: all of them.** A test that fails or reaches its limit holds the release until its cause is known. When the cause is the
   test or the Mac, correct that and repeat the test. A second run that passes without a known cause does not count as an answer.
4. Write the result into [test-results.md](test-results.md): each test, its time, what was repeated and why, and what was not tested.
5. Play the packed game shortly. A green run does not say that the game looks right.

A correction after the full run needs the tests of what it touches again, and that goes into the result too.

## History

| When | What |
| --- | --- |
| 2027-01-01 | `abandon-ship` and `black-box`. |
| 2027-01-01 | `calm-map` and `arrival-time`. |
| 2027-01-01 | `data-panel`. |
| 2027-01-01 | `radio-and-notices`. |
| 2027-01-01 | `message-list`. |
| 2027-01-01 | `autopilot-says`. |
| 2027-01-01 | `fight-follow`. |
| 2027-01-01 | `police-after-fight`. |
| 2027-01-01 | `time-back`. |
| 2027-01-01 | `first-shot`. |
| 2027-01-01 | `slow-moves` turns beside a wall in three bays (B-413), and its limit is 900 seconds. |
| 2027-01-01 | `mining-ship`. |
| 2027-01-01 | `ship-view`. |
| 2027-01-01 | `ai-button`. |
| 2027-01-01 | `pioneer-repairs`. |
| 2027-01-01 | The tests run one after the other, unless you ask for `--jobs` (B-363). |
| 2027-01-01 | `closed-exit`. |
| 2026-12-31 | The full run before a release, and its results in test-results.md. |
| 2026-12-31 | `dock-large-station`. |
| 2026-12-31 | `land-from-above`. |
| 2026-12-31 | `ai-radio`. |
| 2026-12-31 | `mining-height`. |
| 2026-12-31 | `automatic-run`. |
| 2026-12-31 | `start-options`. |
| 2026-12-31 | `copilot-copy`. |
| 2026-12-31 | `ai-pictures`. |
| 2026-12-31 | `arrow-keys`. |
| 2026-12-31 | `leave-and-load`. |
| 2026-12-31 | `leave-by-back`. |
| 2026-12-31 | `leave-station`. |
| 2026-12-30 | `show-in-system-map`. |
| 2026-12-30 | `destination`. |
| 2026-12-30 | `autopilot-arrival`. |
| 2026-12-30 | `rock-names`, `loose-ore`. |
| 2026-12-30 | `mined-rocks`, `real-rocks`, `ai-rocks`, `rubbish`. |
| 2026-12-30 | `mined-rocks`. |
| 2026-12-30 | `beam-saves`. |
| 2026-12-31 | `slow-moves`. |
| 2026-12-30 | `flight-recorder`. |
| 2026-12-30 | `time-speed`. |
| 2026-12-30 | `gone-cloud`. |
| 2026-12-29 | `gone-ships`. |
| 2026-12-29 | `distress-call`. |
| 2026-12-29 | `escape-pod`. |
| 2026-12-29 | `age`. |
| 2026-12-29 | `find-my-ship`. |
| 2026-12-29 | `ship-parts`. |
| 2026-12-29 | `mining`. |
| 2026-12-29 | `ai-radar`. |
| 2026-12-29 | `autosave`. |
| 2026-12-28 | `quit-in-jump`, and `game` checks the log of the game before. |
| 2026-12-26 | `lua-names`. |
| 2026-12-25 | First version. |
