-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs44 -- CustomCodeDoc/change-sets/cs44-sensor-parts.md
--
-- What the player's ship knows about other ships. Traders, police and the ships of errands say by radio where they are (their
-- transponder is on). Pirates do not: they are known only within the range of our own radar, or when they are close enough to see.
-- This is the ONLY place that decides it. A ship that is not known gets the property 'not_seen', and the engine then leaves it out of
-- the radar screen, the marks in space, the map and the choice of a target. The AI and the ship computer ask here too.

local Equipment = require 'Equipment'
local EquipTypes = require 'modules.Equipment.Types'
require 'modules.Equipment.Internal' -- it makes the radar that is changed here
local Event = require 'Event'
local Game = require 'Game'
local Lang = require 'Lang'
local OutfitRules = require 'modules.MissionUtils.OutfitRules'
local ShipBuilder = require 'modules.MissionUtils.ShipBuilder'
local ShipTemplates = require 'modules.MissionUtils.ShipTemplates'
local Slot = require 'HullConfig'.Slot
local Space = require 'Space'
local Standing = require 'modules.Standing.Standing'
local Timer = require 'Timer'

local l = Lang.GetResource('module-sensors')

local M = {}

-- ---------------------------------------------------------------------------------------------------------------------
-- The parts. Balance, not physics

local RADARS = {               -- meters, and seconds from one look to the next
	['sensor.radar'] = { range = 1e5, every = 1.0 },
	['sensor.radar_fast'] = { range = 1e5, every = 0.5 },
	['sensor.radar_combat'] = { range = 1e5, every = 0.25 },
}
local AMPLIFIED = 1.4
local EYES = 1e4               -- meters. Nearer than this a ship is seen through the window
local KEPT_S = 10              -- seconds. A ship that leaves the range stays on the screen for so long

-- cs46: a pirate sees the player by the same numbers, with the plain radar
M.EYES, M.KEPT_S, M.PLAIN_RANGE = EYES, KEPT_S, RADARS['sensor.radar'].range

local function socket() return Slot:clone { id = 'module', type = 'sensor_module', size = 1, i18n_res = 'module-sensors', i18n_key = 'SOCKET' } end

Equipment.Register('sensor.radar_fast', EquipTypes.SensorType.New {
	l10n_key = 'FAST_RADAR', l10n_resource = 'module-sensors',
	price = 2400, purchasable = true, tech_level = 6,
	slot = { type = 'sensor.radar', size = 1 }, provides_slots = { socket() },
	mass = 1, volume = 1, capabilities = { radar = 1 },
	icon_name = 'equip_radar'
})
Equipment.Register('sensor.radar_combat', EquipTypes.SensorType.New {
	l10n_key = 'COMBAT_RADAR', l10n_resource = 'module-sensors',
	price = 9500, purchasable = true, tech_level = 10,
	slot = { type = 'sensor.radar', size = 1 }, provides_slots = { socket() },
	mass = 1, volume = 1, capabilities = { radar = 1 },
	icon_name = 'equip_radar'
})
Equipment.Register('sensor.amplifier', EquipTypes.SensorType.New {
	l10n_key = 'AMPLIFIER', l10n_resource = 'module-sensors',
	price = 1500, purchasable = true, tech_level = 5,
	slot = { type = 'sensor_module.amplifier', size = 1 },
	mass = 0.1, volume = 0, capabilities = { radar_amplifier = 1 },
	icon_name = 'equip_radar'
})

-- The radar of every ship has a socket too, also the one in an old saved game: its instance reads this from the prototype
Equipment.Get('sensor.radar').provides_slots = { socket() }

-- Other ships keep the plain radar (cs46). Without this line the dice would give them the new ones, which are not measured yet
OutfitRules.DefaultRadar.equip = 'sensor.radar'

-- ---------------------------------------------------------------------------------------------------------------------
-- Our own radar

-- { range, every }, or nil without a radar
function M.radar()
	local set = Game.player and Game.player:GetComponent('EquipSet')
	local part = set and set:GetInstalledOfType('sensor.radar')[1]
	if not part then return nil end
	local r = RADARS[part:GetPrototype().id] or RADARS['sensor.radar']
	return { range = r.range * ((Game.player['radar_amplifier_cap'] or 0) > 0 and AMPLIFIED or 1), every = r.every, name = part:GetName() }
