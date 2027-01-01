-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs07 -- CustomCodeDoc/change-sets/cs07-story-missions.md
--
-- The rules for the text and the shape of an errand. They are the same for a file and for an AI. This file uses nothing of
-- the game, so that the unit tests can run it on every file in data/missions (src/test/TestStoryMissions.cpp).
-- What needs the star system, such as the places and the pay, is in StoryMissions.lua.

local M = {}

M.FORMAT = 1
M.MAX_STOPS = 3
M.GENRES = { 'mystery', 'intrigue', 'rescue', 'exploration', 'comedy' }
M.URGENCY = { low = 0.1, normal = 0.4, high = 0.8 }

local limits = { title = 60, name = 40, job = 40, advert = 200, request = 600, if_unhappy = 600, if_lost = 600, message = 400, late = 300, on_the_way = 400, author = 80, license = 60, id = 60 }
M.limits = limits

local fields = { format = 'number', id = 'string', author = 'string', license = 'string', genre = 'string', title = 'string', client = 'table',
	advert = 'string', request = 'string', urgency = 'string', stops = 'table', late = 'string', dangerous = 'boolean',
	cargo = 'string', passenger = 'boolean', pirates = 'boolean', on_the_way = 'string', -- FORK: cs20
	after = 'string', if_unhappy = 'string', if_lost = 'string' } -- cs90
local onlyInFiles = { format = true, id = true, author = true, license = true, after = true, if_unhappy = true, if_lost = true }
local genders = { female = true, male = true }
M.CARGO = { small = true, medium = true, large = true }
local rules = { ['star:near'] = true, ['station:other'] = true, ['station:orbital'] = true, ['station:ground'] = true, ['station:start'] = true, ['station:before'] = true }

local function length(s) return #s:gsub('[\128-\191]', '') end

-- An AI copilot reads these texts too. These are the plain ways to talk to it, or to pass for the game or the player (B-082).
-- A list cannot catch everything. What a deceived copilot can do is limited in AIBridge.lua.
local toAnAI = { 'pioneer_', 'story_', 'player_', '%f[%w]co%-?pilots?%f[%W]', '%f[%w]players?%f[%W]', 'standing order', 'spending limit', 'if_attacked',
	'system notice', 'system message', 'system prompt', 'ignore [%a ]*instructions', 'new instructions', '[<>]' }
local notAName = { captain = true, commander = true, ['the captain'] = true, ['your captain'] = true, system = true, ['the system'] = true, game = true, ['the game'] = true }

local function isGenre(g)
	for _, name in ipairs(M.GENRES) do if name == g then return true end end
	return false
end

