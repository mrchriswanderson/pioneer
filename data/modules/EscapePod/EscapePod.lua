-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs29 -- CustomCodeDoc/change-sets/cs29-escape-pod.md
--
-- When the hull of the player's ship gives out, the game goes on: everybody leaves in the escape pod, a ship picks it up,
-- and the player starts again at a station with a simple ship. The engine (Ship::SavedByEscapePod) sends 'onPlayerShipLost'
-- instead of the player's death, but only when this script has set the ship's property 'escape_pod'.

local CommodityType = require 'CommodityType'
local Engine = require 'Engine'
local EquipSet = require 'EquipSet'
local Equipment = require 'Equipment'
local Event = require 'Event'
local Game = require 'Game'
local GoneShips = require 'GoneShips' -- cs47
local HullConfig = require 'HullConfig'
local Lang = require 'Lang'
local Mission = require 'Mission'
local ModalWindow = require 'pigui.libs.modal-win'
local Serializer = require 'Serializer'
local Ship = require 'Ship'
local ShipDef = require 'ShipDef'
local Space = require 'Space'
local SystemPath = require 'SystemPath'
local Timer = require 'Timer'
local LogBook = require 'modules.LogBook.LogBook'
local Practice = require 'modules.AIBridge.Practice'
local ui = require 'pigui'

local l = Lang.GetResource('module-escapepod')

local M = {}

local POD = 'escape_pod'
local SIMPLE = 'lunarshuttle'      -- the cheapest ship that can jump to another star
local CALL_S = 8                   -- the pod drifts this long before somebody answers
local RESCUE_S = 75                -- the longest that the rescue takes after that
local NEAR_M = 1500                -- the rescue ship has the pod. The autopilot stops 1 to 2 km away
local MAX_GRAVITY = 12             -- m/s2. The simple ship must be able to leave again
local DAY = 24 * 60 * 60
local RESCUERS = { 'coronatrix', 'xylophis', 'pumpkinseed', 'lunarshuttle' }

local S                            -- nil while the player has a ship. Is in the saved game
local loaded

-- For the AI copilot, which sets this
M.news = function(_text, _wake) end

local function say(line, args) return string.interp(l[line], args or {}) end

-- ---------------------------------------------------------------------------------------------------------------------
-- The place to go

-- Can the simple ship live there and leave again? 'body' is the station's SystemBody
local function usable(body, def)
	if body.type ~= 'STARPORT_SURFACE' then return true end
	local planet = body.parent
	return planet.gravity <= MAX_GRAVITY and planet.surfacePressure < def.atmosphericPressureLimit
end

