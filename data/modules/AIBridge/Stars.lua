-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs10 -- CustomCodeDoc/change-sets/cs10-star-jumps.md
--
-- Other star systems: what the ship can reach, and a route with stops for fuel. It only reads; AIBridge.lua does the jump.

local Game = require 'Game'
local SystemPath = require 'SystemPath'

local M = {}

local SEARCH_LY = 80   -- how far to look. The number of stars grows with the cube of it
local MARGIN = 0.98    -- the range changes a little with the mass of the ship, so a route does not use all of it

local function round(x, n) local m = 10 ^ (n or 0); return math.floor(x * m + 0.5) / m end

function M.handle(path) return string.format('star:%d,%d,%d,%d', path.sectorX, path.sectorY, path.sectorZ, path.systemIndex) end

function M.path(handle)
	local x, y, z, i = tostring(handle):match('^star:(%-?%d+),(%-?%d+),(%-?%d+),(%d+)$')
	local ok, path = pcall(function() return x and SystemPath.New(tonumber(x), tonumber(y), tonumber(z), tonumber(i)) end)
	if not ok or not path then error("there is no star '" .. tostring(handle) .. "'. Use pioneer_stars to get handles. Nothing was done.", 0) end
	return path
end

-- The stars around the ship. Only the facts are kept, for one place and distance at a time
local kept = {}
local function around(ly)
	local here = Game.system.path
	if kept.path and kept.path:IsSameSystem(here) and kept.ly >= ly then return kept.stars end
	local stars = {}
	for i, s in ipairs(Game.system:GetNearbySystems(ly)) do
		stars[i] = { path = s.path, name = s.name, distance = here:DistanceTo(s.path), stations = #s:GetStationPaths() }
	end
	table.sort(stars, function(a, b) return a.distance < b.distance end)
	kept = { path = here, ly = ly, stars = stars }
	return stars
end

function M.forget() kept = {} end

local function drive()
	local d = Game.player:GetInstalledHyperdrive()
	if not d then error('this ship has no hyperdrive, so it cannot leave this system. pioneer_station shows the shop. Nothing was done.', 0) end
	return d
end

-- What a jump takes, whether or not the fuel for it is on board
local function jump(from, to)
	local P, d = Game.player, drive()
	local ly = from:DistanceTo(to)
	local now, full = d:GetRange(P)
	return { ly = ly, fuel = d:GetFuelUse(P, ly), seconds = d:GetDuration(P, ly), now = ly <= now, full = ly <= full }
end

-- Can the ship get fuel after the jump: there, or with the fuel that is left in a system that it can still reach?
local function wayOn(path, fuelUsed)
	if #path:GetStarSystem():GetStationPaths() > 0 then return true end
	local P, d = Game.player, drive()
	local left = d.storedFuel - fuelUsed
	if left <= 0 then return false end
	local function reach(to) return d:GetFuelUse(P, path:DistanceTo(to)) <= left * MARGIN end
	if #Game.system:GetStationPaths() > 0 and reach(Game.system.path) then return true end
	for _, s in ipairs(around(SEARCH_LY)) do if s.stations > 0 and not s.path:IsSameSystem(path) and reach(s.path) then return true end end
	return false
end

-- The fewest jumps, and of those the shortest way. Every stop has a station, so the ship can buy fuel there.
-- Returns a list of {path, name}, or nil
function M.route(to)
	local P, d, here = Game.player, drive(), Game.system.path
	local now, full = d:GetRange(P)
	local first = P:GetDockedWith() and full or now
	local whole = here:DistanceTo(to)
	if whole <= first then return { { path = to, name = to:GetStarSystem().name } } end
	if whole > SEARCH_LY or full <= 0 then return nil end
	local open = {}
	for _, s in ipairs(around(SEARCH_LY)) do
		if s.stations > 0 and not s.path:IsSameSystem(to) and s.distance + s.path:DistanceTo(to) <= whole * 1.4 + full then open[#open + 1] = s end
	end
	local target = { path = to, name = to:GetStarSystem().name }
	open[#open + 1] = target
	local edge, reach = { { path = here, way = 0 } }, first
	while #edge > 0 do
		local found, rest = {}, {}
		for _, s in ipairs(open) do
			local best
			for _, e in ipairs(edge) do
				local ly = e.path:DistanceTo(s.path)
				if ly <= reach * MARGIN and (not best or e.way + ly < best.way) then best = { path = s.path, name = s.name, way = e.way + ly, before = e } end
			end
			if best then
				found[#found + 1] = best
				if s == target then target.best = best end
			else rest[#rest + 1] = s end
		end
		if target.best then
			local out, at = {}, target.best
			while at.before do table.insert(out, 1, { path = at.path, name = at.name }); at = at.before end
			return out
		end
		edge, open, reach = found, rest, full
	end
	return nil
end

function M.names(route)
	local out = {}
	for i, r in ipairs(route) do out[i] = r.name end
	return table.concat(out, ', then ')
end

-- All about one star, as far as it can be known from here. Returns it, and the numbers of the jump
function M.about(path)
	local s, P = path:GetStarSystem(), Game.player
	local stations = #s:GetStationPaths()
	local law = s.lawlessness
	local out = {
		handle = M.handle(path), name = s.name, stations = stations, explored = s.explored or nil,
		distance_light_years = round(Game.system.path:DistanceTo(path), 2),
		people_millions = s.population > 0 and round(s.population * 1000, 1) or nil,
		faction = stations > 0 and s.faction and s.faction.name or nil,
		law = stations > 0 and (law < 0.25 and 'safe' or law < 0.5 and 'some crime' or law < 0.75 and 'dangerous' or 'very dangerous') or nil,
	}
	if path:IsSameSystem(Game.system.path) then out.note = 'the ship is in this system'; return out end
	if not P:GetInstalledHyperdrive() then out.jump = 'the ship has no hyperdrive'; return out end
	local j = jump(Game.system.path, path)
	if j.full then
		out.fuel_t, out.days = round(j.fuel, 2), round(j.seconds / 86400, 1)
		out.jump = j.now and 'possible now' or 'possible with a full hyperdrive tank'
	else
		out.jump = 'too far for one jump'
	end
	return out, j
end

function M.range()
	local d = drive()
	local now, full = d:GetRange(Game.player)
	return { now_light_years = round(now, 1), with_a_full_tank_light_years = round(full, 1), fuel_t = round(d.storedFuel, 2), tank_t = d.fuel_resv_size }
end

-- pioneer_stars
function M.look(a, array)
	if not Game.system then error('the ship is in hyperspace. Wait until it arrives.', 0) end
	local P = Game.player
	local out = { here = Game.system.name, hyperdrive = P:GetInstalledHyperdrive() and M.range() or 'none' }
	if a.target then
		local path = M.path(a.target)
		local about, j = M.about(path)
		out.star = about
		if j then
			if j.full then about.fuel_after_the_jump = wayOn(path, j.fuel) and 'yes: there, or in reach from there' or 'NO: the ship could not get away again' end
			if not j.now then
				local route = M.route(path)
				if route then
					out.route = array()
					for i, r in ipairs(route) do out.route[i] = { name = r.name, handle = M.handle(r.path) } end
					out.note = 'every stop on the route has a station. Dock there and fill the hyperdrive before the next jump'
				else
					out.note = 'no route found with a station at every stop, within ' .. SEARCH_LY .. ' light years'
				end
			end
		end
		return out
	end
	local want, found = a.name and a.name:lower(), {}
	local _, full = 0, 0
	if P:GetInstalledHyperdrive() then _, full = P:GetHyperspaceRange() end
	for _, s in ipairs(around(want and SEARCH_LY or math.max(full, 10))) do
		if want and s.name:lower():find(want, 1, true) or not want and s.distance <= math.max(full, 10) and (s.stations > 0 or a.empty) then found[#found + 1] = s end
	end
	out.stars = array()
	for i = 1, math.min(#found, a.limit or 12) do out.stars[i] = M.about(found[i].path) end
	out.found = #found
	out.note = want and 'searched within ' .. SEARCH_LY .. ' light years' or a.empty and 'all stars in reach' or 'only stars with stations. empty: true shows the others too'
	return out
end

local WHY = {
	NO_DRIVE = 'this ship has no hyperdrive', CURRENT_SYSTEM = 'the ship is already in this system', DRIVE_ACTIVE = 'the hyperdrive is already running',
	SAFETY_LOCKOUT = 'the hyperdrive is locked: the ship is not in free flight', OUT_OF_RANGE = 'it is out of range',
	INSUFFICIENT_FUEL = 'there is not enough fuel in the hyperdrive', WRONG_SHIP = 'the hyperdrive does not work in this ship',
}
function M.why(status) return WHY[status] or tostring(status) end

-- May the ship jump there at once? Ends with an error that says what to do instead. Returns the facts, and whether the ship could get stranded
function M.ready(path)
	local d = drive()
	if path:IsSameSystem(Game.system.path) then error('the ship is already in this system. Nothing was done.', 0) end
	local about, j = M.about(path)
	if not j.now then
		local now, full = d:GetRange(Game.player)
		local text = string.format('%s is %.1f light years away. The drive reaches %.1f with its fuel, and %.1f with a full tank. ', about.name, j.ly, now, full)
		if j.full then text = text .. "Fill the hyperdrive first: pioneer_deal 'refuel_hyperdrive' at a station."
		else
			local route = M.route(path)
			text = text .. (route and 'A route with stations: ' .. M.names(route) .. '. Jump to the first one.' or 'There is no route with a station at every stop.')
		end
		error(text .. ' Nothing was done.', 0)
	end
	return about, not wayOn(path, j.fuel)
end

-- Where to jump from a fight: the nearest safe star with a station, or else the least dangerous one
function M.refuge()
	if not Game.system or not Game.player:GetInstalledHyperdrive() then return nil end
	local now, best, lawless = (Game.player:GetHyperspaceRange()), nil, nil
	for _, s in ipairs(around(math.min(math.max(now, 1), SEARCH_LY))) do
		if s.stations > 0 and s.distance <= now * MARGIN then
			local law = s.path:GetStarSystem().lawlessness
			if law < 0.25 then return M.handle(s.path) end
			if not best or law < lawless then best, lawless = M.handle(s.path), law end
		end
	end
	return best
end

-- The game is strict only near a planet or a station. Around the centre of two stars its own check has no answer
function M.farEnough()
	local by = Game.player.frameBody
	if by and by.type == 'GRAVPOINT' then return true end
	return Game.player:IsHyperjumpAllowed() and true or false
end

-- Where the ship flies until it is far enough
function M.around()
	local by = Game.player:GetDockedWith() or Game.player.frameBody
	if by and by:isa('SpaceStation') then
		local parent = by:GetSystemBody().parent
		for _, b in ipairs(require 'Space'.GetBodies()) do
			if parent and b.path and b.path.bodyIndex == parent.path.bodyIndex and b.path:IsBodyPath() then return b end
		end
		return nil
	end
	return by
end

-- The route on the player's own star map
function M.show(route)
	local map = Game.sectorView
	map:ClearRoute()
	for _, r in ipairs(route) do map:AddToRoute(r.path) end
	Game.player:SetHyperspaceTarget(route[1].path)
	require 'pigui.modules.hyperjump-planner'.updateRouteList()
end

return M

--====================================================================================\
-- Change Log (oldest first; add new entries at the end)
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
-- 2026-12-26 - cs10: First version: star systems in reach, and a route with stops for fuel.
--------------------------------------------------------------------------------------/
