-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs96 -- CustomCodeDoc/change-sets/cs96-data-panel.md
-- What the player is told about an object that was clicked: the lines for each kind of object. object-panel.lua draws them on the flight
-- screen and system-view-ui.lua on the system map, so both show the same.
-- 'read' is the ONLY place that looks at the object itself. Sensors that limit what the player can know change only that table.

local Destination = require 'pigui.modules.destination'
local Game = require 'Game'
local Gravity = require 'pigui.libs.gravity'
local Lang = require 'Lang'
local Rocks = require 'Rocks'
local Scan = require 'modules.AIBridge.Scan'
local ShipData = require 'ShipData' -- cs97
local ShipDef = require 'ShipDef'
local SpaceStation = require 'SpaceStation'
local ui = require 'pigui'

local lc = Lang.GetResource('core')
local lm = Lang.GetResource('module-masks')
local ls = Lang.GetResource('ships')
local lui = Lang.GetResource('ui-core')
local colors = ui.theme.colors
local Format = ui.Format

local UNKNOWN = 'unknown'
local NEEDS_SCANNER = 'Needs a target scanner'
local NEEDS_ADVANCED = 'Needs an advanced target scanner'
local NEEDS_ANALYZER = 'Needs a hyperspace cloud analyzer'

local ObjectData = {}

local function tons(t) return t and string.format('%d %s', math.floor(t + 0.5), lc.UNIT_TONNES) or UNKNOWN end

-- ---------------------------------------------------------------------------------------------------------------------
-- Where each value comes from. Nil means that the ship does not know it

local read = {}

function read.scannerLevel() return Game.player['target_scanner_level_cap'] or 0 end
function read.hasAnalyzer() return (Game.player['hypercloud_analyzer_cap'] or 0) > 0 end

function read.distance(body) return math.max(Game.player:GetAltitudeRelTo(body), 0) end
function read.speed(body) return Game.player:GetVelocityRelTo(body):length() end
function read.closing(body) return Destination.closingSpeed(body) end

function read.shipType(ship)
	local def = ShipDef[ship.shipId]
	return def and ls[def.i18n_key]
end
function read.size(ship) return ship:GetPhysicalRadius() * 2 end
function read.hyperdrive(ship)
	local drive = ship:GetInstalledHyperdrive()
	return drive and drive:GetName() or lui.NO_DRIVE
end
function read.mass(ship) return ship.staticMass end
function read.cargo(ship) return ship.usedCargo end

-- Hull, shields, guns, shield generators and missiles, as the AI gets them too. A mask can make them false
function read.report(ship) return Scan.look(ship) end

-- Around what a ship flies, its lowest and its highest point in metres. Without the points it is not in orbit there
function read.orbit(ship)
	local around = ship.flightState == 'FLYING' and ship.frameBody
	if not around then return end
	local orbit = ship:GetOrbit()
	if not orbit or orbit.eccentricity < 0 or orbit.eccentricity >= 1 or orbit.perigee <= 0 then return around.label end
	return around.label, orbit.perigee, orbit.apogee
end

function read.cloud(cloud)
	local ship = cloud:GetShip()
	if not ship then return end
	local _, system = ship:GetHyperspaceDestination() -- in an arrival cloud this is where the ship comes from
	return { type = read.shipType(ship), mass = read.mass(ship), system = system, due = cloud:GetDueDate() }
end

function read.bay(station)
	local bay = station:GetAssignedBayNumber(Game.player)
	return bay >= 0 and bay + 1 or nil
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Why it is marked, and how a ship stands toward the player. Only what the player can know: a pirate who hides is not given away

-- Returns a few words, and 'hostile', 'friend' or nil
function ObjectData.standing(ship)
	-- these load after the screens
	local attackers = require 'modules.AIBridge.State'.S.attackers
	local toll = require 'modules.TollTakers.TollTakers'.demand()
	if toll and toll.ship == ship or require 'modules.PirateTypes.PirateTypes'.demands(ship) then return 'It demands your cargo', 'hostile' end
	if attackers and attackers[ship] then return 'It shot at you', 'hostile' end
	if require 'modules.Alliances.Alliances'.helps(ship) then return 'Your ally', 'friend' end
	local faction = Game.system and Game.system.faction
	if faction and (ship.label == faction.policeName or ship.shipId == faction.policeShip) then return 'Police' end
	return 'Nothing hostile seen'
