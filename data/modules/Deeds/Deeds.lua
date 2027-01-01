-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs89 -- CustomCodeDoc/change-sets/cs89-deeds.md
--
-- What the player did, for whom, how it ended, and whether that person was happy, with the reasons. The Log Book is for reading. This is the
-- same as facts, for other scripts. It is saved with the game, so an older saved game brings back the older deeds.
-- LogBook.lua tells when a mission begins and ends. All rules about being happy are here.

local Character = require 'Character'
local Engine = require 'Engine'
local Event = require 'Event'
local Game = require 'Game'
local Lang = require 'Lang'
local Practice = require 'modules.AIBridge.Practice'
local Serializer = require 'Serializer'

local l = Lang.GetResource('module-deeds')

local M = {}

local KEEP = 500    -- deeds without a story that are kept. Those of a story stay for good
local EARLY = 0.5   -- with this share of the time left, the player came clearly early

-- The kind of work, by the type of the mission. What is missing here belongs to none
local ROLE = { Taxi = 'driver', Ride = 'driver', Delivery = 'hauler', CargoRun = 'hauler', Combat = 'fighter', Scout = 'scout', searchrescue = 'rescuer' }

-- How happy a client is, from 1 to 5. ship_lost and ended are missing: nobody judges these
local START = 4
local CHANGE = { early = 1, late = -2, cargo_lost = -2 }
local WORST = { passenger_lost = true, failed = true }
local WORDS = { 'ANGRY', 'DISAPPOINTED', 'CONTENT', 'GLAD', 'DELIGHTED' }

-- deeds: the oldest first. counts: role -> { jobs, done }, also of the deeds that are forgotten
local function fresh() return { deeds = {}, counts = {} } end
local S, loaded = fresh(), nil
local shipLostAt

-- A lasting id, as a UUID of version 4. The bits come from the game's own random numbers until scripts can have better ones (B-330)
function M.newId()
	local h = {}
	for i = 1, 8 do h[i] = Engine.rand:Integer(0, 0xffff) end
	h[4], h[5] = h[4] % 0x1000 + 0x4000, h[5] % 0x4000 + 0x8000
	return string.format('%04x%04x-%04x-%04x-%04x-%04x%04x%04x', table.unpack(h))
end

function M.roleOf(m)
	if m.type == 'Errand' then return m.passenger and 'driver' or 'hauler' end
	return ROLE[m.type]
end

-- ---------------------------------------------------------------------------------------------------------------------
-- How it ended

-- A script may say it in m.outcome. Else it is seen from outside: 'seen' is done, failed or ended
local function resultOf(m, seen)
	if m.outcome then return m.outcome end
	if shipLostAt == Game.time then return 'ship_lost' end
	if seen == 'ended' then return 'ended' end
	-- Who pays after the deadline does not mind: some clients want the work in time, and only the report later
	if seen == 'failed' and m.due and m.due > 0 and Game.time > m.due then return 'late' end
	return seen
end

