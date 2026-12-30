-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs46 -- CustomCodeDoc/change-sets/cs46-pirate-sensors.md
--
-- Pirates that are after the player, with the same limits as the player's own ship. A pirate knows where the player is by its radar, by
-- eye, or because the player's transponder says so, and only as long as no planet, moon or star is between them. One that loses the
-- player flies to where the player went out of sight, searches for a while, and gives up.
-- The scripts of the pirates send their ships through here, and never with AIKill or AIFlyTo at the player.

local Event = require 'Event'
local Game = require 'Game'
local Serializer = require 'Serializer'
local Timer = require 'Timer'
local Tracks = require 'modules.Sensors.Tracks'

local M = {}

local SEARCH_S = 180

-- ship -> { mode = 'attack' or 'follow', party, seen = when it last knew where the player is, lost = since when it searches }
local S = {}
local loaded

M.news = function(text, wake) end -- the copilot listens here, by way of TollTakers
M.onGiveUp = {}                   -- each is called with the ship

-- Does this ship itself pick up the player now? 'radar', 'eyes', 'transponder' or nil
function M.how(ship)
	local P = Game.player
	local d = P:DistanceTo(ship)
	local how = d < Tracks.EYES and 'eyes' or (ship['radar_cap'] or 0) > 0 and d < Tracks.PLAIN_RANGE and 'radar'
		or not Tracks.isSilent(P) and 'transponder' or nil
	if not how or Tracks.between(ship, P) then return nil end
	return how
end

-- The same, but ships of one party tell each other
function M.knows(ship)
	if M.how(ship) then return true end
	local s = S[ship]
	if not s or not s.party then return false end
	for mate, m in pairs(S) do if mate ~= ship and m.party == s.party and mate:exists() and M.how(mate) then return true end end
	return false
end

function M.isSearching(ship) return S[ship] ~= nil and S[ship].lost ~= nil end

local function go(ship, s)
	if s.mode == 'attack' then ship:AIKill(Game.player) else ship:AIFlyTo(Game.player) end
end

local function lose(ship, s)
	s.lost = Game.time
	ship:CancelAI()
	-- Behind a planet, it comes around. In open space, it only keeps its course
	local body = Tracks.between(ship, Game.player)
	if body and ship:GetFlightState() == 'FLYING' then ship:AIEnterMediumOrbit(body) end
	if Tracks.isKnown(ship) then M.news(ship.label .. ' does not come after us any more. It seems to have lost us') end
end

local function order(ship, mode, party)
	local s = S[ship]
	if not s then
		s = { seen = Game.time }
		S[ship] = s
	elseif s.mode == mode and (s.lost or ship:GetCurrentAICommand()) then return end
	s.mode, s.party = mode, party
	if s.lost then return end
	if M.knows(ship) then go(ship, s) else lose(ship, s) end
end

-- 'party': any name that the ships of one party share
function M.attack(ship, party) order(ship, 'attack', party) end
function M.follow(ship, party) order(ship, 'follow', party) end

-- This ship is not after the player any more, or gets its orders elsewhere
function M.drop(ship) S[ship] = nil end

local function update()
	if not Game.player or not Game.system then return end
	local over = {}
	for ship, s in pairs(S) do
		if not ship:exists() then over[#over + 1] = { ship }
		elseif M.knows(ship) then
			s.seen = Game.time
			if s.lost then s.lost = nil; go(ship, s) end
		elseif not s.lost then
			if Game.time - s.seen >= Tracks.KEPT_S then lose(ship, s) end -- as long as a lost ship stays on the player's screen
		elseif Game.time - s.lost >= SEARCH_S then over[#over + 1] = { ship, true } end
	end
	for _, o in ipairs(over) do S[o[1]] = nil end
	for _, o in ipairs(over) do if o[2] then for _, run in ipairs(M.onGiveUp) do run(o[1]) end end end
end
M.update = update

Event.Register('onShipDestroyed', function(ship) S[ship] = nil end)
Event.Register('onLeaveSystem', function(ship) if ship:IsPlayer() then S = {} end end)
Event.Register('onGameStart', function()
	if loaded then S = loaded end
	loaded = nil
	Timer:CallEvery(1, function() update() end)
end)
Event.Register('onGameEnd', function() S = {} end)

-- A ship that has left the game cannot be saved: the game would report an error, and the save would be lost
local function save()
	local out = {}
	for ship, s in pairs(S) do if ship:exists() then out[ship] = s end end
	return out
end

Serializer:Register('PirateChase', save, function(data) loaded = next(data) and data or nil end) -- a save from before this script gives an empty table

return M
