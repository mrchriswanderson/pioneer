-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs32 -- CustomCodeDoc/change-sets/cs32-ai-mining.md
--
-- Mining an asteroid: what to do next, and when to stop. The flying is in two commands of the game, which know nothing of this:
-- Ship:AIShootGround(asteroid) fires once at the ground below, and Ship:AICatch(piece) flies into a piece, so that the scoop takes it.

local Commodities = require 'Commodities'
local Game = require 'Game'
local Space = require 'Space'

local Mining = {}

local REACH = 10e3       -- metres: a piece farther away is not worth the fuel
local PATIENCE_S = 60    -- after so many seconds of game time a piece is given up
local DRY_SHOTS = 6      -- so many shots without a piece in a row, and something is wrong
local LAW = 60e3         -- metres to a station: weapons are a crime within 50 km
Mining.STOP_FUEL = 25    -- percent. AICmdFlyTo keeps a quarter back too

local function hold() return Game.player:GetComponent('CargoManager') end

function Mining.isAsteroid(body)
	local sbody = body:GetSystemBody()
	return sbody ~= nil and sbody.type == 'PLANET_ASTEROID'
end

-- Weapons near a station are a crime
local function stationNear(body)
	for _, s in ipairs(Space.GetBodies('SpaceStation')) do
		if body:DistanceTo(s) < LAW + (body == Game.player and 0 or body:GetPhysicalRadius()) then return s.label end
	end
end

-- Why this ship cannot mine there now, or nil
function Mining.why(body)
	local P = Game.player
	if not Mining.isAsteroid(body) then return body.label .. " is not an asteroid. Only the ground of an asteroid breaks: look for 'asteroid' in pioneer_nearby" end
	if #P:GetComponent('EquipSet'):GetInstalledOfType('weapon.mining') == 0 then return "this ship has no mining cannon. Some stations sell one, and it takes the place of a laser of size 2 or 4" end
	if (P['cargo_scoop_cap'] or 0) == 0 then return 'this ship has no cargo scoop, so it cannot catch the pieces. Some stations sell one' end
	if hold():GetFreeSpace() < 1 then return 'the hold is full' end
	if P.fuel <= Mining.STOP_FUEL then return string.format('there is only %d%% fuel, and mining stops at %d%%', math.floor(P.fuel), Mining.STOP_FUEL) end
	local station = stationNear(body)
	if station then return body.label .. ' is too near to ' .. station .. ', where weapons are a crime. Choose another asteroid' end
end

function Mining.start(p)
	p.mined = p.mined or { tons = 0, goods = {}, shots = 0, missed = 0, rubbish_left = 0 }
	p.left, p.dry, p.piece = {}, 0, nil
	Game.player:AIShootGround(p.target)
end

local function shoot(p)
	p.piece, p.step, p.done = nil, 'shooting', nil
	Game.player:SetFlightControlState('CONTROL_AUTOPILOT')
	Game.player:AIShootGround(p.target)
end

-- After the mining the bow may point at the ground, a few seconds above it, so the ship must not hold its speed but stop
function Mining.hover()
	local P = Game.player
	P:SetFlightControlState('CONTROL_FIXSPEED')
	P:ChangeCruiseSpeed(-P:GetCruiseSpeed())
	return true
end

-- The nearest piece that is worth catching
local function choose(p)
	local P, best, distance = Game.player, nil, REACH
	for _, c in ipairs(Space.GetBodiesNear(P, REACH, 'CargoBody')) do
		if not p.left[c] then
			local d = P:DistanceTo(c)
			if c.label == Commodities.rubbish:GetProperName() then
				p.left[c] = true
				p.mined.rubbish_left = p.mined.rubbish_left + 1
			elseif d < distance then best, distance = c, d end
		end
	end
	return best
end

-- The scoop has taken something, or could not because the hold is full
function Mining.scooped(p, success, goods)
	if not success then p.full = true; return end
	local name, m = goods:GetName(), p.mined
	m.tons, m.goods[name] = m.tons + 1, (m.goods[name] or 0) + 1
	p.caught = true
end

-- Runs in every frame. Returns how it ended and why, or nothing while it goes on
function Mining.update(p)
	local P = Game.player
	local working = P.frameBody == p.target and P:GetAltitudeRelTo(p.target) < 6e3
	-- at more than 1x a step is longer than a ship, and the pieces fly through it
	if working and Game.GetRequestedTimeAcceleration() ~= '1x' and not Game.paused then Game.SetTimeAcceleration('1x') end

	if p.full or hold():GetFreeSpace() < 1 then return 'reached', 'the hold is full' end
	if p.tons and p.mined.tons >= p.tons then return 'reached', 'enough is mined' end
	if P.fuel <= Mining.STOP_FUEL then return 'stopped', 'the fuel is low' end
	if P:GetAlertState() == 'ship-firing' then return 'stopped', 'there is shooting near the ship' end
	local station = working and stationNear(P)
	if station then return 'stopped', station .. ' is near, where weapons are a crime' end

	if p.piece then
		if p.caught then p.caught = nil; return shoot(p) end
		if not p.piece:exists() or Game.time > p.until_s or P:DistanceTo(p.piece) > 2 * REACH then
			if p.piece:exists() then p.left[p.piece] = true end
			p.mined.missed = p.mined.missed + 1
			return shoot(p)
		end
		return
	end
	if not p.done then return end
	if p.done ~= 'NONE' then return 'failed', 'the autopilot gave up: ' .. p.done end
	p.mined.shots, p.done = p.mined.shots + 1, nil
	local piece, rubbish = nil, p.mined.rubbish_left
	piece = choose(p)
	if not piece then
		p.dry = p.mined.rubbish_left > rubbish and 0 or p.dry + 1
		if p.dry >= DRY_SHOTS then return 'failed', 'the shots break nothing out of the ground here' end
		return shoot(p)
	end
	p.dry, p.piece, p.step, p.caught, p.until_s = 0, piece, 'catching', nil, Game.time + PATIENCE_S
	P:SetFlightControlState('CONTROL_AUTOPILOT')
	P:AICatch(piece)
end

return Mining
