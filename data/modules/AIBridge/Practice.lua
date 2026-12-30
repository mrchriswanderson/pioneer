-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs03 -- CustomCodeDoc/change-sets/cs03-ai-bridge.md
--
-- Combat practice: a game of its own, started from the main menu, with fights that always begin the same way. Nothing is
-- saved in it, so the player's own games stay as they are.

local AIBridge = require 'AIBridge'
local Character = require 'Character'
local CombatPilots = require 'modules.CombatPilots.CombatPilots'
local Engine = require 'Engine'
local Equipment = require 'Equipment'
local Event = require 'Event'
local Game = require 'Game'
local PlayerState = require 'PlayerState'
local Space = require 'Space'
local SystemPath = require 'SystemPath'
local Timer = require 'Timer'
local Commodities = require 'Commodities'
local TollTakers = require 'modules.TollTakers.TollTakers' -- cs11
local Masks = require 'modules.Masks.Masks' -- cs14
local PirateTypes = require 'modules.PirateTypes.PirateTypes' -- cs12
local ShipComputer = require 'modules.ShipComputer.ShipComputer' -- cs28
local Tracks = require 'modules.Sensors.Tracks' -- cs44
local ui = require 'pigui'

local PILOT_THREAT = 20     -- how good the pilots are on average: CombatPilots.lua picks a level, and nobody is told before the end
local START_KM = 5          -- how far away the enemies begin
local AWAY_M = 1e5          -- farther than this from every enemy counts as escaped
local MISSILE_EVERY_S = 12

-- The same ships and equipment each time. Only the game's own dice, such as the aim, differ.
local LIGHT = { 'laser.pulsecannon_1mw', 'misc.autopilot', 'sensor.radar' }
local STRONG = { 'laser.pulsecannon_2mw', 'shield.basic_s1', 'shield.basic_s1', 'misc.autopilot', 'sensor.radar' }
local scenarios = {
	{ id = 'weak', name = 'One weak pirate', about = 'A small ship with a 1 MW laser and no shield',
		ships = { { 'pumpkinseed', LIGHT } } },
	{ id = 'strong', name = 'One strong pirate', about = 'Your kind of ship, with a 2 MW laser and two shields',
		ships = { { 'coronatrix', { 'laser.pulsecannon_2mw', 'shield.basic_s1', 'shield.basic_s1', 'misc.autopilot', 'sensor.radar' } } } },
	{ id = 'group', name = 'Three weak pirates', about = 'The weak pirate, three times',
		ships = { { 'pumpkinseed', LIGHT }, { 'pumpkinseed', LIGHT }, { 'pumpkinseed', LIGHT } } },
	{ id = 'missiles', name = 'A pirate with missiles', about = 'The weak pirate with four guided missiles. Your ship has ECM',
		ships = { { 'pumpkinseed', { 'laser.pulsecannon_1mw', 'missile.guided_s1', 'missile.guided_s1', 'missile.guided_s1', 'missile.guided_s1',
			'misc.autopilot', 'sensor.radar' } } } },
	{ id = 'toll', name = 'A toll taker', about = 'The strong pirate, who asks for a part of your cargo before shooting', goods = { 'computers', 6 }, toll = true,
		ships = { { 'coronatrix', { 'laser.pulsecannon_2mw', 'shield.basic_s1', 'shield.basic_s1', 'misc.autopilot', 'sensor.radar' } } } },
	{ id = 'scavenger', name = 'A scavenger', about = 'A small ship that follows you and waits. Your hull is damaged, so you look weak', goods = { 'computers', 6 },
		pirates = 'scavenger', km = 20, hull = 50, ships = { { 'pumpkinseed', { 'laser.pulsecannon_1mw', 'shield.basic_s1', 'misc.autopilot', 'sensor.radar' } } } },
	{ id = 'raiders', name = 'Three raiders', about = 'Three small ships from several sides, who want all of your cargo', goods = { 'computers', 6 },
		pirates = 'raider', km = 8, ships = { { 'pumpkinseed', LIGHT }, { 'pumpkinseed', LIGHT }, { 'pumpkinseed', LIGHT } } },
	{ id = 'stranger', name = 'A ship that may bluff', about = 'Your kind of ship. What the scan reports may be true or false. A close and patient look tells', km = 14,
		oneOf = { { 'coronatrix', STRONG }, { 'coronatrix', LIGHT, 'lion' }, { 'coronatrix', STRONG, 'lamb' } } },
	{ id = 'mask', name = 'A scavenger, and you have a mask', about = 'The scavenger again, and your hull is damaged. A mask takes the place of your ECM', goods = { 'computers', 6 },
		pirates = 'scavenger', km = 20, hull = 50, masked = true, ships = { { 'pumpkinseed', { 'laser.pulsecannon_1mw', 'shield.basic_s1', 'misc.autopilot', 'sensor.radar' } } } },
}
local function names()
	local out = {}
	for i, s in ipairs(scenarios) do out[i] = s.id end
	return table.concat(out, ', ')
