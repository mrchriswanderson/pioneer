-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs33 -- CustomCodeDoc/change-sets/cs33-distress-call.md
--
-- A ship without fuel calls for help. A station, a passing trader or a friendly band of pirates answers with a price and a time. The player
-- picks one, the ship comes, brings hydrogen and is paid. Pirates may hear the call too.

local Alliances = require 'modules.Alliances.Alliances'
local Comms = require 'Comms'
local Commodities = require 'Commodities'
local Engine = require 'Engine'
local EscapePod = require 'modules.EscapePod.EscapePod'
local Event = require 'Event'
local Format = require 'Format'
local Game = require 'Game'
local GoneShips = require 'GoneShips' -- cs47
local Lang = require 'Lang'
local LogBook = require 'modules.LogBook.LogBook'
local MissionUtils = require 'modules.MissionUtils'
local PlayerState = require 'PlayerState'
local Practice = require 'modules.AIBridge.Practice'
local Serializer = require 'Serializer'
local Ship = require 'Ship'
local ShipBuilder = require 'modules.MissionUtils.ShipBuilder'
local ShipDef = require 'ShipDef'
local Space = require 'Space'
local Standing = require 'modules.Standing.Standing'
local Stars = require 'modules.AIBridge.Stars'
local Timer = require 'Timer'
local TollTakers = require 'modules.TollTakers.TollTakers'
local ui = require 'pigui'

local l = Lang.GetResource('module-distresscall')

local M = {}

local HOUR, DAY = 3600, 86400
local EMPTY = 5                 -- percent. Below this the main tank counts as empty, as in the copilot's check before a launch
local FILL = 50                 -- percent. The helper fills the main tank up to here
local LIGHT = 299792458         -- m/s. Radio is not faster
local THRUST = 14.7             -- m/s2. The helper flies at 1.5 g: half the way faster, half the way braking
local READY_S = 600             -- a station needs this long to send a ship
local CALL_OUT = 150            -- dollars, and the fuel at FUEL_PRICE times its usual price
local FUEL_PRICE = 3
local TRADER_PRICE = 2          -- times that of a station
local LAW_PRICE = { friend = 0.5, enemy = 2 } -- by what the faction thinks of the player
local ANSWERS = 0.5             -- how often a trader, or a band that knows the player, is near enough
local NOBODY_RISK = 0.2         -- the chance of a pirate where nobody lives
local PIRATE_S = { 1200, 4 * HOUR }
local PIRATE_THREAT = { 10, 30 }
local PIRATE_KM = { 20, 28 }    -- a toll taker calls from 30 km
local NEAR_M = 1500             -- the helper is there. The autopilot stops 1 to 2 km away
local APPROACH_S = 120          -- the longest that the last kilometers take
local HELPERS = { 'coronatrix', 'xylophis', 'pumpkinseed', 'lunarshuttle' }

-- offers: { who = 'station', 'trader' or 'band', name, band, price, seconds, at, told }, 'at' is when the answer arrives
-- chosen: the offer that was accepted. due: when that ship is there. ship: the helper, for its last kilometers
-- pirateAt: when a pirate comes, or nil. Nil while nobody calls. Is in the saved game
local S
local loaded
local need, hidden              -- why the ship may call now, or nil. hidden: only a button is left of the window
local reach = {}                -- can the hyperdrive reach a star with a station? Asked again when its fuel has changed

-- The copilot listens here. 'wake' ends the AI's wait
M.news = function(_text, _wake) end

local function say(line, args) return string.interp(l[line], args or {}) end
local function money(x) return Format.Money(x, false) end
local function duration(s) return ui.Format.Duration(s, 2) end

-- ---------------------------------------------------------------------------------------------------------------------
-- Does the ship need help?

local function hasStation() return #Space.GetBodies('SpaceStation') > 0 end

-- No station here, and the hyperdrive has too little fuel to reach one
local function stranded(P)
	local drive = P:GetInstalledHyperdrive()
	if not drive or drive.storedFuel >= drive:GetMaxFuel() - 0.005 or hasStation() then return false end
	if reach.system ~= Game.system or reach.fuel ~= drive.storedFuel then
		reach = { system = Game.system, fuel = drive.storedFuel, star = Stars.refuge() }
	end
	return reach.star == nil
end

local function lookAtTanks()
	local P = Game.player
	if Practice.active or EscapePod.active() or not Game.system or Game.InHyperspace() or P:GetDockedWith() then return nil end
	local state = P:GetFlightState()
	if state ~= 'FLYING' and state ~= 'LANDED' then return nil end
	if P.fuel < EMPTY then return 'main' end
	return stranded(P) and 'hyperdrive' or nil
end

-- Hydrogen in the hold can go into the tank, so there is no need to call
local function hydrogenOnBoard() return Game.player:GetComponent('CargoManager'):CountCommodity(Commodities.hydrogen) end

