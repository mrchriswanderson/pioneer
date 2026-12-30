-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs67 -- CustomCodeDoc/change-sets/cs67-fit-in-flight.md
--
-- People on board fit a part from the hold, without a yard: a job for the crew. CrewWork.lua has the time line, the people and their skill.
-- Here is what they can fit, where, and the deed at the end.
--
-- Nothing changes before the work is done. So a job that waits, or that is stopped, leaves the ship as it was.

local CrewWork = require 'modules.CrewWork.CrewWork'
local EquipSet = require 'EquipSet'
local Game = require 'Game'
local Lang = require 'Lang'
local PartHealth = require 'PartHealth' -- cs74
local Rules = require 'modules.CrewWork.Rules'
local SpareParts = require 'SpareParts'

local l = Lang.GetResource('module-spareparts')

local PartFit = {}

local function set() return Game.player:GetComponent('EquipSet') end
local function hold() return Game.player:GetComponent('CargoManager') end

-- On the hull. The game counts the shielding of the hull as inside
local function onHull(slot) return slot and (slot.hardpoint or EquipSet.SlotTypeMatches(slot.type, 'hull')) end

local function smallDrive(part)
	local class = (part.capabilities or {}).hyperclass
	return class and class <= Rules.DRIVE.class
end

-- Why this part cannot go into this place here and now, as text, or nil. 'old' is the part that is in the place, and 'best' the highest
-- level of those who do it, or nil when that is not known yet
local function whyNot(part, slot, old, best)
	if not EquipSet.CompatibleWithSlot(part, slot) or slot and set():GetItemInSlot(slot) ~= old then return l.NO_PLACE end
	if slot and (slot.count or 1) ~= (part.count or 1) then return l.OTHER_COUNT end
	if part.SpecializeForShip then
		local new = SpareParts.made(set().config, part, function(p) return p.price end)
		if new.price ~= (part.full_price or part.price) or new.mass ~= part.mass then return l.YARD_MAKES_IT end
	end
	local state = Game.player:GetFlightState()
	local here = (state == 'LANDED' or state == 'DOCKED') and Rules.GROUND or Rules.FLIGHT
	local tons = math.max(part.mass, old and old.mass or 0) -- both go through their hands
	if tons > here.tons and smallDrive(part) and (not old or smallDrive(old)) then
		if best and best < Rules.DRIVE.level then return l.GOOD_ENGINEER:interp({ level = Rules.DRIVE.level }) end
	elseif tons > Rules.GROUND.tons then return l.YARD_ONLY:interp({ tons = Rules.GROUND.tons })
	elseif onHull(slot) and not here.hull then return l.OUTSIDE_IN_FLIGHT
	elseif tons > here.tons then return l.GROUND_ONLY:interp({ tons = here.tons }) end
	if set():GetFreeVolume() + (old and old.volume or 0) < part.volume then return l.NO_SPACE_FOR_PARTS end
	if old then
		if SpareParts.never(old) or not old:CanBeSold(Game.player) then return l.OLD_STAYS end
		if not hold():HasRoomForPart(old, part) then return l.OLD_NO_ROOM end
	end
end

-- A job is saved with the game. It knows the parts by a label on them, because a part can be another object after loading
local count = 0
local function labelOf(part)
	if not part then return nil end
	if not part.work_label then count = count + 1; part.work_label = string.format('%.0f-%d', Game.time, count) end
	return part.work_label
end

PartFit.labelOf, PartFit.onHull = labelOf, onHull -- cs74

-- The part in the hold, its place, and what is in that place now. Or nil and the reason
local function find(data)
	local part
	for _, p in ipairs(hold():GetParts()) do if p.work_label == data.part then part = p end end
	if not part then return nil, l.NOT_IN_HOLD end
	local slot = data.place and set():GetSlotHandle(data.place) or nil
	local old = slot and set():GetItemInSlot(slot) or nil
	if data.place and not slot or (old and (old.work_label or 'another one')) ~= data.old then return nil, l.NO_PLACE end
	return part, slot, old
end

local function blocked(data)
	local part, slot, old = find(data)
	if not part then return slot end
	return whyNot(part, slot, old, data.best)
end

CrewWork.register('part', {
	need = function(data) return data.level end,
	tons = function(data) return data.tons end,
	outside = function() return true end, -- also inside the ship they need calm: engines off, no jump
	key = function(data) return data.place or data.part end,
	label = function(data) return l.FIT_JOB:interp({ name = data.name }) end,
	blocked = blocked,
	finish = function(data, ok)
		local part, slot, old = find(data)
		local why = blocked(data)
		if why or not SpareParts.fit(Game.player, { part = part, new = part, slot = slot, old = old, cost = 0 }) then
			return l.FIT_NOT_DONE:interp({ name = data.name, why = why or l.NO_PLACE })
		end
		if ok then return l.FIT_DONE:interp({ name = data.name }) end
		PartHealth.set(part, PartHealth.of(part) / 2) -- it works, and is worth half
		return l.FIT_SPOILED:interp({ name = data.name })
	end,
})

-- The places that a part can go to, the free ones first, as a list of { slot = , old = }
local function places(part)
	if not part.slot then return { {} } end
	local free, taken = {}, {}
	for id, slot in pairs(set().slotCache) do
		if EquipSet.CompatibleWithSlot(part, slot) and (slot.hardpoint or false) == (part.slot.hardpoint or false) then
			local old = set():GetItemInSlot(slot)
			table.insert(old and taken or free, { slot = slot, old = old, id = id })
		end
	end
	for _, list in ipairs { free, taken } do table.sort(list, function(a, b) return a.id < b.id end) end
	for _, place in ipairs(taken) do free[#free + 1] = place end
	return free
end

-- The plan to fit a part from the hold, as CrewWork.plan returns it, or nil and the reason. 'old' is the installed part whose place it takes;
-- without it, the first place that is possible. 'who' as in CrewWork.plan
function PartFit.plan(part, old, who)
	local first
	for _, job in ipairs(CrewWork.jobs()) do
		if job.kind == 'part' and job.data.part == part.work_label then return nil, l.FIT_RUNS end
	end
	for _, place in ipairs(places(part)) do
		if not old or place.old == old then
			local why = whyNot(part, place.slot, place.old)
			if not why then
				local data = { part = labelOf(part), place = place.id, old = labelOf(place.old), name = part:GetName(), tons = part.mass, level = SpareParts.fitLevel(part) }
				local plan
				plan, why = CrewWork.plan('part', data, who)
				if plan then
					data.best = 0
					for _, c in ipairs(plan.people) do data.best = math.max(data.best, CrewWork.level(c, plan.guided)) end
					why = whyNot(part, place.slot, place.old, data.best)
					plan.old = place.old
					if not why then return plan end
				end
			end
			first = first or why
		end
	end
	return nil, first or l.NO_PLACE
end

-- For the crew page: each part in the hold, with its plan, or with 'why' not
function PartFit.offers()
	local out = {}
	for i, part in ipairs(hold():GetParts()) do
		local plan, why = PartFit.plan(part)
		out[i] = { part = part, plan = plan, why = why }
	end
	return out
end

return PartFit
