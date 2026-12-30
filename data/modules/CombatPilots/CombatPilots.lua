-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs08 -- CustomCodeDoc/change-sets/cs08-scan-and-pilots.md
--
-- Who flies the ships that can fight: from a beginner to an ace. Each ship that a mission or a pirate band sends gets a pilot when
-- it is made. The pilot is saved with the ship, and no sensor shows it: how good they are can only be seen in how they fight.

local Engine = require 'Engine'
local Equipment = require 'Equipment'
local ShipBuilder = require 'modules.MissionUtils.ShipBuilder'

local M = {}

-- Errors in aiming and dodging, read by the combat autopilot (src/ShipAICmd.cpp). 0.5 is every pilot of upstream's game.
-- 'easy' and 'hard': how many of 100 pilots are like this in the weakest and in the strongest ships
M.levels = {
	{ id = 'beginner', aim = 1.2, dodge = 1.1, easy = 50, hard = 10 },
	{ id = 'regular', aim = 0.5, dodge = 0.5, easy = 40, hard = 40 },
	{ id = 'veteran', aim = 0.3, dodge = 0.3, easy = 8, hard = 35 },
	{ id = 'ace', aim = 0.12, dodge = 0.1, easy = 2, hard = 15 },
}

local EASY_THREAT, HARD_THREAT = 10, 70  -- the game's own number for how dangerous a ship is

function M.assign(ship, id)
	for _, level in ipairs(M.levels) do
		if level.id == id then
			ship:setprop('pilot_aim_error', level.aim)
			ship:setprop('pilot_dodge_error', level.dodge)
			return
		end
	end
	error('no such pilot level: ' .. tostring(id))
end

function M.pick(threat)
	local t = math.max(0, math.min(((threat or 40) - EASY_THREAT) / (HARD_THREAT - EASY_THREAT), 1))
	local roll = Engine.rand:Number(100)
	for _, level in ipairs(M.levels) do
		roll = roll - (level.easy + (level.hard - level.easy) * t)
		if roll <= 0 then return level.id end
	end
	return 'regular'
end

-- cs22: a pilot who is better than this becomes one of this level
function M.atMost(ship, id)
	for _, level in ipairs(M.levels) do
		if level.id == id and (ship.pilot_aim_error or 0.5) < level.aim then M.assign(ship, id) end
	end
	return ship
end

-- cs22: for a ship that comes to fight right away. ShipBuilder leaves some without a gun, and every new ship has empty shields, which
-- need four minutes. This one gets the smallest gun if it has none, and full shields.
function M.ready(ship)
	local set = ship:GetComponent('EquipSet')
	if #set:GetInstalledOfType('weapon') == 0 then
		local gun = Equipment.Get('laser.pulsecannon_1mw'):Instance()
		local slot = set:GetFreeSlotForEquip(gun)
		if slot then set:Install(gun, slot); ship:UpdateEquipStats() end
	end
	ship:SetShieldsPercent(100)
	return ship
end

-- Every module makes its fighters with one of these. They are called through the table, so this reaches all of them
-- and no file of upstream has to change. The threat is the third argument, and the first one of MakeShipAroundStar is the template.
for name, at in pairs { MakeShipNear = 2, MakeShipOrbit = 2, MakeShipLanded = 2, MakeShipDocked = 2, MakeShipAroundStar = 1 } do
	local make = ShipBuilder[name]
	ShipBuilder[name] = function(...)
		local ship, args = make(...), { ... }
		if ship then
			local template, threat = args[at], args[at + 1]
			-- the police train their pilots
			M.assign(ship, template and template.role == 'police' and 'regular' or M.pick(threat))
		end
		return ship
	end
end

return M

--====================================================================================\
-- Change Log (oldest first; add new entries at the end)
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
-- 2026-12-26 - cs08: First version: pilots with different skill.
-- 2026-12-28 - cs22: A ship that comes to fight has a gun and full shields.
-- 2026-12-28 - cs22: atMost: a limit for the skill of a pilot.
--------------------------------------------------------------------------------------/
