-- Copyright (c) 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- B-337 -- CustomCodeDoc/2026-12-30-ship-ratings.md
--
-- Not a part of the game: measure-ships.sh puts it into a copy of the data. The autopilot flies one ship of each kind at the same time,
-- with a full tank and a full hold and no equipment. Each result is one line of JSON, and ship-rate.ts compares it with the formulas.

local Commodities = require 'Commodities'
local Event = require 'Event'
local Game = require 'Game'
local Plan = require 'modules.MeasureShips.Plan' -- written by measure-ships.sh: { ships, tests, km, rounds, empty, gap, trace }
local ShipDef = require 'ShipDef'
local Space = require 'Space'
local Timer = require 'Timer'

local STEP = 0.5          -- game seconds between two looks at a ship
local LIMIT = { trip = 900, dock = 900, land = 4800, takeoff = 1800, leave = 900 } -- game seconds, after which a flight counts as not finished
local AGAIN = 15          -- game seconds until a ship asks again for a free bay
local WAIT = 1800         -- game seconds that a ship waits for a free bay, before it counts as too large for the place
local AWAY = { takeoff = 100000, leave = 20000 } -- meters above the planet, or from the station, where the flight ends
local TRACE = 120         -- game seconds between two notes about a landing
local CLEAR = 60          -- meters that a ship moves out of its bay before the autopilot gets the order: inside, it gets stuck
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

-- Not frameBody: a port has none
local function planetOf(station) return Space.GetBody(station.path:GetSystemBody().parent.index) or error('no planet for ' .. station.label) end

local function begin(f, test)
	f.test, f.from, f.fuel, f.hull, f.turned, f.top, f.waited, f.done = test, Game.time, f.ship.fuel, f.ship:GetHullPercent(), 0, 0, 0, nil
	f.seen = nil
	f.now = f.fuel
	f.goal = (test == 'land' or test == 'takeoff') and ground or orbital
	f.start_km = f.ship:DistanceTo(f.goal) / 1000
	if test == 'trip' then f.ship:AIFlyTo(f.goal)
	elseif AWAY[test] then f.launched = f.ship:Undock()
	else f.ship:AIDockWith(f.goal) end
end

local function report(f, result)
	local alive = f.ship:exists()
	out('RESULT', json {
		ship = f.id, test = f.test, result = result, km = f.start_km, mass_t = f.mass, seconds = Game.time - f.from - f.waited, waited = f.waited,
		fuel = alive and f.fuel - f.now or nil, hull_lost = alive and f.hull - f.ship:GetHullPercent() or nil, turned = f.ship.GetMotion and f.turned or nil, top_speed = f.top,
	})
end

local function spawn(id, test)
	local ship
	if test == 'land' then
		local planet = planetOf(ground)
		local r = planet:GetPhysicalRadius() * ORBIT
		ship = Space.SpawnShipOrbit(id, planet, r, r)
	elseif AWAY[test] then
		ship = Space.SpawnShipDocked(id, test == 'takeoff' and ground or orbital)
		if not ship then return false end -- no free bay that it fits into
	else
		ship = Space.SpawnShipNear(id, orbital, Plan.km, Plan.km) -- at rest, seen from the station
	end
	ship:SetFuelPercent(100)
	local hold = ship:GetComponent('CargoManager')
	local tons = Plan.empty and 0 or math.floor(hold:GetFreeSpace())
	if tons > 0 and not hold:AddCommodity(Commodities.metal_ore, tons) then error(id .. ' does not take its cargo') end
	local f = { id = id, ship = ship, mass = ship.staticMass + ship.fuelMassLeft }
	flights[f] = true
	if test == 'land' then
		local planet = planetOf(ground):GetSystemBody()
		out('TRACE', string.format('%s weighs %.0f t. Its thrusters push up with %.1f m/s2, and the planet pulls with %.1f', id, f.mass, ShipDef[id].linearThrust.UP / f.mass / 1000, planet.gravity))
	end
	begin(f, test)
	return true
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

