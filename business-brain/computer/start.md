---
name: computer-start
description: Writing a program for the ship computer in Pioneer -- what it is, the shortest one that works, how to try it, and how to make it better after a fight. Read it before the first program.
metadata:
  status: draft -- every program in it is tested; no AI has worked with it yet
  owner: Chris
  written: 2026-12-29
---

# Programs for the ship computer

**You are too slow to fly a fight. A program is not.** You need seconds for an answer, and a fight can be over in twenty. So you write down what the ship shall do, and the computer does it within two seconds of a change.
It decides: attack, run away, stop, or jam a missile. The game's autopilot does the turning and the shooting.

**It works only in combat practice yet.** Nothing is at stake there, so try things.

## 1. The shortest program

```lua
function look()
  for _, t in ipairs(tracks) do
    if t.hostile and memory.target ~= t.id then
      memory.target = t.id
      order.attack(t.id, 'it attacked us')
      return
    end
  end
end
```

- **The game calls `look()` after each look of the radar,** once a second with the plain radar, up to four times a second with a combat radar. It runs to its end. It cannot wait or sleep.
- **`ship` and `tracks` hold what the sensors know,** and they are already a little old. All words are on the page `computer/words`.
- **Only `memory` stays** from one look to the next. This program notes its target there, because an order goes on by itself. Do not send the same one at each look.
- **Give each order a reason,** as short as this one. The player reads it in the game, and you read it in the log.

## 2. How to work

1. `pioneer_computer` with `show`, and `with_text`: read the program that is in the computer now.
2. Write yours, and send it with `check`. It tries nine situations in a row, such as "a missile comes" and "our shields are gone", and lists the orders for each. Nothing in the game changes.
3. `load` it, with a name and one sentence for the player. If the check finds a mistake, nothing is loaded.
4. **The player starts the computer** with **Let the computer fly**. Ask them once. It stays on for the next fights.
5. `pioneer_practice` starts a fight. Then `pioneer_wait`: do not disturb the fight.
6. `log` shows each decision with its delay, what the program had seen and what was true by then. Change one thing, and load it again.

**One fight proves little.** Chance decides much. Fly at least five before you tell the player that a program is better, and say how many they were.

## 3. During a fight

You may load a better program in the middle of a fight. It needs one second for each KB of text. The old one flies until then, the ship goes on with its last order, and the new one starts with an empty `memory`. So the first look of your
program must work without knowing what happened before.

## 4. What makes a program good

- **It is short.** Each instruction costs time: the first computer does 200 in a second. Comments cost no time and no memory, only loading time.
- **It reads few ships.** Each one costs time at the port. `port.tracks = 1` is enough against one enemy.
- **It thinks ahead.** What you read is up to two seconds old when the order arrives. At 20% shields, two seconds are often too late.
- **It knows when running makes sense.** A ship that is as fast as yours, with a better gun, catches you: turning away costs you your own shots. In 100 test fights for each rule, running earlier did not save more ships against
  the strong pirate than fighting on.

More programs are on the page `computer/examples`.

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version. |
