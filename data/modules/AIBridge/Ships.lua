-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs45 -- CustomCodeDoc/change-sets/cs45-trade-ships.md
--
-- The ships on sale at the station, and the deal that trades the player's ship for one of them.
-- The player has one ship at a time, so to sell it means to trade it in. The game has this logic inside its ship market
-- (data/pigui/modules/station-view/04-shipMarket.lua), so it is repeated here. Compare them after a merge with upstream.

local EquipSet = require 'EquipSet'
local Equipment = require 'Equipment'
local Format = require 'Format'
local Game = require 'Game'
local HullConfig = require 'HullConfig'
local Passengers = require 'Passengers'
local PlayerState = require 'PlayerState'
local Lang = require 'Lang'
local ShipDef = require 'ShipDef'
local ShipTrade = require 'ShipTrade' -- cs64
local Parts = require 'modules.AIBridge.Parts'

local Ships = {}

local G = 9.8066
-- What a station pays for a ship and for the parts in it: as in the ship market
local SHIP_PAYS, PARTS_PAY = 0.65, ShipTrade.PARTS_PAY

local function money(x) return Format.Money(x, true) end
local function round(x, n) local m = 10 ^ (n or 0); return math.floor(x * m + 0.5) / m end

-- ---------------------------------------------------------------------------------------------------------------------
-- Handles. One belongs to the offer itself, so an old handle can never buy another ship

local handles, count = setmetatable({}, { __mode = 'k' }), 0

local function handleOf(offer)
	if not handles[offer] then count = count + 1; handles[offer] = 'sale:' .. count end
	return handles[offer]
end

local function find(station, handle)
	for _, offer in pairs(station:GetShipsOnSale()) do
		if handles[offer] == handle then return offer end
	end
	error("there is no ship '" .. tostring(handle) .. "' on sale here now. pioneer_station 'ships' lists them. Nothing was done.", 0)
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Prices

