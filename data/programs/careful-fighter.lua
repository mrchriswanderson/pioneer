-- Careful fighter: the program that comes with every ship computer. It fights a ship that attacks us, and runs when it is losing.
-- This file is not a part of the game's own scripts. It runs shut in a room, on the computer of the ship. FORK: cs28 -- CustomCodeDoc/change-sets/cs28-ship-computer.md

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
