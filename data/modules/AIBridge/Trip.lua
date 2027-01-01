-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs93 -- CustomCodeDoc/change-sets/cs93-split-ai-bridge.md
--
-- Before a launch: how long a trip takes, and what would stop the ship or spoil the trip. It only reads.

local Character = require 'Character'
local Game = require 'Game'
local PlayerState = require 'PlayerState'
local Stars = require 'modules.AIBridge.Stars'
local Json = require 'modules.AIBridge.Json'
local State = require 'modules.AIBridge.State'
local Look = require 'modules.AIBridge.Look'
local Station = require 'modules.AIBridge.Station'

local array = Json.array
local round, km, money = State.round, State.km, State.money
local findBody, hasRadar = Look.findBody, Look.hasRadar
local dueInfo, placeInfo, missionPage = Station.dueInfo, Station.placeInfo, Station.missionPage

-- How long the autopilot needs, about: full thrust to the middle, then braking. It keeps a part of the fuel back, so a ship
-- with little fuel flies slower. This leaves out turning, planets in the way and the landing.
local function tripTo(b)
	local P = Game.player
	local acceleration, distance, all = P:GetAcceleration('forward'), P:DistanceTo(b), P:GetRemainingDeltaV()
	local fuel = P.fuel / 100
	if acceleration <= 0 or fuel < 0.001 then return nil end
	local keep = fuel < 0.5 and fuel / 2 or 0.25
	local best, top = math.sqrt(acceleration * distance), 0.47 * all * (fuel - keep) / fuel
	local speed = math.min(best, top)
	local seconds = distance / speed + speed / acceleration
	return { seconds = seconds, coasts = top < best, days = round(seconds / 86400, 2), uses_fuel_percent = round(P.fuel * 2 * speed / all) }
end

-- Before a launch: what would stop the ship or spoil the trip. It reads only.
local function check(a)
	local P, stops, warns = Game.player, array(), array()
	local function stop(s) stops[#stops + 1] = s end
	local function warn(s) warns[#warns + 1] = s end
	local docked = P:GetDockedWith()

	if (P['autopilot_cap'] or 0) < 1 then stop('the ship has no autopilot') end
	if not P:HasCorrectCrew() then stop('too few or too many crew members') end
	local _, debt = PlayerState.GetCrimeOutstanding()
	if debt > 0 then (docked and stop or warn)('an unpaid fine of ' .. money(debt)) end
	local fuel, hull = string.format('fuel is at %.0f%%', P.fuel), string.format('the hull is at %.0f%%', P:GetHullPercent())
	if P.fuel < 5 then stop(fuel) elseif P.fuel < 50 then warn(fuel) end
	if P:GetHullPercent() < 50 then stop(hull) elseif P:GetHullPercent() < 99.5 then warn(hull) end
	local care = debt > 0 or P.fuel < 50 or P:GetHullPercent() < 99.5
	if not hasRadar() then warn('no radar: no warning of ships that come near' .. (docked and '. pioneer_station shows the shop' or '')) end

	local trip
	if a.target and a.target:find('^star:') then
		local ok, about, stranded = pcall(Stars.ready, Stars.path(a.target))
		if not ok then stop(about) else
			trip = { to = about.name, light_years = about.distance_light_years, days_in_hyperspace = about.days, hyperdrive_fuel_t = about.fuel_t }
			if stranded then warn('there is no fuel at ' .. about.name .. ', and the ship could not get away again') end
			if about.stations == 0 then warn('there is no station at ' .. about.name) end
			if P.fuel < 80 then warn('stations are often far from where the ship arrives: a full main tank is better') end
		end
	elseif a.target then
		local b = findBody(a.target)
		trip = tripTo(b)
		if not trip then stop('there is no fuel for a trip') else
			trip.to, trip.distance_km = b.label, km(P:DistanceTo(b))
			if trip.coasts and P.fuel < 95 then warn('with a full tank this trip is faster') end
			trip.seconds = nil
		end
	end

	local jobs = array()
	for _, m in pairs(Character.persistent.player.missions) do
		-- a pickup mission goes to the cargo first, and then back to the client
		local waiting = m.pickup and not m.cargo_picked_up
		local where = placeInfo(m.pickup and m.cargo_picked_up and m.domicile or m.location or m.destination)
		local job = { type = m:GetTypeDescription(), to = where, due = dueInfo(m.due) }
		for _, action in ipairs(missionPage(m).customActions or {}) do
			if action.id == 'cargorun_load_cargo' and action.enabled() then stop('the cargo of a mission waits here: pioneer_load_cargo'); break end
		end
		if waiting then
			job.cargo = 'to be picked up there'
			if m.amount and P:GetComponent('CargoManager'):GetFreeSpace() < m.amount then warn(string.format('a mission needs %d t of free cargo space', m.amount)) end
		end
		if where and where.handle then
			local need = tripTo(findBody(where.handle))
			if need and type(m.due) == 'number' then
				local left, both = m.due - Game.time, need.seconds * (waiting and 2 or 1)
				job.trip_days = round(both / 86400, 2)
				if left < both then warn('too late for the mission to ' .. where.name .. ': the trip takes about ' .. job.trip_days .. ' days')
				elseif left < both * 1.3 then warn('little time for the mission to ' .. where.name) end
			end
		elseif where and where.distance_light_years then
			local ok, route = pcall(Stars.route, Stars.path(where.star))
			job.jumps = ok and route and Stars.names(route) or nil
			job.note = ok and route and 'in another star system: pioneer_stars shows the way, pioneer_jump flies it. Add some days for each flight inside a system'
				or 'in another star system, and there is no safe route for this ship'
		end
		jobs[#jobs + 1] = job
	end
	return { ready = #stops == 0, must_be_solved = stops, tell_the_player = warns, trip = trip, missions = jobs,
		next = docked and care and "pioneer_deal 'take_care' does fuel, repair, fine and hyperdrive in one step" or nil }
end

return {
	check = check,
}

-- Change log (oldest first)
-- 2027-01-01 - cs93: First version. The code comes from AIBridge.lua, and does the same as before (B-333).
