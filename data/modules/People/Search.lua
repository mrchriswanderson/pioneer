-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs91 -- CustomCodeDoc/change-sets/cs91-people-here.md
--
-- Somebody asks the player to find a person. The trail goes from station to station inside one star system, and the last one is where the
-- person is. At each place before it somebody has a tip, so a search never ends in a dead end. There is no deadline.
-- A search is a mission of its own type, which is saved with the game. All that is said comes from a file in data/missions/searches.

local Character = require 'Character'
local Deeds = require 'modules.Deeds.Deeds'
local Engine = require 'Engine'
local FileSystem = require 'FileSystem'
local Game = require 'Game'
local Json = require 'Json'
local Lang = require 'Lang'
local Mission = require 'Mission'
local People = require 'modules.People.People'
local Space = require 'Space'

local l = Lang.GetResource('module-people')

local M = {}

local FOLDER = 'missions/searches'
local WAIT_S = 3 * 86400               -- so long after the mission before, the client asks
local MIN_M, MAX_M = 1000, 20 * 1.496e11 -- from the client to a place, as for errands
local NEAREST = 5                      -- the trail takes some of this many nearest stations
local LIKES = 5                        -- a client asks only somebody whom they like so much (People.value)
local MAX_TEXT = 700

-- ---------------------------------------------------------------------------------------------------------------------
-- The files