-- Returns 1 to 5 and the reasons, or nil when nobody judges it
local function judge(d, m)
	if d.result == 'ship_lost' or d.result == 'ended' then return nil, {} end
	if WORST[d.result] then return 1, { d.result } end
	local why = { d.result ~= 'done' and d.result or nil }
	if d.result == 'done' and d.left and d.left >= 0 then
		local all = m.due - (m.accepted_at or m.due)
		why[1] = all > 0 and d.left / all >= EARLY and 'early' or 'on_time'
	elseif d.result == 'done' then
		why[1] = 'done'
	end
	-- A script that knows better what pleased the client says it in m.mood: the change, and the reason (cs92). Then early is no merit
	if m.mood and why[1] == 'early' then why[1] = 'on_time' end
	local happy = START
	for _, reason in ipairs(why) do happy = happy + (CHANGE[reason] or 0) end
	if m.mood then
		happy = happy + m.mood[1]
		if m.mood[2] then why[1] = m.mood[2] end
	end
	-- A passenger does not like a fight, and forgives it when it ends well
	if d.attacked and d.role == 'driver' and why[1] ~= 'broke_quiet' then
		if d.result ~= 'done' then happy = happy - 1 end
		why[#why + 1] = 'fight'
	end
	return math.max(1, math.min(5, happy)), why
end

local function count(d, by)
	if not d.role then return end
	local c = S.counts[d.role] or { jobs = 0, done = 0 }
	S.counts[d.role] = c
	c.jobs = c.jobs + by
	if d.result == 'done' then c.done = c.done + by end
end

local function forget()
	local others = 0
	for _, d in ipairs(S.deeds) do if not d.story then others = others + 1 end end
	local i = 1
	while others > KEEP do
		if S.deeds[i].story then i = i + 1 else table.remove(S.deeds, i); others = others - 1 end
	end
end

-- ---------------------------------------------------------------------------------------------------------------------
-- For LogBook.lua, which hears of every mission

-- f(deed, mission) is called after each mission (cs92)
local listeners = {}
function M.listen(f) listeners[#listeners + 1] = f end

function M.taken(m)
	local path = m.location or m.destination
	local station = Game.player and Game.player:GetDockedWith()
	m.accepted_at, m.accepted_in = Game.time, station and station.path or Game.system and Game.system.path or nil
	if type(path) == 'userdata' and Game.system then
		m.accepted_ly = path:IsSameSystem(Game.system.path) and 0 or Game.system:DistanceTo(path)
	end
end

function M.ended(m, seen, pay)
	local client = m.client
	local station = Game.player and Game.player:GetDockedWith()
	local d = {
		id = M.newId(), at = Game.time, place = station and station.path or Game.system and Game.system.path or nil,
		kind = m.type, story = m.story, title = m.title, role = M.roleOf(m),
		client = client and { name = client.name, job = client.title } or nil,
		result = resultOf(m, seen), choice = m.choice, pay = pay,
		took = m.accepted_at and Game.time - m.accepted_at or nil,
		left = m.due and m.due > 0 and m.due - Game.time or nil, -- below 0: so long it was late
		from = m.accepted_in, ly = m.accepted_ly, danger = m.danger, attacked = m.attacked,
	}
	d.happy, d.why = judge(d, m)
	S.deeds[#S.deeds + 1] = d
	count(d, 1)
	forget()
	m.deed = d
	for _, f in ipairs(listeners) do f(d, m) end
	return d
end

-- ---------------------------------------------------------------------------------------------------------------------
-- To read

-- The newest first. 'want' has fields that must be the same, such as { role = 'driver' }, or client = a name
function M.find(want, most)
	local out = {}
	for i = #S.deeds, 1, -1 do
		local d, fits = S.deeds[i], true
		for key, value in pairs(want or {}) do
			local has = d[key]
			if key == 'client' then has = d.client and d.client.name end
			if has ~= value then fits = false end
		end
		if fits then
			out[#out + 1] = d
			if #out == most then break end
		end
	end
	return out
end

function M.counts(role)
	local c = S.counts[role]
	return c and c.jobs or 0, c and c.done or 0
end

-- A length of time in one unit, such as 2 days
local function long(seconds)
	local hours = math.max(1, math.floor(math.abs(seconds) / 3600 + 0.5))
	local days = math.floor(hours / 24 + 0.5)
	if hours >= 48 then return string.interp(l.DAYS, { count = days }) end
	return hours == 1 and l.ONE_HOUR or string.interp(l.HOURS, { count = hours })
end

-- The reason at place i, by default the first, such as "you came in time", or nil
function M.why(d, i)
	local reason = d.why[i or 1]
	return reason and string.interp(l['WHY_' .. reason:upper()], { time = d.left and long(d.left) or '?' })
end

-- In words with the reasons, such as "glad: you came in time", or nil when nobody judged it
function M.words(d)
	if not d.happy then return nil end
	local why = {}
	for i in ipairs(d.why) do why[i] = M.why(d, i) end
	return l[WORDS[d.happy]] .. (#why > 0 and ': ' .. table.concat(why, ', ') or '')
end

-- ---------------------------------------------------------------------------------------------------------------------

-- Each mission remembers that somebody shot at the ship on the way
Event.Register('onShipHit', function(ship, by)
	if ship ~= Game.player or not by or Practice.active then return end
	for _, m in ipairs(Character.persistent.player.missions) do m.attacked = true end
end)

-- The ship is lost, and some scripts may have ended their missions before this was heard
Event.Register('onPlayerShipLost', function()
	shipLostAt = Game.time
	for i = #S.deeds, 1, -1 do
		local d = S.deeds[i]
		if d.at ~= Game.time then break end
		if d.result ~= 'done' then d.result, d.happy, d.why = 'ship_lost', nil, {} end
	end
end)

Event.Register('onGameStart', function()
	S, shipLostAt = fresh(), nil
	-- A saved game from before this script gives an empty table, not nothing (B-107)
	if loaded and loaded.deeds then S = loaded end
	loaded = nil
end)
Event.Register('onGameEnd', function() S = fresh() end)

Serializer:Register('Deeds', function() return S end, function(data) loaded = data end)

return M