end

-- The line under the name, and its color. Nil when there is nothing to say
function ObjectData.stand(body)
	local player = Game.player
	local mark
	if body == player:GetCombatTarget() then mark = 'Your combat target.'
	elseif body == player:GetNavTarget() then
		mark = Destination.chosenBy(body).name and "Your AI copilot's target." or 'Your navigation target.'
	end
	if not body:IsShip() or body == player then return mark, colors.fontDim end
	local words, kind = ObjectData.standing(body)
	return (mark and mark .. ' ' or '') .. words .. '.', kind == 'hostile' and colors.alertRed or kind == 'friend' and colors.alertYellow or colors.fontDim
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The lines. Each is { name, value }, { name, gauge = percent, color = }, { heading = , value = } or { note = }

-- About how long the ship needs: full thrust, turn around, and brake. The other one can turn, and the autopilot is more careful
local function timeToReach(distance, closing)
	local a = Game.player:GetAcceleration('forward')
	if not a or a <= 0 or distance < 1000 then return end
	if closing > 0 and closing * closing / (2 * a) > distance then -- too fast to stop there: brake, and come back
		return closing / a + 2 * math.sqrt((closing * closing / (2 * a) - distance) / a)
	end
	return (2 * math.sqrt(a * distance + closing * closing / 2) - closing) / a
end

local function addGeneral(lines, body)
	local distance, closing = read.distance(body), read.closing(body)
	table.insert(lines, { 'Distance', distance and Format.Distance(distance) or UNKNOWN })
	table.insert(lines, { 'Relative speed', Format.Speed(read.speed(body)) })
	if math.abs(closing) >= 1 then
		table.insert(lines, { closing > 0 and 'Coming closer at' or 'Moving away at', Format.Speed(math.abs(closing)) })
	end
	-- FORK: cs97 -- the autopilot knows better when it is there, and the line at the destination shows its number
	local left, goal = ShipData.timeLeft()
	local time = left and goal == body and left or timeToReach(distance, closing)
	if time then table.insert(lines, { 'Time to reach it', 'about ' .. Destination.duration(time) }) end
end

local function counted(names)
	local out, count = {}, {}
	for _, name in ipairs(names) do
		if not count[name] then table.insert(out, name) end
		count[name] = (count[name] or 0) + 1
	end
	for i, name in ipairs(out) do if count[name] > 1 then out[i] = count[name] .. ' x ' .. name end end
	return out
end

-- The layout that Chris chose for issue 149
local function addDefense(lines, ship, level)
	local report = read.report(ship)
	if not report then return end
	local note = report.mask == 'seen' and lm.NOTE_SEEN or report.mask == 'suspected' and lm.NOTE_SUSPECTED or lm.NOTE_REPORTED
	table.insert(lines, { heading = 'Weapons and defense', value = note })
	if level >= 2 then
		local guns = report.guns and counted(report.guns.value)
		if not guns then guns = { UNKNOWN } elseif #guns == 0 then guns = { lui.NONE } end
		for i, gun in ipairs(guns) do table.insert(lines, { i == 1 and 'Guns' or '', gun }) end
		local function number(value) return value and (value > 0 and tostring(math.ceil(value)) or lui.NONE) or UNKNOWN end
		table.insert(lines, { 'Shield generators', number(report.shield_t and report.shield_t.value / Scan.SHIELD_T) })
		table.insert(lines, { 'Missiles', number(report.missiles and report.missiles.value) })
	else
		table.insert(lines, { note = NEEDS_ADVANCED })
	end
	table.insert(lines, { 'Shields', gauge = report.shields_percent.value, color = colors.gaugeShield })
	table.insert(lines, { 'Hull', gauge = report.hull_percent.value, color = colors.gaugeHull })
