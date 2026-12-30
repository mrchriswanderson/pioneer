-- Copyright (c) 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- Not a part of the game: measure-objects.sh puts it into a copy of the data. It adds objects of one kind in steps, far from every
-- planet, and prints how long a step of the physics and a picture take. How each number is made is in CustomCodeDoc/object-count.md.

local Commodities = require 'Commodities'
local Engine = require 'Engine'
local Event = require 'Event'
local Game = require 'Game'
local Plan = require 'modules.MeasureObjects.Plan' -- written by measure-objects.sh: { kind, counts, warm_minutes }
local Practice = require 'modules.AIBridge.Practice'
local Serializer = require 'Serializer'
local Space = require 'Space'
local Timer = require 'Timer'
local ui = require 'pigui'

local SHIP = 'coronatrix' -- the starter ship
local PARTS = { 'misc.autopilot', 'sensor.radar', 'thruster.default_s1' }
local FAST = '10000x'
local FRAME_S = 0.052     -- a picture this long gives three steps of the physics in one picture, the most that the game does
local STOP_MS = 50        -- no larger number is tried when a step and a picture take longer than this
local ADD_LIMIT_S = 40    -- nor when adding the objects takes longer than this

local function out(...) print('[OBJECTS] ' .. string.format(...)) end
local function now() return Engine.nowTime end

-- ---------------------------------------------------------------------------------------------------------------------
-- The kinds of objects

local objects, records = {}, {}

local function cargo(near, far) -- metres
	local c = Space.SpawnCargoNear(Commodities.metal_ore, Game.player, near, far, 0) -- 0: it never destroys itself
	c:SetVelocity(Game.player:GetVelocity()) -- or it would fly away in an orbit of its own
	return c
end

local function ship(near, far) -- kilometres
	local s = Space.SpawnShipNear(SHIP, Game.player, near, far)
	Practice.install(s, PARTS)
	return s
end

local function place(name) for _, b in ipairs(Space.GetBodies()) do if b.path and b.label == name then return b end end end

local function pilot(near, far)
	local s = ship(near, far)
	s:AIFlyTo(place('Neptune'))
	return s
end

local function hex(n)
	local t = {}
	for i = 1, n do t[i] = string.format('%x', Engine.rand:Integer(0, 15)) end
	return table.concat(t)
end

-- As a mapped rock could be: a UUID, a kind, a weight and a place
local function record()
	return { uuid = string.format('%s-%s-4%s-a%s-%s', hex(8), hex(4), hex(3), hex(3), hex(12)), kind = 'metal_ore', tons = Engine.rand:Integer(1, 500),
		x = Engine.rand:Number(-1e9, 1e9), y = Engine.rand:Number(-1e9, 1e9), z = Engine.rand:Number(-1e9, 1e9), seen = Game.time }
end

local KINDS = {
	['cargo-close'] = function() return cargo(200, 2000) end,
	['cargo-near'] = function() return cargo(5e3, 50e3) end,
	['cargo-far'] = function() return cargo(2e9, 2e10) end,
	['ships-near'] = function() return ship(5, 50) end,
	['ships-far'] = function() return ship(2e6, 2e7) end,
	['pilots-near'] = function() return pilot(5, 50) end,
	['pilots-far'] = function() return pilot(2e6, 2e7) end,
	['records'] = record,
}
local PILOTS = Plan.kind:find('^pilots') ~= nil
local list = Plan.kind == 'records' and records or objects

Serializer:Register('MeasureObjects', function() return { records = records } end, function() end)

-- ---------------------------------------------------------------------------------------------------------------------
-- The clocks. "stamps" has the time at the end of each step of the physics, with the number of the picture that it belongs to

local picture, picture_began, stamps, stretch = 0, 0, nil, false

local function mean(t)
	local sum, most = 0, 0
	for _, v in ipairs(t) do sum, most = sum + v, math.max(most, v) end
	return #t > 0 and sum / #t or 0, most
end

-- What follows runs in a coroutine. wait() ends the picture, and main(f) runs f outside of the coroutine, because
-- the C++ part of the game expects the main state of Lua
local wait = coroutine.yield
local function main(f) return coroutine.yield(f) end
local function rest(seconds) local t = now() repeat wait() until now() - t >= seconds end

-- Milliseconds of one step of the physics, on average and at most. Two steps in one picture have nothing between them but the second step
local function step_time(speed, seconds)
	main(function() Game.SetTimeAcceleration(speed, true) end)
	stretch = true
	rest(0.2)
	local real = Game.GetTimeAcceleration()
	stamps = {}
	rest(seconds)
	local t = stamps
	stamps, stretch = nil, false
	local steps = {}
	for i = 2, #t do if t[i].picture == t[i - 1].picture then steps[#steps + 1] = (t[i].at - t[i - 1].at) * 1000 end end
	if real ~= speed or #steps < 10 then out('NOTE %s: %d steps at %s', speed, #steps, real) end
	return mean(steps)
end

-- Milliseconds of one picture while time stands still
local function picture_time(seconds)
	main(function() Game.SetTimeAcceleration('paused') end)
	rest(0.1)
	local from, began = picture, now()
	rest(seconds)
	return (now() - began) * 1000 / (picture - from)
