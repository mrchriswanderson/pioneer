-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs67 -- CustomCodeDoc/change-sets/cs67-fit-in-flight.md
--
-- A person on board fits a part from the hold, without a yard: what they can do, how long it takes, and the deed at the end.
-- This file has the rules only. It asks nobody and runs no clock: a common script for all work of the crew will do that.
--
-- Nothing changes before the work is done. So a job that is interrupted or given up leaves the ship as it was.

local EquipSet = require 'EquipSet'
local SpareParts = require 'SpareParts'

local FieldFit = {}

FieldFit.SKILL_PER_LEVEL = 7                      -- engineering 15, a new captain, is level 2
FieldFit.MOST_TONS = { inside = 1, outside = 2 }  -- the heaviest part that people can handle: in flight, and on the ground or docked
FieldFit.HOURS, FieldFit.HOURS_PER_TON = 2, 4
FieldFit.SPOILS = 0.25                            -- how often somebody who is one level short damages the part

-- On the hull. The game counts the shielding of the hull as inside
local function outside(slot) return slot and (slot.hardpoint or EquipSet.SlotTypeMatches(slot.type, 'hull')) end

function FieldFit.level(person) return math.floor((person.engineering or 0) / FieldFit.SKILL_PER_LEVEL) end

-- Plans the work. 'old' is the part in the place, or nil. Changes nothing. Returns a plan with 'hours' and 'risk', or with 'why': a key of
-- data/lang/module-spareparts, and 'about' for its text
function FieldFit.plan(ship, person, part, slot, old)
	local set, hold = ship:GetComponent 'EquipSet', ship:GetComponent 'CargoManager'
	local plan = { ship = ship, person = person, part = part, slot = slot, old = old }
	local function no(why, about) plan.why, plan.about = why, about; return plan end

	local here = false
	for _, p in ipairs(hold:GetParts()) do here = here or p == part end
	if not here then return no 'NOT_IN_HOLD' end
	if not EquipSet.CompatibleWithSlot(part, slot) or slot and set:GetItemInSlot(slot) ~= old then return no 'NO_PLACE' end
	if slot and (slot.count or 1) ~= (part.count or 1) then return no 'OTHER_COUNT' end
	-- A scoop that was made for another ship has to be made anew
	if part.SpecializeForShip then
		local new = SpareParts.made(set.config, part, function(p) return p.price end)
		if new.price ~= part.price or new.mass ~= part.mass then return no 'YARD_MAKES_IT' end
	end

	local state = ship:GetFlightState()
	local ground = state == 'LANDED' or state == 'DOCKED'
	local tons = math.max(part.mass, old and old.mass or 0) -- both go through their hands
	if tons > FieldFit.MOST_TONS.outside then return no('YARD_ONLY', { tons = FieldFit.MOST_TONS.outside }) end
	if not ground and outside(slot) then return no 'OUTSIDE_IN_FLIGHT' end
	if not ground and tons > FieldFit.MOST_TONS.inside then return no('GROUND_ONLY', { tons = FieldFit.MOST_TONS.inside }) end

	local need, has = SpareParts.fitLevel(part), FieldFit.level(person)
	if has < need - 1 then return no('SKILL', { has = has, level = need }) end

	if set:GetFreeVolume() + (old and old.volume or 0) < part.volume then return no 'NO_SPACE_FOR_PARTS' end
	if old then
		if SpareParts.never(old) or not old:CanBeSold(ship) then return no 'OLD_STAYS' end
		if not hold:HasRoomForPart(old, part) then return no 'OLD_NO_ROOM' end
	end
	plan.hours, plan.risk = FieldFit.HOURS + FieldFit.HOURS_PER_TON * part.mass, 0
	if has < need then plan.hours, plan.risk = plan.hours * 2, FieldFit.SPOILS end
	return plan
end

-- The end of the work. The ship can have changed in the meantime, so it is planned anew. 'dice' is a number from 0 to 1.
-- Returns true and whether the part was damaged, or false and the plan with its 'why'. Then all is as before
function FieldFit.finish(plan, dice)
	local now = FieldFit.plan(plan.ship, plan.person, plan.part, plan.slot, plan.old)
	if now.why then return false, now end
	now.new, now.cost = plan.part, 0 -- nobody is paid
	if not SpareParts.fit(plan.ship, now) then now.why = 'NO_PLACE'; return false, now end
	local damaged = dice < now.risk
	-- It works. Until parts can have damage (r7), it is only worth half
	if damaged then plan.part.price = plan.part.price / 2 end
	return true, damaged
end

return FieldFit
