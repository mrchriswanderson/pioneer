---
name: computer-examples
description: Three programs for the ship computer that work, to learn from and to change -- the one that comes with the ship, one that takes the weakest enemy first, and one that never runs.
metadata:
  status: draft -- a test runs each of them; only the first one was flown
  owner: Chris
  written: 2026-12-29
---

# Programs to learn from

## 1. Careful fighter, the program that comes with the ship

It attacks the nearest ship that has hit us, and runs when the hull is low **and** the enemy is better off.

```lua
local HULL = 70    -- above this percentage of the hull it always goes on
local BEHIND = 30  -- how much worse off than the enemy we may be, in points of shields and hull together

memory.mode = memory.mode or 'watch'

local function nearest()
  local best
  for _, t in ipairs(tracks) do
    if t.hostile and t.distance and (not best or t.distance < best.distance) then best = t end
  end
  return best
end

local function losing(enemy)
  if not enemy.hull then return ship.hull < 50 end  -- no scanner on board
  return ship.hull < HULL and (ship.shields or 0) + ship.hull < (enemy.shields or 0) + enemy.hull - BEHIND
end

function look()
  if ship.missile_near then order.ecm('a missile comes') end
  local enemy = nearest()
  if not enemy then
    memory.mode, memory.target = 'watch', nil
  elseif memory.mode ~= 'run' and losing(enemy) then
    memory.mode = 'run'
    order.escape('hull ' .. ship.hull .. '%, and the enemy is better off')
  elseif memory.mode ~= 'run' and ship.attacked and memory.target ~= enemy.id then
    memory.mode, memory.target = 'fight', enemy.id
    order.attack(enemy.id, 'the nearest attacker')
  end
end
```

## 2. The weakest first

Against several small ships it is good to have fewer guns against you soon. It changes its target only when another ship is much weaker, because turning around costs shots.

```lua
port.tracks = 4

local function strength(t) return (t.shields or 0) + (t.hull or 100) end

function look()
  if ship.missile_near then order.ecm('a missile comes') end
  local weakest, current
  for _, t in ipairs(tracks) do
    if t.hostile then
      if not weakest or strength(t) < strength(weakest) then weakest = t end
      if t.id == memory.target then current = t end
    end
  end
  if weakest and (not current or strength(weakest) < strength(current) - 40) then
    memory.target = weakest.id
    order.attack(weakest.id, 'the weakest one')
  end
end
```

## 3. To the end

It never runs. It reads one ship only, so it reacts fast.

```lua
port.tracks = 1

function look()
  if ship.missile_near then order.ecm('a missile comes') end
  local t = tracks[1]
  if t and t.hostile and t.id ~= memory.target then
    memory.target = t.id
    order.attack(t.id, 'one enemy, one target')
  end
end
```

## History

| When | What |
| --- | --- |
| 2026-12-29 | First version. |
