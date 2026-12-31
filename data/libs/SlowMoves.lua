-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs79 -- CustomCodeDoc/change-sets/cs79-slow-moves.md
--
-- Slow moves of the player's ship without the autopilot: push, go to points, turn, hold still. For getting free, and for flying out of a
-- station. The AI copilot uses them, and the programs of the ship computer will: this is the one place for both, with the same limits.
--
--   SlowMoves.look()          what the ship can measure from, where it is, and how far each way is open
--   SlowMoves.whyNot(order)   the reason why it cannot be done now, or nil
--   SlowMoves.start(order)    true, or nil and the reason why not. Then nothing has changed
--   SlowMoves.update()        in every frame while a move runs: 'going', 'done' or 'stopped', and the reason
--   SlowMoves.stop()          ends the move. The ship brakes and stays where it is
--
-- order = { action = 'push', way = 'forward', metres = 50, speed = 5 }
--       | { action = 'go', points = { { x = 0, y = 0, z = 900, speed = 1 }, ... }, speed = 5 }
--       | { action = 'go', way = 'exit' }   the points of way_out in look(), which leads out of the station
--       | { action = 'turn', way = 'left', degrees = 90 } | { action = 'turn', way = 'exit' }
--       | { action = 'still' }
-- careless = true, for the order or for one point: do not look at what is in the way. Then the ship goes at 2 m/s at most.
--
-- Points are in metres from the middle of the station, along its own axes. Beside a station that turns, the points turn with it, and so
-- does the ship. Each move ends by itself, and before something in the way. Only at 1x.

local Event = require 'Event'
local Game = require 'Game'

local M = {
	MAX_SPEED = 20,        -- m/s. SlowMove::MAX_SPEED in src/ShipAICmd.h is what really counts
	CARELESS_SPEED = 2,    -- m/s
	MAX_BRAKE = 1000,      -- m/s: from so fast 'still' brakes
	MAX_METRES = 5000,     -- for one push, and between two points
	MAX_POINTS = 20,
}

local SPEED = 5            -- m/s, when the order names none
local TOO_FAST = 50        -- m/s against the station or the ground: too fast for a slow move
local LONG = 200           -- metres
local LOOK = 2000          -- metres
local HULL_LOSS = 3        -- percent of the hull, and the move stops
local FREE_S = 2           -- seconds without a touch, and the ship counts as free: the next touch stops the move

local WAYS = {
	forward = Vector3(0, 0, -1), back = Vector3(0, 0, 1), left = Vector3(-1, 0, 0), right = Vector3(1, 0, 0), up = Vector3(0, 1, 0), down = Vector3(0, -1, 0),
}
-- The axis of each turn, in the ship's own axes: x to the right, y up, z to the back
local TURNS = {
	left = Vector3(0, 1, 0), right = Vector3(0, -1, 0), up = Vector3(1, 0, 0), down = Vector3(-1, 0, 0), roll_left = Vector3(0, 0, 1), roll_right = Vector3(0, 0, -1),
}

local move -- what runs now
local touch -- the last body that the ship has touched, and when

local function round(x, n) local m = 10 ^ (n or 0); return math.floor(x * m + 0.5) / m end
local function plain(v, n) return { x = round(v.x, n), y = round(v.y, n), z = round(v.z, n) } end
local function isNumber(x) return type(x) == 'number' and x == x and math.abs(x) < 1e9 end

-- What the ship is beside, or nil
local function place()
	local P = Game.player
	if not P or Game.InHyperspace() or P:GetFlightState() ~= 'FLYING' then return end
	local body, turning, point, speed, turn, holds, x, y, z = P:GetMovePlace()
	if not body then return end
	return { body = body, turning = turning, point = point, speed = speed, turn = math.deg(turn), holds = holds,
		-- a direction of the ship in the axes of the points
		out = function(v) return x * v.x + y * v.y + z * v.z end }
end

local function notHere()
	local state = Game.player and Game.player:GetFlightState()
	if state and state ~= 'FLYING' then return 'the ship does not fly: it is ' .. state:lower() .. '. Slow moves work only in flight, so leave with the autopilot first' end
	return "slow moves need a ship that flies within 20 km of a station, or low above the ground"
end