-- What the ship is sold with, and the price of all of it
local function factory(def)
	local config = assert(HullConfig.GetHullConfig(def.id))
	local out, price = {}, def.basePrice
	for _, slot in pairs(config.slots) do
		local proto = slot.default and Equipment.Get(slot.default)
		if proto then
			local part = proto:Instance()
			if part.SpecializeForShip then part:SpecializeForShip(config) end
			if slot.count then part:SetCount(slot.count) end
			out[#out + 1] = { place = slot.id, part = part }
			price = price + part.price
		end
	end
	return out, price
end

local function tradeIn()
	local P = Game.player
	local value = ShipDef[P.shipId].basePrice * SHIP_PAYS * P.hullPercent / 100
	for _, part in pairs(P:GetComponent('EquipSet'):GetInstalledEquipment()) do value = value + part.price * PARTS_PAY end
	return math.ceil(value)
end

-- ---------------------------------------------------------------------------------------------------------------------
-- What the player must know before the deal

-- Why this ship cannot be bought, or nil. The market does not look at passengers: they would be gone, and their missions with them
local function stuck(def)
	local P = Game.player
	if P:CrewNumber() > def.maxCrew then return string.format('it has room for a crew of %d, and we are %d', def.maxCrew, P:CrewNumber()) end
	if P.usedCargo > def.cargo then return string.format('it holds %d t, and we carry %d t of cargo', def.cargo, P.usedCargo) end
	if Passengers.CountOccupiedBerths(P) > P:GetCrewInCabins() --[[ cs71 ]] then return 'there are passengers in the cabins, and they cannot move to the new ship' end
end

-- What the parts of a new ship can do, all together
local function ability(fitted, cap)
	local sum = 0
	for _, f in ipairs(fitted) do sum = sum + (f.part.capabilities and f.part.capabilities[cap] or 0) end
	return sum
end

local function hasKind(fitted, kind)
	for _, f in ipairs(fitted) do
		if f.part.slot and EquipSet.SlotTypeMatches(f.part.slot.type, kind) then return true end
	end
	return false
end

-- The acceleration in g with a full tank and an empty hold
local function push(def, way) return def.linearThrust[way] / (G * 1000 * (def.hullMass + def.fuelTankMass)) end

-- One text with all that is lost or missing, or nil
local function losses(station, def, fitted)
	local P, out = Game.player, {}
	local function lose(text) out[#out + 1] = text end
	local set = P:GetComponent('EquipSet')

	if P:CrewNumber() < def.minCrew then
		lose(string.format('it needs a crew of %d and we are %d: it cannot launch before the player hires %d', def.minCrew, P:CrewNumber(), def.minCrew - P:CrewNumber()))
	end
	if ability(fitted, 'autopilot') < 1 then
		local stock = station:GetEquipmentStock(Equipment.Get 'misc.autopilot') or 0
		lose('it has no autopilot, so the AI cannot fly it before one is installed' .. (stock < 1 and ', and this station has none on sale' or ''))
	end
	if ability(fitted, 'hyperclass') < 1 then lose('it has no hyperdrive, so it cannot reach other stars') end

	-- What the old ship can do and the new one cannot
	local gone = {}
	for _, x in ipairs { { 'radar', 'radar' }, { 'shield', 'shields' }, { 'cargo_scoop', 'cargo scoop' }, { 'fuel_scoop', 'fuel scoop' }, { 'cabin', 'passenger cabins' }, { 'atmo_shield', 'hull shielding' } } do
		if (P[x[1] .. '_cap'] or 0) > 0 and ability(fitted, x[1]) <= 0 then gone[#gone + 1] = x[2] end
	end
	if #set:GetInstalledOfType('weapon') > 0 and not hasKind(fitted, 'weapon') then table.insert(gone, 1, 'weapon') end
	if #gone > 0 then lose('it comes without: ' .. table.concat(gone, ', ')) end

	local dock = station:GetSystemBody()
	local air = Parts.airAt(dock)
	if air > def.atmosphericPressureLimit then lose('DANGER: the air at this station would crush it after the launch') end
	if dock.type == 'STARPORT_SURFACE' and dock.parent then
		local load = (def.hullMass + def.fuelTankMass + P.usedCargo) / (def.hullMass + def.fuelTankMass)
		if push(def, 'UP') * G / load <= dock.parent.gravity then lose('DANGER: its engines are too weak to rise from this station with a full tank') end
	end

	local function mission(why, test) return Parts.missionNeeds(lose, why, test) end
	local now, after = P['hyperclass_cap'] or 0, ability(fitted, 'hyperclass')
	if after < now then mission(after > 0 and 'a jump, and the new drive is weaker' or 'a hyperdrive', Parts.elsewhere) end
	if ability(fitted, 'radar') < 1 then mission('a radar', function(m) return m.type == 'Combat' end) end
	if not hasKind(fitted, 'weapon') then mission('a weapon', function(m) return m.type == 'Combat' or m.type == 'Assassination' end) end
	if ability(fitted, 'cargo_scoop') < 1 then mission('a cargo scoop', function(m) return m.type == 'Scoop' end) end
	if not hasKind(fitted, 'utility.scanner.planet') then mission('a planet scanner', function(m) return m.type == 'Scout' end) end
	local berths = ability(fitted, 'cabin')
	mission('free cabins', function(m)
		if m.type == 'searchrescue' then return berths < (tonumber(m.pickup_crew) or 0) + (tonumber(m.pickup_pass) or 0) end
		return m.type == 'FindPerson' and m.flavour and m.flavour.taxi and berths < 1
	end)
	mission('more cargo space', function(m) return m.pickup and not m.cargo_picked_up and (m.amount or 0) > def.cargo - P.usedCargo end)
	mission('a hull that bears the air there', function(m)
		local path = m.location or m.destination
		return type(path) == 'userdata' and path:IsBodyPath() and Parts.airAt(path:GetSystemBody()) > def.atmosphericPressureLimit
	end)
	return #out > 0 and table.concat(out, '; ') or nil
end

-- ---------------------------------------------------------------------------------------------------------------------
-- cs64: the parts to keep

local function reason(item) return item.why and Lang.GetResource('module-spareparts')[item.why]:interp(item.about or {}) or nil end

-- What the AI asks for: 'all_that_fits', or handles
local function wanted(station, def, fitted, keep)
	if keep == 'all_that_fits' then return ShipTrade.allThatFit(Game.player, station, def, fitted) end
	local out, seen = {}, {}
	for handle in (keep or ''):gmatch('[^%s,]+') do
		if not seen[handle] then seen[handle] = true; out[#out + 1] = Parts.find(handle) end
	end
	return out
end

-- Where the parts go, as one text
local function where(plan)
	local ship, hold = {}, {}
	for _, item in ipairs(plan.items) do
		if not item.to then error(item.part:GetName() .. ' cannot be kept: ' .. reason(item) .. (item.no_room and ', and the new hold has no room for it' or '') .. '. Nothing was done.', 0) end
		table.insert(item.to == 'ship' and ship or hold, item.part:GetName())
	end
	return (#ship > 0 and '. The yard moves into the new ship: ' .. table.concat(ship, ', ') or '') .. (#hold > 0 and '. The yard puts into the hold: ' .. table.concat(hold, ', ') or '')
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The deal. It returns the same as those in AIBridge.lua

function Ships.trade(station, a)
	local P, offer = Game.player, find(station, a.ship)
	-- The question was about one ship of the player. Another one, bought in the meantime, is not part of it
	local mine = P.shipId .. ' ' .. P.label
	a.instead_of = a.instead_of or mine
	if a.instead_of ~= mine then error('the player has another ship now. Nothing was done.', 0) end

	local def = offer.def
	local why = stuck(def)
	if why then error('the ' .. def.name .. ' cannot be bought: ' .. why .. '. Nothing was done.', 0) end
	local fitted, price = factory(def)
	-- cs64: 'all that fits' is what fitted when the player was asked. After the Yes it must still go to the same places
	local parts = wanted(station, def, fitted, a.keep)
	local plan = ShipTrade.plan(P, station, def, fitted, parts)
	local moves = where(plan)
	if a.keep then
		local list = {}
		for _, part in ipairs(parts) do list[#list + 1] = Parts.handleOf(part) end
		a.keep = table.concat(list, ' ')
		a.moves = a.moves or moves
		if a.moves ~= moves then error('the parts do not go to the same places any more. Nothing was done.', 0) end
	end
	local gets, loses = tradeIn(), losses(station, def, plan.fitted)
	local old = ShipDef[P.shipId]
	local text = string.format('Trade the ship: give the %s %s with all its %sparts for %s, and buy the %s %s for %s', old.name, P.label, #plan.items > 0 and 'other ' or '', money(gets - plan.extra), def.name, offer.label, money(price)) .. moves
	return { yard = #plan.items > 0, cost = price - gets + plan.extra, loses = loses, text = loses and text .. '. CAREFUL: ' .. loses or text, run = function()
		if not ShipTrade.takeOut(plan) then error('a part could not be taken out. All is as before', 0) end -- cs64
		PlayerState.AddMoney(gets - price - plan.extra)
		station:ReplaceShipOnSale(offer, { def = old, skin = P:GetSkin(), pattern = P.model.pattern, label = P.label })
		P:SetShipType(def.id)
		P:SetSkin(offer.skin)
		if offer.pattern then P.model:SetPattern(offer.pattern) end
		P:SetLabel(offer.label)

		local set, missing = P:GetComponent('EquipSet'), {}
		for _, f in ipairs(fitted) do
			local slot = set:GetSlotHandle(f.place)
			if not plan.sold[f.part] and not (slot and set:CanInstallInSlot(slot, f.part) and set:Install(f.part, slot)) then missing[#missing + 1] = f.part:GetName() end
		end
		local wrong = ShipTrade.putIn(plan) -- cs64
		P:SetFuelPercent(100)
		Parts.refreshScreen()
		return 'The main tank is full' .. (P:GetInstalledHyperdrive() and ', the hyperdrive has no fuel yet' or '')
			.. (#missing > 0 and '. NOT installed: ' .. table.concat(missing, ', ') or '') .. (#wrong > 0 and '. ' .. table.concat(wrong, '; ') or '')
	end }
end

-- ---------------------------------------------------------------------------------------------------------------------
-- What the AI can read

-- How many places of each kind, such as { weapon = 2, shield = 3 }
local function places(config)
	local out = {}
	for _, slot in pairs(config.slots) do
		local kind = slot.type:match('^[%w_]+')
		if kind ~= 'thruster' and kind ~= 'hyperdrive' then out[kind] = (out[kind] or 0) + (slot.count or 1) end
	end
	return out
end

local function facts(def, all)
	local config = HullConfig.GetHullConfig(def.id)
	local out = {
		type = def.name, class = (def.shipClass or ''):gsub('_', ' '), cargo_t = def.cargo, crew = def.minCrew .. '-' .. def.maxCrew, passengers_at_most = Passengers.GetMaxPassengersForHull(config),
		acceleration_g = round(push(def, 'FORWARD'), 1),
	}
	if all then
		local full = def.hullMass + def.fuelTankMass
		out.room_for_parts_m3, out.places, out.hull_t, out.fuel_t = def.equipCapacity, places(config), def.hullMass, def.fuelTankMass
		out.brakes_g, out.up_g = round(push(def, 'REVERSE'), 1), round(push(def, 'UP'), 1)
		out.speed_from_a_full_tank_km_s = round(def.effectiveExhaustVelocity * math.log(full / def.hullMass) / 1000)
		out.bears_air_of_atm = def.atmosphericPressureLimit
	end
	return out
end

-- The ships on sale, or one of them with all that is known
function Ships.onSale(station, a, array)
	local P, out, want = Game.player, array(), a.name and a.name:lower()
	local gets, purse = tradeIn(), PlayerState.GetMoney()
	local one = a.ship and find(station, a.ship)
	for _, offer in pairs(one and { one } or station:GetShipsOnSale()) do
		local def = offer.def
		if not want or def.name:lower():find(want, 1, true) then
			local fitted, price = factory(def)
			local ship = facts(def, one)
			ship.ship, ship.price, ship.cost_after_trade_in, ship.money_left = handleOf(offer), round(price), round(price - gets), round(purse - price + gets)
			ship.hyperdrive_class, ship.cannot_be_bought = ability(fitted, 'hyperclass'), stuck(def)
			if one then
				ship.before_you_buy, ship.comes_with = losses(station, def, fitted), array()
				for _, f in ipairs(fitted) do ship.comes_with[#ship.comes_with + 1] = f.part:GetName() end
				-- cs64: each part of ours, as if it were the only one
				ship.our_parts = array()
				for _, part in ipairs(ShipTrade.parts(P)) do
					local item = ShipTrade.plan(P, station, def, fitted, { part }).items[1]
					ship.our_parts[#ship.our_parts + 1] = { part = Parts.handleOf(part), name = part:GetName(), goes_into_the = item.to, costs = item.cost and round(item.cost) or nil, not_into_the_ship_because = reason(item) }
				end
				ship.all_that_fits_costs = ShipTrade.plan(P, station, def, fitted, ShipTrade.allThatFit(P, station, def, fitted)).extra
			end
			out[#out + 1] = ship
		end
	end
	table.sort(out, function(x, y) return x.price < y.price end)
	local mine = facts(ShipDef[P.shipId], one)
	mine.name, mine.trade_in, mine.hyperdrive_class, mine.cargo_on_board_t, mine.crew_on_board = P.label, gets, P['hyperclass_cap'] or 0, P.usedCargo, P:CrewNumber()
	return { station = station.label, ships = out, our_ship = mine, money = round(purse),
		note = "to buy a ship always gives ours in payment: nobody can sell a ship without buying one, but a cheaper one brings money ('cost_after_trade_in' below 0). All parts go with the old ship, at 80% of their price, except those that the player keeps; cargo and crew move over. "
			.. "The new one has only its factory parts and those that the yard moves for 'keep' in 'trade_ship', so keep money for an autopilot, a radar and the hyperdrive's fuel. " .. (one and '' or "'ship' with a handle shows one in full, with what is missing and where each of our parts would go. ") .. "pioneer_deal 'trade_ship' does it" }
end

return Ships
