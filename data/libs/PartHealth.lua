-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs75 -- CustomCodeDoc/change-sets/cs75-repair-parts.md
--
-- The condition of a ship part: 1 is as new. A part is worth its price times its condition, everywhere where something reads its price.
-- It works at any condition: parts that fail come in r7 (B-290).

local PlayerState = require 'PlayerState'
local SpareParts = require 'SpareParts'

local PartHealth = {}

function PartHealth.of(part) return part.condition or 1 end

function PartHealth.set(part, condition)
	part.full_price = part.full_price or part.price
	part.condition = condition < 1 and condition or nil
	part.price = part.full_price * condition
end

-- What can be damaged. Thrusters and hyperdrives come with the failing engines (r7), cabins and cargo racks are rooms
function PartHealth.canBreak(part)
	return not SpareParts.never(part) and not (part.capabilities or {}).hyperclass and (part.price or 0) > 0
end

-- The damaged parts of the player's ship, in their places and in the hold, the worst first: a list of { part =, slot = }
function PartHealth.damaged(ship)
	local set, out = ship:GetComponent('EquipSet'), {}
	for id, part in pairs(set.installed) do
		if PartHealth.of(part) < 1 then out[#out + 1] = { part = part, slot = type(id) == 'string' and set:GetSlotHandle(id) or nil } end
	end
	for _, part in ipairs(ship:GetComponent('CargoManager'):GetParts()) do
		if PartHealth.of(part) < 1 then out[#out + 1] = { part = part } end
	end
	table.sort(out, function(a, b)
		local x, y = PartHealth.of(a.part), PartHealth.of(b.part)
		if x ~= y then return x < y end
		return a.part:GetName() < b.part:GetName()
	end)
	return out
end

-- The tech level that repairs a part: one below the level that makes it
function PartHealth.level(part) return math.max(1, SpareParts.level(part.tech_level or 1) - 1) end

-- What a yard asks to make a part as new, or nil when its level is too low
function PartHealth.yardCost(station, part)
	if SpareParts.level(station.techLevel) < PartHealth.level(part) then return nil end
	return (part.full_price or part.price) * (1 - PartHealth.of(part))
end

function PartHealth.yardRepair(station, part)
	local cost = PartHealth.yardCost(station, part)
	if not cost or cost <= 0 or PlayerState.GetMoney() < cost then return false end
	PlayerState.AddMoney(-cost)
	PartHealth.set(part, 1)
	return true
end

return PartHealth
