-- Copyright (c) 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- cs22 -- CustomCodeDoc/change-sets/cs22-fight-tuning.md
--
-- Not a part of the game: measure-fights.sh puts it into a copy of the data. It flies many fights at once, far from everything, and
-- prints tables. A stand-in flies the player's ship with the combat autopilot, as the AI copilot does. The enemies, their pilots and
-- all limits come from the scripts of the game, so a change there shows here without any work.

local Alliances = require 'modules.Alliances.Alliances'
local CombatPilots = require 'modules.CombatPilots.CombatPilots'
local Engine = require 'Engine'
local Event = require 'Event'
local Game = require 'Game'
local Masks = require 'modules.Masks.Masks'
local PirateTypes = require 'modules.PirateTypes.PirateTypes'
local Plan = require 'modules.MeasureFights.Plan' -- written by measure-fights.sh: { rounds, only }
local Practice = require 'modules.AIBridge.Practice'
local Scan = require 'modules.AIBridge.Scan'
local ShipBuilder = require 'modules.MissionUtils.ShipBuilder'
local ShipDef = require 'ShipDef'
local ShipTemplates = require 'modules.MissionUtils.ShipTemplates'
local Space = require 'Space'
local StoryMissions = require 'modules.StoryMissions.StoryMissions'
local Timer = require 'Timer'

local LIMIT_S = 300      -- a fight that is not over by then counts as open
local SHIPS = 330        -- about how many ships fight at the same time
local JUDGES = 60        -- how many pirates look at each ship of the second table

local WILD = { 10, 45 }  -- the threat of those pirates

-- The ships of the player. The starter ship is the one of a new game at Mars
local OURS = {
	starter = { 'coronatrix', { 'laser.pulsecannon_1mw', 'shield.basic_s1', 'shield.basic_s1', 'misc.autopilot', 'sensor.radar', 'hyperspace.hyperdrive_2', 'thruster.default_s1' } },
	better = { 'coronatrix', { 'laser.pulsecannon_2mw', 'shield.basic_s1', 'shield.basic_s1', 'misc.autopilot', 'sensor.radar', 'hyperspace.hyperdrive_2', 'thruster.default_s1' } },
	practice = { 'coronatrix', Practice.PLAYER },
}

local function out(...) print('[MEASURE] ' .. string.format(...)) end

local function between(t) return Engine.rand:Number(t[1], t[2]) end

local function armed(ship) return #ship:GetComponent('EquipSet'):GetInstalledOfType('weapon') > 0 end

-- One pirate as the game makes it. It must have a gun, as the game's scripts ask for too
local function pirate(near, threat, km, pilot, most_hull_t)
	for _ = 1, 40 do
		local ship = ShipBuilder.MakeShipNear(near, ShipTemplates.GenericPirate, between(threat), km, km)
		if armed(ship) and not (most_hull_t and ShipDef[ship.shipId].hullMass > most_hull_t) then
			if pilot then CombatPilots.assign(ship, pilot) end
			ship:SetShieldsPercent(100)
			return ship
		end
		ship:Explode()
	end
	error('no such pirate')
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The fights: who flies for us, and a function that makes the enemies

