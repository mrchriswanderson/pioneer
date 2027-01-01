-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs90 -- CustomCodeDoc/change-sets/cs90-people.md
--
-- People who remember the player: the clients of story missions. Each has a face, a home and an opinion, which comes from the deeds
-- (Deeds.lua, cs89). They greet the player by what happened last. All of it is saved with the game.
-- They are not in Character.persistent, because the crew advert offers everybody there who is free.

local Character = require 'Character'
local Comms = require 'Comms'
local Deeds = require 'modules.Deeds.Deeds'
local Event = require 'Event'
local Game = require 'Game'
local Lang = require 'Lang'
local Practice = require 'modules.AIBridge.Practice'
local Serializer = require 'Serializer'

local l = Lang.GetResource('module-people')

local M = {}

local DAY = 86400
local POINTS = { -20, -8, 0, 8, 15 }   -- what a deed counts, by how happy the person was, 1 to 5
local FADE_S = 30 * DAY                -- one point back toward 0 in this time
local STRONG = 30                      -- above it, a feeling fades at half the speed
local LEVELS = { { -10, 'COLD' }, { 4, 'UNSURE' }, { 19, 'FRIENDLY' }, { 49, 'GLAD' }, { 100, 'DEVOTED' } }
local AGAIN_S = 20 * DAY               -- somebody greets the player at the station at most once in this time
local REST_S = DAY / 2                 -- and not right after the mission
local VARIANTS = 2                     -- how many texts there are for each greeting

-- people: key -> { id, char, home, since, value, at, greeted }. 'at' is when the value was last worked out
local function fresh() return { people = {} } end
local S, loaded = fresh(), nil

local function keyOf(name) return name:lower() end

local function settle(p)
	while p.value ~= 0 do
		local step = math.abs(p.value) > STRONG and 2 * FADE_S or FADE_S
		if Game.time - p.at < step then return end
		p.at, p.value = p.at + step, p.value + (p.value > 0 and -1 or 1)
	end
	p.at = Game.time
end

-- ---------------------------------------------------------------------------------------------------------------------
-- To read

-- The person with this name, or nil when the player never worked for them
function M.known(name) return S.people[keyOf(name)] end

-- Who lives at a station, in the order of their names
function M.at(path)
	local out = {}
	for _, p in pairs(S.people) do if p.home == path then out[#out + 1] = p end end
	table.sort(out, function(a, b) return a.char.name < b.char.name end)
	return out
end

-- -100 to 100
function M.value(p) settle(p); return p.value end

function M.level(p)
	local value = M.value(p)
	for _, x in ipairs(LEVELS) do if value <= x[1] then return x[2] end end
	return 'DEVOTED'
end

-- The last deed for this person, or nil when it is forgotten
function M.last(p) return Deeds.find({ person = p.id }, 1)[1] end

-- What the person thinks of the player, in words with the reason, such as "friendly: you came in time"
function M.words(p)
	local d = M.last(p)
	local why = d and (d.result == 'ship_lost' and l.SHIP_LOST or Deeds.why(d))
	return l[M.level(p)] .. (why and ': ' .. why or '')
end

-- What the person says first. It depends on the last deed, or on how the player met them
function M.greeting(p)
	local d = M.last(p)
	if not d and p.says then return p.says end
	local kind = not d and 'KNOWN' or d.result == 'ship_lost' and 'LOST' or not d.happy and 'KNOWN' or d.happy >= 4 and 'GLAD' or d.happy >= 2 and 'DISAPPOINTED' or 'ANGRY'
	if d and d.kind == 'Search' then kind = 'SEARCH' end
	local text = l['GREET_' .. kind .. '_' .. (p.char.seed % VARIANTS + 1)]
	return string.interp(text, { why = d and Deeds.why(d) or '' })
end

-- ---------------------------------------------------------------------------------------------------------------------
-- To tell

local function entry(char, home)
	local p = S.people[keyOf(char.name)]
	if not p then
		p = { id = Deeds.newId(), char = char, since = Game.time, value = 0, at = Game.time }
		S.people[keyOf(char.name)] = p
	end
	p.home = home
	settle(p)
	return p
end

-- Somebody whom the player found or got to know without working for them (cs91). 'says' is their greeting from now on
function M.meet(char, home, trust, says)
	local p = entry(char, home)
	p.value, p.says, p.greeted = math.max(-100, math.min(100, p.value + trust)), says, Game.time
	return p
end

-- A story mission has ended. 'home' is where its advert hung, or where the client went as a passenger
function M.remember(char, home, d)
	local p = entry(char, home)
	d.person = p.id
	p.value = math.max(-100, math.min(100, p.value + (d.happy and POINTS[d.happy] or 0)))
	return p
end

-- Who waits for the player to finish something says so then, and does not greet first
local function waits(p)
	for _, m in ipairs(Character.persistent.player.missions) do if m.client and m.client.name == p.char.name then return true end end
	return false
end

-- At most one person greets the player at a station, the one with the strongest feeling
Event.Register('onPlayerDocked', function(_, station)
	if Practice.active then return end
	local best
	for _, p in ipairs(M.at(station.path)) do
		local d = M.last(p)
		local rested = not d or Game.time - d.at > REST_S
		if rested and not waits(p) and (not p.greeted or Game.time - p.greeted > AGAIN_S) and (not best or math.abs(M.value(p)) > math.abs(M.value(best))) then best = p end
	end
	if not best then return end
	best.greeted = Game.time
	Comms.ImportantMessage(M.greeting(best), best.char.name)
end)

Event.Register('onGameStart', function()
	S = loaded and loaded.people and loaded or fresh() -- a saved game from before this script gives an empty table (B-107)
	loaded = nil
end)
Event.Register('onGameEnd', function() S = fresh() end)

Serializer:Register('People', function() return S end, function(data) loaded = data end)

return M