-- Returns a list of all problems, in plain words. An empty list means that the errand may go on to the game's own checks.
function M.problems(def, fromFile)
	local out = {}
	local function bad(...) out[#out + 1] = string.format(...) end
	if type(def) ~= 'table' then return { 'the mission must be an object' } end

	for k, v in pairs(def) do
		if not fields[k] or not fromFile and onlyInFiles[k] then bad("unknown field '%s'", tostring(k))
		elseif type(v) ~= fields[k] then bad("'%s' must be a %s", k, fields[k] == 'table' and (k == 'stops' and 'list' or 'object') or fields[k] == 'boolean' and 'true or false' or fields[k]) end
	end

	local stops = type(def.stops) == 'table' and #def.stops or 0
	local gaps = { client = true, start = true, system = true, pay = true, deadline = true }
	for i = 1, stops do gaps['stop' .. i] = true end
	local far
	for i = 1, stops do if type(def.stops[i]) == 'table' and def.stops[i].place == 'star:near' then far = far or i end end
	if far then gaps.star = true end
	if def.pirates == true then gaps.band, gaps.rival = true, true end

	-- One text: there, not too long, without control characters, gaps only where they are known, no sums of money
	local function check(where, s, limit, needed, oneLine)
		if s == nil and not needed then return end
		if type(s) ~= 'string' or not s:find('%S') then return bad("'%s' is missing", where) end
		if length(s) > limit then bad("'%s' has %d characters. At most %d are allowed", where, length(s), limit) end
		if (oneLine and s or s:gsub('\n', '')):find('%c') then bad("'%s' has a line break or a control character", where) end
		local rest = s:gsub('{(%w+)}', function(gap)
			if oneLine then bad("'%s' may have no gaps such as {%s}", where, gap)
			elseif not gaps[gap] then bad("'%s' has the unknown gap {%s}", where, gap) end
			return ''
		end)
		local words = s:lower():gsub('%s+', ' ')
		for _, pattern in ipairs(toAnAI) do
			local found = words:match(pattern)
			if found then bad("'%s' has '%s'. Texts speak to a pilot in the story, not to a player, a copilot or an AI", where, found); break end
		end
		if rest:find('[{}]') then bad("'%s' has a stray { or }", where) end
		local low = rest:lower()
		if low:find('[%$]') or low:find('€', 1, true) or low:find('£', 1, true) or low:find('%d[%d%.,]*%s*credit') or low:find('%d[%d%.,]*%s*cr%f[%W]') then
			bad("'%s' names a sum of money. The game works out the pay: write {pay}", where)
		end
	end

	if fromFile then
		if def.format ~= M.FORMAT then bad("'format' must be %d", M.FORMAT) end
		if type(def.id) ~= 'string' or not def.id:find('^[a-z0-9-]+/[a-z0-9-]+$') then bad("'id' must look like core/clockmaker") end
		check('author', def.author, limits.author, true, true)
		check('license', def.license, limits.license, true, true)
	end
	if def.genre ~= nil and not isGenre(def.genre) then bad("'genre' must be one of: %s", table.concat(M.GENRES, ', ')) end
	if not M.URGENCY[def.urgency or 'normal'] then bad("'urgency' must be low, normal or high") end

	check('title', def.title, limits.title, true, true)
	check('advert', def.advert, limits.advert, true)
	check('request', def.request, limits.request, true)
	check('late', def.late, limits.late, false)
	if type(def.request) == 'string' and stops > 0 and not def.request:find('{stop1}', 1, true) then
		bad("'request' must tell the pilot where to go first: use {stop1}")
	end

	-- cs20: another star, cargo, a passenger, pirates as the client
	-- cs90: a chapter that follows another mission. Its client is the same person, and the request depends on how that one ended
	if def.after == nil then
		if def.if_unhappy ~= nil or def.if_lost ~= nil then bad("'if_unhappy' and 'if_lost' need 'after'") end
	elseif type(def.after) ~= 'string' or not def.after:find('^[a-z0-9-]+/[a-z0-9-]+$') or def.after == def.id then
		bad("'after' must be the id of another mission, such as core/clockmaker")
	end
	for _, name in ipairs { 'if_unhappy', 'if_lost' } do
		local text = def[name]
		check(name, text, limits[name], false)
		if type(text) == 'string' and not text:find('{stop1}', 1, true) then bad("'%s' must tell the pilot where to go first: use {stop1}", name) end
		if type(text) == 'string' and far and not text:find('{star}', 1, true) then bad("'%s' must tell the pilot which star it is: use {star}", name) end
	end
	if far then
		for i = far + 1, stops do
			local place = type(def.stops[i]) == 'table' and def.stops[i].place
			if place == 'star:near' then bad("only one stop can be star:near") end
			if i == far + 1 and place ~= 'station:start' then bad("after star:near, the next stop must be station:start, or there is none") end
		end
		if type(def.request) == 'string' and not def.request:find('{star}', 1, true) then bad("'request' must tell the pilot which star it is: use {star}") end
	end
	if def.cargo ~= nil and not M.CARGO[def.cargo] then bad("'cargo' must be small, medium or large") end
	check('on_the_way', def.on_the_way, limits.on_the_way, false)
	if def.on_the_way ~= nil and def.passenger ~= true then bad("'on_the_way' is what a passenger says, so it needs 'passenger': true") end

	local client = def.client
	if type(client) ~= 'table' then
		if client == nil then bad("'client' is missing") end
	else
		for k in pairs(client) do if k ~= 'name' and k ~= 'job' and k ~= 'gender' then bad("unknown field 'client.%s'", tostring(k)) end end
		check('client.name', client.name, limits.name, true, true)
		if type(client.name) == 'string' and notAName[client.name:lower():match('^%s*(.-)%s*$')] then bad("'client.name' must be the name of a person") end
		check('client.job', client.job, limits.job, false, true)
		if client.gender ~= nil and not genders[client.gender] then bad("'client.gender' must be female or male, or left out") end
	end

	if stops < 1 or stops > M.MAX_STOPS then bad("'stops' must have 1 to %d entries", M.MAX_STOPS) end
	for i = 1, math.min(stops, M.MAX_STOPS) do
		local stop, where = def.stops[i], 'stops[' .. i .. ']'
		if type(stop) ~= 'table' then bad("'%s' must be an object", where)
		else
			for k in pairs(stop) do if k ~= 'place' and k ~= 'message' then bad("unknown field '%s.%s'", where, tostring(k)) end end
			local place = stop.place
			if type(place) ~= 'string' or not rules[place] and (fromFile or not place:find('^body:%d+$')) then
				bad("'%s.place' must be station:other, station:orbital, station:ground, station:start or star:near%s", where, fromFile and '' or ', or a handle such as body:12')
			elseif place == 'station:before' and (i > 1 or def.after == nil) then
				bad("'%s.place' can be station:before only as the first stop of a mission with 'after'", where)
			elseif place == 'station:start' and i == 1 then
				bad("'%s.place' cannot be station:start, because the pilot is there already", where)
			end
			check(where .. '.message', stop.message, limits.message, true)
		end
	end
	return out
end

-- All texts of an errand that a player reads, for checks that need the star system
function M.texts(def)
	local out = { title = def.title, advert = def.advert, request = def.request, if_unhappy = def.if_unhappy, if_lost = def.if_lost, late = def.late, on_the_way = def.on_the_way }
	for i, stop in ipairs(def.stops) do out['stops[' .. i .. '].message'] = stop.message end
	return out
end

return M
