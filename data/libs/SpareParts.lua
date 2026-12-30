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

-- ---------------------------------------------------------------------------------------------------------------------
-- FORK: cs66 -- CustomCodeDoc/change-sets/cs66-fit-from-the-hold.md. A yard fits a part from the hold

SpareParts.FEE = 0.1       -- of the part's price, for the work of the yard
SpareParts.FIT_BELOW = 3   -- to fit a part takes less than to make it: so many tech levels

local function level(x) return x == 'MILITARY' and 11 or x end
SpareParts.level = level

function SpareParts.fitLevel(part) return math.max(1, level(part.tech_level or 1) - SpareParts.FIT_BELOW) end

-- What it costs, and the part as it will be in the ship. A cargo scoop is made for its ship, so it is made anew from the basic part. If it is
-- worth more then, the player pays the difference. 'config' is the hull, and 'price' is what the station asks for a part
function SpareParts.made(config, part, price)
	if not part.SpecializeForShip then return part, price(part) * SpareParts.FEE end
	local new = part:GetPrototype():Instance()
	new:SpecializeForShip(config)
	return new, price(new) * SpareParts.FEE + math.max(0, price(new) - price(part))
end

-- Plans to fit a part from the hold into 'slot', or without one into the free room of the ship. 'old' is the part in that place: it goes into the
-- hold. Changes nothing. Returns a plan with its cost, or with 'why': a key of data/lang/module-spareparts, and 'about' for its text
function SpareParts.plan(ship, station, part, slot, old, price)
	local set, hold = ship:GetComponent('EquipSet'), ship:GetComponent('CargoManager')
	local plan = { part = part, slot = slot, old = old, station = station }
	plan.new, plan.cost = SpareParts.made(set.config, part, price)
	local yard = level(station.techLevel)
	local volume = set:GetFreeVolume() + (old and old.volume or 0)
	local function no(why) plan.why = why; return plan end
	if not EquipSet.CompatibleWithSlot(plan.new, slot) then return no 'NO_PLACE' end
	if slot and (slot.count or 1) ~= (part.count or 1) then return no 'OTHER_COUNT' end
	if slot and set:GetItemInSlot(slot) ~= old then return no 'NO_PLACE' end
	if yard < SpareParts.fitLevel(part) then plan.about = { yard = yard, level = SpareParts.fitLevel(part) }; return no 'LEVEL' end
	if volume < plan.new.volume then return no 'NO_SPACE_FOR_PARTS' end
	if old then
		if SpareParts.never(old) or not old:CanBeSold(ship) then return no 'OLD_STAYS' end
		if not hold:HasRoomForPart(old, part) then return no 'OLD_NO_ROOM' end
	end
	if PlayerState.GetMoney() < plan.cost then return no 'NO_MONEY' end
	return plan
end

-- Does what the plan says. If the part does not go in, everything is as before, and nothing is paid
function SpareParts.fit(ship, plan)
	local set, hold = ship:GetComponent('EquipSet'), ship:GetComponent('CargoManager')
	if plan.why or plan.cost > 0 and PlayerState.GetMoney() < plan.cost or not hold:RemovePart(plan.part) then return false end
	if plan.old and not set:Remove(plan.old) then
		assert(hold:AddPart(plan.part))
		return false
	end
	local ok, installed = pcall(set.Install, set, plan.new, plan.slot)
	if not ok or not installed then
		pcall(set.Remove, set, plan.new) -- an error can come when it is half in
		if plan.old then assert(set:Install(plan.old, plan.slot), 'the new part did not fit, and the old one did not go back in') end
		assert(hold:AddPart(plan.part))
		return false
	end
	if plan.old then assert(hold:AddPart(plan.old), 'the old part has left its place, and is not in the hold') end
	PlayerState.AddMoney(-plan.cost)
	return true
end

return SpareParts