local cases = {}
local function case(id, ours, them, more)
	if Plan.only and not id:find(Plan.only) then return end
	local c = { id = id, ours = ours, them = them, won = 0, lost = 0, open = 0, hull = 0, seconds = 0, forecast = 0, ships = 1 }
	for k, v in pairs(more or {}) do c[k] = v end
	cases[#cases + 1] = c
end

local raider, scavenger, helper = PirateTypes.types.raider, PirateTypes.types.scavenger, Alliances.helper

local function lone(threat, best)
	return function(us)
		local ship = pirate(us, threat, 6)
		return { best and CombatPilots.atMost(ship, best) or ship }
	end
end
local function raiders(n)
	return function(us)
		local list = {}
		for i = 1, n do list[i] = pirate(us, raider.threat, 8, raider.skill) end
		return list
	end
end

for _, ours in ipairs { 'starter', 'better' } do
	for _, d in ipairs { 'low', 'middle', 'high' } do
		local t = StoryMissions.DANGER[d].threat
		case(string.format('%s, pirate of danger %s, threat %d-%d', ours, d, t[1], t[2]), ours, lone(t, StoryMissions.DANGER[d].best))
	end
	case(ours .. ', pirate where there is no law, threat 45-75', ours, lone { 45, 75 })
	case(ours .. ', pirate where there is no law, threat 75-110', ours, lone { 75, 110 })
	case(ours .. ', scavenger', ours, function(us) return { pirate(us, { 10, 40 }, 6, scavenger.skill, scavenger.most_hull_t) } end, { runs = scavenger })
	for n = 2, 4 do case(string.format('%s, %d raiders', ours, n), ours, raiders(n), { ships = n, half = true }) end
end
for n = helper.count[1], helper.count[2] do case(string.format('starter, 3 raiders, and %d allies', n), 'starter', raiders(3), { ships = 3 + n, half = true, helpers = n }) end
for _, s in ipairs(Practice.scenarios) do
	if not s.masked and not s.toll then -- the same ships as 'scavenger' and 'strong'
		case('practice: ' .. s.name, 'practice', function(us)
			local list = {}
			local pilot = s.pirates and PirateTypes.types[s.pirates].skill or CombatPilots.pick(Practice.PILOT_THREAT)
			for i, ship in ipairs(s.oneOf and { s.oneOf[Engine.rand:Integer(1, #s.oneOf)] } or s.ships) do
				list[i] = Space.SpawnShipNear(ship[1], us, 5, 5)
				Practice.install(list[i], ship[2])
				CombatPilots.assign(list[i], pilot)
				list[i]:SetShieldsPercent(100)
			end
			return list
		end, { ships = s.oneOf and 1 or #s.ships, runs = s.pirates == 'scavenger' and scavenger or nil, half = s.pirates == 'raider', our_hull = s.hull })
	end
end

-- ---------------------------------------------------------------------------------------------------------------------

local fights, queue, side = {}, {}, {}
local anchor, finished

local PILOT = {}
for _, level in ipairs(CombatPilots.levels) do PILOT[level.aim] = level.id end

local function about(ships)
	local words = {}
	for i, s in ipairs(ships) do
		local guns = {}
		for k, gun in ipairs(s:GetComponent('EquipSet'):GetInstalledOfType('weapon')) do guns[k] = gun:GetName() end
		words[i] = string.format('%s with %s, shields %d t, %s', s.shipId, table.concat(guns, ' and '), (s['shield_cap'] or 0) * 10, PILOT[math.floor(s['pilot_aim_error'] * 100 + 0.5) / 100] or '?')
	end
	return table.concat(words, ' + ')
end

local function begin(c)
	local us = Space.SpawnShipNear(OURS[c.ours][1], anchor, 500, 20000)
	Practice.install(us, OURS[c.ours][2])
	us:SetShieldsPercent(100)
	local f = { case = c, us = us, them = c.them(us), helpers = {}, lost = 0 }
	for i = 1, c.helpers or 0 do f.helpers[i] = pirate(us, helper.threat, between(helper.km), helper.pilot) end
	f.sent = #f.them
	f.about = about(f.them)
	side[us] = f
	for _, s in ipairs(f.them) do side[s] = f end
	fights[f] = true
end

local function alive(list)
	local left = {}
	for _, s in ipairs(list) do if s:exists() then left[#left + 1] = s end end
	return left
end

local function aim(ship, targets)
	local best, distance
	for _, t in ipairs(targets) do
		local d = ship:DistanceTo(t)
		if not distance or d < distance then best, distance = t, d end
	end
	if best then ship:AIKill(best) end
end

local function start(f)
	f.started = Game.time
	if Plan.radar then for _, list in ipairs { { f.us }, f.them, f.helpers } do for _, s in ipairs(list) do s:setprop('radar_every', Plan.radar) end end end -- cs46
	if f.case.our_hull then f.us:SetHullPercent(f.case.our_hull) end
	local reports, seen = {}, {}
	for i, s in ipairs(f.them) do reports[i], seen[i] = Scan.report(s, 2, {}, nil), {}; s:AIKill(f.us) end
	f.forecast = (Scan.chance(f.us, reports, seen))
	f.case.forecast = f.case.forecast + f.forecast
	aim(f.us, f.them)
	for _, h in ipairs(f.helpers) do aim(h, f.them) end
	if #f.helpers > 0 then PirateTypes.draw(f.them, f.helpers) end
end

local function finish(f, how)
	local c = f.case
	c[how] = c[how] + 1
	if how == 'won' then c.hull, c.seconds = c.hull + f.us:GetHullPercent(), c.seconds + Game.time - f.started end
	out('DETAIL %s; %s after %d s; forecast %d%%; against %s', c.id, how, Game.time - f.started, 100 * f.forecast, f.about)
	fights[f] = nil
	for _, list in ipairs { { f.us }, f.them, f.helpers } do
		for _, s in ipairs(alive(list)) do side[s] = nil; s:Explode() end
	end
end

local function watch(f)
	if not f.us:exists() then return finish(f, 'lost') end
	local them, t = alive(f.them), f.case.runs
	local gone = f.sent - #them
	if #them == 0 or f.case.half and gone * 2 >= f.sent then return finish(f, 'won') end
	if t then
		local shields = them[1]:GetShieldsPercent()
		if shields and shields < t.shields_left or not shields and them[1]:GetHullPercent() < t.hull_left then return finish(f, 'won') end
	end
	if Game.time - f.started > LIMIT_S then return finish(f, 'open') end
	if gone ~= f.lost then
		f.lost = gone
		aim(f.us, them)
		for _, h in ipairs(alive(f.helpers)) do aim(h, them) end
	end
	for _, s in ipairs(them) do if not s:GetCurrentAICommand() then s:AIKill(f.us) end end
	for i, h in ipairs(f.helpers) do
		if h:exists() and h:GetHullPercent() < helper.leaves then h:Explode(); table.remove(f.helpers, i); break end
	end
end

-- ---------------------------------------------------------------------------------------------------------------------
-- What pirates decide when they see the player. No shot is fired

local function percent(n, of) return math.floor(100 * n / of + 0.5) .. '%' end

-- One row for each hull and mask of this ship
local function judge(ours, scavengers, raids)
	local P = Game.player
	for _, hull in ipairs { 100, 50 } do
		P:SetHullPercent(hull)
		for _, mode in ipairs { 'off', 'lion', 'lamb' } do
			Masks.set(P, mode)
			local attack, leave, come, many = 0, 0, 0, 0
			for _, one in ipairs(scavengers) do
				local win = PirateTypes.judge('scavenger', one, { watch = { since = Game.time - 30, last = Game.time } }) -- it has followed for a while
				if win >= scavenger.strike then attack = attack + 1 elseif win < scavenger.fear then leave = leave + 1 end
			end
			for _, one in ipairs(raids) do
				local n = PirateTypes.judge('raider', one, {})
				if n then come, many = come + 1, many + n end
			end
			out('| %s, hull %d%% | %s | %s | %s | %s | %s | %.1f |', ours, hull, mode, percent(attack, #scavengers), percent(#scavengers - attack - leave, #scavengers), percent(leave, #scavengers),
				percent(come, #raids), many / math.max(come, 1))
		end
	end
	Masks.set(P, 'off')
end

-- Called each second, until it answers true
local todo, scavengers, raids = { 'starter', 'better' }, {}, {}
local wears
local function judges()
	local P = Game.player
	if #raids < JUDGES then
		for _ = 1, 10 do
			scavengers[#scavengers + 1] = pirate(anchor, WILD, 9000, scavenger.skill, scavenger.most_hull_t)
			raids[#raids + 1] = pirate(anchor, WILD, 9000, raider.skill)
		end
		return false
	end
	if not wears then
		wears = todo[1]
		if not wears then return true end
		P:SetShipType('coronatrix')
		Practice.install(P, OURS[wears][2])
		if not Masks.give(P, 'off') then error('the ship has no place for a mask') end
	end
	P:SetShieldsPercent(100)
	if #todo == 2 then
		out('')
		out('| Our ship, full shields | Mask | Scavengers that attack | that wait | that leave | Raids that come | Raiders in each |')
		out('| --- | --- | --- | --- | --- | --- | --- |')
	end
	judge(wears, scavengers, raids)
	table.remove(todo, 1)
	wears = nil
	return false
end

local function report()
	out('| Fight | Won | Lost | Open | Hull after winning | Seconds to win | Forecast |')
	out('| --- | --- | --- | --- | --- | --- | --- |')
	for _, c in ipairs(cases) do
		local n = c.won + c.lost + c.open
		out('| %s | %d%% | %d%% | %d%% | %s | %s | %d%% |', c.id, 100 * c.won / n + 0.5, 100 * c.lost / n + 0.5, 100 * c.open / n + 0.5,
			c.won > 0 and string.format('%d%%', c.hull / c.won) or '-', c.won > 0 and string.format('%d', c.seconds / c.won) or '-', 100 * c.forecast / n)
	end
end

local reported = false
local function update()
	if finished then return end
	if not next(fights) then
		if #queue == 0 then
			if #cases > 0 and not reported then reported = true; report() end
			if Plan.only and not ('decisions'):find(Plan.only) or judges() then finished = true; out('END') end
			return
		end
		local ships = 0
		while #queue > 0 and ships < SHIPS do
			local c = table.remove(queue)
			begin(c)
			ships = ships + 1 + c.ships
		end
		Game.SetTimeAcceleration('1x')
		for f in pairs(fights) do start(f) end
		return out('PROGRESS %d fights to go', #queue)
	end
	for f in pairs(fights) do watch(f) end
end

Event.Register('onShipHit', function(ship, by)
	local f = side[ship]
	if f and f.case.half and by and by:exists() and by ~= f.us and side[by] ~= f then PirateTypes.turnsOn(ship, by) end
end)

Event.Register('onGameStart', function()
	anchor = Space.SpawnShip('coronatrix', 4, 5)
	for _, c in ipairs(cases) do for _ = 1, Plan.rounds do queue[#queue + 1] = c end end
	Timer:CallEvery(1, function()
		local ok, why = pcall(update)
		if not ok then finished = true; out('ERROR %s', why) end
	end)
end)
