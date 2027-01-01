-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs93 -- CustomCodeDoc/change-sets/cs93-split-ai-bridge.md
--
-- Fights: attack, run, the standing order, ECM, what pirates want, and the mask. The fight itself is the game's combat autopilot.

local Character = require 'Character'
local Format = require 'Format'
local Game = require 'Game'
local Lang = require 'Lang'
local Space = require 'Space'
local Practice = require 'modules.AIBridge.Practice'
local Scan = require 'modules.AIBridge.Scan'
local Stars = require 'modules.AIBridge.Stars'
local Alliances = require 'modules.Alliances.Alliances'
local LogBook = require 'modules.LogBook.LogBook'
local Masks = require 'modules.Masks.Masks'
local PirateTypes = require 'modules.PirateTypes.PirateTypes'
local Standing = require 'modules.Standing.Standing'
local TollTakers = require 'modules.TollTakers.TollTakers'
local Json = require 'modules.AIBridge.Json'
local State = require 'modules.AIBridge.State'
local Look = require 'modules.AIBridge.Look'
local Permission = require 'modules.AIBridge.Permission'
local Program = require 'modules.AIBridge.Program'

local array = Json.array
local S, chatLine, event, round, km = State.S, State.chatLine, State.event, State.round, State.km
local handleOf, places, programInfo, RADAR_RANGE = Look.handleOf, Look.places, Look.programInfo, Look.RADAR_RANGE
local EYE_RANGE, hasRadar, shipHandle, scannerLevel = Look.EYE_RANGE, Look.hasRadar, Look.shipHandle, Look.scannerLevel
local look, contacts, findShip, stationNear = Look.look, Look.contacts, Look.findShip, Look.stationNear
local purse, fullAutonomy, mayFly, riskier = Permission.purse, Permission.fullAutonomy, Permission.mayFly, Permission.riskier
local ask = Permission.ask
local finish, stopProgram, jump, fly = Program.finish, Program.stopProgram, Program.jump, Program.fly

-- Runs in every frame while the AI may fly: ECM is of use only in the seconds before a missile hits.
-- It reaches 4 km, and the chance to stop a missile grows as the missile comes nearer. So the first try comes when there is just time for a second one.
local ECM_RANGE = 4000

local function defend()
	local P = Game.player
	if not P:GetAlertState() or (P["ecm_power_cap"] or 0) <= 0 then return end
	for _, m in ipairs(Space.GetBodiesNear(P, ECM_RANGE, 'Missile')) do
		local away = P:GetPositionRelTo(m)
		local distance = away:length()
		local closing = -away:dot(P:GetVelocityRelTo(m)) / math.max(distance, 1)
		if closing > 0 and distance / closing < (P["ecm_recharge_cap"] or 0) + 1 then -- the player's own missiles fly away
			if not stationNear() and P:UseECM() then event(string.format('ECM used against a missile, %g km away', km(distance))) end
			return
		end
	end
end

-- Away by a jump: the drive needs some seconds, a flight to a station can take hours (cs10)
local function jumpAway()
	local to = Stars.refuge()
	if not to then error('no star with a station is in reach of the hyperdrive now. Nothing was done.', 0) end
	local out = jump({ target = to })
	event('the ship jumps away', 'the ship runs')
	return out
end

-- Away from here, to the nearest station: that is where pirates give up
local function escape()
	local best, distance
	for _, b in ipairs(places()) do
		if b:IsStation() and (not distance or Game.player:DistanceTo(b) < distance) then best, distance = b, Game.player:DistanceTo(b) end
	end
	if not best then error('there is no station in this system to run to. Use pioneer_fly to get away. Nothing was done.', 0) end
	local out = fly({ action = 'dock', target = handleOf(best) })
	event('the ship runs to ' .. best.label, 'the ship runs')
	return out
end