end

-- The player's ship: the one of a new game at Mars, plus ECM and a target scanner
local PLAYER = { 'misc.autopilot', 'laser.pulsecannon_1mw', 'shield.basic_s1', 'shield.basic_s1', 'sensor.radar',
	'misc.ecm_basic', 'misc.target_scanner', 'hyperspace.hyperdrive_2', 'thruster.default_s1' }

-- cs44: the radars that one can try here. The ship of a practice game costs nothing
local RADARS = { 'sensor.radar', 'sensor.radar_fast', 'sensor.radar_combat' }

local M = { active = false, radar = 1, results = {}, scenarios = scenarios, PLAYER = PLAYER, PILOT_THREAT = PILOT_THREAT }
local wanted           -- the next practice game: { scenario, carry }
local round            -- the fight that runs now
local fresh = false    -- no fight yet in this game

local function install(ship, list)
	local set = ship:GetComponent('EquipSet')
	for _, id in ipairs(list) do
		local e = Equipment.Get(id):Instance()
		if e.SpecializeForShip then e:SpecializeForShip(set.config) end
		local slot = set:GetFreeSlotForEquip(e)
		if slot and slot.count then e:SetCount(slot.count) end
		if slot and not set:Install(e, slot) or not slot then print('[Practice] ' .. ship.shipId .. ' has no place for ' .. id) end
	end
	ship:UpdateEquipStats()
end

-- cs44
local function fitRadar()
	local set = Game.player:GetComponent('EquipSet')
	for _, old in ipairs(set:GetInstalledOfType('sensor.radar')) do set:Remove(old) end
	install(Game.player, { RADARS[M.radar] })
end

function M.nextRadar()
	M.radar = M.radar % #RADARS + 1
	fitRadar()
end

M.install = install -- cs22: measure-fights.sh uses the same ships

local function find(id)
	for _, s in ipairs(scenarios) do if s.id == id then return s end end
end

local function newGame()
	M.active, fresh, round = true, true, nil
	AIBridge.AllowSaves(false)
	Game.StartGame(SystemPath.New(0, 0, 0, 0, 16), 0, 'coronatrix') -- in orbit around Mars
	local P = Game.player
	PlayerState.SetMoney(1000)
	P:SetLabel('PRACTICE')
	local me = Character.New({ title = 'Commander' })
	me.player, me.missions, me.killcount, me.reputation = true, {}, 0, 0
	me:SetAge() -- cs30
	Character.persistent = { player = me }
	P:Enroll(me)
	install(P, PLAYER)
	fitRadar()
end

