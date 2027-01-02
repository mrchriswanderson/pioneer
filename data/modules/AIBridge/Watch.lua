-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs93 -- CustomCodeDoc/change-sets/cs93-split-ai-bridge.md
--
-- The speed of time: who slows it down and why, and what the AI hears about it. Also the watch for unknown ships, and the warnings
-- about the flight.

local Engine = require 'Engine'
local Game = require 'Game'
local ShipData = require 'ShipData'
local Space = require 'Space'
local TimeInfo = require 'pigui.modules.time-info'
local Practice = require 'modules.AIBridge.Practice'
local DistressCall = require 'modules.DistressCall.DistressCall'
local PirateTypes = require 'modules.PirateTypes.PirateTypes'
local TollTakers = require 'modules.TollTakers.TollTakers'
local State = require 'modules.AIBridge.State'
local Look = require 'modules.AIBridge.Look'
local Permission = require 'modules.AIBridge.Permission'

local S, Link, QUIET_S, chatLine, event, round = State.S, State.Link, State.QUIET_S, State.chatLine, State.event, State.round
local km = State.km
local RADAR_RANGE, hasRadar, shipHandle, look = Look.RADAR_RANGE, Look.hasRadar, Look.shipHandle, Look.look
local mayFly = Permission.mayFly

-- The watch (B-092): when an unknown ship comes near in open space, time goes down to 1x and the AI is told. Each ship counts once.
-- Only with an AI that listens: nobody else would speed time up again. Without a radar the ship sees nothing, as before.
local OPEN_SPACE = 5e5  -- metres to the nearest station. Nearer than this there is always traffic
local ANSWER_S = 90     -- seconds without an answer from the AI, then the old speed comes back

