-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs48 -- CustomCodeDoc/change-sets/cs48-traders-drop-cargo.md
--
-- Picking up loose cargo: which container comes next, and when to stop. The flying is Ship:AICatch of the game (cs32), which knows nothing
-- of this. A container goes into the hold as a whole or not at all, so one that is too big stays where it is.

local Commodities = require 'Commodities'
local Game = require 'Game'
local Space = require 'Space'

local Collect = {}

local REACH = 50e3        -- metres: farther away it is not worth the fuel
local PATIENCE_S = 400    -- after so many seconds of game time a container is given up
local NEAR = 10e3         -- metres: here a step of fast time is longer than a ship, and it would fly through the container
local STATION = 10e3      -- metres: nearer to a station the ship could fly into it
local GROUND = 20e3       -- metres: nearer to the ground of a planet the ship could fly into that
Collect.STOP_FUEL = 25    -- percent, as for mining

local fast = { ['100x'] = true, ['1000x'] = true, ['10000x'] = true }

local function hold() return Game.player:GetComponent('CargoManager') end

-- A container only tells its label, which is the proper name of the goods
local function goodsOf(body)
	for _, item in pairs(Commodities) do if item:GetProperName() == body.label then return item end end
end

local function danger(body)
	for _, s in ipairs(Space.GetBodies('SpaceStation')) do if body:DistanceTo(s) < STATION + s:GetPhysicalRadius() then return s.label .. ' is too near' end end
	local by = body.frameBody
	if by and (by:IsPlanet() or by:IsMoon()) and body:GetAltitudeRelTo(by) < GROUND then return 'the ground of ' .. by.label .. ' is too near' end
end

-- Not rubbish, which costs money to get rid of, and nothing that is a crime to have on board
local function wanted(body)
	local goods = goodsOf(body)
	return goods and goods.price > 0 and Game.system:IsCommodityLegal(goods.name) and not danger(body)
end

-- The nearest container that is worth it, and how many others in reach are left out
local function choose(p)
	local P, best, distance, out = Game.player, nil, REACH, 0
	for _, c in ipairs(Space.GetBodiesNear(P, REACH, 'CargoBody')) do
		if c:exists() and not p.left[c] then
			local d = P:DistanceTo(c)
			if not wanted(c) then out = out + 1
			elseif d < distance then best, distance = c, d end
		end
	end
	return best, out
end

-- Why the ship cannot pick up anything now, or nil
function Collect.why()
	local P = Game.player
	if (P['cargo_scoop_cap'] or 0) == 0 then return 'this ship has no cargo scoop, so it cannot pick up cargo. Some stations sell one' end
	if P:GetFlightState() ~= 'FLYING' then return 'the ship is not in open space' end
	if hold():GetFreeSpace() < 1 then return 'the hold is full' end
	if P.fuel <= Collect.STOP_FUEL then return string.format('there is only %d%% fuel, and this stops at %d%%', math.floor(P.fuel), Collect.STOP_FUEL) end
	local near = danger(P)
	if near then return near end
	local piece, out = choose { left = {} }
	if not piece then
		return out > 0 and 'the loose cargo within 50 km is rubbish, illegal here, or too near to a station or the ground' or 'there is no loose cargo within 50 km'
	end
end

local function go(p, piece)
	p.piece, p.frames, p.idle, p.until_s, p.free = piece, 0, 0, Game.time + PATIENCE_S, hold():GetFreeSpace()
	Game.player:SetFlightControlState('CONTROL_AUTOPILOT')
	Game.player:AICatch(piece)
end

function Collect.start(p)
	p.picked, p.left = { tons = 0, goods = {}, missed = 0, too_big = 0 }, {}
	go(p, (choose(p)))
end

-- The scoop has touched a container. The event does not say how many tons were in it, but the hold does
function Collect.scooped(p, success, goods)
	local m, free = p.picked, hold():GetFreeSpace()
	if success then
		local tons, name = p.free - free, goods:GetName()
		m.tons, m.goods[name], p.free = m.tons + tons, (m.goods[name] or 0) + tons, free
	elseif p.piece then
		if p.piece:exists() then p.left[p.piece] = true end
		m.too_big, p.next = m.too_big + 1, true
	end
end

-- Runs in every frame. Returns how it ended and why, or nothing while it goes on
function Collect.update(p)
	local P = Game.player
	if P:GetFlightState() ~= 'FLYING' then return 'stopped', 'the ship is not in open space any more' end
	if P.fuel <= Collect.STOP_FUEL then return 'stopped', 'the fuel is low' end
	if P:GetAlertState() == 'ship-firing' then return 'stopped', 'there is shooting near the ship' end
	local why = danger(P)
	if why then return 'stopped', why end

	local there = p.piece:exists()
	local d = there and P:DistanceTo(p.piece)
	if there and not p.next then
		local speed = Game.GetRequestedTimeAcceleration()
		if not Game.paused then
			if d < NEAR and speed ~= '1x' then Game.SetTimeAcceleration('1x') elseif fast[speed] then Game.SetTimeAcceleration('10x') end
		end
		if Game.time <= p.until_s and d <= 2 * REACH then
			p.frames = p.frames + 1
			p.idle = not P:GetCurrentAICommand() and not Game.paused and p.idle + 1 or 0
			if p.frames > 5 and p.idle > 10 then return 'stopped', 'the autopilot was switched off in the game' end
			return
		end
		p.left[p.piece], p.picked.missed = true, p.picked.missed + 1
	elseif not there and p.wait ~= p.piece then
		p.wait = p.piece -- its event comes in the next frame
		return
	end
	p.next = nil
	if hold():GetFreeSpace() < 1 then return 'reached', 'the hold is full' end
	local piece = choose(p)
	if piece then go(p, piece); return end
	return p.picked.tons > 0 and 'reached' or 'failed', p.picked.tons > 0 and 'no more cargo in reach' or 'nothing could be picked up'
end

return Collect