function M.running() return move ~= nil end

-- The station in orbit that the ship is caught in, or nil: hardly any room on three sides or more
function M.caught()
	local at, tight = place(), 0
	if not at or not at.turning then return end
	for _, way in pairs(WAYS) do
		if Game.player:GetFreeWay(way, 1) < 0.3 then tight = tight + 1 end
	end
	return tight >= 3 and at.body or nil
end

-- For the AI: only looks, and changes nothing
function M.look()
	local P, at = Game.player, place()
	if not at then return nil, notHere() end
	local open = {}
	for name, way in pairs(WAYS) do
		local metres, what = P:GetFreeWay(way, LOOK)
		open[name] = { metres = round(metres, metres < 10 and 1 or 0), then_comes = what and what.label or nil }
	end
	local size = P:GetHullSize()
	local out = {
		ship_size_m = { width = round(size.x, 1), height = round(size.y, 1), length = round(size.z, 1) },
		touching = touch and Game.time - touch.at < 2 and touch.label or nil,
		measured_from = at.body.label, speed_m_s = round(at.speed, 2), turning_deg_s = round(at.turn, 2),
		point = at.point and plain(at.point, 1) or nil,
		axes = at.point and (at.turning and 'the points and the ship turn along with the station' or 'the axes stand still') or 'no station is near, so there are no points here: use push',
		nose = at.point and plain(at.out(WAYS.forward), 3) or nil, top = at.point and plain(at.out(WAYS.up), 3) or nil,
		open_ways = open, open_ways_note = 'metres from the hull, not from the middle of the ship. ' .. LOOK .. ' means at least that much',
		thrusters_too_weak_to_stay_here = not at.holds or nil,
	}
	local way = P:GetStationExit()
	if way and at.point then
		local distance = way:length()
		local free, what = P:GetFreeWay(way, math.max(1, distance))
		out.exit = { point = plain(at.point + at.out(way), 1), distance_m = round(distance), degrees_from_the_nose = round(math.deg(math.acos(math.max(-1, math.min(1, -way.z / math.max(distance, 0.01)))))),
			straight_way_free_m = distance > 5 and round(free) or nil, then_comes = what and what.label or nil }
		local points, walls, metres = {}, 0, 0
		local from = at.point
		for i, p in ipairs(P:GetWayOut() or {}) do
			points[i] = plain(p.at, 1)
			points[i].careless = p.careless or nil
			walls, metres, from = walls + (p.careless and 1 or 0), metres + (p.at - from):length(), p.at
		end
		if distance > 5 then out.way_out = #points > 0 and { points = points, metres = round(metres), through_walls = walls, note = "for this attitude. 'go' with way 'exit' flies it" }
			or 'none found from here. Push to where there is more room, and look again'
		else out.exit.note = 'the ship is outside, at the exit point' end
	end
	return out
end

