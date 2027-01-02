---
name: cs98-abandon-and-black-box
description: Change set cs98 -- the player can leave a whole ship in the escape pod, and a black box records every contact and hit with speed, side, damage and who was flying. Read it before you change the escape pod, the player's collisions and damage in Player.cpp, a mission with something on board, or the kinds of entries in the Log Book.
metadata:
  status: draft -- that the pod is always an option, and the black box, are decided by Chris; the details are a proposal
  owner: Chris
  written: 2027-01-01
---

# cs98: abandon ship, and the black box

| | |
| --- | --- |
| **Change set** | cs98 |
| **Work item** | B-304, [issue 254](https://github.com/mrchriswanderson/pioneer/issues/254). B-397, [issue 422](https://github.com/mrchriswanderson/pioneer/issues/422). For r4 |
| **Status** | `LIVE-VERIFIED` in hidden games, 2027-01-01. Not tested by hand |
| **Needs** | [cs19](cs19-log-book.md), [cs29](cs29-escape-pod.md), [cs33](cs33-distress-call.md), [cs74](cs74-flight-recorder.md), [cs95](cs95-radio-and-notices.md) |
| **Touches** | `src/Player.cpp`, `src/Player.h`, `src/Ship.cpp`, `src/Ship.h`, `src/Space.cpp`, `src/Missile.cpp`, `src/lua/LuaPlayer.cpp`, `data/pigui/modules/info-view/01-ship-info.lua`, `data/pigui/modules/info-view/06-flightlog.lua`, and the missions `CargoRun.lua`, `Taxi.lua`, `FindPerson.lua`, `Scoop.lua`, `SearchRescue.lua` |
| **Files of ours** | `data/libs/ShipLoss.lua`, `data/modules/BlackBox/BlackBox.lua`, `data/lang/module-blackbox/en.json`, `data/modules/EscapePod/EscapePod.lua`, `data/modules/LogBook/Messages.lua`, `CustomCodeBuildScripts/tests/abandon-ship.sh`, `CustomCodeBuildScripts/tests/black-box.sh`, and small additions to the distress call, the story missions, the copilot and its tools |

## 1. Abandon ship (B-304)

Chris, 2026-12-30: "We always have an escape pod option." Until now the pod started only when the hull was lost, so a player who could not get away had to crash the ship.

- **The button "Abandon ship"** is at the top of the ship's own page, and in the window of the distress call. It has no key, so that nobody presses it by accident.
- **It asks first.** The question names the ship, the cargo, the missions that end and the crew that has to leave, says what is kept, and that there is no way back. "Stay on board" is already chosen, and Escape does the same.
- **The game is saved just before,** as `_before_pod`. It is in the list of saved games with the automatic ones. When saving fails, the question says why, and a second press leaves without it.
- **The ship does not explode.** It stays behind as it was, empty, with its cargo, its color and its damage. On the radar it is "AB-1234, abandoned". It is gone when the player leaves the system. Its equipment is not kept: nobody can board it yet.
- **After that it goes on as in cs29:** a ship picks up the pod, and a simple ship waits at a station.
- **No button** at a station, during a jump, in combat practice, and in the pod.

**The AI copilot can only suggest it:** `pioneer_distress` with `suggest_pod` and a reason opens the same question with its words. Only the player's click leaves the ship, also in full autonomy. After "Stay on board" it cannot ask again for 5 minutes.

**To watch:** a player with an empty simple ship gets a full one for free. That was possible before, by crashing the ship.

## 2. The black box (B-397)

Chris, 2026-12-31: "Do we have a black box that records hits?"

Every contact and every hit has an entry, also without damage: date, place, what it was, the speed of the blow, where on the ship, the damage to the shields and the hull, who was flying, and the speed of time.

- **One entry for what belongs together:** a long scrape, or a burst of shots from one ship. It has the hardest blow, the sum of the damage and how long it took.
- **In the Log Book** it is a kind of its own, "Black box", with a check box. It is on from the start.
- **The AI copilot** reads it with `pioneer_log`, `show: black_box`.
- **It is in the saved game and survives the ship.** So does the last minute of the flight recorder before a loss, for the last three ships: `show: last_minute` has the newest as a table.
- **200 entries.** Over that, the oldest one without damage to the hull goes first.
- **Not recorded:** docking, a touch of the ground at less than 5 m/s, cargo that the scoop catches, combat practice, and what hits the pod.

## 3. How

- **`Player::OnCollision`, `OnDamage` and `DoDamage`** compare the shields and the hull before and after each blow, and send `onPlayerBlow` (ship, by, kind, speed, side, shields lost, hull lost). `by` is the ship itself when nobody did it, as with heat: an event drops an empty value in the middle, and the others would move up. The kinds are `bump`, `ground`, `shot`, `missile`, `heat` and `pressure`. The old events stay as they are, because many scripts use them.
- **`Space.cpp`** gives the player the place of the contact, which upstream throws away. **`Missile.cpp`** gives the place of the explosion, so the shields also glow on that side.
- **`Player:LaunchEscapePod(type, true)`** leaves the ship whole. The pod is the player's own body, as in cs29, so a twin of the ship is made at the same place (`Ship::MakeEmptyTwin`), and the pod starts above it.
- **`ShipLoss.lua`:** each mission script says once which of its missions end with the ship. The question and the loss use the same function. **A new mission with something on board needs a rule there.**
- **`Messages.source`** in the Log Book mixes other entries in by date.

## 4. What an upstream merge could break

- `Ship::OnCollision` returns true for a docking surface and false for a caught piece of cargo. `Player::OnCollision` relies on that.
- A new mission script of upstream's that carries something has no rule in `ShipLoss.lua`, and none for `onPlayerShipLost` either.

## 5. Tests

`abandon-ship` and `black-box`, in hidden games. Both pass (2027-01-01):

- **Abandon ship:** in orbit at Mars and on its ground. The empty ship had its place, its cargo and its damage, the mission that waits for its cargo went on, and the game saved just before had the ship.
- **The black box:** a bump at 5.9 m/s, shots while the autopilot flew, a missile, and a crash on Mars, each with its side and damage. All were there after the loss and after loading.
- **Found by the test:** heat stopped the game with an error, because an event drops an empty value in the middle. Corrected.
- Also pass: `escape-pod`, `distress-call`, `radio-and-notices`, `message-list`, `gone-ships`, `loose-ore`, `police-after-fight`, `game` and `unit`. `flight-recorder` failed once, because a waiting call ended too early, and then passed twice. The reason is not known.
- **Not tested:** a picture of the question, a loss by heat or pressure alone, the button in the distress call, and a real AI.

## History

| When | What |
| --- | --- |
| 2027-01-01 | First version. |
