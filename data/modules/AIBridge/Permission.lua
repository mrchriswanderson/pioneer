-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs93 -- CustomCodeDoc/change-sets/cs93-split-ai-bridge.md
--
-- What the AI may do by itself, and how the player is asked. Only the player sets the limits, in the window. Every order that
-- flies, costs money or puts the ship at risk goes through here.

local Engine = require 'Engine'
local Game = require 'Game'
local Practice = require 'modules.AIBridge.Practice'
local LogBook = require 'modules.LogBook.LogBook'
local State = require 'modules.AIBridge.State'
local Look = require 'modules.AIBridge.Look'

local S, chatLine, round = State.S, State.chatLine, State.round
local programInfo = Look.programInfo

-- What the AI may do by itself (B-064). Only the player sets the limit, with the box in the window. It counts for one stop at a station,
-- and it is kept here in the game: no instruction to an AI, and nothing that somebody writes into an advert, can go around it.
local SPEND_STEPS = { 0, 250, 1000, 5000, 20000 }
-- 'total' is all that it spent without a question since the player last set the limit: many small stops add up too (B-084).
-- 'bought' is the cargo that it bought without a question, in tons: only that may it sell without one (B-083).
local purse = { limit = 0, spent = 0, total = 0, bought = {} }
local STOPS_IN_ALL = 10  -- the limit in all is that of ten stops
local OPEN_MISSIONS = 5  -- with so many open missions, the player is asked about the next one (B-086)
-- cs34, cs36: what the AI asks about. Only the player sets it, with the box in the window, never the AI. Each step asks less than the one before.
-- Money, attacks and all else are asked in every step but the last. Money that a client wants first counts against the spending limit.
local JOBS = {
	{ id = 'all', label = 'All: all jobs', alone = 'none: the player decides about every mission' },
	{ id = 'risky', label = 'Risky and illegal jobs', alone = 'safe and lawful ones, up to ' .. OPEN_MISSIONS .. ' open at a time' }, -- at the start
	{ id = 'illegal', label = 'Only illegal jobs', alone = 'lawful ones, also risky ones, and any number' },
	{ id = 'none', label = 'No jobs, but money and attacks', alone = 'any mission, also dangerous or illegal ones, and any number' },
	{ id = 'full', label = 'Nothing: full autonomy', alone = 'any mission, also dangerous or illegal ones, and any number' },
}
local jobs = { asks = 'risky' }

local function jobStep()
	for i, step in ipairs(JOBS) do if step.id == jobs.asks then return i, step end end
end

-- Every question of the AI goes through 'concern' or 'ask', and both look here first. Without the permission to fly nothing changes
local function fullAutonomy() return S.allowed and jobs.asks == 'full' end

local function resetPurse(limit) purse.limit, purse.spent, purse.total = limit, 0, 0 end

local function spending()
	if jobs.asks == 'full' then return { no_limit = 'full autonomy: the player does not want to be asked. It is still their money' } end -- cs36
	local all = purse.limit * STOPS_IN_ALL
	return { limit_for_one_stop = purse.limit, left = round(math.max(0, math.min(purse.limit - purse.spent, all - purse.total))),
		spent_since_the_player_set_the_limit = round(purse.total), limit_in_all = all }
end

local function mayFly()
	if not S.allowed then
		error("the player has the controls. Ask them to press 'Let the AI fly' in the AI copilot window. Nothing was done.", 0)
	end
	if Game.InHyperspace() then error('the ship is in hyperspace. Nothing was done.', 0) end
end

local RISK = { escape = 0, jump = 0, report = 1, attack = 2 }

-- Is this order riskier than the one that the player knows? Nothing is at stake in a practice game
local function riskier(order)
	if Practice.active then return false end
	local new, old = RISK[order.if_attacked], RISK[S.agreed.if_attacked]
	return new > old or new == 2 and order.run_below_hull < S.agreed.run_below_hull
end

local function ask(text, run, byPlayer)
	if fullAutonomy() and not byPlayer then -- cs36
		run()
		chatLine('note', 'The AI decided: ' .. text)
		LogBook.event('The AI decided: ' .. text)
		return { done = text, program = programInfo(S.program), next = 'it is done, without a question. Tell the player in one sentence' }
	end
	if S.offer then error("the player has not answered yet: '" .. S.offer.text .. "'. Nothing was done.", 0) end
	S.offer = { text = text, shown = Engine.nowTime, run = run, byPlayer = byPlayer }
	if not byPlayer then chatLine('note', 'The AI asks: ' .. text) end
	return { asked_the_player = text, next = 'nothing is done yet. Use pioneer_wait for the answer' }
end

return {
	SPEND_STEPS = SPEND_STEPS, STOPS_IN_ALL = STOPS_IN_ALL, OPEN_MISSIONS = OPEN_MISSIONS, JOBS = JOBS, purse = purse, jobs = jobs,
	jobStep = jobStep, fullAutonomy = fullAutonomy, resetPurse = resetPurse, spending = spending, mayFly = mayFly,
	riskier = riskier, ask = ask,
}

-- Change log (oldest first)
-- 2027-01-01 - cs93: First version. The code comes from AIBridge.lua, and does the same as before (B-333).
