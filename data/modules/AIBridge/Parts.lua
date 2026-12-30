-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs40 -- CustomCodeDoc/change-sets/cs40-ship-parts.md
--
-- The parts of the ship: what is installed, what the station pays for it, and the deals that buy, sell and swap a part.
-- The game has this logic inside its shop (equipment-outfitter.lua, ship-equipment.lua), so it is repeated here. Compare them after a
-- merge with upstream.

local Character = require 'Character'
local Economy = require 'Economy'
local EquipSet = require 'EquipSet'
local Equipment = require 'Equipment'
local Format = require 'Format'
local Game = require 'Game'
local Lang = require 'Lang'
local PlayerState = require 'PlayerState'
local PartFit = require 'modules.CrewWork.PartFit' -- cs67
local PartHealth = require 'PartHealth' -- cs74
local PartMend = require 'modules.CrewWork.PartMend' -- cs74
local ShipDef = require 'ShipDef'
local SpareParts = require 'SpareParts' -- cs65

local Parts = {}

local function set() return Game.player:GetComponent('EquipSet') end
local function money(x) return Format.Money(x, true) end
local function isA(part, kind) return part ~= nil and part.slot ~= nil and EquipSet.SlotTypeMatches(part.slot.type, kind) end

-- ---------------------------------------------------------------------------------------------------------------------
-- Handles. One belongs to the part itself and not to its place, so an old handle can never sell another part.

local handles, count = setmetatable({}, { __mode = 'k' }), 0

local function handleOf(part)
	if not handles[part] then count = count + 1; handles[part] = 'part:' .. count end
	return handles[part]
end

local function find(handle)
	for _, part in pairs(set():GetInstalledEquipment()) do
		if handles[part] == handle then return part end
	end
	error("there is no part '" .. tostring(handle) .. "' in the ship. pioneer_station 'installed' lists them. Nothing was done.", 0)
end

-- cs65: the spares in the hold
local function hold() return Game.player:GetComponent('CargoManager') end

local function findSpare(handle)
	for _, part in ipairs(hold():GetParts()) do
		if handles[part] == handle then return part end
	end
	error("there is no spare part '" .. tostring(handle) .. "' in the hold. pioneer_station 'installed' lists the spares. Nothing was done.", 0)
end

