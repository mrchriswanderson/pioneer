---
name: computer-words
description: Every word that a program of the ship computer can use -- readings with their units, orders, memory, the parts of Lua that are there, the limits, and what the messages of the check mean.
metadata:
  status: draft -- a test compares the lists with the game
  owner: Chris
  written: 2026-12-29
---

# The words of a program

The language is Lua 5.2, with only the words on this page.

## 1. What the program reads

**A value that no sensor gives is `nil`.** Check for it, or the look fails.

| `ship` | What | `nil` when |
| --- | --- | --- |
| `ship.hull` | 0 to 100 percent | |
| `ship.shields` | 0 to 100 percent | The ship has no shields |
| `ship.fuel` | 0 to 100 percent of the main tank | |
| `ship.attacked` | `true` when a ship that has hit us is still there | |
| `ship.missile_near` | `true` when a missile comes nearer and ECM can reach it | |
| `ship.time` | Seconds since the game began, for measuring a time | |

`tracks` is a list of ships within 100 km. Those that have hit us come first, then the nearest.

| In each track | What | `nil` when |
| --- | --- | --- |
| `id` | Its handle, such as `'ship:3'` | |
| `hostile` | `true` when it has hit us. You can attack only these | |
| `kind` | Its type, as it reports it | |
| `distance` | Meters | |
| `closing` | Meters in a second. More than 0: it comes nearer | |
| `bearing` | Degrees from our nose: 0 is ahead, 180 is behind | |
| `hull`, `shields` | Percent, as it reports them | Our ship has no target scanner. `shields` also when it has none |
| `error` | How wrong the distance can be. Always 0 with today's radar | |
| `age` | How old this is, in seconds, when the program begins to think. The order arrives later still | |

## 2. What the program orders

At most 4 orders in one look. The last text of each is the reason. It costs no time.

| Order | What happens |
| --- | --- |
| `order.attack(id, why)` | The combat autopilot fights this ship until it is destroyed. Refused when the ship has not hit us, when it is the police, or near a station |
| `order.escape(why)` | The ship runs to the nearest station. It does not shoot any more |
| `order.hold(why)` | The autopilot stops, and the ship drifts |
| `order.ecm(why)` | Destroys guided missiles that are near. It has to charge again, so ask at each look while `missile_near` is true |
| `order.tell(text)` | Puts a line into the window and the log. Useful to find a mistake |

## 3. What it keeps

- **`memory`** is a table for numbers, texts, `true`, `false`, and tables of them. A new program begins with an empty one.
- **`port.tracks`** is how many ships the next look reads: 0 to 10, and 3 if you say nothing.

## 4. From Lua

`if`, `for`, `while`, `repeat`, functions, tables, `..` and `#` work as always.

| Group | Words |
| --- | --- |
| Alone | `ipairs`, `pairs`, `type`, `tostring`, `tonumber` |
| Numbers | `math.abs`, `math.atan2`, `math.ceil`, `math.cos`, `math.floor`, `math.huge`, `math.max`, `math.min`, `math.pi`, `math.sin`, `math.sqrt` |
| Lists | `table.insert`, `table.remove` |

**Not there:** `string`, `print`, `pcall`, `error`, `require`, `os`, `io`, `coroutine`, metatables, chance (`math.random`), and everything of the game. `pairs` goes in a fixed order: numbers, texts, `false`, `true`.

## 5. The limits of the first computer

| | |
| --- | --- |
| Memory | 4 KB for the program and what it keeps |
| Steps | 200 in a second. A look with more than 2,000 is stopped |
| Text | 16 KB. A single text in the program: about 1,000 characters |

A look takes this long: up to 1.0 s until the radar looks (0.5 s with a fast radar, 0.25 s with a combat radar), 0.08 s to read our ship and 0.08 s for each track, the steps, and 0.2 s for an order. `reacts_within_s` in the check is the sum with up to three ships.

## 6. Messages

| Message | What to do |
| --- | --- |
| `attempt to compare number with nil`, `attempt to perform arithmetic on field 'shields' (a nil value)` | A value was `nil`. Write `(ship.shields or 0)` |
| `attempt to call global 'print' (a nil value)` | The word is not there. For messages use `order.tell` |
| `there is no function look()` | It must be global: `function look()`, not `local function look()` |
| `too many steps` | A loop that does not end, or far too much work |
| `the program and what it keeps need more memory than the computer has` | Shorten it, or keep less in `memory` |
| `more than 4 orders in one look` | Decide first, then give one order |
| `order.attack needs the id of a track` | Give `t.id`, not `t` |

A failed look gives no order, and the next one starts normally. After three in a row the computer switches itself off, and you are told.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version. |
