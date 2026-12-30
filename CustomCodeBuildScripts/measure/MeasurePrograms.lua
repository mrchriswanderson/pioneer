-- Copyright (c) 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- cs28 -- CustomCodeDoc/change-sets/cs28-ship-computer.md
--
-- Not a part of the game: measure-fights.sh --programs puts it into a copy of the data. When should a program run away? It flies the
-- practice fights many times at once, each with another rule for running, and prints how often the ship wins, is lost or gets away.
-- The rules are written here in Lua of the game, not run in the room. They see everything as late as the first ship computer.

local CombatPilots = require 'modules.CombatPilots.CombatPilots'
local Engine = require 'Engine'
local Event = require 'Event'
local Game = require 'Game'
local Plan = require 'modules.MeasureFights.Plan'
local Practice = require 'modules.AIBridge.Practice'
local Space = require 'Space'
local Timer = require 'Timer'

local LOOK_S, LATE_S = 1.0, 0.6 -- a look each second, and the order leaves this much later
local LIMIT_S = 120             -- a ship that lives this long has got away, or the fight is even
local SHIPS = 330               -- about how many ships fight at the same time

-- Each rule: own shields and hull, and shields and hull of the enemy. True: run
local rules = {
	{ 'never', function() return false end },
	{ 'shields below 30 (first version)', function(s, h) return s < 30 or h < 50 end },
	{ 'shields below 60', function(s, h) return s < 60 or h < 50 end },
	{ 'behind by 60, at shields below 60', function(s, h, es, eh) return s < 60 and s + h < es + eh - 60 end },
	{ 'behind by 30, at hull below 70', function(s, h, es, eh) return h < 70 and s + h < es + eh - 30 end },
}

local function out(...) print('[MEASURE] ' .. string.format(...)) end

local queue, fights, side, sums, order = {}, {}, {}, {}, {}
local anchor, station, finished

local function begin(q)
	local us = Space.SpawnShipNear('coronatrix', anchor, 500, 20000)
	Practice.install(us, Practice.PLAYER)
	us:SetShieldsPercent(100)
	local f = { q = q, us = us, them = {}, looks = {}, started = Game.time }
	local pilot = CombatPilots.pick(Practice.PILOT_THREAT)
	for i, ship in ipairs(q.scenario.ships) do
		local e = Space.SpawnShipNear(ship[1], us, 5, 5)
		Practice.install(e, ship[2])
		CombatPilots.assign(e, pilot)
		e:SetShieldsPercent(100)
		e:AIKill(us)
		f.them[i], side[e] = e, f
	end
	side[us] = f
	fights[f] = true
end

local function nearest(f)
	local best, d
	for _, e in ipairs(f.them) do
		if e:exists() then
			local x = f.us:DistanceTo(e)
			if not d or x < d then best, d = e, x end
		end
	end
	return best
end

local function finish(f, how)
	local sum = f.q.sum
	sum[how] = sum[how] + 1
	if how ~= 'lost' then sum.hull = sum.hull + f.us:GetHullPercent() end
	if f.ran then sum.ran = sum.ran + 1 end
	fights[f] = nil
	for _, s in ipairs { f.us, table.unpack(f.them) } do side[s] = nil; if s:exists() then s:Explode() end end
end

local function look(f)
	if not f.us:exists() then return finish(f, 'lost') end
	local e = nearest(f)
	if not e then return finish(f, 'won') end
	if Game.time - f.started > LIMIT_S then return finish(f, f.ran and 'away' or 'open') end
	for _, s in ipairs(f.them) do if s:exists() and not s:GetCurrentAICommand() then s:AIKill(f.us) end end
	if f.ran or not f.hit then return end
	local us = f.us
	local run = f.q.rule[2](us:GetShieldsPercent() or 100, us:GetHullPercent(), e:GetShieldsPercent() or 0, e:GetHullPercent())
	Timer:CallAt(Game.time + LATE_S, function()
		if not fights[f] or not us:exists() or f.ran then return end
		if run then f.ran = true; us:AIDockWith(station)
		elseif e:exists() and f.target ~= e then f.target = e; us:AIKill(e) end
	end)
end

local function update()
	if finished then return end
	if not next(fights) then
		if #queue == 0 then
			finished = true
			out('| Fight | Runs at | Won | Lost | Got away | Open | Hull of those that live |')
			out('| --- | --- | --- | --- | --- | --- | --- |')
			for _, s in ipairs(order) do
				local n = s.won + s.lost + s.away + s.open
				out('| %s | %s | %d%% | %d%% | %d%% | %d%% | %d%% |', s.fight, s.rule, 100 * s.won / n + 0.5, 100 * s.lost / n + 0.5, 100 * s.away / n + 0.5, 100 * s.open / n + 0.5, s.hull / math.max(n - s.lost, 1))
			end
			return out('END')
		end
		local ships = 0
		while #queue > 0 and ships < SHIPS do
			local q = table.remove(queue, Engine.rand:Integer(1, #queue))
			begin(q)
			ships = ships + 1 + #q.scenario.ships
		end
		Game.SetTimeAcceleration('1x')
		return out('PROGRESS %d fights to go', #queue)
	end
	for f in pairs(fights) do look(f) end
end

Event.Register('onShipHit', function(ship, by)
	local f = side[ship]
	if f and ship == f.us then f.hit = true end
end)

Event.Register('onGameStart', function()
	anchor = Space.SpawnShip('coronatrix', 4, 5)
	station = Space.GetBodies('SpaceStation')[1]
	for _, s in ipairs(Practice.scenarios) do
		if s.ships and not s.pirates and not s.toll and not s.masked and (not Plan.only or s.id:find(Plan.only)) then
			for _, rule in ipairs(rules) do
				local sum = { fight = s.name, rule = rule[1], won = 0, lost = 0, away = 0, open = 0, ran = 0, hull = 0 }
				order[#order + 1] = sum
				for _ = 1, Plan.rounds do queue[#queue + 1] = { scenario = s, rule = rule, sum = sum } end
			end
		end
	end
	Timer:CallEvery(LOOK_S, function()
		local ok, why = pcall(update)
		if not ok then finished = true; out('ERROR %s', why) end
	end)
end)
