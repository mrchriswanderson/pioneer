-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs12 -- CustomCodeDoc/change-sets/cs12-pirate-types.md
--
-- Two types of pirates beside the toll taker. Both look at the player first, and decide by what they see:
--   The scavenger is alone in a cheap ship. It follows, waits for a weak moment, and runs from the first hit or without shields.
--   The raiders are two to four and come from several sides. They want the whole cargo, and break off when half of them are lost.
-- What they see comes only from Scan.report, so a device that deceives a scanner deceives them too.

local Chase = require 'modules.Sensors.Chase' -- cs46
local Comms = require 'Comms'
local CombatPilots = require 'modules.CombatPilots.CombatPilots'
local CommodityType = require 'CommodityType'
local Engine = require 'Engine'
local Event = require 'Event'
local Game = require 'Game'
local GoneShips = require 'GoneShips' -- cs47
local Lang = require 'Lang'
local MissionUtils = require 'modules.MissionUtils'
local Scan = require 'modules.AIBridge.Scan'
local Serializer = require 'Serializer'
local ShipDef = require 'ShipDef'
local ShipBuilder = require 'modules.MissionUtils.ShipBuilder'
local Standing = require 'modules.Standing.Standing' -- cs15
local Timer = require 'Timer'
local TollTakers = require 'modules.TollTakers.TollTakers'

local l = Lang.GetResource('module-piratetypes')

local M = {}

-- What makes the types different. share: how many of the pirates that lie in wait are of this type
M.types = {
	scavenger = {
		share = 0.25, least_t = 1, skill = 'beginner', scanner = 1, -- a target scanner
		most_hull_t = 40,        -- only a small ship is a scavenger's
		near_m = 4e4,            -- from here it counts as following
		look_s = 45,             -- it watches at least this long
		patience_s = 360,        -- and gives up after this
		strike = 0.6,            -- its chance to win from which it dares to attack
		fear = 0.1,              -- below this it leaves at once
		shields_left = 5,        -- percent. It runs when it has less
		hull_left = 85,          -- and one without shields runs here
	},
	raider = {
		share = 0.2, least_t = 4, skill = 'regular', scanner = 2, -- the advanced one
		enough = 0.6, dare = 0.5, -- as many come as win with this chance, and nobody comes when four have less than that
		near_m = 1.5e5,          -- here the others join the first one
		join_km = { 90, 110 },   -- about where the radar ends, each on a side of its own
		threat = { 15, 40 },     -- of those that join
		call_m = 2e4,            -- the first one says what they want from here
	},
}

local LOST_M = 2e5       -- farther away than this, the player has got away
local LIFE_S = 1800      -- how long dropped cargo floats in space, as in the game's own cargo screen

-- party: the pirates that are at it now: { type, ships, sent, lost, state = 'coming', 'following' or 'attacking', known, since, called }
-- over: ships that are finished with the player, and why: 'fled', 'paid', 'bored', 'escaped', 'docked'
-- met: the types that have come since the arrival in this system
local S = { over = {}, met = {} }
local loaded

local function news(text, wake) TollTakers.news(text, wake) end

local function hold() return Game.player:GetComponent('CargoManager') end

