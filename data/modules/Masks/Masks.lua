-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs14 -- CustomCodeDoc/change-sets/cs14-mask.md
--
-- A mask makes a scan report a ship that is stronger ("lion") or weaker ("lamb") than the real one. This file is the device: who has
-- one, how it is set, and what it costs. What a scan makes of it is in Scan.lua. The same rules hold for the player and for pirates.
-- The setting is a property of the ship, so it is saved with it.

local Engine = require 'Engine'
local EquipType = require 'EquipType'
local Equipment = require 'Equipment'
local Event = require 'Event'
local Game = require 'Game'
local ShipBuilder = require 'modules.MissionUtils.ShipBuilder'

local M = {}

-- The mask takes a utility place, as a target scanner and an ECM do
Equipment.Register('misc.mask_simple', EquipType.New {
	l10n_key = 'MASK_SIMPLE', l10n_resource = 'module-masks',
	price = 4000, purchasable = true, tech_level = 8,
	slot = { type = 'utility.mask', size = 1, hardpoint = true },
	mass = 1, volume = 1, capabilities = { mask_strength = 2 },
	icon_name = 'equip_scanner'
})

local LION_RECHARGE = 0.5  -- the real shields fill this much as fast while the lion is on
local PIRATES, LAWLESS = 0.1, 0.1  -- how many pirates wear one: this many, and up to this many more where there is no law

-- The game multiplies the speed at which shields fill by this property. 0 means 1 there.
local BOOSTER = 'shield_energy_booster_cap'

function M.has(ship) return (ship.mask_strength_cap or 0) > 0 end

local function restore(ship)
	if not ship:hasprop('mask_booster_before') or ship.mask_booster_before < 0 then return end
	ship:setprop(BOOSTER, ship.mask_booster_before)
	ship:setprop('mask_booster_before', -1)
end

local function burden(ship)
	restore(ship)
	if ship.mask_mode ~= 'lion' or not M.has(ship) or ship:GetDockedWith() then return end
	local now = ship:hasprop(BOOSTER) and ship[BOOSTER] or 0
	ship:setprop('mask_booster_before', now)
	ship:setprop(BOOSTER, (now > 0 and now or 1) * LION_RECHARGE)
end

-- 'off', 'lion' or 'lamb', or nil without a mask
function M.mode(ship) return M.has(ship) and (ship.mask_mode or 'off') or nil end

-- What a scan meets: the mode and the strength, or nil when there is nothing to see through
function M.worn(ship)
	local mode = M.mode(ship)
	if not mode or mode == 'off' then return nil end
	return mode, ship.mask_strength_cap
end

function M.set(ship, mode)
	if mode ~= 'off' and mode ~= 'lion' and mode ~= 'lamb' then error("a mask is 'off', 'lion' or 'lamb'", 0) end
	if not M.has(ship) then error('this ship has no mask', 0) end
	ship:setprop('mask_mode', mode)
	burden(ship)
end

-- Puts a mask into a ship that has a place for it
function M.give(ship, mode)
	local set, mask = ship:GetComponent('EquipSet'), Equipment.Get('misc.mask_simple'):Instance()
	local slot = set:GetFreeSlotForEquip(mask)
	if not slot or not set:Install(mask, slot) then return false end
	M.set(ship, mode)
	return true
end

-- The copilot listens here
M.news = function(text) end

-- Pirates wear them too: the weak ones play the lion, the strong ones the lamb. Wrapped as in CombatPilots.lua, so no file of upstream changes.
local STRONG_THREAT = 35
for name, at in pairs { MakeShipNear = 2, MakeShipOrbit = 2, MakeShipLanded = 2, MakeShipDocked = 2, MakeShipAroundStar = 1 } do
	local make = ShipBuilder[name]
	ShipBuilder[name] = function(...)
		local ship, args = make(...), { ... }
		local template, threat = args[at], args[at + 1]
		if ship and template and template.role == 'pirate' and Engine.rand:Number(1) < PIRATES + LAWLESS * (Game.system and Game.system.lawlessness or 0) then
			M.give(ship, (threat or 20) < STRONG_THREAT and 'lion' or 'lamb')
		end
		return ship
	end
end

-- The first shot that hits gives a lamb away
Event.Register('onShipHit', function(_, by)
	if not by or not by:exists() or not by:isa('Ship') or M.worn(by) ~= 'lamb' then return end
	M.set(by, 'off')
	if by:IsPlayer() then M.news('Our shots gave the lamb away. The mask is off') end
end)

-- In the shop the ship has its own numbers, so that new equipment adds up
Event.Register('onShipDocked', function(ship) if M.has(ship) then restore(ship) end end)
Event.Register('onShipUndocked', function(ship) if M.has(ship) then burden(ship) end end)

return M

--====================================================================================\
-- Change Log (oldest first; add new entries at the end)
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
-- 2026-12-28 - cs14: First version: a device that deceives a scan.
--------------------------------------------------------------------------------------/
