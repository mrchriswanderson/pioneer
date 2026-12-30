-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs73 -- CustomCodeDoc/change-sets/cs73-hull-repair-takes-time.md
--
-- Work of the people on board that takes time: who does it, how long it takes, what interrupts it. The crew page, the AI and every kind
-- of job share this file. HullRepair.lua is the first kind. The rules are those of CustomCodeDoc/2026-12-30-crew.md, sec. 3.1.
--
-- A new kind of job, such as fitting a part, calls CrewWork.register(name, kind) while the scripts load. 'kind' is a table of functions:
--
--   need(data)        the engineering level that the job needs, at least 1
--   tons(data)        the weight that sets the hours
--   outside(data)     true for work on the hull or the engines: it waits while the engines burn and during a jump
--   key(data)         a name for what is worked on. Two jobs with the same key cannot run at once
--   label(data)       the text for the player and the AI
--   blocked(data)     optional: why it cannot go on now, as text, or nil
--   progress(data, done)  optional: called when the work moves on, with 0 to 1. It may return less, when something ran out on the way
--   finish(data, ok, job)  the work is over. 'ok' is false when it failed; the kind decides what that costs. It checks again whether the deed
--                     is possible, and returns the text that says what happened
--
-- 'data' is saved with the game, so it holds numbers, texts and game objects, and no functions. Keep the id of a slot, not the slot.

local Comms = require 'Comms'
local Engine = require 'Engine'
local Event = require 'Event'
local Game = require 'Game'
local Lang = require 'Lang'
local Rules = require 'modules.CrewWork.Rules' -- cs67
local Serializer = require 'Serializer'
local Timer = require 'Timer'

local l = Lang.GetResource('module-crewwork')

local CrewWork = {}

local EVERY = 60             -- seconds of game time between two looks at the work
local HOUR = 3600
local POINTS = 7             -- points of skill for one level
local GUIDED_BELOW = 4       -- the AI knows the manual: it helps people below this level
local FAILS = 0.25           -- the chance to fail for somebody who is one level short
local LOW_THRUST = 0.1       -- the engines count as off below this share of their thrust

local kinds, jobs, last, loaded = {}, {}, nil, nil

function CrewWork.register(name, kind) kinds[name] = kind end

-- AIBridge.lua sets these: is there an AI that can guide the work, and who wants to hear of the end of a job
CrewWork.guided = function() return false end
CrewWork.news = function() end

-- ---------------------------------------------------------------------------------------------------------------------
-- The people

function CrewWork.level(c, guided)
	local level = math.max(0, math.floor((c.engineering or 0) / POINTS))
	return guided and level < GUIDED_BELOW and level + 1 or level
end

