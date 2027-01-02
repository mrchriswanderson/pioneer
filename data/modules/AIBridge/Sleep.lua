-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs93 -- CustomCodeDoc/change-sets/cs93-split-ai-bridge.md
--
-- The end of a session, and what the memory of the AI captain gets (cs19, Memory.lua).
-- Its facts go into every saved game, so they hold also when nobody said goodbye.

local Engine = require 'Engine'
local Game = require 'Game'
local Memory = require 'modules.AIBridge.Memory'
local Practice = require 'modules.AIBridge.Practice'
local Json = require 'modules.AIBridge.Json'
local State = require 'modules.AIBridge.State'
local Status = require 'modules.AIBridge.Status'

local array = Json.array
local S, Link, QUIET_S, chatLine, event = State.S, State.Link, State.QUIET_S, State.chatLine, State.event
local demand = Status.demand

local function flightInfo(p, state) return { action = p.action, orbit = p.orbit, to = p.targetInfo.name, target = p.targetInfo.handle, state = state or p.state, reason = p.reason } end

Memory.facts = function()
	if not S.game then return {} end
	-- the game's autopilot goes on after a load, but without the AI
	local flies = not S.program and not S.last and S.before and S.before.state == 'was under way' and Game.player and Game.player:GetCurrentAICommand()
	return { autopilot = flies and 'the autopilot still flies the ship there, but you do not lead it. When the player lets you fly, start the same flight again' or nil,
		flight = S.program and flightInfo(S.program, 'was under way') or S.last and flightInfo(S.last) or S.before,
		orders = S.orders, agreed = S.agreed, question = S.offer and S.offer.text or nil, talk = Memory.talk(S.chat) }
end
Memory.calm = function()
	local alert = Game.player:GetAlertState()
	return S.told and not Game.InHyperspace() and alert ~= 'ship-firing' and not S.fight and not demand()
end

-- Saves the game with the memory in it, and stops time, so that nothing happens before the player closes the game
local function sleep()
	if Practice.active then error('a practice game cannot be saved. The player can just close it. Nothing was done.', 0) end
	if Game.InHyperspace() then error('the game cannot be saved in hyperspace. The memory is written: use sleep again after the arrival.', 0) end
	S.sleepy = nil
	local ok, name = pcall(Memory.save)
	if not ok then error('the game could not be saved: ' .. tostring(name), 0) end
	Game.SetTimeAcceleration('paused')
	chatLine('note', "Saved, and the game is paused. You can close Pioneer and the AI app now. Next time: 'Continue' in the main menu, then tell your AI: Be my copilot in Pioneer.")
	return { saved_as = name, paused = true, next = "say goodbye to the player in one sentence. The window has told them how to go on: 'Continue' in the main menu, then a new AI session" }
end

local function memory(a)
	local wrote = Memory.write(a)
	if a.sleep then return sleep() end
	return { written = wrote or nil, memory = Memory.read(array) or 'empty' }
end

-- The player's button. An AI that listens gets a minute to write its notes. Without one, the facts are enough
local function goToSleep()
	if #Link.waits > 0 or Link.client and Engine.nowTime - Link.lastCall < QUIET_S then
		S.sleepy = Engine.nowTime
		event("the player wants to stop now. Call pioneer_memory with your notes and sleep: true", 'the player wants to stop')
		return chatLine('note', 'The AI writes down where things stand...')
	end
	local ok, why = pcall(sleep)
	if not ok then chatLine('note', tostring(why)) end
end

local function updateMemory()
	if S.sleepy and Engine.nowTime - S.sleepy > 60 then
		local ok, why = pcall(sleep)
		S.sleepy = nil
		if not ok then chatLine('note', tostring(why)) end
	end
	Memory.update()
end

return {
	memory = memory, goToSleep = goToSleep, updateMemory = updateMemory,
}

-- Change log (oldest first)
-- 2027-01-01 - cs93: First version. The code comes from AIBridge.lua, and does the same as before (B-333).
