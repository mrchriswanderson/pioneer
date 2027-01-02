---
name: cs14-mask
description: Change set cs14 -- the mask, a device with which a ship looks stronger or weaker to a scan than it is, for the player and for pirates. Read it before you change Masks.lua, Scan.lua or the data panel on the screen.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-28
---

# cs14: the mask

| | |
| --- | --- |
| **Change set** | cs14 |
| **Work item** | B-077 |
| **Status** | `COMMITTED`, for r3 |
| **Files touched** | Sec. 6 |
| **Related** | [Design](../2026-12-26-pirates-alliances-and-deception.md) sec. 4 to 6, [cs08](cs08-scan-and-pilots.md), [cs12](cs12-pirate-types.md) |

## 1. Why

Chris: it is fair to deceive with technology, for both sides, and better technology sees through it. This is the first such device. The numbers are a first version.

## 2. The device

| | |
| --- | --- |
| **What** | "Mask", 4,000 credits, 1 t, one utility place, tech level 8. Legal |
| **Lion** | A scan shows full hull and shields, and about twice the guns and shield generators. Your real shields fill at half speed while it is on |
| **Lamb** | A scan shows no guns, no shields and no missiles. Your first shot that hits ends it |
| **It cannot fake** | The type of ship, its mass, how it flies, and what its shots do |

## 3. Who sees through it

There are no dice. Three things add up to the **look**, and the simple mask has the strength 2:

| Adds | How much |
| --- | --- |
| The scanner | 1 for the target scanner, 2 for the advanced one |
| Closer than 10 km | 1 |
| 20 seconds of watching, without a pause of more than a minute | 1 |

| The look is | The scan shows |
| --- | --- |
| Less than 2 | False values, no warning |
| 2 | False values, and "Does not add up". The chance to win then gets a wide range, in which the false values count 70% ([cs22](cs22-fight-tuning.md)) |
| 3 or more | The truth, and "Wears a mask" |

- A target scanner cannot see guns and shields. But a "lion" shines so brightly that it guesses them as strong, without being sure (cs22).
- A captain who has seen through a mask is not fooled by it again. The same holds for a ship that was scanned before it put its mask on.
- **The same function serves both sides.** `Scan.report` takes the ship that looks. The scavenger has a target scanner, raiders have an advanced one.
- After a fight you learn the truth: "PIRATE 1 wore a mask that made it look stronger. It really had 1MW pulse cannon, and no shield".

## 4. Pirates

- About one pirate in ten wears one, and up to one in five where there is no law. Weak ones play the lion, strong ones the lamb.
- **Raiders decide in a new way** (cs12): the first one asks how two, three or four ships like its own would do. The smallest group with a chance of 60% comes. When four
  have less than 50%, none comes ([cs22](cs22-fight-tuning.md)). Before this, a stronger look only brought more of them.
- A pirate without a gun no longer becomes a scavenger or a raider. The test found one that could.

## 5. The screen and the copilot

- The panel on the screen reads the same report, and has one more row: "As reported", "Does not add up" or "Wears a mask".
- `scan` gives the AI captain a `mask` warning at the same moments, and the number of places its type has for guns and devices. The game says no more than that: to compare is the captain's work.
- `fight` with the action `mask` sets our own. **The player is asked before "lamb"**, because it invites pirates, but not in combat practice. The window has a list to set it by hand.
- Two practice fights: `stranger`, one of three ships by chance (honest, lion or lamb), and `mask`, the scavenger with a mask on board of your damaged ship.

## 6. The files

| File | Holds |
| --- | --- |
| `data/pigui/modules/object-data.lua` | Of [cs96](cs96-data-panel.md), before it `target-scanner.lua` of upstream. The panel reads the report |
| `data/modules/Masks/Masks.lua`, `data/lang/module-masks/en.json` | The device, its cost, the pirates who wear one |
| `data/modules/AIBridge/Scan.lua` | Of cs08. Look against mask, the false values, the truth after a fight |
| `data/modules/PirateTypes/PirateTypes.lua` | Of cs12. Sec. 4 |
| `data/modules/AIBridge/AIBridge.lua`, `data/modules/AIBridge/Practice.lua`, `copilot/src/server.ts` | Of cs03. Sec. 5 |

## 7. Tests

In hidden test copies, 2026-12-28:

| Tried | Result |
| --- | --- |
| Hull at 50%, lion on, a scavenger 20 km away | It saw full hull and shields and followed. It attacked only when it had come close enough to see through the mask. Without a mask it attacks after 45 s |
| An enemy with a lion, 14 km away, target scanner | First a chance of 52%, then after 20 s of watching "Does not add up" and 38 to 93%. The enemy was weak |
| An enemy with a lamb, 14 km away | First 98%, then "Does not add up" and 16 to 98%. It was seen through closer than 10 km, and showed 44 to 98% |
| The end of a fight with a masked enemy | The sentence of sec. 3 came. The enemy was removed by a test command |
| Shields with the lion on | They filled 0.20% per second, and 0.40% with it off |
| Save and load with the lion on | The setting and the slower shields were kept. Off gave the full speed back |
| Buying one at a station | The game asked the player, and the mask was installed. The stock was set by a test command, because Mars High is of tech level 6 |
| Lion set while docked, then undocked | The shields filled slowly only after leaving |
| "Lamb" outside practice | The player was asked first |
| 200 pirates made in two systems | 16 with a mask near the Sun (law 0.01), 36 in Gliese 667 (law 0.98) |
| A raider against the same ship | Mask off: two came. Lion: three came |
| "Lamb" on, and a hit on the scavenger (test command) | The mask went off, and the player was told |
| With the watch for unknown ships (B-092), 10x time, lion on, radar | At 99.8 km time went to 1x and the AI was told. After a scan and 10x again, the scavenger followed at 39 km, then gave up by itself |
| The panel on the screen | The new row fits. Seen in a screenshot |

**Not tested:** a real AI captain with a mask, a masked pirate met on a real journey, and a lion that keeps raiders away altogether.

**Good to know:** the watch reports each ship once. When the AI calls a ship harmless and speeds time up, a follower wakes the AI again, but time does not slow down until the attack.

## History

| When | What |
| --- | --- |
| 2027-01-01 | The panel is the one of [cs96](cs96-data-panel.md). |
| 2026-12-28 | First version. |
