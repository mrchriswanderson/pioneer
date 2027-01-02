-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs93 -- CustomCodeDoc/change-sets/cs93-split-ai-bridge.md
--
-- The answer to pioneer_status: the ship, the place, what runs, and what waits for somebody.

local Game = require 'Game'
local PlayerState = require 'PlayerState'
local ShipData = require 'ShipData'
local Practice = require 'modules.AIBridge.Practice'
local EscapePod = require 'modules.EscapePod.EscapePod'
local Masks = require 'modules.Masks.Masks'
local PirateTypes = require 'modules.PirateTypes.PirateTypes'
local Standing = require 'modules.Standing.Standing'
local TollTakers = require 'modules.TollTakers.TollTakers'
local Json = require 'modules.AIBridge.Json'
local State = require 'modules.AIBridge.State'
local Look = require 'modules.AIBridge.Look'
local Permission = require 'modules.AIBridge.Permission'
local Distress = require 'modules.AIBridge.Distress'

local array = Json.array
local S, round, km = State.S, State.round, State.km
local brief, programInfo, measure, hasRadar, shipHandle = Look.brief, Look.programInfo, Look.measure, Look.hasRadar, Look.shipHandle
local contacts, onRadar, cargo, nearby = Look.contacts, Look.onRadar, Look.cargo, Look.nearby
local jobs, jobStep, spending = Permission.jobs, Permission.jobStep, Permission.spending
local distress = Distress.distress

-- What a toll taker wants now (cs11)
local function demand()
	local d, all = TollTakers.demand(), PirateTypes.demand()
	if all then -- raiders (cs12)
		return { ship = shipHandle(all.ship), name = all.ship.label, ships = all.ships, wants = 'the whole cargo', wants_t = all.tons, distance_km = km(Game.player:DistanceTo(all.ship)),
			choices = "they shoot already. pioneer_fight 'drop_cargo' drops everything, and they leave. They also leave when half of them are destroyed, or when we get 200 km away" }
	end
	if not d then return nil end
	return { ship = shipHandle(d.ship), name = d.ship.label, wants_t = d.tons, goods = d.id, seconds_left = d.seconds_left, distance_km = km(Game.player:DistanceTo(d.ship)),
		choices = "pioneer_fight 'drop_cargo' pays it, and the ship then leaves for good. 'escape', 'jump_away' or 'attack' mean no" }
end

-- cs30: who is on board. 'age' is that of the body, in years, without time in hibernation
local function people()
	local out = array()
	for c in Game.player:EachCrewMember() do
		out[#out + 1] = { name = c.name, title = c.title, is_the_player = c.player or nil, age = c:GetAge(), born = c:GetBirthday() }
	end
	return out
end

local function status(a)
	local P = Game.player
	local function podStatus()
		local pod = EscapePod.status()
		if not pod then return nil end
		pod.next = not S.allowed and 'the player has the controls: they can end a pause, and press the button in the window'
			or pod.stage == 'aboard' and 'the way to the station goes on by itself, but not while the game is paused (pioneer_time 1x)'
			or "the rescue goes on by itself, but not while the game is paused. pioneer_distress 'to_station' ends the pause and skips the wait"
		return pod
	end
	local y, mo, d, h, mi = Game.GetDateTime()
	local drive = P:GetInstalledHyperdrive()
	local out = {
		game_date = string.format('%04d-%02d-%02d %02d:%02d', y, mo, d, h, mi),
		system = Game.system and Game.system.name or 'hyperspace',
		time_acceleration = Game.GetTimeAcceleration(),
		time_acceleration_asked = Game.GetRequestedTimeAcceleration(),
		ai_may_fly = S.allowed,
		ship = {
			type = P.shipId, name = P.label, flight_state = P:GetFlightState(),
			landing_gear = P:GetWheelState() == 0 and 'up' or P:GetWheelState() == 1 and 'down' or 'moving', -- B-381
			hull_percent = round(P:GetHullPercent()), fuel_percent = round(P.fuel, 1),
			alert = P:GetAlertState(),
			shields_percent = P:GetShieldsPercent() and round(P:GetShieldsPercent()) or nil,
			mask = Masks.mode(P),
			lasers = #P:GetComponent('EquipSet'):GetInstalledOfType('weapon'), missiles = #P:GetComponent('EquipSet'):GetInstalledOfType('missile'),
			radar = hasRadar(), ecm = (P["ecm_power_cap"] or 0) > 0, target_scanner = (P["target_scanner_level_cap"] or 0) > 0,
			autopilot_on_board = (P["autopilot_cap"] or 0) >= 1,
			hyperdrive = drive and drive:GetName() or nil,
			hyperspace_range_light_years = drive and round(P:GetHyperspaceRange(), 1) or nil,
			money = round(PlayerState.GetMoney()),
		},
		place = measure(nil),
		motion = ShipData.short(), -- cs74
		nav_target = brief(P:GetNavTarget()),
		program = programInfo(S.program),
		standing_order = S.orders,
		pirate_demands = demand(),
		escape_pod = podStatus(), -- B-377
		distress = distress(),
		standing_here = not Practice.active and Standing.here() or nil,
		may_spend_alone = spending(),
		full_autonomy = jobs.asks == 'full' and 'on: the game asks the player about nothing, so decide by yourself' or nil, -- cs36
		may_take_missions_alone = select(2, jobStep()).alone, -- cs34
		practice = Practice.status(),
		waiting_for_players_yes = S.offer and S.offer.text or nil,
		last_program = programInfo(S.last),
	}
	if a.all then out.places, out.cargo = nearby({ limit = 10 }).places, cargo()
		local seen = onRadar({ kind = 'ship' }) -- cs37
		out.ships_near, out.on_the_screen = seen.seen, seen.on_the_screen
		out.on_board = people() -- cs30
		out.standing = array(Standing.all())
	elseif P:GetAlertState() or S.program and S.program.action == 'attack' then out.ships_near = contacts() end
	return out
end

return {
	demand = demand, status = status,
}

-- Change log (oldest first)
-- 2027-01-01 - cs93: First version. The code comes from AIBridge.lua, and does the same as before (B-333).