end

local function addShip(data, ship)
	local lines, own, level = data.lines, ship == Game.player, read.scannerLevel()
	data.kind = read.shipType(ship) or UNKNOWN
	local around, low, high = read.orbit(ship)
	if low then
		table.insert(lines, { 'Orbit around ' .. around, Format.Distance(low) .. ' to ' .. Format.Distance(high) })
	elseif around then
		table.insert(lines, { 'Near', around })
	end
	table.insert(lines, { 'Size', string.format('%d m', math.floor(read.size(ship) + 0.5)) })
	if not own and level == 0 then
		table.insert(lines, { note = NEEDS_SCANNER })
		return
	end
	table.insert(lines, { lui.HYPERDRIVE, read.hyperdrive(ship) })
	table.insert(lines, { lui.MASS, tons(read.mass(ship)) })
	table.insert(lines, { lui.CARGO, tons(read.cargo(ship)) })
	if not own then addDefense(lines, ship, level) end
end

local function addCloud(data, cloud)
	data.kind = cloud:IsArrival() and 'Hyperspace cloud, arrival' or 'Hyperspace cloud, departure'
	if not read.hasAnalyzer() then
		table.insert(data.lines, { note = NEEDS_ANALYZER })
		return
	end
	local found = read.cloud(cloud)
	if not found then return end
	table.insert(data.lines, { lui.SHIP_TYPE, found.type or UNKNOWN })
	table.insert(data.lines, { lui.MASS, tons(found.mass) })
	table.insert(data.lines, { cloud:IsArrival() and lui.HUD_HYPERSPACE_ORIGIN or lui.HUD_HYPERSPACE_DESTINATION, found.system or UNKNOWN })
	table.insert(data.lines, { lui.HUD_ARRIVAL_DATE, Format.Datetime(found.due) })
end

local function addCargo(data, body)
	local kind = Rocks.kindOf(body)
	data.kind = body:IsRock() and 'Rock' or 'Cargo container'
	table.insert(data.lines, { body:IsRock() and 'Made of' or 'Holds', kind and kind:GetName():gsub('^%l', string.upper) or UNKNOWN })
	if body:IsRock() then
		table.insert(data.lines, { lui.MASS, tons(body:GetTons()) })
		table.insert(data.lines, { 'Size', string.format('%.1f m', body:GetDiameter()) })
	end
end

-- From getObjectData of system-view-ui.lua. All of it is in the atlas of every ship, and never changes
local function systemBodyFacts(body)
	local parent = body.parent
	local starport = body.superType == 'STARPORT'
	local orbits = parent and body.type ~= 'STARPORT_SURFACE'
	local facts = {}
	local function add(name, value) if value then table.insert(facts, { name, value }) end end
	if not starport then
		add(lc.MASS, Format.Mass(body.mass))
		add(lc.RADIUS, Format.Distance(body.radius))
		add(lc.SURFACE_TEMPERATURE, Format.Temperature(body.averageTemp))
		add(lc.SURFACE_PRESSURE, Format.Pressure(body.surfacePressure))
		add(lc.SURFACE_GRAVITY, Format.Speed(body.gravity, true) .. '² (' .. Format.Gravity(body.gravity / 9.80665) .. ')')
		facts.gravity = #facts
		add(lc.ESCAPE_VELOCITY, Format.Speed(body.escapeVelocity, true))
		add(lc.MEAN_DENSITY, Format.Number(body.meanDensity, 0) .. ' ' .. lc.UNIT_DENSITY)
	end
	local year, day = body.orbitPeriod * 24 * 60 * 60, body.rotationPeriod * 24 * 60 * 60
	add(lc.ORBITAL_PERIOD, year > 0 and Format.Duration(year, 2))
	add(lc.DAY_LENGTH, day > 0 and Format.Duration(day, 2))
	add(lui.ORBIT_APOAPSIS, orbits and Format.Distance(body.apoapsis))
	add(lui.ORBIT_PERIAPSIS, orbits and Format.Distance(body.periapsis))
	add(lc.SEMI_MAJOR_AXIS, body.semiMajorAxis and body.semiMajorAxis > 0 and Format.Distance(body.semiMajorAxis))
	add(lc.ECCENTRICITY, orbits and string.format('%0.2f', body.eccentricity))
	add(lc.AXIAL_TILT, not starport and string.format('%0.2f', body.axialTilt))
	local people = math.round(body.population * 1e9)
	add(lc.POPULATION, people > 0 and Format.NumberAbbv(people))
	if starport then
		local level = SpaceStation.GetTechLevel(body)
		add(lui.TECH_LEVEL, level == 11 and lui.MILITARY or tostring(level))
	end
	return facts