-- What a pirate wants from the hold, and how much it is. Rubbish and illegal goods do not count, as for the toll taker
local function loot()
	local goods, tons = {}, 0
	for name, count in hold():Commodities() do
		local c = CommodityType.GetCommodity(name)
		if c and count > 0 and c.price > 0 and Game.system:IsCommodityLegal(name) then
			goods[#goods + 1] = { id = name, name = c:GetName():lower(), tons = count }
			tons = tons + count
		end
	end
	return goods, tons
end

local function alive(p)
	local out = {}
	for _, ship in pairs(p.ships) do if ship:exists() then out[#out + 1] = ship end end -- pairs: a damaged saved game has gaps in this list
	return out
end

local function nearest(p)
	local best, distance
	for _, ship in ipairs(alive(p)) do
		local d = Game.player:DistanceTo(ship)
		if not distance or d < distance then best, distance = ship, d end
	end
	return best, distance
end

-- Its chance to win against the player, alone or as one of several
local function chance(p, ship, count)
	p.known = Scan.report(Game.player, M.types[p.type].scanner, p.known or {}, ship)
	return (Scan.chance(ship, { p.known }, { {} }, count))
end

local function stop(why, text, wake)
	local p = S.party
	S.party = nil
	for _, ship in ipairs(alive(p)) do
		S.over[ship] = why
		if why == 'fled' and ship == nearest(p) then Standing.runs(ship) end -- one for each party
		TollTakers.leave(ship)
	end
	if text then news(text, wake) end
end

local function attack(p)
	p.state = 'attacking'
	for _, ship in ipairs(alive(p)) do Chase.attack(ship, p.type) end
end

-- ---------------------------------------------------------------------------------------------------------------------
-- What each type does, once a second

local act = {}

function act.scavenger(p, t)
	local ship, d = nearest(p)
	local shields = ship:GetShieldsPercent()
	if p.state == 'attacking' then
		if shields and shields < t.shields_left or not shields and ship:GetHullPercent() < t.hull_left then
			stop('fled', ship.label .. ' breaks off the attack and runs', 'the attacker runs')
		elseif d > LOST_M then stop('escaped', ship.label .. ' is left behind') end
		return
	end
	if p.state == 'coming' then
		if d > t.near_m then
			if not ship:GetCurrentAICommand() then Chase.follow(ship, p.type) end
			return
		end
		p.state, p.since = 'following', Game.time
		news(string.format('%s follows the ship, %d km away, and does not answer calls', ship.label, math.floor(d / 1000)), 'a ship follows')
		return
	end
	if d > LOST_M then return stop('escaped', ship.label .. ' does not follow any more') end
	if not ship:GetCurrentAICommand() and d > t.near_m / 2 then Chase.follow(ship, p.type) end
	local waited = Game.time - p.since
	if waited < t.look_s or Game.player:GetFlightState() ~= 'FLYING' or not Chase.knows(ship) then return end
	local win = chance(p, ship)
	if win >= t.strike then
		attack(p)
		Game.SetTimeAcceleration('1x')
		news(ship.label .. ' stops following and attacks', 'a pirate attacks')
	elseif win < t.fear or waited > t.patience_s then
		stop('bored', ship.label .. ' does not follow any more')
	end
end

-- As many as they need by what they see of the player, or nil when even four are too few
local function howMany(p, t, first)
	for n = 2, 4 do if chance(p, first, n) >= t.enough then return n end end
	return chance(p, first, 4) >= t.dare and 4 or nil
end

local function gather(p, t, first, count)
	for _ = 2, count do
		local ship = ShipBuilder.MakeShipNear(Game.player, MissionUtils.ShipTemplates.GenericPirate, Engine.rand:Number(t.threat[1], t.threat[2]), t.join_km[1], t.join_km[2])
		CombatPilots.assign(CombatPilots.ready(ship), t.skill)
		p.ships[#p.ships + 1] = ship
	end
	p.sent = #p.ships
end

function act.raider(p, t)
	local first, d = nearest(p)
	if p.state == 'coming' then
		if d > t.near_m then
			if not first:GetCurrentAICommand() then Chase.follow(first, p.type) end
			return
		end
		if Game.player:GetFlightState() ~= 'FLYING' then return end
		if p.sent == 1 then
			local count = howMany(p, t, first)
			if not count then return stop('bored') end -- too far away for the player to notice
			gather(p, t, first, count)
		end
		attack(p)
		Game.SetTimeAcceleration('1x')
		news(string.format('%d ships come nearer from different sides', p.sent), 'several ships come nearer')
		return
	end
	if d > LOST_M then return stop('escaped', 'the pirates are left behind') end
	for _, ship in ipairs(alive(p)) do if not ship:GetCurrentAICommand() then Chase.attack(ship, p.type) end end -- the ally it fought is gone
	local _, tons = loot()
	if tons == 0 then
		Comms.ImportantMessage(p.called and l.PAID or l.NOTHING, first.label)
		if p.called then Standing.paid(first) end
		return stop('paid', 'the pirates find nothing left on board and leave')
	end
	if not p.called and d < t.call_m then
		p.called = true
		Comms.ImportantMessage(l['DEMAND_' .. Engine.rand:Integer(1, 3)], first.label)
		Comms.Message(l.HOW, first.label)
		news(string.format('%s, a pirate, wants the whole cargo, %d t. They shoot until it is out', first.label, tons), 'pirates demand the cargo')
	end
end

local function clean()
	GoneShips.drop(S.over)
	if S.party then S.party.ships = alive(S.party) end
end

local function update()
	clean()
	local p = S.party
	if not p or not Game.player or not Game.system then return end
	if not nearest(p) then S.party = nil; return end
	if Game.player:GetDockedWith() then return stop('docked') end
	act[p.type](p, M.types[p.type])
end

-- ---------------------------------------------------------------------------------------------------------------------
-- For the other scripts

-- Makes these ships pirates of this type. They come to the player by themselves. A single raider calls others when it is near.
function M.send(type, ships)
	if S.party or TollTakers.busy() then return false end
	local t = M.types[type]
	S.party = { type = type, ships = { table.unpack(ships) }, sent = #ships, lost = 0, state = 'coming' }
	S.met[type] = true
	for _, ship in ipairs(ships) do
		CombatPilots.assign(ship, t.skill)
		Chase.follow(ship, type)
	end
	return true
end

-- Is this ship one of them, now or earlier? Then it does not act like the game's own pirates.
function M.has(ship)
	if S.over[ship] then return true end
	for _, s in ipairs(S.party and S.party.ships or {}) do if s == ship then return true end end
	return false
end

-- Pirates.lua asks this before a pirate attacks. True: it does not attack, or not yet, because others are at it.
function M.meets(ship)
	if S.party or S.over[ship] then return true end
	local standing = Standing.with(ship) -- cs15
	if standing == 'friend' then Standing.greet(ship); return true end
	if standing == 'enemy' or TollTakers.busy() then return false end
	local _, tons = loot()
	local roll = Engine.rand:Number(1)
	for _, type in ipairs { 'scavenger', 'raider' } do
		local t = M.types[type]
		if roll < t.share then
			if S.met[type] or tons < t.least_t or t.most_hull_t and ShipDef[ship.shipId].hullMass > t.most_hull_t
				or #ship:GetComponent('EquipSet'):GetInstalledOfType('weapon') == 0 then return false end
			return M.send(type, { ship })
		end
		roll = roll - t.share
	end
	return false
end

-- cs22, for measure-fights.sh: what this ship would do about the player. The scavenger's chance to win, or how many raiders come (nil: none)
function M.judge(type, ship, known)
	local p, t = { type = type, known = known }, M.types[type]
	if type == 'raider' then return howMany(p, t, ship) end
	return chance(p, ship)
end

-- How it ended with this ship, or nil
function M.outcome(ship) return S.over[ship] end

-- What raiders want now, or nil
function M.demand()
	local p = S.party
	if not p or p.type ~= 'raider' or not p.called then return nil end
	local ship = nearest(p)
	local goods, tons = loot()
	if not ship or tons == 0 then return nil end
	return { ship = ship, goods = goods, tons = tons, ships = #alive(p) }
end

-- Drops all that they want
function M.pay()
	local d = M.demand()
	if not d then error('nobody demands the cargo now', 0) end
	if Game.player:GetFlightState() ~= 'FLYING' then error('the ship is not in open space', 0) end
	for _, g in ipairs(d.goods) do Game.player:Jettison(CommodityType.GetCommodity(g.id), g.tons, LIFE_S) end
	return d
end

-- cs22: a raider that is hit by somebody who helps the player fights that one first, so allies take fire away from the player
function M.turnsOn(ship, by)
	if ship:hasprop('turned') then return false end
	ship:setprop('turned', true)
	Chase.drop(ship)
	ship:AIKill(by)
	return true
end

-- cs26: when help arrives, one raider for each helper turns on it at once, but at least one stays with the player
function M.draw(ships, helpers)
	for i = 1, math.min(#helpers, #ships - 1) do
		local best, distance
		for _, s in ipairs(ships) do
			local d = not s:hasprop('turned') and s:DistanceTo(helpers[i])
			if d and (not distance or d < distance) then best, distance = s, d end
		end
		if best then M.turnsOn(best, helpers[i]) end
	end
end

function M.helpCame(helpers)
	local p = S.party
	if p and p.type == 'raider' and p.state == 'attacking' then M.draw(alive(p), helpers) end
end

-- cs46: one that has searched long enough. The others of its party knew no more than it did
Chase.onGiveUp[#Chase.onGiveUp + 1] = function(ship)
	for _, s in ipairs(S.party and S.party.ships or {}) do if s == ship then return stop('escaped', 'the pirates have lost us and give up') end end
end

Event.Register('onShipHit', function(ship, by)
	if not by or not by:exists() or not by:isa('Ship') then return end
	local p = S.party
	if not by:IsPlayer() then
		if p and p.type == 'raider' and p.state == 'attacking' and M.has(ship) and not M.has(by) then M.turnsOn(ship, by) end
		return
	end
	if S.over[ship] == 'paid' then
		-- they had what they wanted, and now somebody shoots at them
		S.over[ship] = nil
		TollTakers.hunt(ship)
	elseif p and p.type == 'scavenger' and p.ships[1] == ship and p.state ~= 'attacking' then
		stop('fled', ship.label .. ' was hit once and runs', 'the ship that followed runs')
	elseif p and p.type == 'raider' and p.state == 'coming' and M.has(ship) then
		attack(p)
	end
end)
Event.Register('onShipDestroyed', function(ship)
	local p = S.party
	S.over[ship] = nil
	if not p then return end
	for i, s in ipairs(p.ships) do
		if s == ship then
			table.remove(p.ships, i)
			p.lost = p.lost + 1
			if #p.ships == 0 then S.party = nil
			elseif p.lost * 2 >= p.sent then stop('fled', 'half of the pirates are lost, and the others run', 'the pirates run') end
			return
		end
	end
end)
Event.Register('onPlayerDocked', function() if S.party then stop('docked', 'the pirates gave up, because the ship is docked') end end)
Event.Register('onPlayerShipLost', function() if S.party then stop('won') end end) -- cs29: there is nothing left to take
local function forget() S = { over = {}, met = {} } end
Event.Register('onLeaveSystem', function(ship) if ship:IsPlayer() then forget() end end)
Event.Register('onGameStart', function()
	if loaded then S = loaded end
	loaded = nil
	clean()
	Timer:CallEvery(1, function() update() end)
end)
Event.Register('onGameEnd', forget)

Serializer:Register('PirateTypes', function() clean() return S end, function(data) loaded = next(data) and data or nil end) -- a save from before this script gives an empty table

return M