end

-- Pictures in a second at 1x, and how fast the clock of the game runs: 1 is right
local function free_run(seconds)
	main(function() Game.SetTimeAcceleration('1x', true) end)
	rest(0.2)
	local from, began, game_began = picture, now(), Game.time
	rest(seconds)
	local real = now() - began
	return (picture - from) / real, (Game.time - game_began) / real
end

-- Milliseconds of a sum that is always the same: it shows whether the processor slows down
local function processor_time()
	local best = math.huge
	for _ = 1, 3 do
		local t, x = now(), 0
		for i = 1, 400000 do x = (x * 31 + i) % 65521 end
		best = math.min(best, now() - t)
	end
	return best * 1000
end

-- Adds objects until there are n. A part in each picture, as they would come in a game
local function add(n)
	local began = now()
	while #list < n do
		main(function()
			local t = now()
			while #list < n and now() - t < 0.03 do list[#list + 1] = KINDS[Plan.kind]() end
		end)
		wait()
		if now() - began > ADD_LIMIT_S then return false end
	end
	return true
end

-- The autopilot takes its ships away in fast time, so each number starts with new ones
local function remove_all()
	main(function() for _, o in ipairs(objects) do if o:exists() then o:Explode() end end end)
	objects = {}
	list = objects
	rest(1)
end

-- ---------------------------------------------------------------------------------------------------------------------

local rows = {}

local function measure(n)
	local row = { n = n }
	main(function() Game.SetTimeAcceleration('1x', true) end)
	if PILOTS and #objects > 0 then remove_all() end
	if not add(n) then out('NOTE adding %d took too long', n) return nil end
	rest(0.7)
	row.bodies = Space.GetNumBodies()
	row.processor = processor_time()
	row.step, row.step_most = step_time('1x', 2)
	row.fps, row.clock = free_run(1)
	row.picture = picture_time(0.4)
	out('HOLD %d', n) -- the script reads the memory now
	rest(0.6)
	local t = now()
	main(function() Game.SaveGame('measure-' .. n) end)
	row.save = now() - t
	row.fast = step_time(FAST, 1.2)
	out('ROW %s %d %d %.3f %.3f %.3f %.3f %.0f %.2f %.3f %.2f', Plan.kind, n, row.bodies, row.step, row.step_most, row.fast, row.picture, row.fps, row.clock, row.save, row.processor)
	rows[#rows + 1] = row
	return row
end

-- The number of objects at which a picture with this many steps takes this long. Between two measured numbers it is a straight line
local function limit(steps, budget_ms, field)
	local before
	for _, r in ipairs(rows) do
		local ms = r.picture + steps * r[field]
		if ms > budget_ms then
			if not before then return 'less than ' .. r.n end
			return string.format('%d', before.n + (r.n - before.n) * (budget_ms - before.ms) / (ms - before.ms))
		end
		before = { n = r.n, ms = ms }
	end
	return before and 'more than ' .. before.n or '-'
end

local function warm_up()
	local n = Plan.counts[#Plan.counts]
	if not add(n) then error('adding the objects took too long') end
	local began = now()
	repeat
		local step = step_time('1x', 2)
		out('WARM %.0f %.3f %.2f', now() - began, step, processor_time())
		free_run(13)
	until now() - began > Plan.warm_minutes * 60
end

local function run()
	-- Halfway to Neptune, at rest: no planet to draw, and nothing to fall on
	main(function()
		Game.SetTimeAcceleration('1x', true)
		Space.PutShipOnRoute(Game.player, place('Neptune'), 0.5)
	end)
	rest(1.5)
	main(function() Game.player:SetVelocity(Vector3(0, 0, 0)) end)
	rest(0.5)
	if Plan.warm_minutes > 0 then return warm_up() end
	for _, n in ipairs(Plan.counts) do
		local row = measure(n)
		if not row or row.step + row.picture > STOP_MS then break end
	end
	out('LIMIT %s; 60 at 1x: %s; 30 at 1x: %s; 60 at %s: %s; 30 at %s: %s', Plan.kind, limit(1, 1000 / 60, 'step'), limit(2, 1000 / 30, 'step'),
		FAST, limit(1, 1000 / 60, 'fast'), FAST, limit(2, 1000 / 30, 'fast'))
end

local thread, finished
local answer

local function go_on()
	while true do
		local ok, wish = coroutine.resume(thread, answer)
		answer = nil
		if not ok then error(wish) end
		if coroutine.status(thread) == 'dead' then finished = true; out('END') return end
		if type(wish) ~= 'function' then return end
		answer = wish()
	end
end

ui.registerModule('game', { id = 'measure-objects', draw = function()
	if not thread or finished then return end
	picture = picture + 1
	local ok, why = pcall(go_on)
	if not ok then finished = true; out('ERROR %s', why) end
	if stretch then while now() - picture_began < FRAME_S do end end
	picture_began = now()
end })

Event.Register('onGameStart', function()
	Timer:CallEvery(0.001, function() if stamps then stamps[#stamps + 1] = { at = now(), picture = picture } end end) -- called in each step
	thread = coroutine.create(run)
end)
