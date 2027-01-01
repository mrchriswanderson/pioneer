-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs92 -- CustomCodeDoc/change-sets/cs92-driver.md
--
-- The kinds of work of the player: experience points, a rank and a rating for each, and whether the player is on duty.
-- Points come from the deeds of Deeds.lua (cs89) and are never lost. The rating comes from the last clients, and can fall.
-- Every number is in data/roles/numbers.json. The work of a driver is in Rides.lua.

local Comms = require 'Comms'
local Deeds = require 'modules.Deeds.Deeds'
local Event = require 'Event'
local Game = require 'Game'
local Json = require 'Json'
local Lang = require 'Lang'
local Serializer = require 'Serializer'

local l = Lang.GetResource('module-roles')

local M = {}

M.numbers = Json.LoadJson('roles/numbers.json')
M.ROLES = { 'driver', 'hauler', 'fighter', 'scout', 'rescuer' }

local N = M.numbers
local DAY = 86400
local RISKY = 0.5                      -- from this risk on, a job of the original game counts as dangerous
local ALWAYS_DANGEROUS = { Combat = true }

-- points and duty: by role. trips: what was done today, for the trips that repeat
local function fresh() return { points = {}, duty = {}, trips = {} } end
local S, loaded = fresh(), nil
local pages                            -- what pages() gave, until something changes

-- ---------------------------------------------------------------------------------------------------------------------
-- To read

function M.points(role) return S.points[role] or 0 end

-- 0 to 5
function M.rankAt(points)
	local rank = 0
	for i, needs in ipairs(N.ranks) do if points >= needs then rank = i - 1 end end
	return rank
end
function M.rank(role) return M.rankAt(M.points(role)) end
function M.rankName(role, rank) return l['RANK_' .. role:upper() .. '_' .. (rank or M.rank(role))] end

-- The average of the last clients, 1 to 5, and how many they are. Nil while there are too few
function M.rating(role)
	local sum, n = 0, 0
	for _, d in ipairs(Deeds.find({ role = role })) do
		if d.happy then sum, n = sum + d.happy, n + 1 end
		if n == N.rating.clients then break end
	end
	return n >= N.rating.new_below and sum / n or nil, n
end

function M.onDuty(role) return S.duty[role] or false end
function M.setDuty(role, on) S.duty[role] = on and true or nil end

-- Such as "140 points, Private driver at 400"
function M.pointsLine(role)
	local points, rank = M.points(role), M.rank(role)
	local needs = N.ranks[rank + 2]
	return string.interp(needs and l.POINTS_NEXT or l.POINTS, { points = points, needs = needs, next = needs and M.rankName(role, rank + 1) })
end
function M.ratingLine(role)
	local rating, n = M.rating(role)
	return rating and string.interp(l.RATING_IS, { rating = string.format('%.1f', rating), count = n }) or l.RATING_NEW
end

-- For the page with the personal information: { { name of the rank, points and rating } }, only for work that was done
function M.pages()
	if pages then return pages end
	pages = {}
	for _, role in ipairs(M.ROLES) do
		if M.points(role) > 0 or S.duty[role] then
			pages[#pages + 1] = { M.rankName(role) .. ':', M.pointsLine(role) .. '\n' .. M.ratingLine(role) }
		end
	end
	return pages
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Points

local function effortOf(d, m)
	local dangerous = m.danger or ALWAYS_DANGEROUS[m.type] or type(m.risk) == 'number' and m.risk >= RISKY
	local long = m.far or (d.ly or 0) > 0
	if long and dangerous and m.urgent then return 'hard' end
	return dangerous and 'dangerous' or long and 'long' or 'short'
end

-- How often this way was done in the last day, with this time
local function timesToday(d)
	for i = #S.trips, 1, -1 do if Game.time - S.trips[i].at > DAY then table.remove(S.trips, i) end end
	if not d.from or not d.place then return 1 end
	S.trips[#S.trips + 1] = { role = d.role, from = d.from, to = d.place, at = Game.time }
	local n = 0
	for _, t in ipairs(S.trips) do
		if t.role == d.role and (t.from == d.from and t.to == d.place or t.from == d.place and t.to == d.from) then n = n + 1 end
	end
	return n
end

-- The points of a deed. A third ride on the same day between the same places gives less
function M.worth(d, m)
	if d.result ~= 'done' or not d.happy then return 0 end
	local points = N.effort[effortOf(d, m)] * N.happy[d.happy]
	if timesToday(d) > N.same_trip.free_each_day then points = points * N.same_trip['then'] end
	return math.floor(points + 0.5)
end

Deeds.listen(function(d, m)
	pages = nil
	if not d.role then return end
	local before = M.rank(d.role)
	d.points = M.worth(d, m)
	S.points[d.role] = M.points(d.role) + d.points
	local rank = M.rank(d.role)
	if rank > before then
		M.rose(string.interp(l.ROSE, { rank = M.rankName(d.role, rank) }))
	end
end)

-- LogBook.lua needs Deeds.lua first, so it is asked for only here
function M.rose(text)
	Comms.ImportantMessage(text, l.OFFICE)
	require 'modules.LogBook.LogBook'.event(text)
end

Event.Register('onPlayerShipLost', function() pages = nil end)
Event.Register('onGameStart', function()
	S, pages = loaded and loaded.points and loaded or fresh(), nil -- an older saved game gives an empty table (B-107)
	loaded = nil
end)
Event.Register('onGameEnd', function() S, pages = fresh(), nil end)

Serializer:Register('Roles', function() return S end, function(data) loaded = data end)

return M
