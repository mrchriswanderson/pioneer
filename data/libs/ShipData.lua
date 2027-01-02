-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs74 -- CustomCodeDoc/change-sets/cs74-flight-recorder.md
--
-- The one source of what the player's ship does: now, and in the last 60 seconds. The AI copilot reads it through AIBridge.lua. Later the
-- programs of the ship computer and programs outside the game read the same names, so a name or a unit never changes without a new version.
--
-- Units: metres, seconds, degrees, tons, percent. Speeds are in m/s. A value that is not known now is nil.
-- 'right', 'up' and 'ahead' are seen from the pilot's seat.

local Engine = require 'Engine'
local Game = require 'Game'

local M = {
	version = 1,
	-- AIBridge.lua sets this: what the AI's program does and the body it goes to, or nil
	program = function() end,
}

local EVERY = 0.5        -- real seconds between two samples
local KEEP = 120         -- samples, so 60 seconds
local ROWS = 20          -- of a table for the AI
local LONG_STEP = 8      -- game seconds. With longer steps between two samples nobody can say how far the ship has turned
local NEAR = 30000       -- metres. Nearer than this the autopilot makes its final approach
local STOP = 15000       -- metres. VICINITY_MIN in src/ShipAICmd.cpp: the autopilot flies to this distance first
local SPIN = 360         -- degrees within a minute are too much for a turn towards the target or for braking
local SAME = 0.1         -- a smaller part of the speed counts as no change
local AGAIN = 60         -- real seconds before the same warning can come again

local THRUSTERS = { 'REVERSE', 'FORWARD', 'UP', 'DOWN', 'LEFT', 'RIGHT' }
for _, name in ipairs(THRUSTERS) do THRUSTERS[name] = Engine.GetEnumValue('ShipTypeThruster', name) end

local ARRIVAL_KEPT = 3   -- real seconds. The autopilot corrects its way now and then, and cannot say for a moment when it arrives (cs97)

-- What goes to a place. In a fight or near a rock the ship turns and swerves all the time
local TRIPS = { autopilot = true, fly_to = true, dock = true, orbit = true }

local samples, last, state

function M.reset()
	samples, last, state = {}, nil, { warned = {}, kept = -1000, arrival = nil }
end
M.reset()

local function round(x, n) local m = 10 ^ (n or 0); return x and math.floor(x * m + 0.5) / m end
local function toShip(v) return Engine.WorldSpaceToShipSpace(v) end
local function axes(v, n) return { right = round(v.x, n), up = round(v.y, n), ahead = round(-v.z, n) } end

-- The angle between the nose and a direction, which is given from the pilot's seat
local function fromNose(v)
	local length = v:length()
	return length > 0.01 and math.deg(math.acos(math.max(-1, math.min(1, -v.z / length)))) or nil
end

-- Which body the ship goes to, and what it does. Without the autopilot it is the target that the player has set
local function goal(P)
	local doing, body = M.program()
	if not doing and P:GetCurrentAICommand() then
		doing = 'autopilot'
		-- cs57 brings GetAIDestination. Without it the target stands for the goal
		body = P.GetAIDestination and P:GetAIDestination()
	end
	body = body or P:GetNavTarget()
	return doing, body and body:exists() and body or nil
end

-- How hard each engine pushes, in percent of what it can do now
local function percent(P, push, plus, minus)
	local side = push > 0 and plus or minus
	local most = P:GetThrusterAcceleration(THRUSTERS[side])
	return side, most > 0 and math.min(100, math.abs(push) / most * 100) or 0
end

