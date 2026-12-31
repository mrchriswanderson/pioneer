-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs72 -- CustomCodeDoc/change-sets/cs72-clear-target.md
-- One line in the comms log when a target is chosen: who chose it, what it is, and how far away.
-- The same target is never told twice, and a series of loose pieces, as in mining, gets one line at its start and one at its end.

local Comms = require 'Comms'
local Event = require 'Event'
local Game = require 'Game'
local ui = require 'pigui'
local Destination = require 'pigui.modules.destination'

local WAIT_S = 1    -- a target counts after this long, so that clicking through several gives one line
local SERIES_S = 60 -- without a new loose piece for this long, the series is over

local TargetLog = {}

function TargetLog.new() return { target = {}, waiting = {}, loose = 0 } end

local function endSeries(log, say)
	if log.loose > 1 then say(string.format('%s %d loose pieces', log.loose_who:gsub(' targets$', ' has targeted'):gsub('^You target$', 'You have targeted'), log.loose)) end
	log.loose = 0
end

-- slot: 'flight' for where the ship flies by itself, 'nav' for another navigation target.
-- target: { body, who, loose, text }, or nil. who: 'AI copilot targets', 'Autopilot targets' or 'You target'
function TargetLog.look(log, slot, target, now, say)
	if log.loose > 0 and now - log.loose_at > SERIES_S then endSeries(log, say) end
	if not target then log.waiting[slot] = nil return end
	local told = log.target[slot]
	if told and told.body == target.body and told.who == target.who then log.waiting[slot] = nil return end
	local waiting = log.waiting[slot]
	if not waiting or waiting.body ~= target.body or waiting.who ~= target.who then
		log.waiting[slot] = { body = target.body, who = target.who, since = now }
		return
	end
	if now - waiting.since < WAIT_S then return end
	log.waiting[slot], log.target[slot] = nil, target

	-- When a flight ends, its body is still the navigation target, and a flight often goes to the target that the same one chose
	local other = log.target[slot == 'nav' and 'flight' or 'nav']
	if other and other.body == target.body and (slot == 'nav' or other.who == target.who) then return end

	if not target.loose then
		endSeries(log, say)
		say(target.who .. ' ' .. target.text)
		return
	end
	if log.loose > 0 and log.loose_who ~= target.who then endSeries(log, say) end
	log.loose, log.loose_at, log.loose_who = log.loose + 1, now, target.who
	if log.loose == 1 then say(target.who .. ' ' .. target.text) end
end

local function kindOf(body)
	if body:IsShip() then return 'ship' end
	if body:IsHyperspaceCloud() then return 'hyperspace cloud' end
	if body:IsMissile() then return 'missile' end
	if body:IsCargoContainer() then return 'loose piece' end
	if body.superType == 'STARPORT' then return body.type == 'STARPORT_ORBITAL' and 'station' or 'port' end
	if body.superType == 'STAR' then return 'star' end
	local system_body = body:GetSystemBody()
	if system_body and system_body.isMoon then return 'moon' end
	if system_body then return body.type == 'PLANET_ASTEROID' and 'asteroid' or 'planet' end
end

local function describe(body, who)
	if not body or not body:exists() then return end
	local kind = kindOf(body)
	return { body = body, who = who.name and who.name .. ' targets' or 'You target', loose = body:IsCargoContainer(),
		text = body.label .. (kind and ', ' .. kind or '') .. ', ' .. Destination.distance(body) }
end

local log = TargetLog.new()
local quiet = true -- after a start or a load, what is already chosen is no news
Event.Register('onGameStart', function() log, quiet = TargetLog.new(), true end)
Event.Register('onGameEnd', function() log = TargetLog.new() end)

ui.registerModule('game', { id = 'target-log', draw = function()
	if not Game.player or Game.InHyperspace() then return end
	local body, who = Destination.flight()
	local nav = Game.player:GetNavTarget()
	local flight = body and describe(body, who)
	local target = nav and nav ~= body and describe(nav, Destination.chosenBy(nav))
	if quiet then
		log.target, quiet = { flight = flight or nil, nav = target or nil }, false
		return
	end
	TargetLog.look(log, 'flight', flight or nil, ui.getTime(), Comms.Message)
	TargetLog.look(log, 'nav', target or nil, ui.getTime(), Comms.Message)
end })

return TargetLog