-- One of several is beaten: the standing order holds for the next one too
local function nextAttacker()
	local best, distance
	for s in pairs(S.attackers) do
		local d = s:exists() and Game.player:DistanceTo(s)
		if d and d < RADAR_RANGE and (not distance or d < distance) then best, distance = s, d end
	end
	S.react = best
end

-- The fight itself is the game's combat autopilot, the one of the pirates. Only its limits are checked here.
local function updateFight(p)
	local P = Game.player
	p.frames = p.frames + 1
	if p.destroyed or p.done then finish('reached', 'the other ship is destroyed'); return nextAttacker() end
	if P:GetHullPercent() < p.limit then
		finish('stopped', string.format('the hull is below %d%%, so the ship runs', p.limit))
		return escape()
	end
	if p.frames > 5 and not P:GetCurrentAICommand() and not Game.paused then
		finish('stopped', 'the autopilot was switched off in the game')
	end
end

-- Defense needs no question. An attack on somebody who has done nothing, on the police, or near a station does.
local function needsYes(target)
	local band = Standing.of(target)
	if band and Alliances.with(band) then return 'it belongs to ' .. Standing.name(band) .. ', and this breaks our deal with them' end -- cs18
	if not S.attackers[target] then return 'it has not attacked us' end
	if target.label == (Game.system.faction.policeName or Lang.GetResource('ui-core').POLICE) then return 'it is the police' end
	if stationNear() then return 'weapons near a station are a crime' end
end

local function attack(target, limit)
	local P = Game.player
	if P:GetFlightState() ~= 'FLYING' then error('the ship is not in open space', 0) end
	if not target:exists() then error('that ship is gone', 0) end
	local replaced = S.program and S.program.label
	if S.program then stopProgram('replaced by a fight') end
	Game.SetTimeAcceleration('1x')
	P:SetCombatTarget(target)
	P:SetFlightControlState('CONTROL_AUTOPILOT')
	P:AIKill(target)
	S.program = { action = 'attack', target = target, targetInfo = { handle = shipHandle(target), name = target.label, kind = 'ship' },
		label = 'Fight with ' .. target.label, state = 'fighting', frames = 0, limit = limit }
	chatLine('note', S.program.label .. ' started')
	return { started = programInfo(S.program), replaced = replaced }
end

-- The standing order: what the ship does by itself in the moment of the first hit. A fight can be over before an AI has answered.
local function react(by)
	if not S.allowed or S.orders.if_attacked == 'report' or not by:exists() or Game.player:GetFlightState() ~= 'FLYING' then return end
	if S.program and (S.program.action == 'attack' or S.program.action == 'jump') then return end
	local P = Game.player
	local armed = #P:GetComponent('EquipSet'):GetInstalledOfType('weapon') > 0
	local ok, why = pcall(function()
		if (P["autopilot_cap"] or 0) < 1 then error('this ship has no autopilot', 0) end
		if S.orders.if_attacked == 'attack' and armed and P:GetHullPercent() >= S.orders.run_below_hull and not needsYes(by) then
			attack(by, S.orders.run_below_hull)
			event('standing order: the ship fights ' .. by.label, 'the ship was attacked')
		elseif S.orders.if_attacked == 'jump' then
			-- no hyperdrive, no fuel for it, or no star in reach: then to a station
			if not pcall(jumpAway) then escape() end
		else
			escape()
		end
	end)
	if not ok then event('the standing order could not be carried out: ' .. tostring(why), 'the ship was attacked') end
end

-- In every frame, before the program goes on
local function update()
	if S.react then local by = S.react; S.react = nil; react(by) end
	if S.allowed then defend() end
end

