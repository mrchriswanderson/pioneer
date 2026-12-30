-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs64 -- CustomCodeDoc/change-sets/cs64-keep-parts.md
--
-- The parts that the player keeps when the ship is traded in: where each goes, and what it costs. The screen and the AI both use this.
-- A part goes into the new ship if it fits, and otherwise into the hold. The rest is sold with the old ship, as always.

local EquipSet = require 'EquipSet'
local HullConfig = require 'HullConfig'
local PlayerState = require 'PlayerState'
local SpareParts = require 'SpareParts'

local ShipTrade = {}

ShipTrade.PARTS_PAY = 0.8 -- what a station pays for a part, also for those in a ship: as in the ship market

-- Why a part always goes with the old ship: a key of data/lang/module-spareparts, or nil
local function stays(ship, part) return SpareParts.never(part) or not part:CanBeSold(ship) and 'NOT_WITHOUT' or nil end

-- The dearest first: when two parts want one place, that one gets it
local function sorted(parts)
	local out = {}
	for _, part in pairs(parts) do out[#out + 1] = part end
	table.sort(out, function(a, b)
		if a.price ~= b.price then return a.price > b.price end
		return a:GetName() < b:GetName()
	end)
	return out
end

-- The parts of the ship that the player can choose from, or is told why not. Thrusters are left out: they are the hull's
function ShipTrade.parts(ship)
	local out = {}
	for _, part in ipairs(sorted(ship:GetComponent('EquipSet'):GetInstalledEquipment())) do
		if SpareParts.never(part) ~= 'NOT_THRUSTERS' then out[#out + 1] = part end
	end
	return out
end

-- The place in the new ship: an empty one, or that of a cheaper factory part, which the station then buys. The smallest that fits
local function findPlace(config, taken, part)
	local best, score, why = nil, nil, 'NO_PLACE'
	for _, slot in pairs(config.slots) do
		local there = taken[slot.id]
		if EquipSet.CompatibleWithSlot(part, slot) and (slot.hardpoint or false) == (part.slot.hardpoint or false) then
			if (slot.count or 1) ~= (part.count or 1) then
				if why == 'NO_PLACE' then why = 'OTHER_COUNT' end
			elseif there and (there.kept or SpareParts.never(there.part) or there.part.price >= part.price) then
				why = 'PLACE_TAKEN'
			else
				local s = (there and 100 or 0) + slot.size
				if not score or s < score or s == score and slot.id < best.id then best, score = slot, s end
			end
		end
	end
	return best, why
end

-- Plans the trade for a ship of the type 'def'. 'factory' is what it is sold with, a list of { place = id of the slot, part = }, and 'keep' a list
-- of installed parts. Changes nothing. Returns
--   items   one for each part to keep: 'to' is 'ship', 'hold' or nil, and 'why' says why it does not go into the ship
--   extra   what the player pays more than for a trade without them, whole dollars
--   fitted  all parts of the new ship, as in 'factory'
--   whole   true if all have found a place
function ShipTrade.plan(ship, station, def, factory, keep)
	local config, hold = assert(HullConfig.GetHullConfig(def.id)), ship:GetComponent('CargoManager')
	local plan = { ship = ship, station = station, items = {}, extra = 0, fitted = {}, whole = true, sold = {} }
	local taken, volume, spares = {}, def.equipCapacity, 0
	for _, f in ipairs(factory) do
		taken[f.place], volume = { part = f.part, factory = f }, volume - f.part.volume
	end
	local free = def.cargo - hold:GetUsedSpace()

	for _, part in ipairs(sorted(keep)) do
		local item = { part = part, why = stays(ship, part) }
		plan.items[#plan.items + 1] = item
		if not item.why then
			local new, work = SpareParts.made(config, part, function(p) return p.price end)
			local slot, there
			if part.slot then
				slot, item.why = findPlace(config, taken, new)
				if slot then item.why, there = nil, taken[slot.id] end
			end
			local need = SpareParts.fitLevel(part)
			if not item.why and SpareParts.level(station.techLevel) < need then
				item.why, item.about = 'LEVEL', { yard = SpareParts.level(station.techLevel), level = need }
			end
			if not item.why and volume + (there and there.part.volume or 0) < new.volume then item.why = 'NO_SPACE_FOR_PARTS' end

			if not item.why then
				item.to, item.new, item.place, item.work, item.instead = 'ship', new, slot and slot.id, work, there and there.factory
				item.cost = part.price * ShipTrade.PARTS_PAY + work - (there and there.part.price * ShipTrade.PARTS_PAY or 0)
				volume = volume - new.volume + (there and there.part.volume or 0)
				if there then plan.sold[there.part] = true end
				if slot then taken[slot.id] = { part = new, kept = true } end
				plan.fitted[#plan.fitted + 1] = { place = item.place, part = new }
			else
				local space = hold.SpaceOfPart(part)
				if hold:GetPartsSpace(spares + space) - hold:GetPartsSpace() <= free then
					item.to, item.cost, spares = 'hold', part.price * ShipTrade.PARTS_PAY, spares + space
				else
					item.no_room = true
				end
			end
		end
		if item.to then plan.extra = plan.extra + item.cost else plan.whole = false end
	end
	-- The ship market wants whole dollars
	plan.extra = #plan.items > 0 and math.ceil(plan.extra - 1e-6) or 0
	for _, f in ipairs(factory) do if not plan.sold[f.part] then plan.fitted[#plan.fitted + 1] = f end end
	return plan
end

-- The parts that go into the new ship when the player wants all that fits
function ShipTrade.allThatFit(ship, station, def, factory)
	local out = {}
	for _, item in ipairs(ShipTrade.plan(ship, station, def, factory, ship:GetComponent('EquipSet'):GetInstalledEquipment()).items) do
		if item.to == 'ship' then out[#out + 1] = item.part end
	end
	return out
end

-- What a ship with these parts cannot do, of the things that nobody wants to miss
function ShipTrade.lacks(fitted)
	local can, out = {}, {}
	for _, f in ipairs(fitted) do
		for cap, x in pairs(f.part.capabilities or {}) do if type(x) == 'number' and x > 0 then can[cap] = true end end
	end
	for _, cap in ipairs { 'autopilot', 'radar', 'hyperclass' } do if not can[cap] then out[#out + 1] = cap end end
	return out
end

-- The first half of the deed, while the player still has the old ship. False: nothing has changed
function ShipTrade.takeOut(plan)
	local set, out = plan.ship:GetComponent('EquipSet'), {}
	if not plan.whole then return false end
	for _, item in ipairs(plan.items) do
		local slot
		for _, s in pairs(set.slotCache) do if set:GetItemInSlot(s) == item.part then slot = s end end
		if not set:Remove(item.part) then
			for i = #out, 1, -1 do assert(set:Install(out[i].part, out[i].slot), 'a part did not go back into its place') end
			return false
		end
		out[#out + 1] = { part = item.part, slot = slot }
	end
	return true
end

-- The second half, when the player has the new ship with its factory parts, without the parts in plan.sold. The player has paid plan.extra.
-- A part that does not go in goes into the hold, or is sold, and its fee comes back. Returns what went wrong, as texts
function ShipTrade.putIn(plan)
	local set, hold, wrong = plan.ship:GetComponent('EquipSet'), plan.ship:GetComponent('CargoManager'), {}
	for _, item in ipairs(plan.items) do
		local fits = false
		if item.to == 'ship' then
			local slot = item.place and set:GetSlotHandle(item.place)
			if slot or not item.place then
				local ok, installed = pcall(set.Install, set, item.new, slot)
				fits = ok and installed
				if not fits then pcall(set.Remove, set, item.new) end -- an error can come when it is half in
			end
			if fits then
				if item.instead then plan.station:AddEquipmentStock(item.instead.part:GetPrototype(), 1) end
			else
				PlayerState.AddMoney(item.work)
				if item.instead then
					PlayerState.AddMoney(-item.instead.part.price * ShipTrade.PARTS_PAY)
					set:Install(item.instead.part, slot)
				end
			end
		end
		if not fits then
			if hold:AddPart(item.part) then
				if item.to == 'ship' then wrong[#wrong + 1] = item.part:GetName() .. ' did not go in, and is in the hold' end
			else
				PlayerState.AddMoney(item.part.price * ShipTrade.PARTS_PAY)
				wrong[#wrong + 1] = item.part:GetName() .. ' did not go in, and was sold'
			end
		end
	end
	return wrong
end

return ShipTrade