end

-- How far a scan, a fight and the warnings reach, in meters
function M.reach()
	local r = M.radar()
	return r and r.range or EYES
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Who is known, and how

-- Every ship made from one of the game's own pirate templates keeps silent. An errand that makes its enemies from a changed copy sends
-- the player to them, so they stay visible. Wrapped as in CombatPilots.lua
local SILENT = { [ShipTemplates.GenericPirate] = true, [ShipTemplates.StrongPirate] = true, [ShipTemplates.WeakPirate] = true }

local seenAt = setmetatable({}, { __mode = 'k' }) -- when a silent ship was last in range

function M.isSilent(ship) return ship:hasprop('silent') and ship.silent == 1 end

-- cs46: the planet, moon or star that is between two ships, or nil. No radar and no eye sees through it
function M.between(a, b)
	for _, class in ipairs { 'Planet', 'Star' } do
		for _, body in ipairs(Space.GetBodies(class)) do
			local from, to = a:GetPositionRelTo(body), b:GetPositionRelTo(body)
			local way = to - from
			local length = way:dot(way)
			local t = length > 0 and -from:dot(way) / length or 0
			-- a bit smaller than it is, so that a ship in a valley does not count as behind it
			if t > 0 and t < 1 and (from + way * t):length() < 0.99 * body:GetSystemBody().radius then return body end
		end
	end
	return nil
end

-- 'radar', 'eyes', 'friend' (it tells us alone), 'transponder', or nil
function M.how(ship)
	local d, r = Game.player:DistanceTo(ship), M.radar()
	if (r and d < r.range or d < EYES) and not (M.isSilent(ship) and M.between(Game.player, ship)) then return r and d < r.range and 'radar' or 'eyes' end
	if not M.isSilent(ship) then return 'transponder' end
	if Standing.with(ship) == 'friend' then return 'friend' end
	return nil
end

-- cs46: the switch of our own transponder. Off: others know us only by their own radar and eyes. It is saved with the ship
function M.transponderOn() return not M.isSilent(Game.player) end
function M.setTransponder(on) Game.player:setprop('silent', on and 0 or 1) end

function M.isKnown(ship) return not (ship:hasprop('not_seen') and ship.not_seen == 1) end

-- The name for the radar screen. A ship that keeps silent is a warning by itself
function M.label(body, name)
	return body:IsShip() and M.isSilent(body) and name .. ' (' .. l.NO_TRANSPONDER .. ')' or name
end

local function look(ship)
	if ship == Game.player or not M.isSilent(ship) then return end
	if M.how(ship) then seenAt[ship] = Game.time end
	local known = seenAt[ship] ~= nil and Game.time - seenAt[ship] < KEPT_S
	if known == M.isKnown(ship) then return end
	ship:setprop('not_seen', known and 0 or 1) -- a number: the engine gets no other kind from a script
	if known then return end
	local P = Game.player
	if P:GetCombatTarget() == ship then P:SetCombatTarget(nil) end
	if P:GetNavTarget() == ship then P:SetNavTarget(nil) end
end

function M.update()
	if not Game.player or not Game.system then return end
	local r = M.radar()
	Game.player:setprop('radar_every', r and r.every or 1.0) -- cs46: how often our own autopilot looks in a fight
	for _, ship in ipairs(Space.GetBodies('Ship')) do look(ship) end
end

function M.silence(ship)
	ship:setprop('silent', 1)
	if Game.player and Game.system then look(ship) end
end

for name, at in pairs { MakeShipNear = 2, MakeShipOrbit = 2, MakeShipLanded = 2, MakeShipDocked = 2, MakeShipAroundStar = 1 } do
	local make = ShipBuilder[name]
	ShipBuilder[name] = function(...)
		local ship, args = make(...), { ... }
		if ship and SILENT[args[at]] then M.silence(ship) end
		return ship
	end
end

Event.Register('onGameStart', function()
	M.update()
	Timer:CallEvery(0.5, function() M.update() end)
end)

return M
