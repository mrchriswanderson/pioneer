-- Copyright (c) 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- B-337 -- CustomCodeDoc/2026-12-30-ship-ratings.md
--
-- Not a part of the game: measure-ships.sh puts it into a copy of the data. The autopilot flies one ship of each kind at the same time,
-- with a full tank and a full hold and no equipment. Each result is one line of JSON, and ship-rate.ts compares it with the formulas.

local Commodities = require 'Commodities'
local Event = require 'Event'
local Game = require 'Game'
local Plan = require 'modules.MeasureShips.Plan' -- written by measure-ships.sh: { ships, tests, km, rounds }
local ShipDef = require 'ShipDef'
local Space = require 'Space'
local Timer = require 'Timer'

local STEP = 0.5          -- game seconds between two looks at a ship
local LIMIT = { trip = 900, dock = 900, land = 7200 } -- game seconds, after which a flight counts as not finished
local AGAIN = 15          -- game seconds until a ship asks again for a free bay
local ORBIT = 1.15        -- where a landing begins, in radii of the planet

local function out(kind, text) print('[SHIPS] ' .. kind .. ' ' .. text) end

local function json(t)
	local parts = {}
	for _, k in ipairs { 'ship', 'test', 'result', 'km', 'mass_t', 'seconds', 'fuel', 'hull_lost', 'turned', 'top_speed', 'waited' } do
		local v = t[k]
		if type(v) == 'number' then parts[#parts + 1] = string.format('"%s":%.4f', k, v)
		elseif v ~= nil then parts[#parts + 1] = string.format('"%s":"%s"', k, tostring(v)) end
	end
	return '{' .. table.concat(parts, ',') .. '}'
end

local orbital, ground
local flights, left = {}, {}

local function nearest(isGround)
	local best
	for _, s in ipairs(Space.GetBodies('SpaceStation')) do
		if s:IsGroundStation() == isGround and (not best or Game.player:DistanceTo(s) < Game.player:DistanceTo(best)) then best = s end
	end
	return best or error(isGround and 'no port on the ground' or 'no station in orbit')
end

local function begin(f, test)
	f.test, f.from, f.fuel, f.hull, f.turned, f.top, f.waited, f.done = test, Game.time, f.ship.fuel, f.ship:GetHullPercent(), 0, 0, 0, nil
	f.goal = test == 'land' and ground or orbital
	f.start_km = f.ship:DistanceTo(f.goal) / 1000
	if test == 'trip' then f.ship:AIFlyTo(f.goal) else f.ship:AIDockWith(f.goal) end
end

local function report(f, result)
	local alive = f.ship:exists()
	out('RESULT', json {
		ship = f.id, test = f.test, result = result, km = f.start_km, mass_t = f.mass, seconds = Game.time - f.from - f.waited, waited = f.waited,
		fuel = alive and f.fuel - f.ship.fuel or nil, hull_lost = alive and f.hull - f.ship:GetHullPercent() or nil, turned = f.ship.GetMotion and f.turned or nil, top_speed = f.top,
	})
end

local function spawn(id, test)
	local ship
	if test == 'land' then
		local planet = ground.frameBody
		local r = planet:GetPhysicalRadius() * ORBIT
		ship = Space.SpawnShipOrbit(id, planet, r, r)
	else
		ship = Space.SpawnShipNear(id, orbital, Plan.km, Plan.km) -- at rest, seen from the station
	end
	ship:SetFuelPercent(100)
	local hold = ship:GetComponent('CargoManager')
	local tons = math.floor(hold:GetFreeSpace())
	if tons > 0 and not hold:AddCommodity(Commodities.metal_ore, tons) then error(id .. ' does not take its cargo') end
	local f = { id = id, ship = ship, mass = ship.staticMass + ship.fuelMassLeft }
	flights[f] = true
	begin(f, test)
end

local function drop(f)
	flights[f] = nil
	if f.ship:exists() then f.ship:Explode() end -- its bay is free again
end

-- The next flight of this ship, or none
local function finish(f, result)
	report(f, result)
	if f.test == 'trip' and result == 'ok' then begin(f, 'dock') else drop(f) end
end

local function watch(f)
	local ship = f.ship
	if not ship:exists() then return finish(f, 'lost') end
	if ship:GetHullPercent() < f.hull - 0.5 and f.test == 'trip' then return finish(f, 'hit something') end
	if f.test ~= 'trip' and ship:GetDockedWith() == f.goal then return finish(f, 'ok') end
	if Game.time - f.from > LIMIT[f.test] + f.waited then return finish(f, 'not finished') end
	f.top = math.max(f.top, ship:GetVelocityRelTo(f.goal):length())
	if ship.GetMotion then f.turned = f.turned + math.deg((ship:GetMotion()):length()) * STEP end
	if f.done then
		if f.done == 'NONE' then
			if f.test == 'trip' then return finish(f, 'ok') end
		elseif f.done == 'REFUSED_PERM' then -- all bays are taken
			if Game.time - f.asked < AGAIN then return end
			f.waited = f.waited + Game.time - f.asked
			f.done = nil
			return ship:AIDockWith(f.goal)
		else
			return finish(f, f.done)
		end
	end
end

Event.Register('onAICompleted', function(ship, why)
	for f in pairs(flights) do
		if f.ship == ship then f.done, f.asked = why or 'NONE', Game.time end
	end
end)

local finished, shown
local function update()
	if finished then return true end
	-- a copy, because a flight that ends leaves the list
	local now = {}
	for f in pairs(flights) do now[#now + 1] = f end
	for _, f in ipairs(now) do watch(f) end
	if #now ~= shown then shown = #now; out('PROGRESS', string.format('%d ships fly, %d rounds to go', #now, #left)) end
	if next(flights) then return end
	local round = table.remove(left, 1)
	if not round then finished = true; out('END', ''); return true end
	-- Near its goal the autopilot's own steering counts, so that part is flown at 1x. The way down from an orbit is long
	Game.SetTimeAcceleration(round == 'land' and '10x' or '1x', true)
	for _, id in ipairs(Plan.ships) do spawn(id, round) end
end

Event.Register('onGameStart', function()
	local ok, why = pcall(function()
		for _, id in ipairs(Plan.ships) do if not ShipDef[id] then error('there is no ship ' .. id) end end
		orbital, ground = nearest(false), nearest(true)
		Game.player:SetInvulnerable(true)
		for _ = 1, Plan.rounds do for _, test in ipairs(Plan.tests) do left[#left + 1] = test end end
	end)
	if not ok then out('ERROR', tostring(why)); return end
	Timer:CallEvery(STEP, function()
		local good, reason = pcall(update)
		if not good then finished = true; out('ERROR', tostring(reason)) end
		return finished
	end)
end)
