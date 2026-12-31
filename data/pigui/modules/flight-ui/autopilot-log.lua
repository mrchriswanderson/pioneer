-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs87 -- CustomCodeDoc/change-sets/cs87-autopilot-says.md
-- The autopilot says in the comms log what it does: it asks a station, it begins to dock, it has arrived.
-- Nothing that the station or the game says itself: the answer, the welcome, and why the autopilot gives up.

local Comms = require 'Comms'
local Destination = require 'pigui.modules.destination'
local Event = require 'Event'
local Game = require 'Game'
local TimeInfo = require 'pigui.modules.time-info'

local AGAIN_S = 600 -- the AI copilot may give several orders for one place, as in mining. Arriving there again within this time is no news

local AutopilotLog = {}

-- The words for a step, or nil when it is not told. The second value is who says it on the radio: only what a station is asked.
-- station: 'port', 'orbital' or nil
function AutopilotLog.words(step, who, label, station, docked, ship)
	local land = station == 'port' and 'land' or 'dock'
	if step == 'asks' then return string.format('%s, asking for clearance to %s.', label, land), Destination.radioName(ship, who) end
	if step == 'begins' then return string.format('%s begins to %s at %s', who, land, label) end
	if step == 'reached' and not docked then return string.format('%s has reached %s', who, label) end
end

local reached = {} -- the place that was told last, and when
Event.Register('onGameStart', function() reached = {} end)
Event.Register('onGameEnd', function() reached = {} end)

-- From src/ShipAICmd.cpp and src/Ship-AI.cpp, only for the player's ship
Event.Register('onAutopilotStep', function(ship, step, body)
	if ship ~= Game.player or not body or not body:exists() then return end
	if not body:GetSystemBody() then return end -- ships, rocks and loose cargo: too many
	if step == 'reached' then
		local again = reached.body == body and Game.time - reached.at < AGAIN_S
		reached = { body = body, at = Game.time }
		if again then return end
	end
	local who = Destination.aiProgram() and TimeInfo.who.ai or TimeInfo.who.autopilot
	local station = body.superType == 'STARPORT' and (body.type == 'STARPORT_ORBITAL' and 'orbital' or 'port') or nil
	local text, sender = AutopilotLog.words(step, who.name, body.label, station, ship.flightState == 'DOCKED', ship.label)
	if text then Comms.Message(text, sender) end
end)

return AutopilotLog

-- Change log (oldest first)
-- 2026-12-31 - First version, for B-385 (Chris: "display message like requested permission to land").
