-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs73 -- CustomCodeDoc/change-sets/cs73-hull-repair-takes-time.md
--
-- The hull repair with metal alloys, as a job for the crew: one ton of alloys mends one ton of hull. Each ton is used when its part of the
-- work is done, so a repair that stops halfway has mended half.

local Commodities = require 'Commodities'
local CrewWork = require 'modules.CrewWork.CrewWork'
local Game = require 'Game'
local Lang = require 'Lang'
local Rules = require 'modules.CrewWork.Rules' -- cs67
local ShipDef = require 'ShipDef'

local l = Lang.GetResource('module-crewwork')

local HullRepair = {}

local function mass() return ShipDef[Game.player.shipId].hullMass end
local function damage() return mass() - Game.player.hullMassLeft end
local function alloys() return Game.player:GetComponent('CargoManager'):CountCommodity(Commodities.metal_alloys) end
local function percent(tons) return math.floor(100 * math.min(tons, mass()) / mass() + 0.5) end

CrewWork.register('hull', {
	need = function() return Rules.HULL.level end,
	tons = function(data) return data.tons end,
	outside = function() return true end,
	key = function() return 'hull' end,
	label = function(data) return string.interp(l.HULL, { tons = data.tons }) end,
	blocked = function(data)
		if data.used < data.tons and damage() > 0 and alloys() == 0 then return l.WAITS_ALLOYS end
	end,
	progress = function(data, done)
		-- The small extra makes up for rounding: 0.1 ten times is a little less than 1
		while data.used < math.floor(done * data.tons + 1e-6) do
			if damage() <= 0 then return 1 end -- a station has repaired it meanwhile
			if Game.player:GetComponent('CargoManager'):RemoveCommodity(Commodities.metal_alloys, 1) < 1 then return data.used / data.tons end
			data.used = data.used + 1
			Game.player:SetHullPercent(math.min(100, 100 * (Game.player.hullMassLeft + 1) / mass()))
		end
		return done
	end,
	finish = function() return string.interp(l.HULL_DONE, { percent = percent(Game.player.hullMassLeft) }) end,
})

-- The plan for as much of the damage as our alloys can mend, or nil and the reason. 'who' as in CrewWork.plan
function HullRepair.plan(who)
	if damage() <= 0 then return nil, l.HULL_IS_FINE end
	local tons = math.min(math.ceil(damage()), alloys())
	if tons < 1 then return nil, l.NO_ALLOYS end
	local plan, why = CrewWork.plan('hull', { tons = tons, used = 0 }, who)
	if plan then plan.from, plan.to = percent(Game.player.hullMassLeft), percent(Game.player.hullMassLeft + tons) end
	return plan, why
end

return HullRepair