-- Pays a toll taker. Cargo that the AI has bought by itself it may drop by itself, all other cargo is the player's
local function dropAll(all)
	local own, names, mission = true, {}, false
	for i, g in ipairs(all.goods) do
		names[i] = g.tons .. ' t of ' .. g.name
		own = own and (purse.bought[g.id] or 0) >= g.tons
		for _, m in pairs(Character.persistent.player.missions) do if m.cargotype and m.cargotype.name == g.id then mission = true end end
	end
	local function drop()
		if not PirateTypes.demand() then error('the pirates do not want it any more', 0) end
		for _, g in ipairs(PirateTypes.pay().goods) do if purse.bought[g.id] then purse.bought[g.id] = math.max(0, purse.bought[g.id] - g.tons) end end
		return 'the cargo is out'
	end
	if Practice.active or own and not mission then
		drop()
		return { dropped_t = all.tons, goods = 'everything' }
	end
	return ask('Drop the whole cargo for the pirates: ' .. table.concat(names, ', ') .. (mission and '. Some of it belongs to a mission, which then fails' or ''), drop)
end

local function dropCargo()
	local all = PirateTypes.demand() -- cs12
	if all then return dropAll(all) end
	local d = TollTakers.demand()
	if not d then error('nobody demands cargo now. Nothing was done.', 0) end
	local mission
	for _, m in pairs(Character.persistent.player.missions) do if m.cargotype and m.cargotype.name == d.id then mission = m end end
	local function drop()
		local now = TollTakers.demand()
		if not now or now.ship ~= d.ship then error('the pirate does not wait for it any more', 0) end
		TollTakers.pay()
		if purse.bought[d.id] then purse.bought[d.id] = math.max(0, purse.bought[d.id] - d.tons) end
		return 'the cargo is out'
	end
	if Practice.active or not mission and (purse.bought[d.id] or 0) >= d.tons then
		drop()
		return { dropped_t = d.tons, goods = d.id }
	end
	local out = ask(string.format('Drop %d t of %s for the pirate%s', d.tons, d.goods, mission and '. It belongs to a mission, which then fails' or ''), drop)
	out.seconds_left = d.seconds_left
	return out
end

-- A lamb invites an attack, so the player decides about it (cs14)
local function setMask(mode)
	local P = Game.player
	if mode ~= 'off' and mode ~= 'lion' and mode ~= 'lamb' then error("'mask' must be off, lion or lamb. Nothing was done.", 0) end
	if not Masks.has(P) then error('this ship has no mask. Some stations sell one, and it needs a utility place. Nothing was done.', 0) end
	local function put()
		if not Masks.has(P) then error('the mask is gone', 0) end
		Masks.set(P, mode)
		chatLine('note', ({ off = 'The mask is off', lion = 'The mask makes us look stronger. Our shields fill at half speed', lamb = 'The mask makes us look weak' })[mode])
	end
	if mode == 'lamb' and not Practice.active then return ask('Look weak to scanners (mask: lamb). Pirates may come', put) end
	put()
	return { mask = mode }
end

