---
name: cs33-distress-call
description: Change set cs33 -- the design of the distress call. A ship without fuel calls for help, and a station, a trader or a friendly band brings hydrogen for a price. Read it before you change DistressCall.lua.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-29
---

# cs33: the distress call

| | |
| --- | --- |
| **Change set** | cs33 |
| **Work item** | B-160 |
| **Status** | `LIVE-VERIFIED` in hidden games, for r3.1. Not yet tried with a real AI |
| **Touches** | Nothing of upstream's |
| **Files of ours** | `data/modules/DistressCall/DistressCall.lua`, `data/lang/module-distresscall/en.json`, `CustomCodeBuildScripts/tests/distress-call.sh`, and small additions to `data/modules/AIBridge/AIBridge.lua`, `copilot/src/server.ts` and `business-brain/work/ship-care.md` |
| **Related** | [The escape pod](cs29-escape-pod.md), [standing](cs15-standing.md), [alliances](cs18-alliances.md), [the toll taker](cs11-danger-on-the-way.md) |

## 1. Why

A ship that runs dry drifts forever and can call nobody. Only an older saved game helps. Chris was asked "Should I build a distress call for ships without fuel, for r3.1?" and
said yes (2026-12-29, form cloud-1229-70c8). **All details below are Claude's choices, for Chris to judge.**

## 2. When it is offered

The ship is not docked, not in hyperspace and not in combat practice, and one of these is true:

- **The main tank is below 5%.** The check before a launch uses the same limit.
- **The hyperdrive cannot reach any star with a station, and this system has none.** The ship is then stranded, also with a full main tank.

Whoever has hydrogen in the hold is told to pump it into the tank first (Ship information, the page with the cargo).

## 3. What happens

1. **Call.** A small window offers it, and **Not now** makes it a single button. It costs nothing. It names the danger that pirates hear it too: low, middle or high.
2. **Answers** come by radio, at the speed of light: from a station as far away as the Earth is from the Sun, after about 17 minutes.
3. **Choose.** Each answer has a price and a time. The player picks one, or none.
4. **Wait.** Time can be sped up. It goes back to 1x when the ship arrives.
5. **Help.** The ship comes from 4 to 5 km away, fills the main tank to half, and leaves. The player pays then, not before. Near the ground or in an atmosphere it happens by message only,
   as with the escape pod.

In a system without a station, the helper also fills the hyperdrive, or the ship would still be stranded.

## 4. Who answers

| Who | When | Price | Time |
| --- | --- | --- | --- |
| **The nearest station** | Always, when the system has one | $150 and three times the price of the fuel. Half of that for a friend of the faction that rules here, twice for an enemy | The flight from there at 1.5 g, and 10 minutes to get ready. About 2.4 days for the distance from the Earth to the Sun |
| **A passing trader** | Half of the time where people live, but not when the law here thinks badly of us. **Always where there is no station** | Twice that of a station | A quarter to three quarters of the station's time. Without a station, 1 to 5 days, and the answer itself takes 1 to 12 hours |
| **The band of this place** | Known: half of the time. A friend, or with a deal: always | Friends: nothing. Known: as a station | As a trader |

**Nobody is left behind for money.** Who has less than the price pays what they have. Otherwise a player without money would be stuck, as before.

## 5. Pirates hear it too

The chance is the lawlessness of the system, from 5% to 60%. Without people it is 20%. It is half as much again for an enemy of the band, up to 90%. It is zero for a friend, for a known captain
and with a deal. The pirate comes 20 minutes to 4 hours after the call, so fast help can be there first.

It is a toll taker (cs11): it wants a part of the cargo and leaves with it, or at once when the hold is empty. An enemy of the band is attacked. Who loses the ship has the escape pod.

## 6. The AI copilot

- `status` has `distress` when a call is possible or running. The AI's wait ends when the tank is nearly empty, for each answer, and when the help arrives.
- The tool `pioneer_distress`: `look`, `call`, `accept` and `call_off`.
- **`call` and `accept` ask the player**, whatever "AI spends" says: the first brings danger, the second costs money. Neither needs the permission to fly. Only in full autonomy
  ([cs36](cs36-full-autonomy.md)) the AI decides by itself, as everywhere.

## 7. Left out of this first version

- Help for other ships that call. The game has rescue missions for that.
- Damage, an empty hyperdrive where a station exists, or no crew. Only fuel counts.
- Opinions: being helped changes no standing, and calling off costs nothing.
- A call to other star systems. How messages travel between stars is B-158.

## 8. Tests

**2026-12-29, without the game,** because Chris was flying on the same Mac:

- `DistressCall.lua` ran in the game's own Lua with stand-ins for the engine: a station, a trader, a friendly band, a pirate, an enemy, a system without a station, a ship on the ground, too little
  money, hydrogen in the hold, calling off, save and load, and a saved game from before this script. All went as designed.
- `lua-names`, `verify-fork.sh` and the copilot's own tests pass.

**2026-12-29, in hidden games,** with `CustomCodeBuildScripts/tests/distress-call.sh`. It plays eight parts, and all go as designed:

| Part | Seen |
| --- | --- |
| A station answers | Its ship appears 4 to 5 km away and comes alongside. The tank goes from 2% to 50%, for $179 |
| A saved game | Help that was on its way still comes after loading |
| Too little money | A player with $10 pays $10 |
| A system without a station | A trader comes, and fills the main tank and the hyperdrive |
| A pirate hears the call | It comes and asks for cargo |
| The ship is lost while help is on its way | The call ends, and the pod cannot call. The rescue works as always |
| Hydrogen in the hold, and combat practice | No call |

The test moves the answers and the arrival forward, because the game limits fast time near a planet. The real waiting times are only calculated.

**Also in a hidden game:** the four states of the window, in pictures at 1280 x 720, and the copilot's commands `look`, `call` and `accept` over the web API, with the player's "Yes, do it".

**Not checked:** a real AI that uses the tool, a friendly band and an enemy in a running game, and the window at other screen sizes.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version. |
| 2026-12-29 | Tested in hidden games. |
