-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs74 -- CustomCodeDoc/change-sets/cs74-repair-parts.md
--
-- People on board repair a damaged part, in its place or in the hold: a job for the crew. A yard does it better.

local Commodities = require 'Commodities'
local CrewWork = require 'modules.CrewWork.CrewWork'
local Game = require 'Game'
local Lang = require 'Lang'
local PartFit = require 'modules.CrewWork.PartFit'
local PartHealth = require 'PartHealth'
local Rules = require 'modules.CrewWork.Rules'

local l = Lang.GetResource('module-spareparts')

local PartMend = {}

local function hold() return Game.player:GetComponent('CargoManager') end

-- How many tons of metal alloys it takes
local function alloysFor(part) return math.max(1, math.ceil(part.mass * (Rules.MEND.best - PartHealth.of(part)))) end

local function whyNot(part, slot, alloys)
	if PartHealth.of(part) >= Rules.MEND.best then return l.MEND_YARD:interp({ percent = Rules.MEND.best * 100 }) end
	local state = Game.player:GetFlightState()
	if PartFit.onHull(slot) and not (state == 'LANDED' or state == 'DOCKED') and not Rules.MEND.hull_in_flight then return l.OUTSIDE_IN_FLIGHT end
	if hold():CountCommodity(Commodities.metal_alloys) < alloys then return l.MEND_ALLOYS:interp({ tons = alloys }) end
end

local function find(data)
	for _, d in ipairs(PartHealth.damaged(Game.player)) do if d.part.work_label == data.part then return d.part, d.slot end end
end

local function blocked(data)
	local part, slot = find(data)
	if not part then return l.MEND_GONE end
	return whyNot(part, slot, data.alloys)
end

CrewWork.register('mend', {
	need = function(data) return data.level end,
	tons = function(data) return data.tons end,
	outside = function() return true end,
	key = function(data) return data.part end,
	label = function(data) return l.MEND_JOB:interp({ name = data.name }) end,
	blocked = blocked,
	finish = function(data, ok)
		local why = blocked(data)
		if why then return l.MEND_NOT_DONE:interp({ name = data.name, why = why }) end
		hold():RemoveCommodity(Commodities.metal_alloys, data.alloys)
		if not ok then return l.MEND_FAILED:interp({ name = data.name, tons = data.alloys }) end
		PartHealth.set(find(data), Rules.MEND.best)
		return l.MEND_DONE:interp({ name = data.name, percent = Rules.MEND.best * 100 })
	end,
})

-- The plan to repair a part, or nil and the reason. 'who' as in CrewWork.plan
function PartMend.plan(part, who)
	local slot
	for _, d in ipairs(PartHealth.damaged(Game.player)) do if d.part == part then slot = d.slot end end
	if PartHealth.of(part) == 1 then return nil, l.MEND_FINE end
	local alloys = alloysFor(part)
	local why = whyNot(part, slot, alloys)
	if why then return nil, why end
	return CrewWork.plan('mend', { part = PartFit.labelOf(part), name = part:GetName(), level = PartHealth.level(part), alloys = alloys, tons = part.mass * (1 - PartHealth.of(part)) }, who)
end

-- For the crew page: each damaged part, with its plan, or with 'why' not
function PartMend.offers()
	local out = {}
	for i, d in ipairs(PartHealth.damaged(Game.player)) do
		local plan, why = PartMend.plan(d.part)
		out[i] = { part = d.part, plan = plan, why = why }
	end
	return out
end

return PartMend