local function watch()
	local P, slowed = Game.player, S.slowed
	if slowed then
		if Game.GetRequestedTimeAcceleration() ~= '1x' or P:GetFlightState() ~= 'FLYING' then
			if not Game.paused then S.slowed = nil end -- somebody has chosen another speed
		elseif not Game.paused then
			slowed.waited = slowed.waited + Engine.frameTime
			if slowed.waited > ANSWER_S and #Link.waits == 0 then
				S.slowed = nil
				if S.allowed and S.program and S.program == slowed.program and P:GetAlertState() ~= 'ship-firing' and not next(S.attackers) and not TollTakers.demand()
					and not PirateTypes.demand() then
					Game.SetTimeAcceleration(slowed.accel)
					chatLine('note', 'The AI has not answered. Time goes on at ' .. slowed.accel)
				end
			end
		end
	end
	local listens = Link.client and (#Link.waits > 0 or Engine.nowTime - Link.lastCall < QUIET_S)
	if not listens or Game.paused or Practice.active or P:GetFlightState() ~= 'FLYING' or not hasRadar() then return end

	local new, distance
	for _, s in ipairs(Space.GetBodiesNear(P, RADAR_RANGE, 'Ship')) do
		if s ~= P and s ~= DistressCall.helper() and not S.met[s] and not S.attackers[s] and s.abandoned ~= 1 and s:GetFlightState() == 'FLYING' then -- cs98: not the ship that we have left
			local d = P:DistanceTo(s)
			if d < RADAR_RANGE and (not distance or d < distance) then new, distance = s, d end
		end
	end
	if not new then return end
	for _, s in ipairs(Space.GetBodies('SpaceStation')) do if P:DistanceTo(s) < OPEN_SPACE then return end end

	S.met[new] = true
	local accel, away = Game.GetRequestedTimeAcceleration(), P:GetPositionRelTo(new)
	local closing = -away:dot(P:GetVelocityRelTo(new)) / math.max(away:length(), 1)
	local text = string.format('an unknown ship is near: %s (%s), %s, %g km away, %s at %d m/s', new.label, shipHandle(new), look(new).type.value, km(distance),
		closing > 0 and 'coming nearer' or 'moving away', math.abs(round(closing)))
	if accel ~= '1x' then
		Game.SetTimeAcceleration('1x')
		TimeInfo.set('game', 'because an unknown ship is near') -- cs56
		if S.program then S.program.accel = nil end
		S.slowed = { accel = accel, waited = 0, program = S.program }
		text = text .. string.format('. Time went from %s down to 1x. Scan the ship with pioneer_scan and tell the player in one sentence what you think. If it looks harmless, %s', accel,
			S.allowed and 'go on with pioneer_time ' .. accel or 'say that the player can speed time up again: the player has the controls')
		chatLine('note', string.format('Unknown ship: %s, %g km. Time goes at 1x%s', new.label, km(distance),
			S.allowed and S.program and ' until the AI has looked at it' or ' now. You can speed it up again'))
	end
	event(text, 'an unknown ship is near')
end

-- cs53: the autopilot slows time down before it reaches something, and the speed that was asked for comes back afterwards. The AI and the player hear why.
-- The first step down, the step to 1x and the way back end the AI's wait. The steps between only ride along with the next answer.
local function tellWarp()
	local P = Game.player
	if Game.paused then return end
	local now, asked = Game.GetTimeAcceleration(), Game.GetRequestedTimeAcceleration()
	local was, name, distance, seconds, goal = S.warp, Game.GetSlowedFor()
	local function tell(text, wake)
		event(text, wake)
		if S.allowed then chatLine('note', text) else require 'Comms'.Message(text) end
	end
	if name then
		if was and was.now == now and was.asked == asked and was.name == name then return end
		-- time goes up and down near a moon. The same step for the same body is news only once in a while
		local told, key = S.warpTold or {}, name .. now
		S.warp, S.warpTold = { now = now, asked = asked, name = name }, told
		if was and tonumber(now:match('%d+')) >= tonumber(was.now:match('%d+')) then return end -- another body, or a little faster again
		if told[key] and Engine.ticks - told[key] < 60000 then return end
		told[key] = Engine.ticks
		tell(string.format('The autopilot slowed time from %s to %s: %s is %g km away%s. %s',
			was and was.now or asked, now, name, km(distance), seconds and string.format(', about %d s', round(seconds)) or '',
			goal and 'The ship flies to it, so time stays slow until it is there' or string.format('Time goes back to %s by itself when the way is clear', asked)),
			(now == '1x' and 'the autopilot slowed time to 1x' or not was and 'the autopilot slowed time down'))
	elseif was then
		S.warp = nil
		-- not when the flight is over, or when somebody has chosen another speed
		if now == was.asked and asked == was.asked and P:GetFlightState() == 'FLYING' then
			tell(string.format('%s is no longer in the way. Time goes at %s again', was.name, now), 'time goes fast again')
		end
	end
end

-- cs74: a warning about the flight wakes a waiting AI. The ship flies on: what to do is for the AI and the player to say
local function tellMotion()
	local text, why = ShipData.update()
	if not text then return end
	event(text .. '. pioneer_telemetry shows the details', why)
	chatLine('note', text:sub(1, 1):upper() .. text:sub(2))
end

local accels = { paused = true, ['1x'] = true, ['10x'] = true, ['100x'] = true, ['1000x'] = true, ['10000x'] = true }

local function setTime(a)
	mayFly()
	if not accels[a.acceleration] then error('unknown time acceleration. Nothing was done.', 0) end
	if a.ignore_slowdown then -- cs53: the AI may overrule the autopilot, for this one body only (Chris)
		local name, distance, seconds, hits, refused = Game.IgnoreSlowdown()
		if not name then error('the autopilot is not slowing time down now. Nothing was done.', 0) end
		if refused then error(name .. ' is where the autopilot takes the ship, and it is less than 5 minutes away. Time stays slow until the ship is there, or it could crash into it. Nothing was done.', 0) end
		S.warp = nil
		Game.SetTimeAcceleration(a.acceleration)
		local reason = a.ignore_slowdown:sub(1, 200)
		chatLine('note', string.format('The AI does not slow down for %s: %s', name, reason))
		print(string.format('[AIBridge] slowdown for %s ignored at %g km, %s asked: %s', name, km(distance), a.acceleration, reason))
		return { asked = a.acceleration, ignored = name, distance_km = km(distance),
			warning = hits and string.format('the ship is on course to hit %s. Without braking or turning that is in about %d s of game time', name, round(seconds / 2)) or nil,
			note = 'this counts only for ' .. name .. ', until the ship has passed it. The next thing on the way slows time down again' }
	end
	-- the game drops back to 10x while a ship leaves a station, so ask again when it is out
	if S.program and S.program.state == 'leaving' then S.program.accel = a.acceleration end
	Game.SetTimeAcceleration(a.acceleration)
	return { asked = a.acceleration, note = 'near ships, stations and planets the game uses less by itself, tells you why, and goes back to this speed when the way is clear. It goes back to 1x when your program ends.' }
end

return {
	watch = watch, tellWarp = tellWarp, tellMotion = tellMotion, setTime = setTime,
}

-- Change log (oldest first)
-- 2027-01-01 - cs93: First version. The code comes from AIBridge.lua, and does the same as before (B-333).