local function onBoard()
	local out = {}
	for c in Game.player:EachCrewMember() do out[#out + 1] = c end
	return out
end

-- The job that somebody works on, or nil
function CrewWork.jobOf(c)
	for _, job in ipairs(jobs) do
		for _, p in ipairs(job.people) do if p == c then return job end end
	end
end

-- How long these people need in all, in hours. Returns nil when nobody is good enough, or the hours, and true when they may fail
local function hours(need, tons, people, guided)
	local best = -1
	for _, c in ipairs(people) do best = math.max(best, CrewWork.level(c, guided)) end
	if best < need - 1 then return nil end
	local short, hands = best < need, 0
	for _, c in ipairs(people) do hands = hands + (CrewWork.level(c, guided) >= math.min(need, best) and 1 or 0.5) end
	local pace = short and 2 or 1 - math.min(0.4, 0.1 * (best - need))
	return (Rules.HOURS + Rules.HOURS_PER_TON * tons) * pace / hands, short
end

local function room(tons) return tons <= 4 and 2 or 4 end

-- Who does the work: the best of those who are free, as many as have room. 'without' leaves the player out
local function choose(tons, guided, without)
	local free = {}
	for i, c in ipairs(onBoard()) do
		if not CrewWork.jobOf(c) and not (without and c.player) then free[#free + 1] = { c = c, i = i, level = CrewWork.level(c, guided) } end
	end
	table.sort(free, function(a, b) if a.level ~= b.level then return a.level > b.level end return a.i < b.i end)
	local out = {}
	for i = 1, math.min(#free, room(tons)) do out[i] = free[i].c end
	return out
end

-- ---------------------------------------------------------------------------------------------------------------------
-- A plan, and a job

-- Changes nothing. 'who' is a list of people, or nil for the best ones, or 'crew' for the best ones without the player.
-- Returns a plan with the people and the hours, or nil and the reason as text
function CrewWork.plan(name, data, who)
	local kind = kinds[name]
	for _, job in ipairs(jobs) do if job.kind == name and kind.key(data) == kinds[job.kind].key(job.data) then return nil, l.RUNS_ALREADY end end
	local need, tons, guided = math.max(1, kind.need(data)), kind.tons(data), CrewWork.guided() and true or false
	local people = type(who) == 'table' and who or choose(tons, guided, who == 'crew')
	if #people == 0 then return nil, l.NOBODY_FREE end
	if #people > room(tons) then return nil, l.TOO_MANY end
	for _, c in ipairs(people) do if CrewWork.jobOf(c) then return nil, string.interp(l.BUSY, { name = c.name }) end end
	local h, short = hours(need, tons, people, guided)
	if not h then return nil, string.interp(l.TOO_HARD, { level = need }) end
	return { kind = name, data = data, people = people, need = need, tons = tons, guided = guided, hours = h, may_fail = short }
end

-- Starts what was planned. Returns the job, or nil and the reason
function CrewWork.start(plan)
	local now, why = CrewWork.plan(plan.kind, plan.data, plan.people)
	if not now then return nil, why end
	local job = { kind = now.kind, data = now.data, people = now.people, need = now.need, tons = now.tons, guided = now.guided, done = 0, ship = Game.player.shipId }
	jobs[#jobs + 1] = job
	return job
end

local function remove(job)
	for i, other in ipairs(jobs) do if other == job then table.remove(jobs, i) return true end end
	return false
end

-- Ends a job before it is done. What is finished stays
function CrewWork.stop(job) return remove(job) end

-- Lets a job wait, or go on. It also waits by itself: CrewWork.waits says why
function CrewWork.pause(job, on) job.paused = on and true or nil end

-- The jobs, the oldest first
function CrewWork.jobs() return jobs end

function CrewWork.label(job) return kinds[job.kind].label(job.data) end

-- Hours of work that are left, or nil when nobody can do it now
function CrewWork.hoursLeft(job)
	local h = hours(job.need, job.tons, job.people, job.guided)
	return h and h * (1 - job.done)
end

function CrewWork.names(people)
	local names = {}
	for i, c in ipairs(people) do names[i] = c.name end
	return table.concat(names, ', ')
end

-- Why a job waits now, as text, or nil while somebody works on it
function CrewWork.waits(job)
	local P, kind = Game.player, kinds[job.kind]
	if job.paused then return l.WAITS_FOR_YOU end
	local alert = P:GetAlertState()
	if alert == 'ship-firing' or alert == 'missile-detected' then return l.WAITS_FIGHT end
	if kind.outside(job.data) then
		local state = P:GetFlightState()
		if state == 'JUMPING' or state == 'HYPERSPACE' then return l.WAITS_JUMP end
		if state == 'DOCKING' or state == 'UNDOCKING' then return l.WAITS_ENGINES end
		if state == 'FLYING' then
			local t = P:GetThrusterState()
			if math.max(math.abs(t.x), math.abs(t.y), math.abs(t.z)) > LOW_THRUST then return l.WAITS_ENGINES end
		end
	end
	if not hours(job.need, job.tons, job.people, job.guided) then return string.interp(l.TOO_HARD, { level = job.need }) end
	return kind.blocked and kind.blocked(job.data) or nil
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Time goes by

local function tell(text)
	Comms.Message(text)
	CrewWork.news(text)
end

-- Whoever has left the ship does not work on it any more. A saved game may bring the player back as another object
local function stillHere(job)
	local here, out = onBoard(), {}
	for _, p in ipairs(job.people) do
		for _, c in ipairs(here) do if p == c or p.player and c.player then out[#out + 1] = c break end end
	end
	job.people = out
end

local function work(job, passed)
	local kind = kinds[job.kind]
	stillHere(job)
	if job.ship ~= Game.player.shipId then remove(job) return end -- another ship, or the escape pod
	if #job.people == 0 then
		remove(job)
		return tell(string.interp(l.NOBODY_LEFT, { job = kind.label(job.data) }))
	end
	if CrewWork.waits(job) then return end
	local h, short = hours(job.need, job.tons, job.people, job.guided)
	local done = math.min(1, job.done + passed / HOUR / h)
	if 1 - done < 1e-9 then done = 1 end
	job.done = kind.progress and kind.progress(job.data, done) or done
	if job.done < 1 then return end
	remove(job)
	tell(kind.finish(job.data, not (short and Engine.rand:Number() < FAILS), job))
end

local function update()
	local now = Game.time
	local passed = now - (last or now)
	last = now
	if passed <= 0 then return end
	local list = {}
	for i, job in ipairs(jobs) do list[i] = job end -- a job that ends leaves the list
	for _, job in ipairs(list) do work(job, passed) end
end

Event.Register('onGameStart', function()
	jobs, last = {}, Game.time
	for _, job in ipairs(loaded or {}) do if kinds[job.kind] then jobs[#jobs + 1] = job end end
	loaded = nil
	for _, job in ipairs(jobs) do stillHere(job) end
	Timer:CallEvery(EVERY, update)
end)

Event.Register('onGameEnd', function() jobs, last, loaded = {}, nil, nil end)

Serializer:Register('CrewWork', function() return { jobs = jobs } end, function(data) loaded = data.jobs end)

return CrewWork