-- Returns a list of all problems, in plain words
function M.problems(def)
	local out = {}
	local function bad(...) out[#out + 1] = string.format(...) end
	if type(def) ~= 'table' then return { 'the search must be an object' } end
	local function text(where, s, gap)
		if type(s) ~= 'string' or not s:find('%S') then return bad("'%s' is missing", where) end
		if #s > MAX_TEXT then bad("'%s' is longer than %d characters", where, MAX_TEXT) end
		if gap and not s:find(gap, 1, true) then bad("'%s' must have %s", where, gap) end
		for g in s:gmatch('{(.-)}') do
			if g ~= 'person' and g ~= 'client' and g ~= 'home' and not (g == 'next' and gap) then bad("'%s' has the unknown gap {%s}", where, g) end
		end
	end
	local function who(where, p)
		if type(p) ~= 'table' then return bad("'%s' is missing", where) end
		text(where .. '.name', p.name); text(where .. '.job', p.job)
		if p.gender ~= 'female' and p.gender ~= 'male' then bad("'%s.gender' must be female or male", where) end
	end
	if def.format ~= 1 then bad("'format' must be 1") end
	for _, id in ipairs { 'id', 'after' } do
		if type(def[id]) ~= 'string' or not def[id]:find('^[a-z0-9-]+/[a-z0-9-]+$') then bad("'%s' must look like core/clockmaker", id) end
	end
	who('client', def.client); who('person', def.person)
	text('title', def.title); text('request', def.request, '{next}'); text('thanks', def.thanks); text('found', def.found)
	if type(def.tips) ~= 'table' or #def.tips < 1 then bad("'tips' needs one entry or more")
	else
		for i, tip in ipairs(def.tips) do who('tips[' .. i .. '].who', tip.who); text('tips[' .. i .. '].message', tip.message, '{next}') end
	end
	if type(def.choices) ~= 'table' or #def.choices < 1 or #def.choices > 4 then bad("'choices' needs 1 to 4 entries")
	else
		for i, c in ipairs(def.choices) do
			local where = 'choices[' .. i .. '].'
			if type(c.id) ~= 'string' then bad("'%sid' is missing", where) end
			for _, name in ipairs { 'say', 'answer', 'report', 'later' } do text(where .. name, c[name]) end
			if type(c.trust) ~= 'number' or math.abs(c.trust) > 20 then bad("'%strust' must be a number from -20 to 20", where) end
		end
	end
	return out
end

local files = {}
for _, file in ipairs(FileSystem.ReadDirectory('data://' .. FOLDER)) do
	if file.name:match('%.json$') then
		local ok, def = pcall(Json.LoadJson, FOLDER .. '/' .. file.name)
		local problems = ok and M.problems(def) or { 'it is not valid JSON' }
		if #problems == 0 then files[#files + 1] = def
		else logWarning('Searches: ' .. file.name .. ' is left out: ' .. table.concat(problems, '; ')) end
	end
end
table.sort(files, function(a, b) return a.id < b.id end)

-- ---------------------------------------------------------------------------------------------------------------------

local function nameOf(path) return path:GetSystemBody().name end

-- The search that is going on, or nil. There is one at a time
function M.current()
	for _, m in ipairs(Character.persistent.player.missions) do if m.type == 'Search' then return m end end
end

-- What is known now: the place to ask at, or that the person is found
function M.state(m)
	if m.choice then return string.interp(l.SEARCH_FOUND, { person = m.person.name, client = m.client.name, station = nameOf(m.start) }) end
	return string.interp(l.SEARCH_LEAD, { person = m.person.name, station = nameOf(m.trail[m.at]) })
end

local function fill(text, m)
	local to = m.trail[m.at]
	return (text:gsub('{(%w+)}', { person = m.person.name, client = m.client.name, home = nameOf(m.start), next = to and nameOf(to) or '' }))
end

local function make(p)
	local known = People.known(p.name)
	if known then return known.char end
	local first, rest = p.name:match('^(%S+)%s*(.*)$')
	local out = Character.New { firstname = first, surname = rest, culture = '', female = p.gender == 'female', title = p.job }
	out.name = p.name
	return out
end

-- The places to ask at, and the last one is where the person is. Nil when this star system has no other station in reach
local function trail(station, most)
	local near = {}
	for _, s in ipairs(Space.GetBodies('SpaceStation')) do
		local d = station:DistanceTo(s)
		if s ~= station and d >= MIN_M and d <= MAX_M then near[#near + 1] = { s.path, d } end
	end
	if #near == 0 then return nil end
	table.sort(near, function(a, b) return a[2] < b[2] end)
	while #near > NEAREST do table.remove(near) end
	local out = {}
	while #out < most and #near > 0 do out[#out + 1] = table.remove(near, Engine.rand:Integer(1, #near))[1] end
	return out
end

-- The search that somebody at this station asks for, and who asks. Nil when nobody does
function M.asked(station)
	if M.current() then return nil end
	for _, def in ipairs(files) do
		local p = People.known(def.client.name)
		local before = Deeds.find({ story = def.after }, 1)[1]
		if p and p.home == station.path and before and before.result == 'done' and Game.time - before.at > WAIT_S
			and People.value(p) >= LIKES and not Deeds.find({ story = def.id }, 1)[1] then return def, p end
	end
end

local function begin(def, p, station)
	local places = trail(station, #def.tips + 1)
	if not places then return nil end
	return Mission.New {
		type = 'Search', client = p.char, title = def.title, story = def.id, reward = 0, start = station.path,
		person = make(def.person), trail = places, at = 1, location = places[1], destination = places[1],
		-- all of the text goes along, so that the search still works when its file is changed or gone
		request = def.request, tips = def.tips, found = def.found, choices = def.choices, thanks = def.thanks, heard = {}, witnesses = {},
	}
end

local function goTo(m, path) m.location, m.destination = path, path end

-- ---------------------------------------------------------------------------------------------------------------------
-- The talks. Each is a function of the window of the adverts: (form, ref, option). 0 is the beginning

local function asks(def, p, station)
	return function(form, _, option)
		form:Clear()
		form:SetFace(p.char)
		if option == 1 and not M.current() then
			local m = begin(def, p, station)
			if m then
				form:AddNavButton(m.location)
				return form:SetMessage(fill(def.request, m) .. '\n\n' .. M.state(m))
			end
			return form:SetMessage(l.SEARCH_NO_PLACE)
		end
		form:SetMessage(People.greeting(p) .. '\n\n' .. l.SEARCH_ASKS)
		form:AddOption(l.SEARCH_LISTEN, 1)
	end
end

local function witness(m, i)
	return function(form)
		if m.at == i then
			m.at = i + 1
			goTo(m, m.trail[m.at])
			m.heard[i] = fill(m.tips[i].message, m)
		end
		form:Clear()
		form:SetFace(m.witnesses[i])
		form:SetMessage(m.heard[i])
		form:AddNavButton(m.location)
	end
end

local function found(m, station)
	return function(form, _, option)
		form:Clear()
		form:SetFace(m.person)
		local c = not m.choice and m.choices[option]
		if c then
			m.choice, m.said = c.id, option
			goTo(m, m.start)
			People.meet(m.person, station.path, c.trust, fill(c.later, m))
		end
		if m.said then return form:SetMessage(fill(m.choices[m.said].answer, m)) end
		form:SetMessage(fill(m.found, m))
		for i, choice in ipairs(m.choices) do form:AddOption(fill(choice.say, m), i) end
	end
end

local function report(m)
	local char, message = m.client, nil
	return function(form)
		if not message then
			message = fill(m.choices[m.said].report, m) .. '\n\n' .. fill(m.thanks, m)
			m.status, m.outcome = 'COMPLETED', 'done'
			m:Remove()
			if m.deed then People.remember(m.client, m.start, m.deed) end
		end
		form:Clear()
		form:SetFace(char)
		form:SetMessage(message)
	end
end

-- Whom the search brings to this station, as { char, note, talk } for Here.lua.
function M.here(station)
	local m = M.current()
	if not m then
		local def, p = M.asked(station)
		return def and { { char = p.char, note = l.NOTE_ASKS, talk = asks(def, p, station) } } or {}
	end
	if m.choice then
		if station.path == m.start then return { { char = m.client, note = l.NOTE_WAITS, talk = report(m) } } end
		if station.path == m.trail[#m.trail] then return { { char = m.person, note = l.NOTE_FOUND, talk = found(m, station) } } end
		return {}
	end
	for i, path in ipairs(m.trail) do
		if path == station.path and i <= m.at then
			if i == #m.trail then return { { char = m.person, note = l.NOTE_FOUND, talk = found(m, station) } } end
			m.witnesses[i] = m.witnesses[i] or make(m.tips[i].who)
			return { { char = m.witnesses[i], note = i == m.at and l.NOTE_KNOWS or l.NOTE_TOLD, talk = witness(m, i) } }
		end
	end
	return {}
end

-- What a stranger says about the person whom the player looks for, or nil
function M.stranger()
	local m = M.current()
	if not m or m.choice then return nil end
	return string.interp(l.STRANGER_SEARCH, { person = m.person.name, station = nameOf(m.trail[m.at]) })
end

Mission.RegisterType('Search', l.SEARCH, function(m)
	local text = { fill(m.request, { trail = m.trail, at = 1, person = m.person, client = m.client, start = m.start }) }
	for i = 1, #m.trail do text[#text + 1] = m.heard[i] end
	text[#text + 1] = M.state(m)
	return { description = table.concat(text, '\n\n'), location = m.location, client = m.client, details = {
		{ l.SEARCH, m.title }, { l.SEARCH_WHOM, m.person.name .. ', ' .. m.person.title }, { l.SEARCH_NEXT, nameOf(m.location) },
	} }
end)

return M