-- Why this order cannot be done, or nil. Fills in what the order leaves out
local function wrong(o, at)
	if not at then return notHere() end
	if Game.player.fuel <= 0 then return 'the tank is empty' end
	local limit = o.action == 'still' and M.MAX_BRAKE or TOO_FAST
	if at.speed > limit then
		return string.format('the ship moves at %d m/s against %s, and the limit for this is %d m/s%s', at.speed, at.body.label, limit, o.action ~= 'still' and ". 'still' brakes it first" or '')
	end
	if not at.holds then return 'the thrusters are too weak to stay in place here' end
	local function badSpeed(s) return s ~= nil and (not isNumber(s) or s < 0.1 or s > M.MAX_SPEED) end
	if badSpeed(o.speed) then return 'the speed must be from 0.1 to ' .. M.MAX_SPEED .. ' m/s' end
	if o.action == 'still' then return end
	if o.action == 'push' then
		if not WAYS[o.way] then return "'way' must be forward, back, left, right, up or down" end
		if not isNumber(o.metres) or o.metres < 0.5 or o.metres > M.MAX_METRES then return "'metres' must be from 0.5 to " .. M.MAX_METRES end
		return
	end
	if o.action == 'turn' then
		if o.way == 'exit' then
			if not Game.player:GetStationExit() then return 'there is no station with an entrance in space here' end
			return
		end
		if not TURNS[o.way] then return "'way' must be left, right, up, down, roll_left, roll_right or exit" end
		if not isNumber(o.degrees) or o.degrees < 1 or o.degrees > 180 then return "'degrees' must be from 1 to 180" end
		return
	end
	if o.action ~= 'go' then return 'unknown move' end
	if o.way == 'exit' then
		if o.points then return "either 'points' or way 'exit', not both" end
		o.points = {}
		local last = at.point
		for i, p in ipairs(Game.player:GetWayOut() or {}) do
			-- a long free way goes faster, or it takes minutes
			o.points[i] = { x = p.at.x, y = p.at.y, z = p.at.z, careless = p.careless, speed = not o.speed and (p.at - last):length() > LONG and M.MAX_SPEED or nil }
			last = p.at
		end
		o.way = nil
		if #o.points == 0 then return 'no way out was found from here. Push to where there is more room' end
		if #o.points > M.MAX_POINTS then for i = #o.points, M.MAX_POINTS + 1, -1 do o.points[i] = nil end end
	elseif o.way then return "'go' takes 'points', or way 'exit'" end
	if not at.point then return 'no station is near, so there are no points here. Use push' end
	if type(o.points) ~= 'table' or #o.points < 1 or #o.points > M.MAX_POINTS then return "'points' must be a list of 1 to " .. M.MAX_POINTS .. ' points' end
	local from = at.point
	for i, p in ipairs(o.points) do
		if type(p) ~= 'table' or not isNumber(p.x) or not isNumber(p.y) or not isNumber(p.z) then return 'point ' .. i .. ' needs x, y and z' end
		if badSpeed(p.speed) then return 'the speed to point ' .. i .. ' must be from 0.1 to ' .. M.MAX_SPEED .. ' m/s' end
		local to = Vector3(p.x, p.y, p.z)
		if (to - from):length() > M.MAX_METRES then return 'point ' .. i .. ' is more than ' .. M.MAX_METRES .. ' m from the one before' end
		from = to
	end
end

-- The ship stays where it is, also beside a station that turns
local function hold()
	local P, at = Game.player, place()
	if not at then return end
	P:SetFlightControlState('CONTROL_FIXSPEED')
	if at.turning then
		P:SetFollowTarget(at.body)
		P:SetFollowMode('FOLLOW_ORI')
	else
		P:SetFollowTarget(nil)
	end
	P:ChangeCruiseSpeed(-(P:GetCruiseSpeed() or 0))
end

local TOO_FAR_OUT = 'the station turns too fast for the ship to stay at that point. Leave it along the way of the exit first'

-- The next leg of the way. False when the ship could not stay there
local function leg()
	local P, to = Game.player, move.points[move.leg]
	move.done, move.idle = nil, 0
	local metres = move.metres or move.leg > 1 and (to.at - move.points[move.leg - 1].at):length() or (to.at - place().point):length()
	move.until_s = Game.time + 60 + 4 * metres / to.speed
	move.careless = move.all_careless or to.careless
	move.touched = Game.time
	return P:AIMove('GO', to.at, to.speed, move.careless, move.turning)
end

-- Why the ship cannot do this now, or nil
function M.whyNot(o) return wrong(o, place()) end

function M.start(o)
	local P, at = Game.player, place()
	local why = wrong(o, at)
	if why then return nil, why end
	local speed = math.min(o.speed or SPEED, o.careless and M.CARELESS_SPEED or M.MAX_SPEED)
	move = { action = o.action, careless = o.careless == true, all_careless = o.careless == true, hull = P:GetHullPercent(), touched = Game.time, turning = at.turning, leg = 1, idle = 0, until_s = Game.time + 120 + at.speed }
	Game.SetTimeAcceleration('1x')
	-- The control state comes first: setting it clears a running program
	P:SetFlightControlState('CONTROL_AUTOPILOT')
	local ok
	if o.action == 'still' then
		ok = P:AIMove('STILL')
	elseif o.action == 'turn' then
		local axis, angle = TURNS[o.way], math.rad(o.degrees or 0)
		if o.way == 'exit' then
			local way = P:GetStationExit():normalized()
			angle = math.acos(math.max(-1, math.min(1, -way.z)))
			axis = Vector3(way.y, -way.x, 0) -- the nose crossed with the way
			if axis:length() < 1e-3 then axis = TURNS.left end
		end
		ok = P:AIMove('TURN', axis, angle, move.careless)
	elseif o.action == 'push' then
		move.metres = o.metres
		local to = P:GetPushPoint(WAYS[o.way] * o.metres)
		move.points = { { at = to, speed = speed } }
		ok = leg()
	else
		move.points = {}
		for i, p in ipairs(o.points) do
			move.points[i] = { at = Vector3(p.x, p.y, p.z), careless = p.careless == true,
				speed = math.min(p.speed or speed, (o.careless or p.careless) and M.CARELESS_SPEED or M.MAX_SPEED) }
		end
		ok = leg()
	end
	if not ok then
		move = nil
		hold()
		return nil, TOO_FAR_OUT
	end
	return true
