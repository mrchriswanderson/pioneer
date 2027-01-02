---
name: cs18-alliances
description: Change set cs18 -- deals with a band of pirates, with terms that the game checks, an end date and a price for breaking them. Read it before you change Alliances.lua or its hooks in Standing.lua, StoryMissions.lua or AIBridge.lua.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-28
---

# cs18: alliances

| | |
| --- | --- |
| **Change set** | cs18 |
| **Work item** | B-079, its second part |
| **Status** | `COMMITTED`, for r3 |
| **Files touched** | Sec. 6 |
| **Related** | [Design](../2026-12-26-pirates-alliances-and-deception.md) sec. 3.2, [cs15](cs15-standing.md) |

## 1. Why

With cs15 a band has an opinion of you. A deal makes something of it: a promise in both directions that the game can check.

## 2. The deals

A deal is made in the area of the band. All numbers are a first version, for Chris to judge.

| Deal | Needs a standing of | Lasts | They | You |
| --- | --- | --- | --- | --- |
| **Free passage** | 10, "Known" | 30 days | Leave you alone: no toll, no attack, also from pirates of a dangerous mission | Pay $500 |
| **Mutual help** | 40, "Friend" | 90 days | Come when you are attacked | Come when they call |
| **A shared enemy** | 40, "Friend" | 90 days | Pay $500 for each destroyed ship of their rivals | Pay no toll to those rivals |

- The terms are shown before the player says Yes. An AI captain always has to ask.
- A deal can be made anew in its last ten days. The new time is added to the old.
- Nobody has a deal with a band while there is a deal against it.

**What breaks a deal:** firing first at one of theirs, destroying one, paying a toll to a shared enemy, or saying so. Then all deals with that band end, the standing
falls by 40, and it falls by 5 with every other band except their rivals. A stray shot at a ship that is helping you breaks nothing.

## 3. Mutual help

**They come:** when a ship hits yours, two or three of theirs arrive 2 to 4 km away and attack it. They are veterans, and raiders turn on them ([cs26](cs26-fight-tuning-2.md)). This happens at most once a day: always in their own area, in
half of the star systems elsewhere, and never in the area of their rivals. A helper leaves below 40% hull, and all leave when no attacker is near. They do not help against the police.

**They call:** in their area, after four of ten arrivals, 5 to 20 minutes later and away from stations. One of theirs is chased by a rival, 70 to 95 km away. Come nearer than
40 km within 15 minutes.

| You | Result |
| --- | --- |
| Come | The two fight, and you may join. When one of them is destroyed or the rival is badly hit: +10 |
| Do not come | The deal of mutual help ends, and -5 |

**The law may see it.** A deal with pirates is a secret, not a crime. When they help you within 100 km of a station or a police ship, the faction's opinion of you falls
by 10, at most once a day.

## 4. Left out

- **A hidden base** where friends can land, and **betrayal** with signs before it. Both are planned for r5.
- **Deals with factions.** Only bands make deals.

## 5. The copilot and the screen

- The tool `pioneer_alliance` looks at the deals, makes one and breaks them. Making and breaking always need the player's Yes, whatever "AI spends" says.
- Before the AI attacks a ship whose band has a deal, the question to the player says that this breaks it.
- "What they think of you" in the window shows the deals that run, and buttons for those that the band would make. The player needs no AI for them.

## 6. The files

| File | Holds |
| --- | --- |
| `data/modules/Alliances/Alliances.lua`, `data/lang/module-alliances/en.json` | The deals |
| `data/modules/Standing/Standing.lua`, `data/lang/module-standing/en.json` | Of cs15. Three hooks and the new reasons |
| `data/modules/StoryMissions/StoryMissions.lua` | Of cs07. A mission's pirate keeps to a deal |
| `data/modules/AIBridge/AIBridge.lua`, `copilot/src/server.ts` | Of cs03. Sec. 5 |
| `data/modules/PolicePatrol/PolicePatrol.lua` | Upstream's. A patrol leaves the player and the helpers alone when they only have the order to attack (B-436) |
| `CustomCodeBuildScripts/tests/lua-names.sh` | Of cs05. Checks the new folder too |

## 7. Tests

In hidden test copies, 2026-12-28:

| Tried | Result |
| --- | --- |
| Ask for deals as a stranger, at 20 and at 60 | None, only passage, all three |
| Buy passage | Yes asked, $500 paid, and the next pirate let us pass |
| Hit by a rival's ship, three times | 1, 2 and 3 ships came |
| The attacker is gone | The helpers left. The shared enemy paid $500 |
| Hit by a ship near a station | 2 ships came, and the Solar Federation went from 0 to -10 |
| A call, and we flew there | They fought. 60 to 70 |
| A call, and we did not come | The deal ended. 60 to 55 |
| Say that we break it | 55 to 15, and -5 with the four other bands |
| Fire first at a friend | All deals ended. 60 to 20, and 5 with the shot itself |
| Pay a rival | The deal against that rival broke. 60 to 20 |
| 100 days later | All deals had run out |
| Save and load | The deals were kept |
| The window | Running deals seen in a screenshot |
| Load a game that was saved with r2, and one with r1 | They run, all opinions are 0, and a toll taker asks. Without the fix (B-107) the r2 game did not start |

**Helped by hand:** the standing, the attackers, their first hits, the destroyed ship, the payment, the calls and the time that passed were made by test commands.

**Seen, to tune with the new turning of ships (cs16):** the helpers are slow to win. In one run the attacker was still there after more than a minute, and they were 80 km away.

**Not tested:** the buttons in the window, a pirate of a mission with a deal, a call that comes by itself, an ally's arrival elsewhere, a real AI captain.

### 7.1 A police patrol after a fight (B-436, [issue 495](https://github.com/mrchriswanderson/pioneer/issues/495))

Every 15 seconds, a patrol without a target attacks the first ship whose autopilot has the order to attack. That was also the player, after a fight that both had won together. Now the patrol leaves out the player and the ships that help the player. Who shoots first near a patrol that has no target is still attacked, as in the original.

The test `police-after-fight`, 2027-01-01, in hidden games:

| Game | After the police chased two pirates, the player has the order to attack a ship 1,000 km away | The player shoots at a peaceful ship |
| --- | --- | --- |
| r3.2 | The police attack the player after 15 s. Nobody had fired | Not reached |
| With the repair | Left alone for 40 s | The police attack the player after 5 s |

**Not tested:** a helper of a band near a patrol, and a whole fight beside the police. **Not changed:** a ship of a friend without a deal, for example one that answers a distress call, can still be attacked. The order of the patrol is still not taken back when its target gives up.

## History

| When | What |
| --- | --- |
| 2027-01-01 | Sec. 7.1: the police leave the player alone after a fight (B-436). |
| 2026-12-28 | First version. |
