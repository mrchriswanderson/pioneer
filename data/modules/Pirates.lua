-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

local Engine = require 'Engine'
local Game = require 'Game'
local Event = require 'Event'
local ShipDef = require 'ShipDef'
local utils = require 'utils'
local Timer = require 'Timer'
local Serializer = require 'Serializer'

local MissionUtils = require 'modules.MissionUtils'
local ShipBuilder  = require 'modules.MissionUtils.ShipBuilder'
local TollTakers = require 'modules.TollTakers.TollTakers' -- FORK: cs11 -- CustomCodeDoc/change-sets/cs11-danger-on-the-way.md
local PirateTypes = require 'modules.PirateTypes.PirateTypes' -- FORK: cs12 -- CustomCodeDoc/change-sets/cs12-pirate-types.md
local Standing = require 'modules.Standing.Standing' -- FORK: cs15 -- CustomCodeDoc/change-sets/cs15-standing.md

local Chase = require 'modules.Sensors.Chase' -- FORK: cs46 -- CustomCodeDoc/change-sets/cs46-pirate-sensors.md

local pirates = {}
local planets = {}

local pirateIsInterested = function (player)
	-- pirates know how big cargo hold the ship model has
	local playerCargoCapacity = ShipDef[player.shipId].equipCapacity

	-- Pirate attack probability proportional to how fully loaded cargo hold is.
	local discount = 2 		-- discount on 2t for small ships.
	return Engine.rand:Number(1) <= math.floor(player.usedCargo - discount) / math.max(1,  playerCargoCapacity - discount) and true or false
end

local calculateThreat = function (lawlessness)
	-- Simple threat calculation based on lawlessness factor and independent of the player's current state.
	-- This will likely not produce an assailant larger than a Deneb.
	return 10.0 + Engine.rand:Number(100.0 * lawlessness)
end

local enterOrbit = function (ship, planet)
	local orbit = {
		function () ship:AIEnterLowOrbit(planet) end,
		function () ship:AIEnterMediumOrbit(planet) end,
		function () ship:AIEnterHighOrbit(planet) end,
	}
	orbit[Engine.rand:Integer(1,3)]()
end

local onEnterSystem = function (player)
	local lawlessness = Game.system.lawlessness
	local population = Game.system.population

	planets = utils.filter_array(Game.system:GetBodyPaths(),
		function (p) return p:GetSystemBody().superType == 'ROCKY_PLANET' and p:GetSystemBody().population > 0 end
	)

	local max_pirates = math.floor(math.sqrt(lawlessness + lawlessness * population * 5 * #planets))

	while max_pirates > 0 do
		max_pirates = max_pirates-1

		if Engine.rand:Number(1) < lawlessness then
			local threat = calculateThreat(lawlessness)
			local planet = planets[Engine.rand:Integer(1, #planets)]:GetSystemBody()
			local ship = ShipBuilder.MakeShipOrbit(planet.body, MissionUtils.ShipTemplates.GenericPirate, threat, planet.radius * 1.2, planet.radius * 3.5)

			if pirateIsInterested(player) then
				pirates[ship] = { status = 'LURK', planet = planet.body }
			else
				pirates[ship] = { status = 'ORBIT', planet = planet.body }
			end
		end
	end
end

local onLeaveSystem = function ()
	pirates = {}
	planets = {}
end

local onShipHit = function (ship, attacker)
	if pirates[ship] and attacker and attacker:isa('Ship') and not PirateTypes.has(ship) then -- FORK: cs12
		if pirates[ship].status ~= 'ATTACK' then
			if attacker:IsPlayer() then Chase.attack(ship) else ship:AIKill(attacker) end -- FORK: cs46
			pirates[ship].status = 'ATTACK'
		end
	end
end

local onShipDestroyed = function (ship)
	if pirates[ship] then
		pirates[ship] = nil

		-- Spawn a new pirate
		local threat = calculateThreat(Game.system.lawlessness)
		local planet = planets[Engine.rand:Integer(1, #planets)]:GetSystemBody()
		local star = planet.nearestJumpable
		local newPirate = ShipBuilder.MakeShipOrbit(star.body, MissionUtils.ShipTemplates.GenericPirate, threat, star.radius * 1.2, star.radius * 3.5)

		pirates[newPirate] = { status = 'ORBIT', planet = planet.body }
		enterOrbit(newPirate, planet.body)
	end
end

local onPlayerDocked = function ()
	for p, s in pairs(pirates) do
		if s.status == 'ATTACK' then
			Chase.drop(p) -- FORK: cs46
			enterOrbit(p, s.planet)
		end
		s.status = 'ORBIT'
	end
end

local onPlayerUndocked = function (player)
	for _, s in pairs(pirates) do
		-- The player may have new cargo
		if pirateIsInterested(player) then
			s.status = 'LURK'
		end
	end
end

-- FORK: cs46: it has lost the player, and goes back to lie in wait
Chase.onGiveUp[#Chase.onGiveUp + 1] = function (ship)
	local s = pirates[ship]
	if s and s.status == 'ATTACK' then
		s.status = 'LURK'
		enterOrbit(ship, s.planet)
	end
end

local onAICompleted = function (ship, error)
	if pirates[ship] and error == 'NONE' then
		-- Back in orbit
		-- Refuel for the next run
		ship:SetFuelPercent()
	end
end

local loaded_data

local onGameStart = function ()
	if loaded_data and loaded_data.pirates and loaded_data.planets then
		pirates = loaded_data.pirates
		planets = loaded_data.planets
	end
	loaded_data = nil

	Timer:CallEvery(60, function ()
		for p, s in pairs(pirates) do
			if (s.status == 'LURK' or s.status == 'ORBIT' and Standing.hunts(p)) and p:DistanceTo(Game.player) < 1.5e10 and Chase.knows(p) and not PirateTypes.meets(p) and not TollTakers.meets(p) then -- FORK: cs11, FORK: cs12, FORK: cs15
				Chase.attack(p) -- FORK: cs46
				s.status = 'ATTACK'
			end
		end
	end)
end

local onGameEnd = function ()
	pirates = {}
	planets = {}
end

local serialize = function ()
	return { pirates = pirates, planets = planets }
end

local unserialize = function (data)
	loaded_data = data
end

Event.Register("onEnterSystem", onEnterSystem)
Event.Register("onLeaveSystem", onLeaveSystem)
Event.Register("onShipHit", onShipHit)
Event.Register("onShipDestroyed", onShipDestroyed)
Event.Register("onPlayerDocked", onPlayerDocked)
Event.Register("onPlayerUndocked", onPlayerUndocked)
Event.Register("onAICompleted", onAICompleted)
Event.Register("onGameStart", onGameStart)
Event.Register("onGameEnd", onGameEnd)

Serializer:Register("Pirates", serialize, unserialize)

