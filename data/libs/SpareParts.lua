-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs65 -- CustomCodeDoc/change-sets/cs65-parts-in-the-hold.md
--
-- Ship parts as spares in the hold: what may go there, and the deals at a station. The screen and the AI both use this.
-- CargoManager keeps the spares and counts their space.

local EquipSet = require 'EquipSet'
local PlayerState = require 'PlayerState'

local SpareParts = {}

-- Why a part can never be a spare: a key of data/lang/module-spareparts, or nil
function SpareParts.never(part)
	local cap = part.capabilities or {}
	if part.slot and EquipSet.SlotTypeMatches(part.slot.type, 'thruster') then return 'NOT_THRUSTERS' end
	if cap.cabin or cap.cargo or part.provides_slots then return 'NOT_ROOMS' end
end

-- The same, and also when the hold has no room for it now
function SpareParts.cannotCarry(ship, part)
	return SpareParts.never(part) or not ship:GetComponent('CargoManager'):HasRoomForPart(part) and 'NO_ROOM' or nil
end

-- Buys a part into the hold. 'part' is what the shop shows, made for this ship if it has to be. It pays nothing if it fails
function SpareParts.buy(ship, station, part, price)
	if part:isProto() then part = part:Instance() end
	if SpareParts.cannotCarry(ship, part) or PlayerState.GetMoney() < price or not ship:GetComponent('CargoManager'):AddPart(part) then return false end
	PlayerState.AddMoney(-price)
	station:AddEquipmentStock(part:GetPrototype(), -1)
	return true
end

-- Takes a part out of its place and puts it into the hold. The caller has asked whether the ship can be without it
function SpareParts.store(ship, part)
	if SpareParts.cannotCarry(ship, part) or not ship:GetComponent('EquipSet'):Remove(part) then return false end
	assert(ship:GetComponent('CargoManager'):AddPart(part), 'the part has left its place, and is not in the hold')
	return true
end

-- Sells a part from the hold
function SpareParts.sell(ship, station, part, price)
	if not ship:GetComponent('CargoManager'):RemovePart(part) then return false end
	PlayerState.AddMoney(price)
	station:AddEquipmentStock(part:GetPrototype(), 1)
	return true
end

return SpareParts
