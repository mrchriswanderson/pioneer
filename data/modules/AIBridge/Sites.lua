-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs61 -- CustomCodeDoc/change-sets/cs61-loose-ore.md
--
-- The ore that a miner leaves floating at an asteroid. Loose rocks drift apart, many kilometers in an hour, so nobody could collect them
-- after a flight to a station. When the ship leaves, the game takes them away and remembers their tons for each asteroid. When the mining
-- program comes back, it asks for them, and a few float around the ship again.
-- Also here: whose turn it is, a hold of that ore or a hold of what the miner keeps (Chris).

local Commodities = require 'Commodities'
local Engine = require 'Engine'
local Event = require 'Event'
local Game = require 'Game'
local Rocks = require 'Rocks'
local Serializer = require 'Serializer'
local Space = require 'Space'
local Timer = require 'Timer'

local Sites = {}

Sites.LEFT = 15e3      -- metres: the ship has left when it is so high above the ground, or somewhere else
Sites.MOST_T = 1000    -- remembered for each asteroid. More is lost
Sites.AT_ONCE = 8      -- so many rocks float around the ship at once, so that the game stays fast
local EVERY_S = 10     -- seconds of game time between two looks for rocks that are left behind
local NEAR, FAR = 200, 600 -- metres from the ship
local RISE = 5         -- m/s, away from the ground. They need minutes to fall

-- by the index of the asteroid in its star system: { goods = { metal_ore = 40 }, now, last, loaded }
--   now     the turn of this visit: 'ore', 'best', or 'drained' when all ore was collected
--   last    the turn of the visit before, 'ore' or 'best'. A visit ends when the ship docks with something mined
local sites, loaded = {}, nil

local function site(body)
	local i = body:GetSystemBody().index
	sites[i] = sites[i] or { goods = {} }
	return sites[i]
end

local function isAsteroid(body)
	local sbody = body and body:GetSystemBody()
	return sbody ~= nil and sbody.type == 'PLANET_ASTEROID'
end

-- The tons and the worth at usual prices. keep: a set of kinds, or nil for all
function Sites.floating(body, keep)
	local tons, worth, goods = 0, 0, {}
	for name, t in pairs(site(body).goods) do
		if t > 0 and (not keep or keep[name]) then
			tons, worth, goods[name] = tons + t, worth + t * Commodities[name].price, t
		end
	end
	return tons, worth, goods
end

-- Remembers so many tons of ore at an asteroid
function Sites.add(body, name, tons)
	local s, all = site(body), Sites.floating(body)
	local t = math.min(tons, Sites.MOST_T - all)
	if t > 0 then s.goods[name] = (s.goods[name] or 0) + t end
end

-- Takes away the rocks at asteroids that the ship has left. Rubbish and boxes stay, as before, until their time is over
function Sites.gather()
	local P = Game.player
	if not P or not P:exists() or P:GetFlightState() == 'HYPERSPACE' then return end
	local target = P:GetNavTarget()
	for _, c in ipairs(Space.GetBodies('CargoBody')) do
		if c:exists() and c:IsRock() and c ~= target then
			local moon, kind = c.frameBody, Rocks.kindOf(c)
			if kind and kind ~= Commodities.rubbish and isAsteroid(moon) and P:GetAltitudeRelTo(moon) > Sites.LEFT then
				Sites.add(moon, kind.name, c:GetTons())
				Space.TakeRock(c)
			end
		end
	end
end

-- Whose turn is it? 'ore': everything that floats here. 'best': only what the miner keeps
function Sites.turn(body, keep)
	if not keep then return 'ore' end
	local s = site(body)
	if s.now then return s.now == 'ore' and 'ore' or 'best' end
	local others = Sites.floating(body) - Sites.floating(body, keep)
	return others > 0 and s.last ~= 'ore' and 'ore' or 'best'
end

-- The mining starts, with this turn
function Sites.start(body, turn)
	local s = site(body)
	if s.now ~= 'drained' or turn == 'ore' then s.now = turn end
end

function Sites.drained(body) site(body).now = 'drained' end
function Sites.caught(body) site(body).loaded = true end

-- Lets remembered rocks float around the ship. keep: a set of kinds, or nil for all. most: the tons of the heaviest. Returns how many
function Sites.place(body, keep, most)
	local s, count = site(body), 0
	local names = {}
	for name in pairs(select(3, Sites.floating(body, keep))) do names[#names + 1] = name end
	table.sort(names, function(a, b) return Commodities[a].price > Commodities[b].price end) -- the best first
	for _, name in ipairs(names) do
		while s.goods[name] and count < Sites.AT_ONCE do
			local t = math.min(s.goods[name], name == 'precious_metals' and 1 or Engine.rand:Integer(2, 5), math.max(1, math.floor(most)))
			Space.SpawnRock(Commodities[name], t, Game.player, NEAR, FAR, RISE)
			count = count + 1
			s.goods[name] = s.goods[name] > t and s.goods[name] - t or nil
		end
	end
	return count
end

-- The visit is over
function Sites.docked()
	for _, s in pairs(sites) do
		if s.loaded and s.now then s.last = s.now == 'best' and 'best' or 'ore' end
		s.now, s.loaded = nil, nil
	end
end

Event.Register('onPlayerDocked', Sites.docked)
Event.Register('onLeaveSystem', function(ship) if ship:IsPlayer() then sites = {} end end) -- loose cargo stays behind too
Event.Register('onGameStart', function()
	sites, loaded = loaded or {}, nil
	Timer:CallEvery(EVERY_S, Sites.gather)
end)
Event.Register('onGameEnd', function() sites, loaded = {}, nil end)

Serializer:Register('MiningSites', function() return sites end, function(data) loaded = data end)

return Sites
