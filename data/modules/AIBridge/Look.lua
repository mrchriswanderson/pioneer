-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs93 -- CustomCodeDoc/change-sets/cs93-split-ai-bridge.md
--
-- What the AI can know of the world: places with their handles, and what the ship's sensors show. It only reads.

local Game = require 'Game'
local Space = require 'Space'
local Mining = require 'modules.AIBridge.Mining'
local Scan = require 'modules.AIBridge.Scan'
local Sensors = require 'modules.AIBridge.Sensors'
local Json = require 'modules.AIBridge.Json'
local State = require 'modules.AIBridge.State'

local array = Json.array
local S, round, km = State.S, State.round, State.km

local function kindOf(b)
	if b:IsStation() then return b:IsGroundStation() and 'ground_station' or 'orbital_station' end
	if b:IsPlanet() or b:IsMoon() then return b:IsMoon() and 'moon' or 'planet' end
	if b.superType == 'STAR' then return 'star' end
	return nil
end

local function handleOf(b) return b and b.path and ('body:' .. b.path.bodyIndex) or nil end

local function brief(b)
	if not b then return nil end
	return { handle = handleOf(b), name = b.label, kind = kindOf(b) }
end

local function places()
	local out = {}
	for _, b in ipairs(Space.GetBodies()) do
		if b.path and kindOf(b) then out[#out + 1] = b end
	end
	return out
end

local function findBody(handle)
	for _, b in ipairs(places()) do if handleOf(b) == handle then return b end end
	error("there is no place '" .. tostring(handle) .. "' in this system. Use pioneer_nearby to get handles.", 0)
end

local function programInfo(p)
	if not p then return nil end
	return { action = p.action, orbit = p.orbit, target = p.targetInfo, state = p.state, reason = p.reason, mined = p.mined, now = p.step, -- cs32
		measured = p.measured or p.target and p.target:exists() and { distance_km = km(Game.player:DistanceTo(p.target)), relative_speed_m_s = round(Game.player:GetVelocityRelTo(p.target):length()) } or nil }
end

-- Facts about the ship's place that a result can be checked against
local function measure(target)
	local P = Game.player
	local m = {}
	local dock = P:GetDockedWith()
	m.docked_with = dock and dock.label or nil
	if target and target:exists() then
		m.distance_km = km(P:DistanceTo(target))
		m.relative_speed_m_s = round(P:GetVelocityRelTo(target):length(), 1)
	end
	if P.frameBody and P:GetFlightState() == 'FLYING' then
		m.near = P.frameBody.label
		m.speed_m_s = round(P:GetVelocityRelTo(P.frameBody):length(), 1) -- cs52: also without a program
		m.altitude_km = km(P:GetAltitudeRelTo(P.frameBody))
		local o = P:GetOrbit()
		if o and o.eccentricity >= 0 and o.eccentricity < 1 then
			m.orbit_low_point_km, m.orbit_high_point_km = km(o.perigee), km(o.apogee)
		end
	end
	return m
end


-- ---------------------------------------------------------------------------------------------------------------------
-- What the ship's sensors know. Combat uses only this, not all that the game knows: other sensors can then change it.
-- cs37: these two are how far a scan, a fight and the warnings reach. What the AI sees on the radar is in Sensors.lua, and reaches much farther

local RADAR_RANGE, EYE_RANGE = 1e5, 1e4  -- metres. Without a radar only what can be seen

local hasRadar = Sensors.hasRadar

local function shipHandle(s)
	if not S.handles[s] then S.shipCount = S.shipCount + 1; S.handles[s] = 'ship:' .. S.shipCount end
	return S.handles[s]
end

-- cs52: loose cargo has handles too
local function cargoHandle(b)
	if not S.handles[b] then S.cargoCount = (S.cargoCount or 0) + 1; S.handles[b] = 'cargo:' .. S.cargoCount end
	return S.handles[b]
end

local function findCargo(handle)
	for b, h in pairs(S.handles) do
		if h == handle and b:exists() then return b end
	end
	error("there is no loose cargo '" .. tostring(handle) .. "' any more. Look with pioneer_radar and kind 'cargo'. Nothing was done.", 0)
end

local function scannerLevel() return Game.player["target_scanner_level_cap"] or 0 end

local function look(s)
	S.known[s] = S.known[s] or {}
	return Scan.report(s, scannerLevel(), S.known[s], Game.player)
end
Scan.look = function(s) return S.game and look(s) or nil end -- cs14: the target scanner on the screen reads the same report

-- One ship, d metres away. Only a near one is looked at: a far one is a name, a type and a place, until it is scanned
local function contact(s, d)
	local P = Game.player
	local away, near = P:GetPositionRelTo(s), d < (hasRadar() and RADAR_RANGE or EYE_RANGE)
	local c = { handle = shipHandle(s), name = s.label, type = near and look(s).type.value or s.shipId, flight_state = s:GetFlightState(), distance_km = km(d),
		closing_speed_m_s = round(-away:dot(P:GetVelocityRelTo(s)) / math.max(away:length(), 1)), has_hit_us = S.attackers[s] and true or nil }
	if near and scannerLevel() > 0 then c.hull_percent, c.shields_percent = round(S.known[s].hull_percent.value), round(S.known[s].shields_percent.value) end
	return c
end

-- The ships in reach of a scan, for a fight and for the warnings
local function contacts()
	local P, found = Game.player, {}
	local range = hasRadar() and RADAR_RANGE or EYE_RANGE
	for _, s in ipairs(Space.GetBodies('Ship')) do
		local d = s ~= P and P:DistanceTo(s)
		if d and d < range then found[#found + 1] = { s = s, d = d } end
	end
	table.sort(found, function(x, y) return x.d < y.d end)
	local out = array()
	for i = 1, math.min(#found, 10) do out[i] = contact(found[i].s, found[i].d) end
	return out
end

-- cs37: what the player's screen shows, for the AI
local function onRadar(a)
	return Sensors.list(a, array, function(t)
		if t.kind == 'ship' then return contact(t.body, t.d) end
		if t.kind == 'cargo' then return Mining.describe(t.body, cargoHandle(t.body), t.d) end -- cs52
		return { kind = t.kind, name = t.name, distance_km = km(t.d) }
	end)
end

local function findShip(handle)
	for s, h in pairs(S.handles) do
		if h == handle and s:exists() then return s end
	end
	error("there is no ship '" .. tostring(handle) .. "' any more. Look with pioneer_radar. Nothing was done.", 0)
end

-- Weapons and ECM are a crime where a station enforces the law
local function stationNear()
	for _, s in ipairs(Space.GetBodies('SpaceStation')) do
		if Game.player:DistanceTo(s) < s.lawEnforcedRange then return s end
	end
end

local function cargo()
	local out = array()
	local manager = Game.player:GetComponent('CargoManager')
	for name, info in pairs(manager.commodities) do out[#out + 1] = { name = name, count = info.count } end
	return { carried = out, free_space = manager:GetFreeSpace() }
end

local function nearby(a)
	local P, found = Game.player, {}
	local want = a.name and a.name:lower()
	for _, b in ipairs(places()) do
		local kind = kindOf(b)
		if (not want or b.label:lower():find(want, 1, true)) and (not a.kind or kind == a.kind) then
			local parent = b:GetSystemBody() and b:GetSystemBody().parent
			found[#found + 1] = { handle = handleOf(b), name = b.label, kind = kind, asteroid = Mining.isAsteroid(b) or nil, floating_ore_t = Mining.isAsteroid(b) and Mining.floating(b) or nil, d = P:DistanceTo(b), at = parent and parent.name or nil }
		end
	end
	table.sort(found, function(x, y) return x.d < y.d end)
	local out = array()
	for i = 1, math.min(#found, a.limit or 15) do
		local f = found[i]; f.distance_km = km(f.d); f.d = nil; out[i] = f
	end
	return { places = out, found = #found, shown = #out }
end

return {
	kindOf = kindOf, handleOf = handleOf, brief = brief, places = places, findBody = findBody, programInfo = programInfo,
	measure = measure, RADAR_RANGE = RADAR_RANGE, EYE_RANGE = EYE_RANGE, hasRadar = hasRadar, shipHandle = shipHandle,
	findCargo = findCargo, scannerLevel = scannerLevel, look = look, contacts = contacts, onRadar = onRadar, findShip = findShip,
	stationNear = stationNear, cargo = cargo, nearby = nearby,
}

-- Change log (oldest first)
-- 2027-01-01 - cs93: First version. The code comes from AIBridge.lua, and does the same as before (B-333).