local queue, queued = {}, 0 -- ships that wait for a bay to start from

-- A ship that leaves a port or a station: first out of the bay, then the autopilot
local function watchStart(f)
	local ship = f.ship
	f.now = ship.fuel
	-- A station lets one ship at a time through a gate, and refuses the others without a message. The flight begins when it may go
	if not f.launched then
		if Game.time - f.from > WAIT then return finish(f, 'the station never let it go') end
		f.launched = ship:Undock()
		if f.launched then f.from, f.waited = Game.time, 0 end
		return
	end
	if Game.time - f.from > LIMIT[f.test] then return finish(f, f.out and 'not finished' or 'stayed in the bay') end
	if not f.out then
		if ship.flightState ~= 'FLYING' then return end
		f.free = f.free or ship:DistanceTo(f.goal)
		-- after 30 s it gets the order anyway, because above a port the ship may just hang there
		f.free_at = f.free_at or Game.time
		if math.abs(ship:DistanceTo(f.goal) - f.free) < CLEAR and Game.time - f.free_at < 30 then return end
		f.out = true
		if f.test == 'takeoff' then ship:AIEnterLowOrbit(planetOf(ground)) else ship:AIFlyTo(planetOf(orbital)) end
		return
	end
	f.top = math.max(f.top, ship:GetVelocityRelTo(f.goal):length())
	if ship.GetMotion then f.turned = f.turned + math.deg((ship:GetMotion()):length()) * STEP end
	local far = f.test == 'takeoff' and ship:GetAltitudeRelTo(planetOf(ground)) or ship:DistanceTo(f.goal)
	if far >= AWAY[f.test] then return finish(f, 'ok') end
	if f.done and f.done ~= 'NONE' then return finish(f, f.done) end
end

-- Where and how fast a ship was when its hull lost something. Within STEP, so the place is a bit off
local function watchHull(f)
	local hull = f.ship:GetHullPercent()
	if hull < (f.seen or f.hull) - 0.001 then
		local near, meters -- the closest other ship: did they ram each other?
		for o in pairs(flights) do
			local d = o ~= f and o.ship:exists() and o.ship:DistanceTo(f.ship)
			if d and d < (meters or 1000) then near, meters = o.id, d end
		end
		out('HIT', string.format('%s %s: %.2f%% of the hull after %.1f s, %.0f m from %s, %.1f m/s, %s, autopilot %s, near: %s', f.id, f.test, (f.seen or f.hull) - hull,
			Game.time - f.from, f.ship:DistanceTo(f.goal), f.goal.label, f.ship:GetVelocityRelTo(f.goal):length(), f.ship.flightState,
			(f.out or not AWAY[f.test]) and 'on' or 'not yet', near and string.format('%s at %.0f m', near, meters) or 'no ship'))
	end
	f.seen = hull
end

-- Where a slow landing is, to see what it waits for
local function trace(f)
	if (f.test ~= 'land' and not Plan.trace) or Game.time - (f.traced or 0) < (Plan.trace or TRACE) then return end
	f.traced = Game.time
	local planet, ship = planetOf(f.goal), f.ship
	local up, speed = ship:GetPositionRelTo(planet):normalized(), ship:GetVelocityRelTo(planet)
	local climb = speed:dot(up)
	local push = ship:GetThrusterState()
	out('TRACE', string.format('%s %.0f s: %.1f km high, %.0f km from the port, climbs %.1f m/s, sideways %.1f m/s, push %.2f %.2f %.2f, fuel %.2f, %s, wheels %.1f, time %s, %s %s', f.id, Game.time - f.from,
		ship:GetAltitudeRelTo(planet) / 1000, ship:DistanceTo(f.goal) / 1000, climb, (speed - up * climb):length(), push.x, push.y, push.z, ship.fuel, ship.flightState, ship:GetWheelState(),
		tostring(Game.GetTimeAcceleration()), f.done or ship:GetCurrentAICommand() or 'no autopilot', ship.GetAIStatus and ship:GetAIStatus() or ''))
