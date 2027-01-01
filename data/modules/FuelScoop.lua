-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

local Event       = require 'Event'
local Commodities = require 'Commodities'
local Game        = require 'Game'
local Lang        = require 'Lang'

local lc = Lang.GetResource("core")
local lm = Lang.GetResource("module-mining") -- FORK: cs52 -- CustomCodeDoc/change-sets/cs52-real-rocks.md

-- Utility functions to handle fuel and cargo scooping.
-- These callbacks are triggered from C++ or Lua and are responsible for
-- providing UI feedback about the scooping process.

-- FORK: cs88 -- CustomCodeDoc/change-sets/cs88-pioneer-repairs.md. The tank is filled in Ship::StaticUpdate, and the hold in Ship:OnScoopFuel.
-- phase: "tank" or "cargo" when the scoop begins to fill it, "stop" when it ends, "collected" for whole tonnes in the hold (amount)
Event.Register("onShipScoopFuel", function(ship, phase, amount)
	if ship ~= Game.player then return end

	if phase == "tank" then
		Game.AddCommsLogLine(lc.FUEL_SCOOP_ACTIVE_FILLING_MAIN_TANK)
	elseif phase == "cargo" then
		Game.AddCommsLogLine(lc.FUEL_SCOOP_ACTIVE_FILLING_CARGO)
	elseif phase == "stop" then
		Game.AddCommsLogLine(lc.FUEL_SCOOP_DEACTIVATED)
	elseif phase == "collected" and amount > 0 then
		---@type CargoManager
		local cargoMgr = ship:GetComponent('CargoManager')
		Game.AddCommsLogLine((lc.FUEL_SCOOP_ACTIVE_N_TONNES_H_COLLECTED:gsub('%%quantity',
			cargoMgr:CountCommodity(Commodities.hydrogen))))
	end
end)

Event.Register("onShipScoopCargo", function (ship, success, cargoType, tons) -- FORK: cs52: tons
	if ship ~= Game.player then return end

	if success then
		Game.AddCommsLogLine(lm.ROCK_CAUGHT:interp { item = cargoType:GetName(), tons = string.format('%d', tons or 1) })
	else
		Game.AddCommsLogLine(lc.CARGO_SCOOP_ATTEMPTED)
	end
end)

-- FORK: cs52. From C++, when a rubbish rock breaks and something of value was in it
Event.Register("onFoundInRubbish", function (piece)
	if not piece:exists() then return end
	Game.AddCommsLogLine(lm.FOUND_INSIDE:interp { item = piece:GetLabel(), tons = string.format('%d', piece:GetTons()) })
end)

-- FORK: cs52. From C++, when a piece is too fast for the scoop of the player's ship
local told = -10
Event.Register("onPlayerCatchTooFast", function (piece, speed, limit)
	if Game.time - told < 2 and Game.time >= told then return end -- a piece can touch the ship several times
	told = Game.time
	Game.AddCommsLogLine(lm.TOO_FAST:interp { item = piece:GetLabel(), speed = string.format('%d', speed), limit = string.format('%d', limit) })
end)

--====================================================================================\
-- Change Log (oldest first; add new entries at the end)
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
-- 2026-12-30 - cs52: Tells the tons of a catch, and when a piece is too fast for it.
-- 2026-12-30 - cs52: Tells when something of value was in a rubbish rock.
-- 2027-01-01 - cs88: Tells when the scoop fills the tank, fills the hold, and stops.
--------------------------------------------------------------------------------------/