end

local kept = {} -- the facts of the body that was asked for last

local function addSystemBody(data, systemBody, body)
	data.kind = systemBody.astroDescription
	if systemBody.superType == 'STARPORT' then
		if systemBody.parent then table.insert(data.lines, { systemBody.type == 'STARPORT_SURFACE' and 'On' or 'Orbits', systemBody.parent.name }) end
		local bay = body and read.bay(body)
		if bay then table.insert(data.lines, { 'Landing bay', tostring(bay) }) end
	end
	if kept.body ~= systemBody then kept = { body = systemBody, facts = systemBodyFacts(systemBody) } end
	data.facts = {}
	for i, line in ipairs(kept.facts) do
		table.insert(data.facts, line)
		if i == kept.facts.gravity then -- the load of our ship changes
			table.insert(data.facts, { lui.TWR_AT_SURFACE, Format.TWR(Game.player:GetAcceleration('up') / (Gravity.GetSurfaceGravity(systemBody) or math.huge), 2) })
		end
	end
end

-- Everything that a panel shows. object: a body in space, or a system body of any system
-- Returns body (nil when it is in another system), name, kind, stand, stand_color, lines, and facts for what can be folded away
function ObjectData.of(object)
	local systemBody, body
	if object:isa('SystemBody') then
		systemBody, body = object, not Game.InHyperspace() and object.body or nil
	else
		systemBody, body = object:GetSystemBody(), object
	end
	local data = { body = body, name = systemBody and systemBody.name or object.label, lines = {} }
	if body then
		data.stand, data.stand_color = ObjectData.stand(body)
		if body ~= Game.player then addGeneral(data.lines, body) end
	end
	if systemBody then addSystemBody(data, systemBody, body)
	elseif body:IsShip() then addShip(data, body)
	elseif body:IsHyperspaceCloud() then addCloud(data, body)
	elseif body:IsCargoContainer() then addCargo(data, body)
	elseif body:IsMissile() then data.kind = 'Missile'
	else data.kind = UNKNOWN end
	return data
end

-- One line for a list of several things on one spot: "PIRATE 1, Pumpkinseed, 12 km"
function ObjectData.short(object)
	local systemBody, body
	if object:isa('SystemBody') then
		systemBody, body = object, not Game.InHyperspace() and object.body or nil
	else
		if not object:exists() then return object.label end
		systemBody, body = object:GetSystemBody(), object
	end
	local parts = { systemBody and systemBody.name or Rocks.label(body) }
	if systemBody then table.insert(parts, (systemBody.astroDescription:gsub('%.$', '')))
	elseif body:IsShip() then table.insert(parts, read.shipType(body))
	elseif body:IsHyperspaceCloud() then table.insert(parts, body:IsArrival() and 'arrival' or 'departure')
	elseif body:IsCargoContainer() and not body:IsRock() then table.insert(parts, 'cargo container') end
	if body and body ~= Game.player then table.insert(parts, Format.Distance(read.distance(body))) end
	return table.concat(parts, ', ')
end

return ObjectData

-- Change log (oldest first)
-- 2027-01-01 - cs96: First version, for B-389, B-237 and B-399. The lines come from system-view-ui.lua and flight-ui/target-scanner.lua.
