-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs07 -- CustomCodeDoc/change-sets/cs07-story-missions.md
--
-- The second place at the game's link: the AI that writes missions. It has a token of its own (src/aibridge), and only the
-- commands below. It cannot fly, buy or talk to the player, and the copilot cannot write missions.
-- AIBridge.lua takes the calls from the web server and hands them over here.

local AIBridge = require 'AIBridge'
local Character = require 'Character'
local Engine = require 'Engine'
local Event = require 'Event'
local Game = require 'Game'
local ShipDef = require 'ShipDef'
local ui = require 'pigui'
local Check = require 'modules.StoryMissions.Check'
local Stories = require 'modules.StoryMissions.StoryMissions'

local QUIET_S, CLIENT_S, KEEP = 20, 120, 30  -- as for the copilot

-- AIBridge.lua fills in its JSON writer
local M = { encode = nil, array = nil }

local gameId
local events, nextId, seen = {}, 1, 0
local client, lastCall
local waits = {}

Stories.news = function(text, wake)
	events[#events + 1] = { id = nextId, text = text, wake = wake or false }
	nextId = nextId + 1
	if #events > KEEP then table.remove(events, 1) end
end

local function unseen()
	local out = M.array()
	for _, e in ipairs(events) do if e.id > seen then out[#out + 1] = e end end
	return out
end

local function list(from)
	local out = M.array()
	for i, x in ipairs(from) do out[i] = x end
	return out
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The commands

local function inSystem()
	if not Game.system then error('the ship is in hyperspace. Use story_wait until it arrives. Nothing was done.', 0) end
end

local function context()
	inSystem()
	local P, system = Game.player, Game.system
	local dock = P:GetDockedWith()
	local places = {}
	for _, s in ipairs(Stories.stations()) do
		local parent = s:GetSystemBody().parent
		places[#places + 1] = { handle = Stories.handleOf(s), name = s.label, kind = s:IsGroundStation() and 'ground' or 'orbital', at = parent and parent.name or nil,
			distance_km = math.floor(P:DistanceTo(s) / 1000) }
	end
	table.sort(places, function(a, b) return a.distance_km < b.distance_km end)
	while #places > 40 do table.remove(places) end
	local y, mo, d = Game.GetDateTime()
	local genre = Stories.genre()
	return {
		game_date = string.format('%04d-%02d-%02d', y, mo, d),
		system = { name = system.name, about = system.shortDescription, government = system.govDescription, economy = system.econDescription,
			lawlessness_0_to_1 = math.floor(system.lawlessness * 100) / 100, faction = system.faction.name },
		stations = list(places), docked_at = dock and dock.label or nil,
		ship_type = ShipDef[P.shipId].name, reputation = Character.persistent.player.reputation,
		genre = genre, genre_note = genre == 'any' and 'the player wants to be surprised' or genre == 'off' and 'the player has switched story missions off: only wait' or nil,
		possible_here = Stories.possible(), -- cs20
		room_in_stock = Stories.MAX_STOCK - #Stories.stock(), last_endings = list(Stories.endings()),
	}
end

local function sameSystem(a)
	inSystem()
	if type(a.mission) ~= 'table' or type(a.system) ~= 'string' then error("'system' and 'mission' are needed. Nothing was done.", 0) end
	if a.system ~= Game.system.name then error('the ship is in ' .. Game.system.name .. ' now. Call story_context again. Nothing was done.', 0) end
end

local function result(r)
	if r.problems then return { accepted = false, problems = list(r.problems), note = 'nothing was added' } end
	return { accepted = true, pay = r.pay, days_to_do_it = math.floor(r.days * 10) / 10, if_the_advert_hangs_at = r.from, where = r.where }
end

local commands = {
	context = { args = {}, run = context },
	check = { args = { system = 'string', mission = 'table' }, run = function(a)
		sameSystem(a)
		local r = result(Stories.check(a.mission))
		r.note = 'only a check. Nothing was added'
		return r
	end },
	offer = { args = { system = 'string', mission = 'table' }, run = function(a) sameSystem(a); return result(Stories.offer(a.mission)) end },
	list = { args = {}, run = function()
		local stock = {}
		for _, item in ipairs(Stories.stock()) do stock[#stock + 1] = { title = item.def.title } end
		return { in_stock = list(stock), on_boards = list(Stories.adverts()), accepted_by_player = list(Stories.accepted()), endings = list(Stories.endings()) }
	end },
	withdraw = { args = { title = 'string' }, run = function(a)
		if not a.title then error("'title' is needed. Nothing was done.", 0) end
		if not Stories.withdraw(a.title) then error('no free mission has this title. A mission that the player has accepted stays. Nothing was done.', 0) end
		return { withdrawn = a.title }
	end },
}

local function handle(req)
	local c = commands[req.method]
	if not c then return nil, 'unknown command. Nothing was done.' end
	for k, v in pairs(req.params or {}) do
		if type(v) ~= c.args[k] then return nil, "unknown or wrong argument '" .. tostring(k) .. "'. Nothing was done." end
	end
	local ok, r = pcall(c.run, req.params or {})
	if not ok then return nil, tostring(r) end
	return r
end

local function reply(id, r, problem)
	return AIBridge.Reply(id, M.encode { ok = problem == nil, error = problem, result = r, game = gameId, busy = false, player_messages = M.array(), events = unseen() })
end

local function refuse(id, problem) return AIBridge.Reply(id, M.encode { ok = false, error = problem .. ' Nothing was done.' }) end

function M.take(id, req)
	local now = Engine.nowTime
	if type(req.client) ~= 'string' then return refuse(id, "the request needs a 'client'.") end
	if client and client ~= req.client and (#waits > 0 or now - lastCall < CLIENT_S) then
		return refuse(id, 'Another AI is making missions for this game. Close that chat, or wait two minutes.')
	end
	if req.method == 'bye' then
		client = nil
		return AIBridge.Reply(id, M.encode { ok = true })
	end
	client, lastCall = req.client, now
	if req.game == gameId then
		seen = math.max(seen, tonumber(req.seen) or 0)
	elseif req.game ~= nil and req.method ~= 'context' then
		return refuse(id, 'Another game was started or loaded. Call story_context first.')
	end
	if req.method == 'wait' then
		local s = type(req.params) == 'table' and tonumber(req.params.max_s) or 20
		waits[#waits + 1] = { id = id, ends = now + math.max(0, math.min(s, 60)) }
		return
	end
	reply(id, handle(req))
end

-- Called in every frame
function M.update()
	for i = #waits, 1, -1 do
		local w, why = waits[i], nil
		for _, e in ipairs(unseen()) do why = why or e.wake or nil end
		if not why and Engine.nowTime >= w.ends then why = 'time is up' end
		if why or not AIBridge.IsWaiting(w.id) then
			table.remove(waits, i)
			lastCall = Engine.nowTime
			if why then reply(w.id, { ended_because = why, genre = Stories.genre(), room_in_stock = Stories.MAX_STOCK - #Stories.stock() }) end
		end
	end
end

-- ---------------------------------------------------------------------------------------------------------------------
-- One line in the copilot's window

local genres = { 'any', 'off' }
local names = { 'Surprise me', 'Off' }
for i, g in ipairs(Check.GENRES) do
	table.insert(genres, i + 1, g)
	table.insert(names, i + 1, g:sub(1, 1):upper() .. g:sub(2))
end

function M.draw()
	local now, state = Stories.genre(), nil
	if now == 'off' then state = 'none'
	elseif #waits > 0 or client and Engine.nowTime - lastCall < QUIET_S then state = 'AI writes, ' .. #Stories.stock() .. ' waiting'
	else state = Stories.catalogSize .. ' built in' .. (#Stories.stock() > 0 and ', ' .. #Stories.stock() .. ' waiting' or '') end
	ui.text('Story missions: ' .. state)
	ui.sameLine()
	local at = 0
	for i, g in ipairs(genres) do if g == now then at = i - 1 end end
	ui.nextItemWidth(-1) -- cs35
	local changed, index = ui.combo('##storygenre', at, names)
	if changed then Stories.genre(genres[index + 1]) end
end

Event.Register('onGameStart', function()
	gameId = string.format('s%x-%x', math.floor(Engine.nowTime * 1000), Engine.rand:Integer(0, 0x7fffffff))
	events, nextId, seen, waits = {}, 1, 0, {}
end)
Event.Register('onGameEnd', function()
	for _, w in ipairs(waits) do refuse(w.id, 'The flight has ended: the player left the game, or loads another one.') end
	waits, gameId = {}, nil
end)

return M

--====================================================================================\
-- Change Log (oldest first; add new entries at the end)
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
-- 2026-12-26 - cs07: First version: missions with a story, from files or from an AI that writes them.
-- 2026-12-26 - cs07: The menu line says how many missions wait.
-- 2026-12-28 - cs20: Tells the AI which kinds of missions are possible.
-- 2026-12-29 - cs35: The list of story kinds takes the rest of the line.
--------------------------------------------------------------------------------------/