-- Every place of the ship, also those that a part brings along, such as a missile rack. Each with its part, or without one
local function places()
	local out, ship = {}, set()
	local function add(slots, inside)
		for _, slot in pairs(slots or {}) do
			local part = ship:GetItemInSlot(slot)
			out[#out + 1] = { slot = slot, part = part, inside = inside }
			if part then add(part.provides_slots, part) end
		end
	end
	add(ship.config.slots)
	for _, part in ipairs(ship:GetInstalledNonSlot()) do
		out[#out + 1] = { part = part }
		add(part.provides_slots, part)
	end
	return out
end

local function placeOf(part)
	for _, p in ipairs(places()) do if p.part == part then return p.slot end end
end

-- The name that the game's own shop shows
local function placeName(slot)
	if not slot then return 'inside the ship' end
	if slot.i18n_key then return Lang.GetResource(slot.i18n_res)[slot.i18n_key] or slot.type end
	return Lang.GetResource('equipment-core')[(slot.hardpoint and 'HARDPOINT_' or 'SLOT_') .. slot.type:match('^[%w_-]+'):upper()] or slot.type
end

-- ---------------------------------------------------------------------------------------------------------------------
-- What the shop allows and pays

local function buyPrice(station, part) return rawget(part, 'price') or station:GetEquipmentPrice(part:GetPrototype()) or 0 end
local function sellPrice(station, part) return buyPrice(station, part) * Economy.BaseResellPriceModifier end

-- Why a part cannot be taken out, or nil. A part that the ship must have can still be swapped
local function stuck(part, slot, swap)
	for _, inner in pairs(part.provides_slots or {}) do
		if set():GetItemInSlot(inner) then return 'other parts are in it. Sell those first' end
	end
	if not part:CanBeSold(Game.player) then
		if part.capabilities and part.capabilities.cabin then return 'a passenger is in it' end
		if part.capabilities and part.capabilities.cargo then return 'cargo is in it' end
		return 'it is fixed in the ship'
	end
	if slot and slot.required and not swap then return 'the ship cannot be without it. It can only be swapped' end
end

-- What the shop has, made to fit this ship. With 'old': whether it can take the place of that part. nil: it is not for this place, or not on sale here
local function shopItem(station, proto, old)
	if not proto.purchasable or not station:GetEquipmentStock(proto) then return nil end
	local ship = set()
	local slot, equip, why = old and placeOf(old) or nil, proto, nil
	if old and not EquipSet.CompatibleWithSlot(proto, slot) then return nil end
	if proto.SpecializeForShip then equip = proto:Instance(); equip:SpecializeForShip(ship.config) end
	if not old and equip.slot then slot = ship:GetFreeSlotForEquip(equip) end
	if slot and slot.count then
		if equip:isProto() then equip = equip:Instance() end
		equip:SetCount(slot.count)
	end
	if old then
		if ship:GetFreeVolume() + old.volume < equip.volume then why = 'no room' end
	elseif equip.slot then
		if slot and not ship:CanInstallInSlot(slot, equip) then slot = nil end
		if not slot then why = ship:HasCompatibleSlotForEquipment(equip) and 'its places are taken, or there is no room' or 'this ship has no place for it' end
	elseif not ship:CanInstallLoose(equip) then why = 'no room' end
	return { equip = equip, slot = slot, price = buyPrice(station, equip), stock = station:GetEquipmentStock(proto), why = why }
end

-- One thing on sale, by its name. Some parts have the same name in several sizes: then the largest that fits
local function choose(station, name, old)
	local want, found, exact = name:lower(), {}, nil
	local function size(item) return item.equip.slot and item.equip.slot.size or 0 end
	for _, proto in pairs(Equipment.new) do
		local label = proto:GetName():lower()
		local item = label:find(want, 1, true) and shopItem(station, proto, old)
		if item then
			found[#found + 1] = item
			if label == want and (not exact or exact.why and not item.why or not exact.why == not item.why and size(item) > size(exact)) then exact = item end
		end
	end
	local item = exact or #found == 1 and found[1]
	if not item then
		error((#found == 0 and "this shop has no equipment named '" or "more than one has the name '") .. name .. "'" .. (old and ' for the place of ' .. old:GetName() or '')
			.. '. Use a full name from pioneer_station. Nothing was done.', 0)
	end
	if item.why then
		error(item.equip:GetName() .. ' cannot be installed: ' .. item.why .. (old and '' or ". A part in its place can be swapped: see pioneer_station 'installed'") .. '. Nothing was done.', 0)
	end
	if item.stock < 1 then error('it is sold out here. Nothing was done.', 0) end
	return item
end

-- cs65: one thing on sale, for the hold. It may be too large for this ship. Some parts have one name in several sizes: then the largest that
-- the ship has a place for, unless 'size' says another
local function sized(part) return part.slot and ', size ' .. part.slot.size or '' end

local function chooseSpare(station, name, size)
	local want, exact, close = name:lower(), nil, {}
	local function better(new, old)
		local fits, did = set():HasCompatibleSlotForEquipment(new), set():HasCompatibleSlotForEquipment(old)
		if fits ~= did then return fits end
		return (new.slot and new.slot.size or 0) > (old.slot and old.slot.size or 0)
	end
	for _, part in pairs(Equipment.new) do
		local label = part:GetName():lower()
		if part.purchasable and station:GetEquipmentStock(part) and label:find(want, 1, true) and (not size or part.slot and part.slot.size == size) then
			close[#close + 1] = part
			if label == want and (not exact or better(part, exact)) then exact = part end
		end
	end
	local part = exact or #close == 1 and close[1]
	if not part then
		error((#close == 0 and "this shop has no equipment named '" or "more than one has the name '") .. name .. "'" .. (size and ' in size ' .. size or '') .. '. Use a full name from pioneer_station. Nothing was done.', 0)
	end
	if station:GetEquipmentStock(part) < 1 then error('it is sold out here. Nothing was done.', 0) end
	if part.SpecializeForShip then part = part:Instance(); part:SpecializeForShip(set().config) end
	return part
end

-- ---------------------------------------------------------------------------------------------------------------------
-- What the ship or an accepted mission loses. Each line is for the player.

local function elsewhere(m)
	local path = m.location or m.destination
	return type(path) == 'userdata' and Game.system ~= nil and not path:IsSameSystem(Game.system.path)
end

-- The air that the ship stands in, or that waits at the place of a mission. In atmospheres
local function airAt(body) return body and body.parent and body.type == 'STARPORT_SURFACE' and body.parent.surfacePressure or 0 end

-- Tells about the first accepted mission for which 'test' is true
local function mission(lose, why, test)
	for _, m in pairs(Character.persistent.player.missions) do
		-- the place of some missions is no path, and asking it for a star system is an error: then nothing is known about it
		local ok, needs = pcall(test, m)
		if ok and needs then return lose('the mission ' .. (m:GetTypeDescription() or m.type) .. ' needs ' .. why) end
	end
end

-- For Ships.lua, which asks the same about a whole ship (cs45)
Parts.missionNeeds, Parts.elsewhere, Parts.airAt = mission, elsewhere, airAt

local function losses(old, new)
	local P, out = Game.player, {}
	local function lose(text) out[#out + 1] = text end
	local function of(part, cap) return part and part.capabilities and part.capabilities[cap] or 0 end
	local function cap(name) local now = P[name .. '_cap'] or 0; return now, now - of(old, name) + of(new, name) end
	local function gone(name) local now, after = cap(name); return now > 0 and after <= 0 end
	local function last(kind)
		if not isA(old, kind) or isA(new, kind) then return false end
		return #set():GetInstalledOfType(kind) <= 1
	end
	local function mission(why, test) return Parts.missionNeeds(lose, why, test) end

	if gone('autopilot') then lose('without an autopilot the AI cannot fly the ship') end
	if isA(old, 'hyperdrive') then
		if not new then lose('without a hyperdrive the ship cannot reach other stars') end
		if not new or of(new, 'hyperclass') < of(old, 'hyperclass') then mission(new and 'a jump, and the new drive is weaker' or 'a hyperdrive', elsewhere) end
	end
	if gone('radar') then
		lose('without a radar there is no warning of ships that come near')
		mission('a radar', function(m) return m.type == 'Combat' end)
	end
	if last('weapon') then
		lose('the ship has no weapon then')
		mission('a weapon', function(m) return m.type == 'Combat' or m.type == 'Assassination' end)
	end
	if gone('shield') then lose('the ship has no shield then') end
	if gone('cargo_scoop') then mission('a cargo scoop', function(m) return m.type == 'Scoop' end) end
	if isA(old, 'utility.scanner.planet') then
		local function kind(part) return part.stats and part.stats.orbital or false end
		mission('this kind of scanner', function(m)
			if m.type ~= 'Scout' or kind(old) ~= (m.orbital or false) then return false end
			if isA(new, 'utility.scanner.planet') and kind(new) == kind(old) then return false end
			return #set():GetInstalledWithFilter('Equipment.BodyScannerType', function(part) return part ~= old and kind(part) == kind(old) end) == 0
		end)
	end
	if of(old, 'cabin') > of(new, 'cabin') then
		local _, berths = cap('cabin')
		berths = berths - (P['cabin_occupied_cap'] or 0)
		mission('more free cabins', function(m)
			if m.type == 'searchrescue' then return berths < (tonumber(m.pickup_crew) or 0) + (tonumber(m.pickup_pass) or 0) end
			return m.type == 'FindPerson' and m.flavour and m.flavour.taxi and berths < 1
		end)
	end
	if of(old, 'cargo') > of(new, 'cargo') then
		local space = P:GetComponent('CargoManager'):GetFreeSpace() - of(old, 'cargo') + of(new, 'cargo')
		mission('more cargo space', function(m) return m.pickup and not m.cargo_picked_up and (m.amount or 0) > space end)
	end
	local now, after = cap('atmo_shield')
	if after < now then
		local bears = ShipDef[P.shipId].atmosphericPressureLimit
		local function crushed(air) return air > bears * math.max(after, 1) and air <= bears * math.max(now, 1) end
		local dock = P:GetDockedWith()
		if dock and crushed(airAt(dock:GetSystemBody())) then lose('DANGER: the air at this station would crush the ship after the launch') end
		mission('this hull shielding against the air there', function(m)
			local path = m.location or m.destination
			return type(path) == 'userdata' and path:IsBodyPath() and crushed(airAt(path:GetSystemBody()))
		end)
	end
	return #out > 0 and table.concat(out, '; ') or nil
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The deals. Each returns the same as those in AIBridge.lua: what it costs, a text for the player, and the deed itself. 'loses' is what
-- the player must hear before it.

-- The shops on the player's screen keep lists of their own, and would sell a part or a ship that is gone
local function refreshScreen()
	local view = require 'pigui.views.station-view'
	local tab = view.tabs[view.currentTab]
	if tab and (tab.id == 'equipmentMarketView' or tab.id == 'shipMarketView') then view:refreshTab(view.currentTab) end
end
Parts.refreshScreen = refreshScreen
-- cs74: a part in the ship or in the hold
function Parts.findAny(handle)
	for _, part in ipairs(hold():GetParts()) do if handles[part] == handle then return part end end
	return find(handle)
end

Parts.handleOf, Parts.find, Parts.findSpare = handleOf, find, findSpare -- cs64, cs67

local function instance(equip) return equip:isProto() and equip:Instance() or equip end

local function warned(text, loses) return loses and text .. '. CAREFUL: ' .. loses or text end

Parts.deals = {
	buy_equipment = function(station, a)
		local item = choose(station, a.name)
		return { cost = item.price, text = 'Buy and install: ' .. item.equip:GetName(), run = function()
			local equip = instance(item.equip)
			if not set():Install(equip, item.slot) then error('it could not be installed', 0) end
			PlayerState.AddMoney(-item.price)
			station:AddEquipmentStock(equip:GetPrototype(), -1)
			refreshScreen()
		end }
	end,

	sell_equipment = function(station, a)
		local part = find(a.part)
		local why = stuck(part, placeOf(part))
		if why then error(part:GetName() .. ' cannot be sold: ' .. why .. '. Nothing was done.', 0) end
		local price, loses = sellPrice(station, part), losses(part)
		return { cost = -price, loses = loses, text = warned('Take out and sell: ' .. part:GetName(), loses), run = function()
			if not set():Remove(part) then error('it could not be taken out', 0) end
			PlayerState.AddMoney(price)
			station:AddEquipmentStock(part:GetPrototype(), 1)
			refreshScreen()
		end }
	end,

	-- All that can be known is checked before the old part leaves the ship. If the new one still does not go in, the old one comes back
	swap_equipment = function(station, a)
		local old = find(a.part)
		local slot = placeOf(old)
		local why = stuck(old, slot, true)
		if why then error(old:GetName() .. ' cannot be taken out: ' .. why .. '. Nothing was done.', 0) end
		local item = choose(station, a.name, old)
		if item.equip:GetPrototype() == old:GetPrototype() then error('the same part is installed there already. Nothing was done.', 0) end
		local gets, loses = sellPrice(station, old), losses(old, item.equip)
		local text = string.format('Swap: sell %s for %s, buy and install %s for %s', old:GetName(), money(gets), item.equip:GetName(), money(item.price))
		if isA(item.equip, 'hyperdrive') then text = text .. '. The new hyperdrive has no fuel yet' end
		return { cost = item.price - gets, loses = loses, text = warned(text, loses), run = function()
			local ship, equip = set(), instance(item.equip)
			if not ship:Remove(old) then error('the old part could not be taken out', 0) end
			local ok, installed = pcall(ship.Install, ship, equip, slot)
			if not ok or not installed then
				pcall(ship.Remove, ship, equip) -- an error can come when it is half in
				if not ship:Install(old, slot) then error('the new part did not fit, and the old one did not go back in', 0) end
				error('the new part could not be installed. The old one is in its place again, and no money was spent', 0)
			end
			PlayerState.AddMoney(gets - item.price)
			station:AddEquipmentStock(old:GetPrototype(), 1)
			station:AddEquipmentStock(equip:GetPrototype(), -1)
			refreshScreen()
		end }
	end,

	-- cs65: into the hold, out of the ship into the hold, and from the hold to the shop. The AI has no hands (Chris, 2026-12-30): it asks people
	-- to do the work, and the texts say who does it. Here that is the yard
	buy_spare = function(station, a)
		local part = chooseSpare(station, a.name, a.size)
		local why = SpareParts.cannotCarry(Game.player, part)
		if why then error(part:GetName() .. ' cannot go into the hold: ' .. Lang.GetResource('module-spareparts')[why] .. '. Nothing was done.', 0) end
		local price = buyPrice(station, part)
		return { cost = price, text = string.format('Buy into the hold: %s%s, it takes %.1f of the hold', part:GetName(), sized(part), hold().SpaceOfPart(part)), run = function()
			if not SpareParts.buy(Game.player, station, part, price) then error('it could not be put into the hold', 0) end
			refreshScreen()
		end }
	end,

	store_equipment = function(station, a)
		local part = find(a.part)
		local why = stuck(part, placeOf(part)) or SpareParts.cannotCarry(Game.player, part)
		if why then error(part:GetName() .. ' cannot be taken out into the hold: ' .. (Lang.GetResource('module-spareparts')[why] or why) .. '. Nothing was done.', 0) end
		local loses = losses(part)
		return { yard = true, cost = 0, loses = loses, text = warned(string.format('The yard takes out %s and puts it into the hold, where it takes %.1f', part:GetName(), hold().SpaceOfPart(part)), loses), run = function()
			if not SpareParts.store(Game.player, part) then error('it could not be put into the hold', 0) end
			refreshScreen()
		end }
	end,

	-- cs66: from the hold into the ship. With 'instead_of' that part goes into the hold
	fit_spare = function(station, a)
		local part, old = findSpare(a.part), a.instead_of and find(a.instead_of) or nil
		local slot = old and placeOf(old)
		if old then
			local why = stuck(old, slot, true)
			if why then error(old:GetName() .. ' cannot be taken out: ' .. why .. '. Nothing was done.', 0) end
		elseif part.slot then
			slot = set():GetFreeSlotForEquip(part)
			if not slot then error(part:GetName() .. " has no free place in this ship, or there is no room. To put it in the place of another part, give that one as 'instead_of'. Nothing was done.", 0) end
		end
		local plan = SpareParts.plan(Game.player, station, part, slot, old, function(e) return buyPrice(station, e) end)
		if plan.why then error(part:GetName() .. ' cannot be fitted: ' .. Lang.GetResource('module-spareparts')[plan.why]:interp(plan.about or {}) .. '. Nothing was done.', 0) end
		local loses = old and losses(old, plan.new) or nil
		local text = 'The yard fits ' .. part:GetName() .. ' from the hold' .. (old and ', and puts ' .. old:GetName() .. ' into the hold' or '')
		return { yard = true, cost = plan.cost, loses = loses, text = warned(text, loses), run = function()
			if not SpareParts.fit(Game.player, plan) then error('it could not be fitted. All is as before', 0) end
			refreshScreen()
		end }
	end,

	-- cs74: the yard makes a damaged part as new
	repair_part = function(station, a)
		local part = Parts.findAny(a.part)
		if PartHealth.of(part) == 1 then error(part:GetName() .. ' is not damaged. Nothing was done.', 0) end
		local cost = PartHealth.yardCost(station, part)
		if not cost then error(string.format('%s takes a yard of tech level %d, and this one has %s. Nothing was done.', part:GetName(), PartHealth.level(part), tostring(station.techLevel)), 0) end
		return { cost = cost, text = string.format('The yard repairs %s, which is at %d%%', part:GetName(), PartHealth.of(part) * 100), run = function()
			if not PartHealth.yardRepair(station, part) then error('it could not be repaired', 0) end
			refreshScreen()
		end }
	end,

	sell_spare = function(station, a)
		local part = findSpare(a.part)
		local price = sellPrice(station, part)
		return { cost = -price, text = 'Sell from the hold: ' .. part:GetName(), run = function()
			if not SpareParts.sell(Game.player, station, part, price) then error('it is not in the hold', 0) end
			refreshScreen()
		end }
	end,
}

-- ---------------------------------------------------------------------------------------------------------------------
-- What the AI can read

local function round(x, n) local m = 10 ^ (n or 0); return math.floor(x * m + 0.5) / m end
local function clean(text) return text and tostring(text):gsub('%s+', ' '):match('^ ?(.-) ?$') or nil end
local function sizeOf(part) return part.slot and part.slot.size or nil end

-- cs74: what to add about a part that is damaged
local function damage(part, entry)
	if PartHealth.of(part) == 1 then return entry end
	local station = Game.player:GetDockedWith()
	local plan, why = PartMend.plan(part)
	local cost = station and PartHealth.yardCost(station, part)
	entry.condition_percent, entry.yard_level_to_repair, entry.yard_repairs_for = math.floor(PartHealth.of(part) * 100), PartHealth.level(part), cost and round(cost) or nil
	entry.crew_can_repair_in_hours, entry.crew_cannot_repair_because = plan and round(plan.hours, 1) or nil, why
	return entry
end

-- The parts in the ship and its empty places. Prices only at a station
function Parts.installed(array)
	local station, parts, empty = Game.player:GetDockedWith(), array(), {}
	for _, p in ipairs(places()) do
		if p.part then
			parts[#parts + 1] = damage(p.part, {
				part = handleOf(p.part), name = p.part:GetName(), place = placeName(p.slot), inside = p.inside and handleOf(p.inside) or nil, size = sizeOf(p.part), mass_t = round(p.part.mass, 2),
				sells_for = station and round(sellPrice(station, p.part)) or nil, cannot_be_sold = stuck(p.part, p.slot), ship_loses = losses(p.part),
			})
		else
			local key = placeName(p.slot) .. ', size ' .. p.slot.size
			empty[key] = (empty[key] or 0) + 1
		end
	end
	table.sort(parts, function(x, y) return x.place < y.place or x.place == y.place and tonumber(x.part:sub(6)) < tonumber(y.part:sub(6)) end)
	local spares = array() -- cs65
	for _, part in ipairs(hold():GetParts()) do
		local plan, why = PartFit.plan(part) -- cs67
		spares[#spares + 1] = damage(part, { part = handleOf(part), name = part:GetName(), size = sizeOf(part), mass_t = round(part.mass, 2), hold = round(hold().SpaceOfPart(part), 1), sells_for = station and round(sellPrice(station, part)) or nil,
			fits_this_ship = part.slot == nil or set():HasCompatibleSlotForEquipment(part), yard_level_to_fit = SpareParts.fitLevel(part),
			crew_can_fit_in_hours = plan and round(plan.hours, 1) or nil, crew_cannot_fit_because = why }) -- cs66
	end
	return { yard_level = station and station.techLevel or nil, station = station and station.label or nil, installed = parts, spares_in_the_hold = spares, hold_of_all_spares = hold():GetPartsSpace(), free_hold = round(hold():GetFreeSpace(), 1), empty_places = empty, free_volume_m3 = round(set():GetFreeVolume(), 1), money = round(PlayerState.GetMoney()),
		note = (station and '' or 'the ship is not docked, so there are no prices. ') .. "'ship_loses' is what the ship or a mission misses without the part. pioneer_station 'equipment' with a 'part' shows what can take its place, "
			.. "and pioneer_deal has 'sell_equipment', 'swap_equipment', and 'store_equipment', which takes a part out into the hold. A spare in the hold does nothing for the ship until 'fit_spare' puts it in, at a yard with the level for it, or people on board do: pioneer_crew 'fit_part'" }
end

-- What the shop sells. With a.part: what can take the place of that part, and the cost after the old one is sold
function Parts.shop(station, a, array, radar)
	local out, want, old = array(), a.name and a.name:lower(), a.part and find(a.part) or nil
	local gets = old and sellPrice(station, old) or nil
	for _, proto in pairs(Equipment.new) do
		local item = (not want or proto:GetName():lower():find(want, 1, true)) and shopItem(station, proto, old)
		if item and (item.why == nil or want or old) and not (old and proto == old:GetPrototype()) then
			out[#out + 1] = {
				name = item.equip:GetName(), price = round(item.price), cost_of_the_swap = old and round(item.price - gets) or nil, stock = item.stock, size = sizeOf(item.equip), mass_t = item.equip.mass,
				cannot_be_installed = item.why, about = (want or old) and clean(item.equip:GetDescription()) or nil,
			}
		end
	end
	table.sort(out, function(x, y) return x.price < y.price end)
	local note
	if old then
		local why = stuck(old, placeOf(old), true)
		note = why and old:GetName() .. ' cannot be taken out: ' .. why .. '. ' or "pioneer_deal 'swap_equipment' sells the old part and installs the new one in one step. A 'cost_of_the_swap' below 0 is money for the player"
	else
		note = (want and '' or "only what fits in a free place now. Search with a name for the rest, and for what a thing does. For something better in a place that is taken, see 'installed'. ")
			.. (radar and '' or 'The ship has no radar, so it gives no warning of ships that come near: suggest one. ') .. 'pioneer_deal buys it, or the game asks the player first'
	end
	return { station = station.label, instead_of = old and { part = a.part, name = old:GetName(), sells_for = round(gets) } or nil, equipment = out, money = round(PlayerState.GetMoney()),
		no_radar = not radar or nil, note = note }
end

return Parts