local function stationsHere(def)
	local out = {}
	for _, s in ipairs(Space.GetBodies('SpaceStation')) do
		if usable(s:GetSystemBody(), def) then out[#out + 1] = { station = s, distance = Game.player:DistanceTo(s) } end
	end
	table.sort(out, function(a, b) return a.distance < b.distance end)
	return out
end

local function hasStation(system, def)
	for _, path in ipairs(system:GetStationPaths()) do
		if usable(path:GetSystemBody(), def) then return true end
	end
	return false
end

local function nearestSystem(def)
	local here = Game.system
	for _, ly in ipairs { 15, 30, 50 } do
		local best, distance
		for _, s in ipairs(here:GetNearbySystems(ly, function(s) return hasStation(s, def) end)) do
			local d = here:DistanceTo(s)
			if not best or d < distance then best, distance = s, d end
		end
		if best then return best.path, distance end
	end
	local sol = SystemPath.New(0, 0, 0, 0)
	return sol, here:DistanceTo(sol)
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The ship is lost

-- Everybody gets a simple ship, but never a better one than the one that was lost
local function newShipType(lost)
	local was, simple = ShipDef[lost], ShipDef[SIMPLE]
	if was and was.tag == 'SHIP' and was.basePrice > 0 and was.basePrice < simple.basePrice then return lost end
	return SIMPLE
end

local function dropCargo(P)
	local cargo, goods = P:GetComponent('CargoManager'), {}
	for name, count in cargo:Commodities() do goods[name] = count end
	for name, count in pairs(goods) do cargo:RemoveCommodity(CommodityType.GetCommodity(name), count) end
end

-- The missions that end because of the loss, for the window at the end
local remove = Mission.Remove
function Mission.Remove(m)
	if S and S.stage == 'lost' then S.missions[#S.missions + 1] = m.title or m:GetTypeDescription() end
	return remove(m)
end

-- This is the first to hear of the loss ('true' below). Then the missions' scripts do, while the ship is still as it was,
-- and the pod itself starts with the next event
Event.Register('onPlayerShipLost', function(P, by)
	if S then return end
	local def = ShipDef[P.shipId]
	S = {
		stage = 'lost', since = Game.time,
		type = P.shipId, name = def.name .. ' ' .. P.label, skin = P:GetSkin(),
		camera = Game.GetWorldCamType(), missions = {}, left = 0,
	}
	local cause = by and by ~= P and by:exists() and by:GetLabel()
	S.by = cause and cause ~= '' and cause or nil
	Event.Queue('onEscapePodLaunch', P)
end, true)

Event.Register('onEscapePodLaunch', function(P)
	S.stage = 'calling'
	dropCargo(P)
	P:LaunchEscapePod(POD)
	Game.SetView('WorldView')
	LogBook.event(S.by and say('LOG_LOST', { ship = S.name, by = S.by }) or say('LOG_LOST_ALONE', { ship = S.name }))
	M.news(say('LOST', { ship = S.name }), 'the ship is lost, and you are in the escape pod')
end)

-- ---------------------------------------------------------------------------------------------------------------------
-- The rescue

-- Is the pod in open space, where another ship can come close?
local function openSpace(P)
	if P:GetFlightState() ~= 'FLYING' then return false end
	local by = P.frameBody
	if not by or not (by:isa('Planet') or by:isa('Star')) then return true end
	local pressure = by:GetAtmosphericState(P)
	return not (pressure and pressure > 0) and P:GetAltitudeRelTo(by) > 30000
end

local function sendRescuer(P)
	local ship = Space.SpawnShipNear(RESCUERS[Engine.rand:Integer(1, #RESCUERS)], P, 4, 5)
	ship:SetLabel(Ship.MakeRandomLabel())
	ship:SetInvulnerable(true)
	ship:AIFlyTo(P)
	return ship
end

-- The same as a new ship from the shop: what the ship is sold with
local function equip(P)
	local set, config = P:GetComponent('EquipSet'), HullConfig.GetHullConfig(P.shipId)
	local function install(id, handle)
		local item = Equipment.Get(id)
		if not item or not handle then return end
		item = item:Instance()
		if item.SpecializeForShip then item:SpecializeForShip(config) end
		if handle.count then item:SetCount(handle.count) end
		if set:CanInstallInSlot(handle, item) then set:Install(item, handle) end
	end
	for id, slot in pairs(config.slots) do
		if slot.default then install(slot.default, set:GetSlotHandle(id)) end
	end
	-- Without these two a beginner is lost, and the AI cannot fly
	for _, id in ipairs { 'misc.autopilot', 'sensor.radar' } do
		local item = Equipment.Get(id)
		for _, handle in ipairs(set:GetAllSlotsOfType(item.slot.type:match('^[^.]+'))) do
			if not set:GetItemInSlot(handle) and EquipSet.CompatibleWithSlot(item, handle) then install(id, handle) break end
		end
	end
	P:UpdateEquipStats()
	local drive = P:GetInstalledHyperdrive()
	if drive then drive:SetFuel(P, drive:GetMaxFuel()) end
end

local function dismissCrew(P)
	local crew, max = {}, ShipDef[P.shipId].maxCrew
	for c in P:EachCrewMember() do if not c.player then crew[#crew + 1] = c end end
	while #crew > 0 and P:CrewNumber() > max do
		P:Dismiss(table.remove(crew))
		S.left = S.left + 1
	end
end

-- Puts the player into the new ship at the station. A station may have no free pad for it: then false, and the pod stays
local function arrive(P)
	local type = newShipType(S.type)
	local stations = stationsHere(ShipDef[type])
	if #stations == 0 then return false end
	P:SetShipType(type)
	local at
	for _, s in ipairs(stations) do
		if P:SetDockedWith(s.station) then at = s.station break end
	end
	if not at then
		P:SetShipType(POD)
		P:SetInvulnerable(true)
		return false
	end
	P:SetInvulnerable(false)
	if S.skin then P:SetSkin(S.skin) end
	P:SetLabel(Ship.MakeRandomLabel())
	equip(P)
	P:SetHullPercent(100)
	P:SetFuelPercent(100)
	dismissCrew(P)

	local ship = ShipDef[type].name
	if S.rescuer and S.rescuer:exists() then S.rescuer:AIDockWith(at) end
	S.rescuer = nil
	S.stage, S.station, S.ship = 'safe', at.label, ship
	LogBook.event(say('LOG_RESCUED', { rescuer = S.rescuerName or l.LOG_CREW, station = at.label, ship = ship }))
	Game.SetWorldCamType(S.camera or 'internal')
	Game.SetView('StationView')
	-- The game sends these only when a ship lands by itself
	Event.Queue('onShipDocked', P, at)
	Event.Queue('onPlayerDocked', P, at)
	M.news(say('ARRIVED', { station = at.label, ship = ship }), 'you are at a station with a new ship')
	return true
end

local function takeAway(P)
	S.stage = 'aboard'
	if P:IsHyperspaceActive() then return end -- the jump is about to begin
	if #stationsHere(ShipDef[newShipType(S.type)]) > 0 then
		if not arrive(P) then S.full = true end
		return
	end
	local path, ly = nearestSystem(ShipDef[newShipType(S.type)])
	S.to = path:GetStarSystem().name
	if P:GetFlightState() == 'LANDED' then P:BlastOff() end
	local status = P:InitiateHyperjumpTo(path, 1, math.min(60, math.max(2, ly)) * DAY, {})
	if status ~= 'OK' then print('[EscapePod] no jump yet: ' .. tostring(status)) end
end

local function update()
	local P = Game.player
	if not S or S.stage == 'safe' or not P or not Game.system or Game.InHyperspace() then return end
	if P.shipId == POD then P:SetInvulnerable(true) end -- a loaded game forgets it

	if S.stage == 'calling' then
		if S.skip or Game.time - S.since >= CALL_S then
			S.stage, S.since = 'coming', Game.time
			if not S.skip and openSpace(P) then
				S.rescuer = sendRescuer(P)
				S.rescuerName = S.rescuer.label
				require 'Comms'.ImportantMessage(l.ANSWER, S.rescuerName)
			end
		end
	elseif S.stage == 'coming' then
		local there = S.rescuer and S.rescuer:exists() and P:DistanceTo(S.rescuer) < NEAR_M
		if S.skip or there or Game.time - S.since >= RESCUE_S or not S.rescuer and Game.time - S.since >= CALL_S then takeAway(P) end
	elseif S.stage == 'aboard' then
		takeAway(P)
	end
end

-- ---------------------------------------------------------------------------------------------------------------------
-- What the player sees

local flags = { 'NoTitleBar', 'NoResize', 'NoMove', 'NoSavedSettings', 'AlwaysAutoResize', 'NoFocusOnAppearing' }

local function lines()
	if S.stage == 'safe' then
		local out = { say('ARRIVED', { station = S.station, ship = S.ship }), l.KEPT, l.GONE }
		if #S.missions > 0 then out[#out + 1] = say('MISSIONS', { n = #S.missions, names = table.concat(S.missions, ', ') }) end
		if S.left > 0 then out[#out + 1] = say('CREW', { n = S.left }) end
		return out
	end
	local now = l.CALLING
	if S.stage == 'coming' then now = S.rescuerName and say('COMING', { ship = S.rescuerName }) or l.GROUND
	elseif S.full then now = l.NO_ROOM
	elseif S.to then now = say('FAR', { system = S.to }) end
	return { say('LOST', { ship = S.name }), now }
end

local function heading(text) ui.withFont(ui.fonts.orbiteer.xlarge, function() ui.text(text) end) end

local function body()
	ui.withFont(ui.fonts.pionillium.body, function()
		for _, text in ipairs(lines()) do ui.textWrapped(text); ui.spacing() end
	end)
end

-- At the station. The station's own screen would cover a normal window
local safe = ModalWindow.New('escape-pod-safe', function(self)
	if not S or S.stage ~= 'safe' then return self:close() end
	heading(l.SAFE)
	body()
	if ui.button(l.OK, Vector2(0, 0)) then S = nil; self:close() end
end)
safe.centered = true

local function draw()
	if not S or not Game.player then return end
	local width = Vector2(ui.screenHeight * 0.55, 0)
	if S.stage == 'safe' then
		safe.size = width
		if not safe.isOpen then safe:open() end
		return
	end
	ui.setNextWindowPos(Vector2(ui.screenWidth / 2, ui.screenHeight * 0.12), 'Always', Vector2(0.5, 0))
	ui.setNextWindowSize(width, 'Always')
	ui.window('escape-pod', flags, function()
		heading(l.TITLE)
		body()
		if not S.skip and S.stage ~= 'aboard' and ui.button(l.SKIP, Vector2(0, 0), nil, l.SKIP_TIP) then S.skip = true end
	end)
end

ui.registerModule('game', { id = 'escape-pod', showInHyperspace = true, draw = draw })

-- ---------------------------------------------------------------------------------------------------------------------

-- Is the player in the pod now?
function M.active() return S ~= nil and S.stage ~= 'safe' end

-- The ship that comes, or nil. For the test
function M.rescuer() return S and S.rescuer end

Event.Register('onGameStart', function()
	S, loaded = loaded, nil
	-- A practice fight that is lost must end as lost
	Game.player:setprop('escape_pod', Practice.active and 0 or 1) -- a number: the engine gets no other kind from a script
	Timer:CallEvery(1, update)
end)

Event.Register('onPlayerUndocked', function() if S and S.stage == 'safe' then S = nil end end)
Event.Register('onGameEnd', function() S = nil end)

Serializer:Register('EscapePod', function()
	if S and not GoneShips.there(S.rescuer) then S.rescuer = nil end
	return S or {}
end, function(data) loaded = next(data) and data or nil end)

return M

--====================================================================================\
-- Change Log (oldest first; add new entries at the end)
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
-- 2026-12-29 - cs29: First version: losing the ship no longer ends the game.
-- 2026-12-29 - cs29: Tells the player first when all stations are full.
-- 2026-12-29 - cs29: The camera shows the pod from near, and the last window stands before the station's screen.
-- 2026-12-29 - cs47: Ships that are gone are taken off the lists, and are not saved.
--------------------------------------------------------------------------------------/