local function mustPump() return need == 'main' and hydrogenOnBoard() >= 1 end

-- What a helper would bring now, in tons
local function missing()
	local P, drive = Game.player, Game.player:GetInstalledHyperdrive()
	local main = math.max(0, FILL - P.fuel) / 100 * ShipDef[P.shipId].fuelTankMass
	local jump = drive and not hasStation() and drive:GetMaxFuel() - drive.storedFuel or 0
	return main, jump, drive
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Who answers

local function opinion()
	local f = Game.system.faction
	return f and f.name ~= 'Independent' and Standing.level(f.name) or 'stranger'
end

-- The band of this place: 'friend' with a deal too
local function bandOpinion()
	local band = Standing.band()
	if not band then return 'stranger' end
	return Alliances.with(band) and 'friend' or Standing.level(band), band
end

local function price(factor)
	local main, jump, drive = missing()
	local fuel = main * Commodities.hydrogen.price + (jump > 0 and jump * (drive.fuel or Commodities.hydrogen).price or 0)
	return math.ceil((CALL_OUT + fuel * FUEL_PRICE) * factor)
end

-- The chance that a pirate hears the call and comes
local function risk()
	local think = bandOpinion()
	if think == 'friend' or think == 'known' then return 0 end
	local chance = Game.system.population > 0 and math.max(0.05, math.min(Game.system.lawlessness, 0.6)) or NOBODY_RISK
	return think == 'enemy' and math.min(0.9, chance * 1.5) or chance
end

local function riskWord()
	local r = risk()
	return r < 0.2 and 'low' or r < 0.45 and 'middle' or 'high'
end

