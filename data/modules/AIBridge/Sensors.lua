-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs37 -- CustomCodeDoc/change-sets/cs37-ai-sees-radar.md
--
-- What the AI sees around the ship: the same as the player's screen. Which ships our sensors know is decided in modules/Sensors/Tracks.lua (cs44).

local Game = require 'Game'
local Space = require 'Space'
local Tracks = require 'modules.Sensors.Tracks' -- cs44
local ui = require 'pigui'

local M = {}

local RADAR_SCREEN = 1e9 -- metres. MAX_RADAR_SIZE in data/pigui/modules/radar.lua
local LABELS = 1e6       -- metres. Without a radar only the labels in space: IN_SPACE_INDICATOR_SHIP_MAX_DISTANCE in data/pigui/views/game.lua
local SHOWN = 10

function M.hasRadar() return (Game.player["radar_cap"] or 0) > 0 end

local function kindOf(b)
	return b:IsShip() and 'ship' or b:IsCargoContainer() and 'cargo' or b:IsMissile() and 'missile' or b:IsHyperspaceCloud() and 'hyperspace_cloud' or nil
end

-- Everything that moves and that the player can see now, nearest first, and how far that reaches. The radar draws planets and
-- stations too, which pioneer_nearby knows. In a loaded game the radar is empty until time runs, so only the direction comes from it
function M.seen()
	local P, range, at, out = Game.player, M.hasRadar() and RADAR_SCREEN or LABELS, {}, {}
	for _, t in pairs(ui.getTargetsNearby(range)) do at[t.body] = t.rel_position end
	for _, b in ipairs(Space.GetBodies()) do
		local kind = b ~= P and kindOf(b)
		if kind == 'ship' and not Tracks.isKnown(b) then kind = nil end -- cs44
		local d = kind and P:DistanceTo(b)
		if d and d < range then out[#out + 1] = { body = b, kind = kind, name = b:GetLabel(), d = d, at = at[b] } end
	end
	table.sort(out, function(x, y) return x.d < y.d end)
	return out, range
end

local function matches(t, a, want)
	if a.kind and t.kind ~= a.kind then return false end
	if a.flying and not (t.kind == 'ship' and t.body:GetFlightState() == 'FLYING') then return false end
	return not want or t.name:lower():find(want, 1, true) ~= nil or t.kind == 'ship' and t.body.shipId:lower():find(want, 1, true) ~= nil
end

local function degrees(x) return math.floor(math.deg(x) + 0.5) end

-- The list for the AI. a: name, kind, flying, distance_km, limit, skip, or body for one alone. row(t) says who a ship is
function M.list(a, array, row)
	local P, all, range = Game.player, M.seen()
	local want, near = a.name and a.name:lower(), a.distance_km and a.distance_km * 1000
	local counts, found = { ship = 0, flying_ship = 0, cargo = 0, missile = 0, hyperspace_cloud = 0 }, {}
	for _, t in ipairs(all) do
		counts[t.kind] = counts[t.kind] + 1
		if t.kind == 'ship' and t.body:GetFlightState() == 'FLYING' then counts.flying_ship = counts.flying_ship + 1 end
		if a.body and t.body == a.body or not a.body and matches(t, a, want) then found[#found + 1] = t end
	end
	-- "that ship at 5,000 km": the one whose distance fits best comes first
	if near then table.sort(found, function(x, y) return math.abs(x.d - near) < math.abs(y.d - near) end) end
	local out, first = array(), math.max(0, math.floor(a.skip or 0))
	for i = first + 1, math.min(#found, first + math.max(1, math.min(math.floor(a.limit or SHOWN), 40))) do
		local t = found[i]
		local r = row(t)
		-- the ship looks along -z, with x to the right and y up
		if t.at then
			r.bearing_deg = degrees(math.atan2(t.at.x, -t.at.z)) % 360
			r.above_deg = degrees(math.asin(math.max(-1, math.min(t.at.y / math.max(t.d, 1), 1))))
		end
		if t.kind == 'ship' then r.seen_by = Tracks.how(t.body) or 'radar, some seconds ago'; r.no_transponder = Tracks.isSilent(t.body) or nil end -- cs44
		r.players_target = (t.body == P:GetCombatTarget() or t.body == P:GetNavTarget()) and true or nil
		out[#out + 1] = r
	end
	local last, radar = first + #out, Tracks.radar()
	return { seen = out, found = #found, next_skip = last < #found and #out > 0 and last or nil, on_the_screen = counts, reach_km = range / 1000,
		our_radar = radar and { name = radar.name, sees_every_ship_up_to_km = radar.range / 1000, a_look_each_s = radar.every } or nil,
		note = not M.hasRadar() and 'no radar on board: only what has a label in space, up to 1000 km' or nil }
end

return M