-- Everything that is measured, in plain numbers. The rest is worked out from this
local function measure()
	local P = Game.player
	if not P or Game.InHyperspace() then return nil end
	local doing, body = goal(P)
	local near = P.frameBody
	local s = {
		real = Engine.nowTime, time = Game.time, flight = P:GetFlightState(), doing = doing, body = body, to = body and body.label,
		fuel = P.fuel, hull = P:GetHullPercent(), near = near and near.label,
	}
	if s.flight ~= 'FLYING' then
		s.phase = s.flight:lower()
		return s
	end

	local turning, turners, push = P:GetMotion()
	s.turning_axes, s.turners, s.push = turning, turners, push
	s.turning = math.deg(turning:length())
	s.engines = {}
	for _, e in ipairs { { push.x, 'RIGHT', 'LEFT' }, { push.y, 'UP', 'DOWN' }, { push.z, 'REVERSE', 'FORWARD' } } do
		local side, level = percent(P, e[1], e[2], e[3])
		s.engines[side] = level
	end

	if near then
		local v = toShip(near:GetVelocityRelTo(P)) * -1
		local down = toShip(near:GetPositionRelTo(P)):normalized()
		s.speed_near, s.climb, s.altitude = v:length(), -v:dot(down), P:GetAltitudeRelTo(near)
		s.velocity = v
	end
	if body then
		local v = toShip(body:GetVelocityRelTo(P)) * -1
		s.way = toShip(body:GetPositionRelTo(P))
		s.distance, s.closing = s.way:length(), v:dot(s.way:normalized())
		s.nose_to_target = fromNose(s.way)
		s.velocity = v
	end
	local v = s.velocity
	s.speed = v and v:length() or 0
	s.nose_to_flight = s.speed > 1 and fromNose(v) or nil

	local force, forward = push:length(), P:GetThrusterAcceleration(THRUSTERS.FORWARD)
	-- a small push only holds the ship on its way
	if force > 0.02 * forward then
		local along = s.speed > 1 and push:dot(v) / s.speed / force or 1
		s.phase = along < -0.5 and 'braking' or along > 0.5 and 'speeding' or 'steering'
	else
		s.phase = s.turning > 2 and 'turning' or 'coasting'
	end

	-- Can it still stop in time? Only at a station does the ship have to stand still. An orbit or a passage needs its speed
	if body and body:IsStation() and s.closing > 1 and s.distance > NEAR and forward > 0 then
		s.needed = s.closing ^ 2 / (2 * (s.distance - STOP))
		s.reserve = 100 * (1 - s.needed / forward)
	end
	return s
end

-- 'turning to brake' when the nose goes from ahead to behind on the way to the target
local function inWords(s, before)
	if not s.doing then return 'off' end
	if s.phase == 'speeding' then return 'speeding up' end
	if s.phase ~= 'turning' then return s.phase end
	local was, now = before and before.nose_to_flight, s.nose_to_flight
	if was and now and now > was + 1 and s.closing and s.closing > 0 then return 'turning to brake' end
	return 'turning'
end

-- Where a thing is and how it moves, seen from the pilot's seat: { x, y, z } with x to the right, y up and z to the back, so ahead is below 0.
-- 'fixed' gives the same from the body that the ship is at. Those numbers do not change when the ship turns.
-- Ask only about what the sensors show: this looks at nobody's radar
function M.where(b, fixed)
	local P = Game.player
	local function three(v, n) return { round(v.x, n), round(v.y, n), round(v.z, n) } end
	local out = { position = three(toShip(b:GetPositionRelTo(P))), velocity = three(toShip(b:GetVelocityRelTo(P)), 1) }
	local near = fixed and P.frameBody
	if near and near ~= b then out.near, out.fixed_position, out.fixed_velocity = near.label, three(b:GetPositionRelTo(near)), three(b:GetVelocityRelTo(near), 1) end
	return out
end