local function fight(a)
	mayFly()
	if a.action == 'mask' then return setMask(a.mask) end
	if a.action == 'drop_cargo' then return dropCargo() end
	if a.action == 'standing_order' then
		if a.if_attacked ~= 'attack' and a.if_attacked ~= 'escape' and a.if_attacked ~= 'jump' and a.if_attacked ~= 'report' then
			error("'if_attacked' must be attack, escape, jump or report. Nothing was done.", 0)
		end
		local order = { if_attacked = a.if_attacked, run_below_hull = math.max(0, math.min(a.run_below_hull or 40, 95)) }
		local words = 'If we are attacked: ' .. ({ attack = 'fight, and run below ' .. order.run_below_hull .. '% hull', escape = 'run', jump = 'jump to another star', report = 'do nothing, only tell the AI' })[a.if_attacked]
		if riskier(order) and not fullAutonomy() then -- in full autonomy it holds only as long as that does (cs36)
			local out = ask(words, function() mayFly(); S.orders, S.agreed = order, order end)
			out.standing_order_until_then = S.orders
			return out
		end
		S.orders = order
		chatLine('note', words)
		return { standing_order = S.orders }
	end
	local P = Game.player
	if (P["autopilot_cap"] or 0) < 1 then error('this ship has no autopilot. Nothing was done.', 0) end
	if a.action == 'escape' then return escape() end
	if a.action == 'jump_away' then return jumpAway() end
	if a.action ~= 'attack' or not a.target then error("'attack' with a target, 'escape', 'jump_away' or 'drop_cargo'. Nothing was done.", 0) end
	local limit = a.run_below_hull or 40
	if limit < 0 or limit > 95 then error("'run_below_hull' is from 0 to 95. Nothing was done.", 0) end
	local target = findShip(a.target)
	-- cs37: a handle can now come from far away. As before, a fight is only with a ship that is, or once was, near enough to look at
	if not S.known[target] and not S.attackers[target] and P:DistanceTo(target) >= (hasRadar() and RADAR_RANGE or EYE_RANGE) then
		error('that ship is too far away for a fight. Nothing was done.', 0)
	end
	if #P:GetComponent('EquipSet'):GetInstalledOfType('weapon') == 0 then error('this ship has no laser. Escape, or dock. Nothing was done.', 0) end
	if P:GetFlightState() ~= 'FLYING' then error('the ship is not in open space. Nothing was done.', 0) end
	if P:GetHullPercent() < limit then error('the hull is already below that limit. Nothing was done.', 0) end
	local why = needsYes(target)
	-- an attacker is fought at once, but not longer than the player knows
	if not why and not Practice.active and limit < S.agreed.run_below_hull then why = 'and run only below ' .. limit .. '% hull' end
	if not why then return attack(target, limit) end
	return ask('Attack ' .. target.label .. ' (' .. why .. ')', function() mayFly(); attack(target, limit) end)
end

-- Knowing the enemy: a scan, a guess of the pilot, the chance of winning, and a log of the fights in the saved game

local fightLog = {}  -- the last fights of this pilot, saved with the game
local LOG_KEPT = 30

local function percent(x) return round(math.max(0.02, math.min(x, 0.98)) * 100) end

-- When a fight or a ship ends, the log keeps what the pilot seemed to be
local function notePilot(ship)
	local seen = S.shown[ship]
	if not seen or not seen.entry then return end
	local _, level, sure = Scan.pilot(seen)
	seen.entry.pilot, seen.entry.sure_percent = level, percent(sure)
	local truth = S.known[ship] and Scan.truth(S.known[ship]) -- cs14
	if truth then event(truth); chatLine('note', truth) end
end