local function begin(s)
	local P = Game.player
	fresh = false
	local ships = s.oneOf and { s.oneOf[Engine.rand:Integer(1, #s.oneOf)] } or s.ships
	Game.SetTimeAcceleration('1x')
	round = { scenario = s, started = Game.time, enemies = {}, sent = #ships, left = #ships, pilot = s.pirates and PirateTypes.types[s.pirates].skill or CombatPilots.pick(PILOT_THREAT) }
	local km = s.km or START_KM
	if s.hull then P:SetHullPercent(s.hull) end
	if s.masked then
		local set = P:GetComponent('EquipSet')
		for _, ecm in ipairs(set:GetInstalledOfType('utility.ecm')) do set:Remove(ecm) end
		Masks.give(P, 'off')
	end
	if s.goods then P:GetComponent('CargoManager'):AddCommodity(Commodities[s.goods[1]], s.goods[2]) end
	for _, ship in ipairs(ships) do
		local e = Space.SpawnShipNear(ship[1], P, km, km)
		e:SetLabel('PIRATE ' .. (#round.enemies + 1))
		install(e, ship[2])
		if ship[3] then Masks.give(e, ship[3]) end
		CombatPilots.assign(e, round.pilot)
		round.enemies[#round.enemies + 1] = e
	end
	M.note('Practice: ' .. s.name .. ', ' .. km .. ' km away. They come when all shields are full')
	round.charging = true
end

-- A new ship has empty shields. Time runs faster until they are full, and only then the fight begins.
local function charge()
	local P, full = Game.player, true
	for _, ship in ipairs({ P, table.unpack(round.enemies) }) do full = full and (ship:GetShieldsPercent() or 100) > 99 end
	if not full then
		if Game.GetRequestedTimeAcceleration() ~= '100x' then Game.SetTimeAcceleration('100x') end
		return
	end
	Game.SetTimeAcceleration('1x')
	round.charging, round.started = nil, Game.time
	if round.scenario.pirates then PirateTypes.send(round.scenario.pirates, round.enemies)
	else for _, e in ipairs(round.enemies) do if not (round.scenario.toll and TollTakers.send(e)) then e:AIKill(P) end end end
	M.note('Practice: the fight begins', true)
	local this = round
	Timer:CallEvery(MISSILE_EVERY_S, function()
		if round ~= this then return true end
		for _, e in ipairs(this.enemies) do
			if e:exists() and #e:GetComponent('EquipSet'):GetInstalledOfType('missile') > 0 then e:FireMissileAt('any', Game.player) end
		end
	end)
end

local function finish(result)
	local P, r = Game.player, round
	round = nil
	local out = { scenario = r.scenario.id, result = result, seconds = math.floor(Game.time - r.started),
		hull_percent = result == 'lost' and 0 or math.floor(P:GetHullPercent()), enemies_destroyed = r.sent - r.left,
		order = M.orders(), the_pilot_was = r.pilot }
	M.results[#M.results + 1] = out
	ShipComputer.fightOver(out) -- cs43
	print(string.format('[Practice] %s %s after %d s, hull %d%%, destroyed %d of %d, order %s, pilot %s', out.scenario, result, out.seconds, out.hull_percent,
		out.enemies_destroyed, r.sent, out.order, r.pilot))
	M.note(string.format('Practice %s: %s after %d s, hull %d%%. The other pilot: %s', result, r.scenario.name, out.seconds, out.hull_percent, r.pilot), true)
	for _, e in ipairs(r.enemies) do
		if e:exists() and result ~= 'lost' and result ~= 'paid' and result ~= 'driven off' then e:CancelAI() end -- one that leaves flies away by itself
	end
end

-- Starts a fight. The first one begins at once, a later one in a new game, so that nothing is left of the one before.
function M.start(id)
	local s = find(id)
	if not s then error('no such practice fight. There are ' .. names() .. '. Nothing was done.', 0) end
	if not M.active then error('this is not a practice game. The player starts one with Combat practice in the main menu. Nothing was done.', 0) end
	if round then error('a practice fight is still running. Nothing was done.', 0) end
	if fresh then
		begin(s)
		return { started = s.id, enemies = s.oneOf and 1 or #s.ships, distance_km = s.km or START_KM }
	end
	wanted = { scenario = s, carry = M.keep() }
	Game.EndGame()
	return { started = s.id, note = 'a new practice game loads now. Call pioneer_status after 10 seconds; the enemies come as soon as it runs' }
end

-- cs28: the ship computer works only while a fight runs
function M.fighting() return M.active and round ~= nil and not round.charging end

function M.status()
	if not M.active then return nil end
	return { fight = round and { scenario = round.scenario.id, seconds = math.floor(Game.time - round.started), enemies_left = round.left } or nil,
		last_result = M.results[#M.results], fights = names() }
end

-- Called in every frame of a game
function M.update()
	if wanted and wanted.ready then
		local w = wanted; wanted = nil
		if w.scenario then begin(w.scenario) end
	end
	if not round or Game.paused then return end
	if round.charging then return charge() end
	local P = Game.player
	if round.left == 0 then return finish('won') end
	if P:GetDockedWith() then return finish('escaped') end
	if round.scenario.toll and TollTakers.hasPaid(round.enemies[1]) then return finish('paid') end
	if round.scenario.pirates then
		for _, e in ipairs(round.enemies) do
			local how = PirateTypes.outcome(e)
			-- 'driven off': they gave up or ran, and nobody had to be destroyed
			if how then return finish(({ paid = 'paid', escaped = 'escaped', docked = 'escaped' })[how] or 'driven off') end
		end
	end
	for _, e in ipairs(round.enemies) do
		if e:exists() and P:DistanceTo(e) < AWAY_M then return end
	end
	finish('escaped')
end

function M.open() wanted = {} end -- cs28: a test has no mouse

function M.draw()
	if not M.active then return end
	ui.separator()
	if round then return ui.text('Practice: ' .. round.scenario.name .. ', ' .. round.left .. ' left') end
	ui.text('Practice. Nothing is saved. Start a fight:')
	for i, s in ipairs(scenarios) do
		if i % 2 == 0 then ui.sameLine() end
		if ui.button(s.name, Vector2(0, 0), nil, s.about) then M.start(s.id) end
	end
	local radar = Tracks.radar()
	if radar and ui.button(string.format('Radar: %s, %g looks a second', radar.name, 1 / radar.every), Vector2(0, 0), nil, 'Another radar for your ship. The ship computer reacts as fast as its radar looks') then M.nextRadar() end
	local r = M.results[#M.results]
	if r then ui.text(string.format('Last: %s, %s after %d s, hull %d%%', find(r.scenario).name, r.result, r.seconds, r.hull_percent)) end
end

Event.Register('onShipDestroyed', function(ship)
	if not round then return end
	if ship:IsPlayer() then return finish('lost') end
	for _, e in ipairs(round.enemies) do if e == ship then round.left = round.left - 1 end end
end)

Event.Register('onGameEnd', function()
	round, M.active = nil, false
	AIBridge.AllowSaves(true)
end)

-- What the last game leaves for this one: the player's permission and the standing order, only between two practice games
function M.carried()
	if not wanted then return nil end
	wanted.ready = true
	return M.active and wanted.carry or nil
end

ui.registerModule('mainMenu', { id = 'ai-practice', draw = function()
	if wanted then return newGame() end
	ui.setNextWindowPos(Vector2(ui.screenWidth * 0.68, ui.screenHeight * 0.74), 'Always')
	ui.window('ai-practice', { 'NoTitleBar', 'NoResize', 'AlwaysAutoResize', 'NoFocusOnAppearing' }, function()
		ui.withFont(ui.fonts.pionillium.medlarge, function()
			if ui.button('Combat practice', Vector2(0, 0)) then M.open() end
			ui.text('Test fights for you, the AI copilot\nand the ship computer. Nothing is saved.')
			for i = math.max(1, #M.results - 3), #M.results do
				local r = M.results[i]
				ui.text(string.format('%s: %s after %d s, hull %d%%', find(r.scenario).name, r.result, r.seconds, r.hull_percent))
			end
		end)
	end)
	ShipComputer.drawLast()
end })

return M