-- The samples of the last seconds of real time, oldest first
local function since(seconds)
	local out, now = {}, last and last.real or 0
	for _, s in ipairs(samples) do if now - s.real < seconds then out[#out + 1] = s end end
	return out
end

-- How far the ship has turned, in degrees. Nil when time runs too fast to say
local function turned(list)
	local sum = 0
	for i = 2, #list do
		local step = list[i].time - list[i - 1].time
		if step > LONG_STEP or step < 0 then return nil end
		sum = sum + step * ((list[i].turning or 0) + (list[i - 1].turning or 0)) / 2
	end
	return sum
end

local function change(name, a, b, unit, scale, n)
	if not a or not b then return nil end
	if math.abs(a - b) <= 0.01 * math.max(math.abs(a), 1) then return string.format('%s unchanged at %g %s', name, round(b / scale, n), unit) end
	return string.format('%s %g to %g %s', name, round(a / scale, n), round(b / scale, n), unit)
end

-- One line that sums up the last seconds
function M.summary(seconds)
	local list = since(seconds or 10)
	if #list < 2 then return nil end
	local a, b, count, parts = list[1], list[#list], {}, {}
	for _, s in ipairs(list) do count[s.phase] = (count[s.phase] or 0) + 1 end
	local same = a.to == b.to -- another target means another distance and another speed
	parts[1] = string.format('last %d s', round(b.real - a.real))
	if b.time - a.time > 1.5 * (b.real - a.real) then parts[1] = parts[1] .. string.format(' (%d s of game time)', round(b.time - a.time)) end
	parts[#parts + 1] = same and change('speed', a.speed, b.speed, 'm/s', 1, 1) or nil
	parts[#parts + 1] = same and b.to and change('distance', a.distance, b.distance, 'km', 1000, 1) or nil
	local degrees = turned(list)
	if degrees and b.turning then parts[#parts + 1] = string.format('turned %d degrees', round(degrees)) end
	local phases = {}
	for phase, n in pairs(count) do phases[#phases + 1] = { phase, n } end
	table.sort(phases, function(x, y) return x[2] > y[2] or x[2] == y[2] and x[1] < y[1] end)
	for i, p in ipairs(phases) do phases[i] = #phases > 1 and string.format('%s %d%%', p[1], round(p[2] / #list * 100)) or p[1] end
	parts[#parts + 1] = table.concat(phases, ' / ')
	if not (count.braking or count.speeding or count.steering) and b.engines then parts[#parts + 1] = 'engines off' end
	if a.fuel - b.fuel >= 0.05 then parts[#parts + 1] = string.format('fuel %g to %g%%', round(a.fuel, 1), round(b.fuel, 1)) end
	if a.hull - b.hull >= 0.5 then parts[#parts + 1] = string.format('hull %d to %d%%', round(a.hull), round(b.hull)) end
	return table.concat(parts, ', ')
end

-- What changed within the last two seconds, for each second of game time
local function rate(get)
	local list = since(2)
	local a, b = list[1], list[#list]
	if not a or b.time - a.time < 0.2 or a.to ~= b.to or not get(a) or not get(b) then return nil end
	return (get(b) - get(a)) / (b.time - a.time)
end

-- FORK: cs97 -- CustomCodeDoc/change-sets/cs97-calm-map.md
-- Game seconds until the autopilot or the AI copilot is there, and the body it goes to. Near a station that is where the docking begins. Nil when nobody can say
-- that well: in the first moments, on the way around a planet, at the docking, in a fight and while mining. The screen and the AI both read it here
function M.timeLeft()
	local P = Game.player
	if not P or Game.InHyperspace() or P:GetFlightState() ~= 'FLYING' then return nil end
	local doing, body = goal(P)
	if not body or not TRIPS[doing] then return nil end
	local left, known = P:GetAISecondsLeft(), state.arrival
	if left then
		state.arrival = { body = body, doing = doing, at = Game.time + left, real = Engine.nowTime }
	elseif known and known.body == body and known.doing == doing and Engine.nowTime - known.real < ARRIVAL_KEPT and P:GetCurrentAICommand() then
		left = known.at - Game.time
	end
	return left and left > 0 and left or nil, body
end

-- Everything about the ship now
function M.now()
	local s = measure()
	if not s then return nil end
	local P = Game.player
	local out = {
		version = M.version, time = round(s.time, 1), time_speed = Game.paused and 'paused' or Game.GetTimeAcceleration(), flight = s.flight:lower(),
		ship = {
			near = s.near, fuel = round(s.fuel, 2), mass = round(P.staticMass + P.fuelMassLeft, 1),
			hull = round(s.hull, 1), shields = P:GetShieldsPercent() and round(P:GetShieldsPercent()) or nil,
		},
	}
	if s.flight ~= 'FLYING' then return out end

	local ship, e = out.ship, s.engines
	local burnt = rate(function(x) return x.fuel end)
	ship.fuel_per_minute = burnt and round(math.max(-burnt, 0) * 60, 3) or nil
	ship.speed, ship.climb, ship.altitude = round(s.speed_near, 1), round(s.climb, 1), round(s.altitude)
	if s.near then
		local heading, pitch, roll = P:GetHeadingPitchRoll('planet')
		ship.heading, ship.pitch, ship.roll = round(math.deg(heading)), round(math.deg(pitch)), round(math.deg(roll))
		if P.frameBody:IsPlanet() or P.frameBody:IsMoon() then
			local latitude, longitude = P:GetGroundPosition()
			ship.latitude, ship.longitude = latitude and round(math.deg(latitude), 3), longitude and round(math.deg(longitude), 3)
		end
	end
	ship.turning = round(s.turning, 1)
	ship.turning_axes = { pitch = round(math.deg(s.turning_axes.x), 1), yaw = round(math.deg(s.turning_axes.y), 1), roll = round(math.deg(s.turning_axes.z), 1) }
	ship.turn_thrusters = { pitch = round(s.turners.x * 100), yaw = round(s.turners.y * 100), roll = round(s.turners.z * 100) }
	ship.nose_to_flight = round(s.nose_to_flight)
	ship.engines = { main = round(e.FORWARD or 0), reverse = round(e.REVERSE or 0), up = round(e.UP or 0), down = round(e.DOWN or 0), left = round(e.LEFT or 0), right = round(e.RIGHT or 0) }
	ship.engine_push = round(s.push:length(), 2)
	ship.acceleration = round(rate(function(x) return x.speed end), 2)
	ship.phase = s.phase

	if s.body then
		out.target = {
			name = s.to, distance = round(s.distance), closing = round(s.closing, 1), speed = round(s.speed, 1), nose_to_target = round(s.nose_to_target),
			direction = axes(s.way), velocity = axes(s.velocity, 1),
		}
	end
	out.autopilot = { on = s.doing ~= nil, doing = s.doing, to = s.doing and s.to or nil, now = inWords(s, samples[#samples - 1]) }
	if s.doing then
		out.autopilot.braking, out.autopilot.brake_reserve = round(s.needed, 2), round(s.reserve)
		out.autopilot.time_left = round((M.timeLeft())) -- FORK: cs97
	end
	return out
end

-- The short form, for the answers that the AI gets all the time
function M.short()
	local all = M.now()
	if not all or not all.autopilot then return nil end
	local ship, target, e = all.ship, all.target or {}, all.ship.engines
	return {
		phase = ship.phase, autopilot = all.autopilot.now, turning = ship.turning, nose_to_flight = ship.nose_to_flight, nose_to_target = target.nose_to_target,
		main_engine = e.main, reverse_engine = e.reverse, acceleration = ship.acceleration, closing = target.closing, brake_reserve = all.autopilot.brake_reserve, time_left = all.autopilot.time_left,
		summary = M.summary(10),
	}
end

M.columns = { 'ago', 'game_s', 'speed', 'distance', 'closing', 'altitude', 'turning', 'nose_to_flight', 'nose_to_target', 'main', 'reverse', 'push', 'fuel', 'hull', 'phase' }

local function row(s, first)
	local e = s.engines or {}
	return { round(last.real - s.real, 1), round(s.time - first.time, 1), round(s.speed, 1), round(s.distance), round(s.closing, 1), round(s.altitude), round(s.turning, 1),
		round(s.nose_to_flight), round(s.nose_to_target), s.engines and round(e.FORWARD or 0), s.engines and round(e.REVERSE or 0), s.push and round(s.push:length(), 2), round(s.fuel, 2), round(s.hull, 1), s.phase }
end

-- The last seconds as a table: at most ROWS rows, oldest first, and always the newest one. A missing value is false, so that no column moves
function M.last(seconds)
	local list, rows = since(seconds), {}
	local step = math.max(1, math.ceil(#list / ROWS))
	for i = #list, 1, -step do
		local r = row(list[i], list[1])
		for c = 1, #M.columns do if r[c] == nil then r[c] = false end end
		table.insert(rows, 1, r)
	end
	return rows
end

-- Writes the last minute into the game's log, which is kept for one more game (cs21). It is for bug reports
function M.keep(why)
	if #samples == 0 then return end
	state.kept = Engine.nowTime
	local out = { string.format('[ShipData] Flight recorder, version %d: %s. Target: %s. Metres, seconds, degrees, percent', M.version, why, last.to or 'none'), '[ShipData] ' .. table.concat(M.columns, ',') }
	for _, s in ipairs(samples) do
		local r = row(s, samples[1])
		for c = 1, #M.columns do r[c] = r[c] == nil and '' or tostring(r[c]) end
		out[#out + 1] = '[ShipData] ' .. table.concat(r, ',')
	end
	print(table.concat(out, '\n'))
end

local function warn(kind, text, why)
	local now = last.real
	if state.warned[kind] and now - state.warned[kind] < AGAIN then return end
	state.warned[kind] = now
	return text, why
end

-- Is something wrong with a trip of the autopilot? Only a report: nothing is stopped here
local function check(before)
	local s = last
	-- B-359: the game shows 0 for every height below the ground, and a ship can get in there without harm. This counts for all that the ship does
	if s.flight == 'FLYING' and s.altitude and s.altitude <= 0 and before and before.altitude and before.altitude <= 0 then
		local text, why = warn('ground', string.format('the ship is on the ground or inside it: its height is 0 m, at %d m/s. It has to climb', round(s.speed_near)), 'the ship is in the ground')
		if text then return text, why end
	end
	if not TRIPS[s.doing] or not s.body or s.flight ~= 'FLYING' then state.best = nil; return end

	-- Turning on and on, while the speed stays the same
	local list = {}
	for i = #samples, 1, -1 do
		if s.time - samples[i].time > 60 or samples[i].to ~= s.to or samples[i].doing ~= s.doing then break end
		table.insert(list, 1, samples[i])
	end
	-- only the last full turn counts: before it the ship may have braked or sped up as it should
	local degrees, first = 0, nil
	for i = #list - 1, 1, -1 do
		local step = list[i + 1].time - list[i].time
		if step > LONG_STEP or step < 0 then break end
		degrees = degrees + step * ((list[i].turning or 0) + (list[i + 1].turning or 0)) / 2
		if degrees >= SPIN then first = list[i] break end
	end
	if first and s.turning > 2 and s.distance > NEAR and first.speed and math.abs(s.speed - first.speed) < SAME * math.max(first.speed, 20) then
		local text, why = warn('spin', string.format('the ship has turned %d degrees in %d s, and its speed has hardly changed: %d m/s, %g km from %s%s', round(degrees), round(s.time - first.time),
			round(s.speed), round(s.distance / 1000, 1), s.to, s.reserve and s.reserve < 20 and '. It should be braking now' or ''), 'the ship keeps turning without braking')
		if text then return text, why end
	end

	-- Too fast to stop, and not braking
	local late = #list >= 5
	for i = math.max(1, #list - 4), #list do late = late and list[i].reserve and list[i].reserve < 0 and list[i].phase ~= 'braking' end
	if late then
		local text, why = warn('late', string.format('the ship is too fast to stop at %s: %d m/s, %g km away, and it is not braking', s.to, round(s.closing), round(s.distance / 1000, 1)), 'the ship should be braking')
		if text then return text, why end
	end

	-- Fuel goes, and the ship comes no nearer
	local best = state.best
	if not best or best.to ~= s.to or best.doing ~= s.doing or s.distance < 0.99 * best.distance or s.fuel > best.fuel + 0.01 then
		state.best = { to = s.to, doing = s.doing, distance = s.distance, fuel = s.fuel, time = s.time }
	elseif best.fuel - s.fuel >= 5 and s.time - best.time >= 300 then
		local minutes, used = round((s.time - best.time) / 60), round(best.fuel - s.fuel)
		state.best = { to = s.to, doing = s.doing, distance = s.distance, fuel = s.fuel, time = s.time }
		return string.format('the ship has come no nearer to %s for %d minutes of game time, and used %d%% of its fuel. That can be right on the way around a planet. Fuel now %g%%',
			s.to, minutes, used, round(s.fuel, 1)), 'fuel goes, but the ship comes no nearer'
	end
end

-- Call it in every frame. Twice a second it takes a sample. Returns a warning and its short form, when there is one
function M.update()
	if Game.paused or last and Engine.nowTime - last.real < EVERY then return end
	local s = measure()
	if not s then
		if #samples > 0 then M.reset() end -- a jump: what came before says nothing about the new place
		return
	end
	local before = last
	samples[#samples + 1], last = s, s
	if #samples > KEEP then table.remove(samples, 1) end
	if before and before.hull - s.hull >= 0.5 and s.real - state.kept > AGAIN then M.keep(string.format('hull %d%% to %d%%', round(before.hull), round(s.hull))) end
	return check(before)
end

return M

-- Change log (oldest first)
-- 2026-12-30 - cs74: First version. What the ship does now, the last 60 seconds, and three warnings.
-- 2026-12-31 - B-359: A fourth warning, when the ship is in the ground.