local function endFight(lost) -- cs29: 'lost' when the player's ship was destroyed
	local f, P = S.fight, Game.player
	if not f then return end
	S.fight = nil
	for s in pairs(S.attackers) do notePilot(s) end
	local entry = { date = Format.Date(f.at), seconds = round(Game.time - f.started), hull_lost_percent = math.max(0, round(f.hull - P:GetHullPercent())),
		enemies = f.enemies, result = lost or f.destroyed == #f.enemies and 'won' or f.destroyed > 0 and 'got away, some destroyed' or 'got away' }
	table.insert(fightLog, entry)
	while #fightLog > LOG_KEPT do table.remove(fightLog, 1) end
	LogBook.fight(f.enemies, f.destroyed, entry.hull_lost_percent, lost) -- cs19
end

-- Every second: how well does each attacker hit?
local lastWatch = 0
local function watchFight()
	if Game.time - lastWatch < 1 and Game.time >= lastWatch then return end
	lastWatch = Game.time
	local P, near = Game.player, false
	for s in pairs(S.attackers) do
		if s:exists() then
			local d, seen = P:DistanceTo(s), S.shown[s]
			near = near or d < RADAR_RANGE
			if Scan.inGunRange(d) and P:GetFlightState() == 'FLYING' then
				seen.near = seen.near + 1
				if seen.now then seen.hit = seen.hit + 1 end
			end
			seen.now = nil
		end
	end
	if S.fight and (not near or P:GetDockedWith()) then endFight() end
end

local function noteAttacker(by)
	S.shown[by] = { near = 0, hit = 0 }
	S.fight = S.fight or { at = Game.time, started = Game.time, hull = LogBook.hullBefore(), enemies = {}, destroyed = 0 }
	local e = { name = by.label, type = look(by).type.value }
	S.fight.enemies[#S.fight.enemies + 1] = e
	S.shown[by].entry = e
end

local function metBefore(name)
	for i = #fightLog, 1, -1 do
		for _, e in ipairs(fightLog[i].enemies) do
			if e.name == name then return { date = fightLog[i].date, result = fightLog[i].result, pilot = e.pilot } end
		end
	end
end

local function scan(a)
	local P, targets = Game.player, {}
	if a.log then
		local out = array()
		for i = #fightLog, math.max(1, #fightLog - 9), -1 do
			local f = fightLog[i]
			out[#out + 1] = { date = f.date, seconds = f.seconds, hull_lost_percent = f.hull_lost_percent, result = f.result, enemies = array({ table.unpack(f.enemies) }) }
		end
		return { last_fights = out, fights = #fightLog }
	end
	if a.target then targets[1] = findShip(a.target) else
		for s in pairs(S.attackers) do if s:exists() and P:DistanceTo(s) < RADAR_RANGE then targets[#targets + 1] = s end end
		if #targets == 0 then
			local near = contacts()
			for _, c in ipairs(near) do targets[#targets + 1] = c.flight_state == 'FLYING' and findShip(c.handle) or nil end
		end
	end
	if #targets == 0 then return { ships = array(), note = 'no ship is near enough to scan. pioneer_radar shows those farther away' } end
	local ships, reports, seen, range = array(), {}, {}, hasRadar() and RADAR_RANGE or EYE_RANGE
	for i, s in ipairs(targets) do
		-- out of reach, only what was found before counts
		local known = P:DistanceTo(s) < range and look(s) or S.known[s]
		if not known then error(string.format('that ship is too far away to scan: %g km, and a scan reaches %g km. Nothing was done.', km(P:DistanceTo(s)), km(range)), 0) end
		reports[i], seen[i] = known, S.shown[s] or {}
		S.met[s] = true
		local all, level, sure = Scan.pilot(seen[i])
		ships[i] = { ship = shipHandle(s), name = known.name.value, distance_km = km(P:DistanceTo(s)), scan = Scan.show(known),
			pilot_guess = { level = level, sure_percent = percent(sure), beginner_regular_veteran_ace_percent = array { round(all[1] * 100), round(all[2] * 100),
				round(all[3] * 100), round(all[4] * 100) }, seen_fighting_s = seen[i].near or 0 }, met_before = metBefore(known.name.value) }
	end
	local out, chance, low, high = { ships = ships }, Scan.chance(P, reports, seen)
	out.chance_to_win = { percent = percent(chance), from = percent(low), to = percent(high), against = #targets == 1 and 'this ship' or ('all ' .. #targets .. ' together') }
	out.scanner = ({ [0] = 'none: hull, guns and shields are guessed from the type of ship', 'target scanner: hull and shields are measured, guns are guessed',
		'advanced target scanner' })[math.min(scannerLevel(), 2)]
	return out
end

-- The log is saved with the game: AIBridge.lua does that
local function getLog() return fightLog end
local function setLog(log) fightLog = log end

Program.updateFight, Program.nextAttacker = updateFight, nextAttacker

return {
	update = update, fight = fight, scan = scan, watchFight = watchFight, noteAttacker = noteAttacker, notePilot = notePilot,
	endFight = endFight, getLog = getLog, setLog = setLog,
}

-- Change log (oldest first)
-- 2027-01-01 - cs93: First version. The code comes from AIBridge.lua, and does the same as before (B-333).
