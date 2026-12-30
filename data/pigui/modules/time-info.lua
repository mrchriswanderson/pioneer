-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs56 -- CustomCodeDoc/change-sets/cs56-time-speed.md
-- Who set how fast time runs, and why: the player, the AI copilot, the autopilot or the game itself. time-window.lua shows it.
-- A script that changes the speed for somebody calls TimeInfo.set right after Game.SetTimeAcceleration.

local Game = require 'Game'
local Space = require 'Space'
local ui = require 'pigui'

local TimeInfo = {
	-- All are light, for a dark icon, and differ for people who do not see colors well. None is red: nothing here is a danger.
	-- The ship computer (r4) gets an entry of its own
	who = {
		player = { color = ui.theme.styleColors.primary_100 },
		ai = { name = 'AI copilot', color = Color '56B4E9' },
		autopilot = { name = 'Autopilot', color = Color 'F0E442' },
		game = { name = 'Game', color = Color 'FF9A3C' },
	}
}

local SHOWN_S = 15 -- at 1x and paused a line goes away after this many seconds of the player

local set_by      -- who asked for the present speed, when it was not the player: who, speed, why, at
local last_asked  -- the speed that was asked for when we last looked

-- who: a key of TimeInfo.who. why: a few words, or nil
function TimeInfo.set(who, why)
	last_asked = Game.GetRequestedTimeAcceleration()
	set_by = who ~= 'player' and { who = who, speed = last_asked, why = why, at = ui.getTime() } or nil
end

local function duration(seconds)
	local function text(n, unit) return string.format('%d %s%s', n, unit, n == 1 and '' or 's') end
	if seconds < 90 then return text(math.floor(seconds + 0.5), 'second') end
	if seconds < 90 * 60 then return text(math.floor(seconds / 60 + 0.5), 'minute') end
	return text(math.floor(seconds / 3600 + 0.5), 'hour')
end

local rank = { paused = 0, ['1x'] = 1, ['10x'] = 2, ['100x'] = 3, ['1000x'] = 4, ['10000x'] = 5 }
local AU = 149598000000

-- How fast time may run this close to a body. The same numbers as in Game::UpdateTimeAccel in src/Game.cpp
local function mostNear(distance, radius)
	if distance < 1000 then return '1x' end
	if distance < math.min(radius + 0.0001 * AU, radius * 1.1) then return '10x' end
	if distance < math.min(radius + 0.001 * AU, radius * 2.5) then return '100x' end
	if distance < math.min(radius + 0.01 * AU, radius * 5) then return '1000x' end
	return '10000x'
end

-- Why the game itself holds the speed down
local function gameReason(now)
	local player = Game.player
	local alert = player:GetAlertState()
	if alert == 'ship-firing' and now == '1x' then return 'after shots' end
	if alert == 'ship-nearby' and now == '10x' then return 'with a ship this close' end
	if alert ~= 'ship-nearby' then
		local nearest, near_distance
		for _, body in ipairs(Space.GetBodies()) do
			if body ~= player and not body:IsHyperspaceCloud() then
				local distance = player:DistanceTo(body)
				if mostNear(distance, math.max(body:GetPhysicalRadius(), 10000)) == now and (not near_distance or distance < near_distance) then
					nearest, near_distance = body, distance
				end
			end
		end
		if nearest then return 'this close to ' .. nearest.label end
	end
	return player:GetCurrentAICommand() and 'here' or 'while the ship turns'
end

local LOOK_S = 0.5 -- the reason is looked up twice a second, not in each frame
local reason, reason_for, reason_at

-- Returns the entry of TimeInfo.who, and the line, or nil when there is nothing to say
function TimeInfo.get()
	local now, asked = Game.GetTimeAcceleration(), Game.GetRequestedTimeAcceleration()
	if not rank[now] or not rank[asked] then set_by, last_asked = nil, nil return TimeInfo.who.player end -- in hyperspace

	if asked ~= last_asked then -- a key, a button, or the game itself
		local flight = Game.player.flightState
		local slower = last_asked and asked ~= 'paused' and rank[asked] < rank[last_asked]
		if slower and asked == '10x' and (flight == 'DOCKING' or flight == 'UNDOCKING' or flight == 'JUMPING') then
			TimeInfo.set('game', flight == 'JUMPING' and 'before the jump' or 'at the station')
		else
			TimeInfo.set('player')
		end
	end

	if rank[now] < rank[asked] then
		-- cs53: the autopilot tells what it slows down for. Without cs53 the game has no such function
		if Game.GetSlowedFor then
			local name, _, seconds = Game.GetSlowedFor()
			if name then return TimeInfo.who.autopilot, string.format('Autopilot: %s, %s is %s away', now, name, duration(seconds)) end
		end
		local time = ui.getTime()
		if reason_for ~= now or time - reason_at > LOOK_S then reason, reason_for, reason_at = gameReason(now), now, time end
		return TimeInfo.who.game, string.format('Game: %s at most %s', now, reason)
	end
	reason_for = nil

	if set_by and rank[now] <= 1 and ui.getTime() - set_by.at > SHOWN_S then set_by = nil end
	if not set_by then return TimeInfo.who.player end
	local who = TimeInfo.who[set_by.who]
	if set_by.who == 'ai' and not set_by.why then return who, now == 'paused' and 'AI copilot paused the game' or 'AI copilot set ' .. now end
	return who, string.format('%s: %s%s%s', who.name, now, set_by.why and ' ' or '', set_by.why or '')
end

return TimeInfo

--====================================================================================\
-- Change Log (oldest first; add new entries at the end)
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
-- 2026-12-30 - cs56: First version: who set how fast time runs, and why.
--------------------------------------------------------------------------------------/