local function answers()
	local rand, out, now = Engine.rand, {}, Game.time
	local nearest, distance
	for _, s in ipairs(Space.GetBodies('SpaceStation')) do
		local d = Game.player:DistanceTo(s)
		if not nearest or d < distance then nearest, distance = s, d end
	end
	local law, flight = opinion(), nearest and READY_S + 2 * math.sqrt(distance / THRUST)
	local function passing() -- the way of a ship that is in this system by chance, or comes to it
		if flight then return math.max(READY_S, flight * rand:Number(0.25, 0.75)), now + rand:Number(30, 600) end
		return rand:Number(1, 5) * DAY, now + rand:Number(1, 12) * HOUR
	end
	if nearest then
		out[1] = { who = 'station', name = nearest.label, price = price(LAW_PRICE[law] or 1), seconds = flight, at = now + 30 + 2 * distance / LIGHT }
	end
	if not nearest or Game.system.population > 0 and law ~= 'enemy' and law ~= 'unwelcome' and rand:Number(1) < ANSWERS then
		local seconds, at = passing()
		out[#out + 1] = { who = 'trader', name = Ship.MakeRandomLabel(), price = price(TRADER_PRICE), seconds = seconds, at = at }
	end
	local think, band = bandOpinion()
	if think == 'friend' or think == 'known' and rand:Number(1) < ANSWERS then
		local seconds, at = passing()
		out[#out + 1] = { who = 'band', name = Ship.MakeRandomLabel(), band = band, price = think == 'friend' and 0 or price(1), seconds = seconds, at = at }
	end
	table.sort(out, function(a, b) return a.at < b.at end) -- so an answer keeps its number when others arrive
	return out
end

local function title(o) return o.who == 'band' and say('OF_BAND', { ship = o.name, band = Standing.name(o.band) }) or o.name end
local function cost(o) return o.price > 0 and money(o.price) or l.FREE end

-- ---------------------------------------------------------------------------------------------------------------------
-- What the player, or the AI after the player's Yes, can do. Each gives an error when it is not possible

function M.call()
	if S then error('the call is out already', 0) end
	need = lookAtTanks()
	if not need then error('the ship does not need help: only a ship in space or on the ground without fuel can call', 0) end
	if mustPump() then error(string.format('there are %d t of hydrogen in the hold. The player can pump them into the tank, on the cargo page of the ship information', hydrogenOnBoard()), 0) end
	S = { since = Game.time, offers = answers() }
	if Engine.rand:Number(1) < risk() then S.pirateAt = Game.time + Engine.rand:Number(PIRATE_S[1], PIRATE_S[2]) end
	LogBook.event(l.LOG_CALLED)
	M.news('the distress call is out. Answers come by radio, and that takes minutes or longer')
end

-- The answers that have arrived
local function arrived()
	local out = {}
	for _, o in ipairs(S and S.offers or {}) do if o.told then out[#out + 1] = o end end
	return out
end

-- The answer with this number, or an error
function M.offer(n)
	if not S then error('there is no distress call', 0) end
	if S.chosen then error('help is on its way already', 0) end
	return arrived()[n] or error('there is no answer with this number', 0)
end

function M.accept(n)
	local o = M.offer(n)
	S.chosen, S.due = o, Game.time + o.seconds
	M.news(string.format('%s is on its way, for %s. It needs about %s', title(o), cost(o), duration(o.seconds)))
end

local function over() S, hidden = nil, nil end

function M.callOff()
	if not S then error('there is no distress call', 0) end
	if S.ship and S.ship:exists() then TollTakers.leave(S.ship) end
	over()
	hidden = true
	M.news('the distress call is called off')
end

-- For the AI: what is possible and what goes on, or nil
function M.status()
	if not S then
		if not need then return nil end
		return { can_call = not mustPump(), because = need == 'main' and string.format('the main tank is at %.1f%%', Game.player.fuel) or 'no star with a station is in reach, and there is none here',
			hydrogen_in_the_hold_t = mustPump() and hydrogenOnBoard() or nil, danger_that_pirates_hear_it = riskWord() }
	end
	if S.chosen then
		return { on_its_way = title(S.chosen), price = S.chosen.price, hours_left = math.max(0, math.floor((S.due - Game.time) / 360 + 0.5) / 10) }
	end
	local out = {}
	for i, o in ipairs(arrived()) do out[i] = { offer = i, from = title(o), kind = o.who, price = o.price, hours = math.floor(o.seconds / 360 + 0.5) / 10 } end
	return { calling = true, answers = out }
end

-- For the question to the player
function M.describe(n)
	local o = M.offer(n)
	return string.format('Help from %s: fuel for %s, here in about %s', title(o), cost(o), duration(o.seconds))
end
M.risk = riskWord

-- The ship that brings the fuel, or nil
function M.helper() return S and S.ship end

-- ---------------------------------------------------------------------------------------------------------------------
-- The help

-- Is the ship in open space, where another one can come close?
local function openSpace(P)
	if P:GetFlightState() ~= 'FLYING' then return false end
	local by = P.frameBody
	if not by or not (by:isa('Planet') or by:isa('Star')) then return true end
	local pressure = by:GetAtmosphericState(P)
	return not (pressure and pressure > 0) and P:GetAltitudeRelTo(by) > 30000
end

local function sendHelper(P)
	local ship = Space.SpawnShipNear(HELPERS[Engine.rand:Integer(1, #HELPERS)], P, 4, 5)
	ship:SetLabel(S.chosen.who == 'station' and Ship.MakeRandomLabel() or S.chosen.name)
	ship:SetInvulnerable(true)
	if S.chosen.band then ship:setprop('band', S.chosen.band) end
	ship:AIFlyTo(P)
	return ship
end

local function deliver(P)
	local o, main, jump, drive = S.chosen, missing()
	local paid = math.min(o.price, math.max(0, PlayerState.GetMoney()))
	if main + jump < 0.005 then paid = 0 end
	if main > 0 then P:SetFuelPercent(math.max(P.fuel, FILL)) end
	if jump > 0 then drive:SetFuel(P, drive:GetMaxFuel()) end
	if paid > 0 then PlayerState.AddMoney(-paid) end
	local who = S.ship and S.ship:exists() and S.ship.label or o.name
	Comms.ImportantMessage(l['BYE_' .. o.who:upper()], who)
	if S.ship and S.ship:exists() then TollTakers.leave(S.ship) end
	local args = { who = title(o), tons = string.format('%.1f', main + jump), price = paid > 0 and money(paid) or l.FREE }
	over()
	LogBook.event(say('LOG_HELPED', args))
	M.news(string.format('%s brought %s t of fuel for %s. The main tank is at %.0f%%', args.who, args.tons, args.price, P.fuel), 'help has arrived')
end

local function sendPirate(P)
	S.pirateAt = nil
	if not openSpace(P) or TollTakers.busy() then return end
	local ship = ShipBuilder.MakeShipNear(P, MissionUtils.ShipTemplates.GenericPirate, Engine.rand:Number(PIRATE_THREAT[1], PIRATE_THREAT[2]), PIRATE_KM[1], PIRATE_KM[2])
	Game.SetTimeAcceleration('1x')
	M.news('a pirate has heard the distress call: ' .. ship.label, 'a pirate heard the call')
	if Standing.with(ship) == 'enemy' then TollTakers.hunt(ship) else TollTakers.send(ship) end
end

local function update()
	local P = Game.player
	if not P then return end
	local before = need
	need = lookAtTanks()
	if not need then hidden = nil end
	if need and not before and not S then
		M.news(need == 'main' and string.format('the main tank is nearly empty, %.1f%%. A distress call is possible', P.fuel)
			or 'the hyperdrive cannot reach a star with a station, and there is none here. A distress call is possible', 'the ship is out of fuel')
	end
	if not S or Game.InHyperspace() then return end
	if P:GetDockedWith() or not need and not S.chosen then
		if S.ship and S.ship:exists() then TollTakers.leave(S.ship) end
		over()
		return M.news('the distress call has ended, because the ship needs no help any more')
	end
	for _, o in ipairs(S.chosen and {} or S.offers) do
		if not o.told and Game.time >= o.at then
			o.told = true
			Comms.ImportantMessage(say('ANSWER', { price = cost(o), time = duration(o.seconds) }), title(o))
			M.news(string.format('%s answers the distress call: fuel for %s, here in about %s', title(o), cost(o), duration(o.seconds)), 'somebody answers the distress call')
		end
	end
	if S.pirateAt and Game.time >= S.pirateAt then sendPirate(P) end
	if not S.chosen or Game.time < S.due then return end
	if not S.near then
		Game.SetTimeAcceleration('1x')
		if not openSpace(P) then return deliver(P) end
		S.ship, S.near = sendHelper(P), Game.time
		M.news(S.ship.label .. ' is here and comes alongside', 'help is near')
	elseif not GoneShips.there(S.ship) or P:DistanceTo(S.ship) < NEAR_M or Game.time - S.near > APPROACH_S then deliver(P) end
end

-- ---------------------------------------------------------------------------------------------------------------------
-- What the player sees

local flags = { 'NoTitleBar', 'NoResize', 'NoMove', 'NoSavedSettings', 'AlwaysAutoResize', 'NoFocusOnAppearing' }

local function button(text, tip) return ui.button(text, Vector2(0, 0), nil, tip) end

local function calling()
	local list = arrived()
	ui.textWrapped(#list > 0 and l.CHOOSE or l.WAITING)
	for i, o in ipairs(list) do
		if button(l.ACCEPT .. '##distress' .. i, o.price > PlayerState.GetMoney() and l.POOR or nil) then M.accept(i) return end
		ui.sameLine()
		ui.textWrapped(say('OFFER', { who = title(o), price = cost(o), time = duration(o.seconds) }))
	end
	if button(l.CALL_OFF) then M.callOff() end
end

local function draw()
	if not (need or S) or not Game.player or not Game.system or not ui.shouldDrawUI() or EscapePod.active() then return end
	ui.setNextWindowPos(Vector2(ui.screenWidth / 2, ui.screenHeight * 0.12), 'Always', Vector2(0.5, 0))
	if hidden and not S then
		return ui.window('distress-call-small', flags, function() if button(l.SHOW) then hidden = nil end end)
	end
	ui.setNextWindowSize(Vector2(ui.screenHeight * 0.55, 0), 'Always')
	ui.window('distress-call', flags, function()
		ui.withFont(ui.fonts.pionillium.body, function()
			if not S then
				ui.textWrapped(need == 'main' and l.EMPTY or l.STRANDED)
				if mustPump() then ui.textWrapped(l.PUMP)
				else
					ui.textWrapped(say('RISK', { risk = l['RISK_' .. riskWord():upper()] }))
					if button(l.CALL, l.CALL_TIP) then M.call() return end
					ui.sameLine()
				end
				if button(l.NOT_NOW) then hidden = true end
			elseif S.near then ui.textWrapped(say('NEAR', { ship = GoneShips.there(S.ship) and S.ship.label or S.chosen.name }))
			elseif S.chosen then
				ui.textWrapped(say('COMING', { who = title(S.chosen), price = cost(S.chosen), time = duration(math.max(0, S.due - Game.time)) }))
				if button(l.CALL_OFF) then M.callOff() end
			else calling() end
		end)
	end)
end

ui.registerModule('game', { id = 'distress-call', draw = draw })

-- ---------------------------------------------------------------------------------------------------------------------

local function forget() S, need, hidden, reach = nil, nil, nil, {} end

Event.Register('onGameStart', function()
	forget()
	S, loaded = loaded, nil
	Timer:CallEvery(1, update)
end)
Event.Register('onLeaveSystem', function(ship)
	if not ship:IsPlayer() then return end
	if S then M.news('the distress call has ended, because the ship has left the system') end
	forget()
end)
Event.Register('onPlayerShipLost', function()
	if S and S.ship and S.ship:exists() then TollTakers.leave(S.ship) end
	forget()
end)
Event.Register('onGameEnd', forget)

Serializer:Register('DistressCall', function()
	if S and not GoneShips.there(S.ship) then S.ship = nil end -- S.near still says that it came
	return S or {}
end, function(data) loaded = next(data) and data or nil end) -- a save from before this script gives an empty table

return M

--====================================================================================\
-- Change Log (oldest first; add new entries at the end)
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
-- 2026-12-29 - cs33: First version: a distress call for a ship without fuel.
-- 2026-12-29 - cs47: Ships that are gone are taken off the lists, and are not saved.
--------------------------------------------------------------------------------------/
