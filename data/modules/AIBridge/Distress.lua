-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs93 -- CustomCodeDoc/change-sets/cs93-split-ai-bridge.md
--
-- A call for help when the ship has no fuel, and the escape pod's way to a station: the AI's orders. The calls themselves are in
-- modules/DistressCall, and the pod is in modules/EscapePod.

local Game = require 'Game'
local DistressCall = require 'modules.DistressCall.DistressCall'
local EscapePod = require 'modules.EscapePod.EscapePod'
local Json = require 'modules.AIBridge.Json'
local State = require 'modules.AIBridge.State'
local Permission = require 'modules.AIBridge.Permission'

local array = Json.array
local S, chatLine = State.S, State.chatLine
local ask = Permission.ask

-- cs33: a call for help, when the ship has no fuel. The player says yes to the call, because pirates may hear it, and to the price
local function distress()
	local d = DistressCall.status()
	if d and d.answers then d.answers = array(d.answers) end
	return d
end

local function distressCall(a)
	if a.action == 'to_station' then -- B-377: the button of the escape pod's window
		if not EscapePod.active() then error('nobody is in the escape pod. Nothing was done.', 0) end
		if not S.allowed then error("the player has the controls. Ask them to press 'Go to the station now', or 'Let the AI fly'. Nothing was done.", 0) end
		if Game.InHyperspace() then error('the rescue ship is in hyperspace, on the way to a station. Nothing was done.', 0) end
		local skipped, was = EscapePod.skip(), Game.paused
		if was then Game.SetTimeAcceleration('1x') end
		if skipped then chatLine('note', 'The AI chose: Go to the station now') end
		return { asked = skipped or nil, already_on_the_way = not skipped or nil, pause_ended = was or nil, next = 'use pioneer_wait. It ends when you are at a station with a new ship' }
	end
	if a.action == 'suggest_pod' then -- cs98
		local ok, why = pcall(EscapePod.suggest, a.why)
		if not ok then error(tostring(why) .. '. Nothing was done.', 0) end
		chatLine('note', 'The AI suggests to abandon the ship. Only you can decide that')
		return { asked = true, next = 'only the player can answer. pioneer_wait ends with the answer' }
	end
	if (a.action == 'call' or a.action == 'accept') and EscapePod.active() then error("you are in the escape pod, and help is on its way. 'to_station' skips the wait. Nothing was done.", 0) end
	if a.action == 'look' then return distress() or { note = 'the ship has fuel, so no call is needed' } end
	if a.action == 'call_off' then DistressCall.callOff(); return { called_off = true } end
	if a.action == 'call' then
		local d = distress()
		if not d or not d.can_call then
			error((not d and 'the ship has fuel' or d.hydrogen_in_the_hold_t and 'there is hydrogen in the hold: the player can pump it into the tank, on the cargo page of the ship information'
				or 'the call is out already') .. '. Nothing was done.', 0)
		end
		return ask('Send a distress call. It is free, but pirates may hear it, danger ' .. DistressCall.risk(), DistressCall.call)
	end
	if a.action ~= 'accept' or not a.offer then error("'action' is look, call, accept with the number of an 'offer', call_off, to_station, or suggest_pod with 'why'. Nothing was done.", 0) end
	local n, chosen = a.offer, DistressCall.offer(a.offer)
	return ask(DistressCall.describe(n), function()
		if DistressCall.offer(n) ~= chosen then error('that answer is from an older call', 0) end
		DistressCall.accept(n)
	end)
end

return {
	distress = distress, distressCall = distressCall,
}

-- Change log (oldest first)
-- 2027-01-01 - cs93: First version. The code comes from AIBridge.lua, and does the same as before (B-333).
-- 2027-01-01 - cs98: 'suggest_pod'.
