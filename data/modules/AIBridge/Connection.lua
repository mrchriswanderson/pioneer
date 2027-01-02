-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs93 -- CustomCodeDoc/change-sets/cs93-split-ai-bridge.md
--
-- The line to the AI: its calls come in, and every answer takes along the player's words, the events and the radio messages that the AI
-- has not had yet.

local AIBridge = require 'AIBridge'
local Engine = require 'Engine'
local Game = require 'Game'
local TimeInfo = require 'pigui.modules.time-info'
local Memory = require 'modules.AIBridge.Memory'
local Pictures = require 'modules.AIBridge.Pictures'
local Practice = require 'modules.AIBridge.Practice'
local Radio = require 'modules.AIBridge.Radio'
local StoryBridge = require 'modules.StoryMissions.Bridge'
local Json = require 'modules.AIBridge.Json'
local State = require 'modules.AIBridge.State'
local Look = require 'modules.AIBridge.Look'
local Status = require 'modules.AIBridge.Status'

local array, encode = Json.array, Json.encode
local S, Link, CLIENT_S, chatLine = State.S, State.Link, State.CLIENT_S, State.chatLine
local measure = Look.measure
local status = Status.status

-- AIBridge.lua gives these: the commands by their names, each with the arguments that it knows and the function that does it
local M = { commands = {} }

-- Returns the result, or nil and the reason why not
local function handle(req)
	local c = M.commands[req.method]
	if not c then return nil, 'unknown command. Nothing was done.' end
	local args = req.params or {}
	for k, v in pairs(args) do
		if not c.args[k] then return nil, "unknown argument '" .. tostring(k) .. "'. Nothing was done." end
		if type(v) ~= c.args[k] then return nil, "argument '" .. k .. "' must be a " .. c.args[k] .. '. Nothing was done.' end
	end
	local ok, r = pcall(c.run, args)
	if not ok then return nil, tostring(r) end
	if req.method == 'time' or args.sleep then TimeInfo.set('ai') end -- cs56
	return r
end

-- Lines and events stay here until the server says that it has them, so none is lost on the way.
local function unseen(list, seen)
	local out = array()
	for _, m in ipairs(list) do if m.id > seen then out[#out + 1] = m end end
	return out
end

-- Every answer has the player's words and the news with it.
local function reply(id, result, problem)
	return AIBridge.Reply(id, encode {
		ok = problem == nil, error = problem, result = result, game = S.game, busy = S.program ~= nil,
		memory = S.told ~= Link.client and Memory.read(array) or nil, -- cs19: goes along until the AI has had it
		player_messages = unseen(S.messages, S.seen), events = unseen(S.events, S.seen),
		radio_messages = Radio.new(S.radio, S.seen, array()), -- B-381
	})
end

local function refuse(id, problem) return AIBridge.Reply(id, encode { ok = false, error = problem .. ' Nothing was done.' }) end

-- An open 'wait' is answered when the player writes, when something happens, or when its time is up.
local function checkWaits()
	for i = #Link.waits, 1, -1 do
		local w, why = Link.waits[i], nil
		for _, e in ipairs(unseen(S.events, S.seen)) do why = why or e.wake or nil end
		why = why or Radio.wakes(S.radio, S.seen) -- B-381
		if #unseen(S.messages, S.seen) > 0 then why = 'the player wrote' end
		if not why and Engine.nowTime >= w.ends then why = 'time is up' end
		if why or not AIBridge.IsWaiting(w.id) then
			table.remove(Link.waits, i)
			Link.lastCall = Engine.nowTime
			if why then
				local result = status({})
				result.ended_because = why
				reply(w.id, result)
			end
		end
	end
end

local function take(id, req)
	local now = Engine.nowTime
	if type(req.client) ~= 'string' then return refuse(id, "the request needs a 'client'.") end
	-- Two AIs at the same controls would undo each other's orders.
	if Link.client and Link.client ~= req.client and (#Link.waits > 0 or now - Link.lastCall < CLIENT_S) then
		return refuse(id, 'Another AI is connected to this game. Close that chat, or wait two minutes.')
	end
	if req.method == 'bye' then
		Link.client = nil
		return AIBridge.Reply(id, encode { ok = true })
	end
	Link.client, Link.lastCall = req.client, now
	if req.game == S.game then
		S.seen = math.max(S.seen, tonumber(req.seen) or 0)
		S.told = Link.client -- it knows this game, so it has had an answer with the memory
	elseif req.game ~= nil and req.method ~= 'status' then
		-- Only a look is safe when the game is a new one: an order may have been meant for the one before.
		return refuse(id, 'Another game was started or loaded. Call pioneer_status first.')
	end
	if S.slowed then S.slowed.waited = 0 end -- the AI is awake, so the speed is its own choice
	if req.method == 'wait' then
		local s = type(req.params) == 'table' and tonumber(req.params.max_s) or 20
		Link.waits[#Link.waits + 1] = { id = id, ends = now + math.max(0, math.min(s, 60)) }
		return
	end
	if req.method == 'screenshot' then -- cs81: the answer comes in a later frame, when the picture is a file
		local ok, problem = pcall(Pictures.ask, id, type(req.params) == 'table' and req.params or {})
		if not ok then reply(id, nil, tostring(problem)) end
		return
	end
	reply(id, handle(req))
end

-- Which copy of the game is this? Any AI may ask, also while another one is connected, and asking changes nothing.
local function hello(id)
	local P, place = Game.player, measure(nil)
	AIBridge.Reply(id, encode { ok = true, game = S.game, result = {
		ship = P.label, ship_type = P.shipId, system = Game.system and Game.system.name or 'hyperspace', docked_with = place.docked_with, near = place.near,
		practice_game = Practice.active or nil, ai_may_fly = S.allowed, ai_connected = Link.client ~= nil and (#Link.waits > 0 or Engine.nowTime - Link.lastCall < CLIENT_S),
	} })
end

local function poll()
	for _ = 1, 8 do -- a few in one frame, so that the game never stutters
		local id, req, story = AIBridge.Next()
		if not id then break end
		-- FORK: cs07 the AI that writes missions has a place of its own
		if req.method == 'hello' then hello(id) elseif story then StoryBridge.take(id, req) else take(id, req) end
	end
	checkWaits()
	Pictures.update(function(id, result, problem) -- cs81
		Link.lastCall = Engine.nowTime
		if result then chatLine('note', 'The AI took a picture of the game') end
		reply(id, result, problem)
	end)
	StoryBridge.update()
end

M.refuse, M.poll = refuse, poll

return M

-- Change log (oldest first)
-- 2027-01-01 - cs93: First version. The code comes from AIBridge.lua, and does the same as before (B-333).
