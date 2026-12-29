-- Careful fighter: the program that comes with every ship computer. It fights a ship that attacks us, and runs before it is too late.
-- This file is not a part of the game's own scripts. It runs shut in a room, on the computer of the ship. FORK: cs28 -- CustomCodeDoc/change-sets/cs28-ship-computer.md

local RUN_BELOW = 30  -- percent of the shields

memory.mode = memory.mode or 'watch'

local function nearest()
  local best
  for _, t in ipairs(tracks) do
    if t.hostile and t.distance and (not best or t.distance < best.distance) then best = t end
  end
  return best
end

function look()
  if ship.missile_near then order.ecm('a missile comes') end
  local enemy = nearest()
  if memory.mode == 'run' then
    if not enemy then memory.mode = 'watch' end
  elseif enemy and (ship.shields or 100) < RUN_BELOW then
    memory.mode = 'run'
    order.escape('shields ' .. ship.shields .. '%, below ' .. RUN_BELOW .. '%')
  elseif enemy and ship.hull < 50 then
    memory.mode = 'run'
    order.escape('hull ' .. ship.hull .. '%, below 50%')
  elseif enemy and ship.attacked then
    if memory.mode ~= 'fight' or memory.target ~= enemy.id then
      memory.mode, memory.target = 'fight', enemy.id
      order.attack(enemy.id, 'the nearest attacker')
    end
  end
end