end

function M.stop()
	if not move then return false end
	move = nil
	hold()
	return true
end

local function ended(state, reason)
	move = nil
	hold()
	return state, reason
end

-- For the AI: how far the move is
function M.progress()
	if not move or not move.points then return end
	local P = Game.player
	return { point = move.leg, of = #move.points, metres_left = P:GetFlightState() == 'FLYING' and round(P['move_left'] or 0, 1) or nil }
end

function M.update()
	if not move then return 'stopped', 'no move runs' end
	local P = Game.player
	if P:GetFlightState() ~= 'FLYING' then move = nil; return 'stopped', 'the ship does not fly any more' end
	if P:GetHullPercent() < move.hull - HULL_LOSS then return ended('stopped', string.format('the hull went from %d%% to %d%%', move.hull, P:GetHullPercent())) end
	if move.bumped then return ended('stopped', 'the ship touched ' .. move.bumped) end
	-- at more than 1x a step is too long for this
	if Game.GetRequestedTimeAcceleration() ~= '1x' and not Game.paused then Game.SetTimeAcceleration('1x') end

	if not move.done then
		if Game.time > move.until_s then return ended('stopped', 'it took too long') end
		-- a command may have ended in this very frame, and its event comes in the next one
		move.idle = not P:GetCurrentAICommand() and not Game.paused and move.idle + 1 or 0
		if move.idle > 10 then move = nil; return 'stopped', 'it was switched off in the game' end
		return 'going'
	end
	local what = P['move_blocked_by']
	if move.action == 'turn' and what and what ~= '' then
		return ended('stopped', string.format('%d degrees before the end: %s is in the way of the nose or the tail. Push away from it first', math.ceil(P['move_left'] or 0), what))
	end
	if not move.points then return ended('done', move.action == 'turn' and 'the ship has turned, and holds still' or 'the ship holds still') end

	local to = move.points[move.leg]
	local left, which = P['move_left'] or 0, #move.points > 1 and 'point ' .. move.leg .. ' of ' .. #move.points or nil
	if left > 1 then
		local why = what and what ~= '' and what .. ' is in the way' or 'the ship does not get any farther. It may be stuck: try another way'
		return ended('stopped', string.format('%.1f m before %s: %s', left, which or 'the end', why))
	end
	if move.leg == #move.points then return ended('done', 'the ship is there, and holds still') end
	move.leg = move.leg + 1
	if not leg() then return ended('stopped', 'at ' .. which .. ': ' .. TOO_FAR_OUT) end
	return 'going'
end

Event.Register('onAICompleted', function(ship)
	if move and ship:IsPlayer() then move.done = true end
end)

-- A stuck ship touches the wall all the time, and must get away from it. Once it is free, a touch ends the move
Event.Register('onShipCollided', function(ship, other)
	if not ship:IsPlayer() then return end
	touch = { at = Game.time, label = other and other.label or 'something' }
	if not move then return end
	if Game.time - move.touched > FREE_S and not move.careless then move.bumped = other and other.label or 'something' end
	move.touched = Game.time
end)

Event.Register('onGameEnd', function() move, touch = nil, nil end)

return M

--=====================================================================================\
-- Change Log (oldest first; add new entries at the end)
--+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
-- 2026-12-31 - 1.0.0: First version, for cs79.
---------------------------------------------------------------------------------------/