end

local function watch(f)
	local ship = f.ship
	if not ship:exists() then return finish(f, 'lost') end
	watchHull(f)
	trace(f)
	if ship:GetHullPercent() < f.hull - 0.5 and f.test == 'trip' then return finish(f, 'hit something') end
	if AWAY[f.test] then return watchStart(f) end
	if f.test ~= 'trip' and ship:GetDockedWith() == f.goal then return finish(f, 'ok') end
	f.now = ship.fuel -- a station fills the tank at once, so the last look before it counts
	if Game.time - f.from > LIMIT[f.test] + f.waited then return finish(f, 'not finished') end
	f.top = math.max(f.top, ship:GetVelocityRelTo(f.goal):length())
	if ship.GetMotion then f.turned = f.turned + math.deg((ship:GetMotion()):length()) * STEP end
	if f.done then
		if f.done == 'NONE' then
			if f.test == 'trip' then return finish(f, 'ok') end
		elseif f.done == 'REFUSED_PERM' then -- all bays are taken
			if Game.time - f.asked < AGAIN then return end
			f.waited = f.waited + Game.time - f.asked
			if f.waited > WAIT then return finish(f, 'no bay') end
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
local AT_GATE, started = { trip = true, leave = true }, 0 -- the tests that end or begin at the gate of the station
local function update()
	if finished then return true end
	-- a copy, because a flight that ends leaves the list
	local now = {}
	for f in pairs(flights) do now[#now + 1] = f end
	for _, f in ipairs(now) do watch(f) end
	if #now ~= shown then shown = #now; out('PROGRESS', string.format('%d ships fly, %d rounds to go', #now, #left)) end
	-- A bay that got free takes the next ship that fits
	-- With a gap they start one after the other, so that they don't ram each other at the gate
	local gap = AT_GATE[queue[#queue] and queue[#queue][2]] and Plan.gap or 0
	if gap > 0 then
		if Game.time - started >= gap and spawn(queue[#queue][1], queue[#queue][2]) then table.remove(queue); started, queued = Game.time, Game.time end
	else for i = #queue, 1, -1 do
		if spawn(queue[i][1], queue[i][2]) then table.remove(queue, i); queued = Game.time end
	end end
	if next(flights) then return end
	if #queue > 0 then
		if Game.time - queued < math.max(AGAIN, 2 * Plan.gap) then return end
		for _, q in ipairs(queue) do out('RESULT', json { ship = q[1], test = q[2], result = 'no bay' }) end
		queue = {}
	end
	local round = table.remove(left, 1)
	if not round then finished = true; out('END', ''); return true end
	-- Near its goal the autopilot's own steering counts, so that part is flown at 1x. The way down from an orbit is long
	Game.SetTimeAcceleration((round == 'land' or round == 'takeoff') and '10x' or '1x', true)
	queued = Game.time
	for _, id in ipairs(Plan.ships) do if (Plan.gap > 0 and AT_GATE[round]) or not spawn(id, round) then table.insert(queue, 1, { id, round }) end end
end

Event.Register('onGameStart', function()
	local ok, why = pcall(function()
		for _, id in ipairs(Plan.ships) do if not ShipDef[id] then error('there is no ship ' .. id) end end
		orbital, ground = nearest(false), nearest(true)
		Game.player:SetInvulnerable(true)
		out('PLACE', string.format('%s; %s on %s', orbital.label, ground.label, planetOf(ground).label))
		for _ = 1, Plan.rounds do for _, test in ipairs(Plan.tests) do left[#left + 1] = test end end
	end)
	if not ok then out('ERROR', tostring(why)); return end
	Timer:CallEvery(STEP, function()
		local good, reason = pcall(update)
		if not good then finished = true; out('ERROR', tostring(reason)) end
		return finished
	end)
end)
