-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs08 -- CustomCodeDoc/change-sets/cs08-scan-and-pilots.md
--
-- What the player's ship knows about another ship. M.report is the ONLY place that looks at the other ship itself. Everything
-- else reads the report: values, how sure each one is, and how old. A device that deceives a scanner then changes only this file.

local Equipment = require 'Equipment'
local Game = require 'Game'
local HullConfig = require 'HullConfig'
local Masks = require 'modules.Masks.Masks' -- cs14
local ShipDef = require 'ShipDef'

local M = {}

local SHIELD_T = 10         -- one shield generator holds as much damage as 10 t of hull
local GUN_RANGE = 4000      -- metres. The combat autopilot of the game fires only when it is closer
local SCAN_FRESH_S = 5
local BEAM = 0.45           -- a beam laser does this much of what its numbers promise. Measured (cs08)

-- What the guns do each second, in tons of hull, when every shot hits
local function gunPower(ship)
	local power, names = 0, {}
	for _, gun in ipairs(ship:GetComponent('EquipSet'):GetInstalledOfType('weapon')) do
		local l = gun.laser_stats
		if l then -- a mining cannon hits ships as well
			power = power + l.damage / 1000 / l.rechargeTime * (l.dual == 1 and 2 or 1) * (l.beam == 1 and BEAM or 1)
			names[#names + 1] = gun:GetName()
		end
	end
	return power, names
end

-- What such a ship usually carries, by its type alone: about half of what fits
local function usual(shipId)
	local config, guns, shields = HullConfig.GetHullConfig(shipId), 0, 0
	for _, slot in pairs(config and config.slots or {}) do
		if slot.type:match('^weapon') then guns = guns + 4 * (slot.size or 1)
		elseif slot.type:match('^shield') then shields = shields + SHIELD_T * (slot.size or 1) end
	end
	return math.max(4, guns * 0.6), shields * 0.5
end

-- How many places its type has for guns and for devices such as a mask. Everybody can look that up
local function places(shipId)
	local config, guns, utility = HullConfig.GetHullConfig(shipId), 0, 0
	for _, slot in pairs(config and config.slots or {}) do
		if slot.type:match('^weapon') then guns = guns + 1 elseif slot.type:match('^utility') then utility = utility + 1 end
	end
	return guns, utility
end

-- ---------------------------------------------------------------------------------------------------------------------
-- A mask against a scanner (cs14). The higher number wins, without dice, so that a captain can learn from the result

local CLOSE_M = 1e4
local PATIENT_S = 20
local PAUSE_S = 60      -- a longer pause between two looks, and the watch begins anew
local MASKED = { 'gun_power', 'shield_t', 'shields_percent', 'hull_percent', 'armed', 'guns', 'missiles' }
local DOUBT = 0.5       -- how sure a value is that may be false
local OTHER = 0.3       -- how much a suspected mask counts for the chance of winning. A doubt is no proof, so the mask still helps (cs22)

-- Is this scan deceived? Returns the mode of the mask when it is
local function deceived(ship, level, known, from)
	local now, mode, strength = Game.time, Masks.worn(ship)
	if not known.watch or now - known.watch.last > PAUSE_S then known.watch = { since = now, last = now } end
	known.watch.last = now
	if not mode then
		if known.mask == 'suspected' then known.mask = nil end
		known.open = true
		return nil
	end
	-- a ship that was scanned without its mask cannot put one on afterwards
	if known.mask == 'seen' or known.open then known.mask = 'seen'; return nil end
	local look = level + (from and from:DistanceTo(ship) < CLOSE_M and 1 or 0) + (now - known.watch.since >= PATIENT_S and 1 or 0)
	local mask = look > strength and 'seen' or (look == strength or known.mask == 'suspected') and 'suspected' or nil
	if mask ~= known.mask then
		known.mask = mask
		for _, field in ipairs(MASKED) do if known[field] then known[field].sure = 0 end end
	end
	return mask ~= 'seen' and mode or nil
end

-- known: what earlier looks have found, kept by the caller for each ship. level: 0 no scanner, 1 target scanner, 2 the advanced one
-- from: the ship that looks. Without it the look counts as one from far away
function M.report(ship, level, known, from)
	local now = Game.time
	local function learn(field, value, sure)
		local old = known[field]
		-- a worse look never replaces a better one
		if not old or sure >= old.sure then known[field] = { value = value, sure = sure, at = now } end
	end
	if not known.type then
		local def = ShipDef[ship.shipId]
		local guns, shields = usual(ship.shipId)
		learn('name', ship.label, 0.95)
		learn('type', ship.shipId, 0.95)
		learn('hull_t', def.hullMass, 0.9)
		learn('size_m', ship:GetPhysicalRadius(), 0.95)
		learn('turn_s', ship:GetTurnTime(), 0.6) -- FORK: cs16. Its size and its thrusters are in plain view, its load is not
		learn('gun_power', guns, 0.3)
		learn('shield_t', shields, 0.3)
		learn('hull_percent', 100, 0.3)
		learn('shields_percent', 100, 0.3)
	end
	if level >= 1 then
		local power, names = gunPower(ship)
		local is = { hull = ship:GetHullPercent(), shields = ship:GetShieldsPercent(), shield_t = (ship['shield_cap'] or 0) * SHIELD_T, power = power, guns = names,
			missiles = #ship:GetComponent('EquipSet'):GetInstalledOfType('missile') }
		local mode, says = deceived(ship, level, known, from), is
		if mode then
			local guns, shields = usual(ship.shipId)
			if mode == 'lion' then
				local twice = {}
				for _ = 1, 2 do for _, n in ipairs(names) do twice[#twice + 1] = n end end
				if #twice == 0 then twice[1] = Equipment.Get('laser.pulsecannon_2mw'):GetName() end
				says = { hull = 100, shields = 100, shield_t = math.max(2 * is.shield_t, 2 * shields, SHIELD_T), power = math.max(2 * power, guns), guns = twice, missiles = is.missiles }
			else
				says = { hull = is.hull, shields = nil, shield_t = 0, power = 0, guns = {}, missiles = 0 }
			end
			known.fooled = mode
		end
		known.is = is -- only for M.truth
		local sure, exact = known.mask == 'suspected' and DOUBT or 0.9, known.mask == 'suspected' and DOUBT or 0.95
		learn('hull_percent', says.hull, exact)
		learn('shields_percent', says.shields or 0, exact)
		learn('armed', says.power > 0, sure)
		learn('mass_t', ship.staticMass, 0.95)
		learn('turn_s', ship:GetTurnTime(), 0.9) -- cs16
		if not says.shields then learn('shield_t', 0, sure) elseif known.shield_t.sure == 0 then known.shield_t = { value = select(2, usual(ship.shipId)), sure = 0.3, at = now } end
		-- cs22: a lion shines so brightly that even a simple scanner takes it for something big
		if mode == 'lion' and level < 2 then
			known.gun_power, known.shield_t = { value = says.power, sure = 0.35, at = now }, { value = says.shield_t, sure = 0.35, at = now }
			known.bright = true
		elseif known.bright then -- the mask went off, or was seen through
			known.bright, known.gun_power.sure, known.shield_t.sure = nil, 0, 0
		end
		if says.power == 0 then learn('gun_power', 0, sure) elseif known.gun_power.sure == 0 then known.gun_power = { value = (usual(ship.shipId)), sure = 0.3, at = now } end
		if level >= 2 then
			learn('gun_power', says.power, sure)
			learn('guns', says.guns, sure)
			learn('shield_t', says.shield_t, sure)
			learn('missiles', says.missiles, sure)
		end
	end
	return known
end

-- After a fight: what a mask had hidden, in one sentence, or nil when nobody was fooled. Never call it before the fight is over
function M.truth(known)
	if not known.fooled or not known.is then return nil end
	local is, lion = known.is, known.fooled == 'lion'
	known.fooled = nil
	return string.format('%s wore a mask that made it look %s. It really had %s, and %s', known.name.value, lion and 'stronger' or 'weaker',
		#is.guns > 0 and table.concat(is.guns, ' and ') or 'no gun', is.shield_t > 0 and 'shields worth ' .. is.shield_t .. ' t of hull' or 'no shield')
end

-- The report in few words for the AI
function M.show(known)
	local out, least = {}, 1
	local function put(name, field, digits)
		local k = known[field]
		if not k then return end
		local v = k.value
		if type(v) == 'number' then local m = 10 ^ (digits or 0); v = math.floor(v * m + 0.5) / m end
		out[name] = { value = v, sure_percent = math.floor(k.sure * 100 + 0.5) }
		if Game.time - k.at > SCAN_FRESH_S and k.sure > 0.3 and (field == 'hull_percent' or field == 'shields_percent') then
			out[name].age_s = math.floor(Game.time - k.at)
		end
		least = math.min(least, k.sure)
	end
	put('type', 'type'); put('mass_t', 'mass_t'); put('hull_t', 'hull_t'); put('hull_percent', 'hull_percent'); put('shield_t', 'shield_t')
	put('shields_percent', 'shields_percent'); put('armed', 'armed'); put('guns', 'guns')
	put('gun_power_t_per_s', 'gun_power', 1); put('missiles', 'missiles'); put('turn_around_s', 'turn_s', 1)
	-- facts about the type, for a captain who compares them with the report
	out.places_of_this_type = { guns = 0, utility = 0 }
	out.places_of_this_type.guns, out.places_of_this_type.utility = places(known.type.value)
	if known.mask == 'seen' then out.mask = 'it wears a mask, and we see through it: these values are true'
	elseif known.mask == 'suspected' then out.mask = 'something does not add up: a mask may hide the true hull, shields and guns. Closer than 10 km and 20 seconds of watching help' end
	return out, least
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The pilot. No sensor shows how good they are. It is guessed from how often they hit, and before that from the type of ship
-- and from the pilots met earlier.

-- Before anything is seen: about what the pilots of small and of large ships are like
local LEVELS = { 'beginner', 'regular', 'veteran', 'ace' }
M.PRIOR = { 0.40, 0.39, 0.16, 0.05 }
-- Seconds in which a hit is felt, of all seconds within gun range. Measured (cs08)
M.HIT_RATE = { 0.11, 0.45, 0.72, 0.82 }
M.LOOSE = 6  -- hits come in rows, so this many seconds count as one look

-- seen: { near = seconds within gun range, hit = how many of them had a hit }
function M.pilot(seen)
	local sum, p = 0, {}
	for i in ipairs(LEVELS) do
		local r, n, k = M.HIT_RATE[i], (seen and seen.near or 0) / M.LOOSE, (seen and seen.hit or 0) / M.LOOSE
		p[i] = M.PRIOR[i] * r ^ k * (1 - r) ^ math.max(n - k, 0)
		sum = sum + p[i]
	end
	local best = 1
	for i in ipairs(p) do p[i] = p[i] / sum; if p[i] > p[best] then best = i end end
	return p, LEVELS[best], p[best]
end

-- What the player's own scanner shows of a ship. AIBridge.lua sets it, so that the screen and the AI read one report
M.look = function(ship) end

function M.inGunRange(d) return d < GUN_RANGE end

-- ---------------------------------------------------------------------------------------------------------------------
-- The chance of winning. Two groups wear each other down: how long the player needs for each enemy, and what all that are left
-- do in that time. The numbers were fitted to duels of the game's own combat autopilot (cs08), which also flies for the AI.

M.FIT = { pilot = { 0.22, 0.93, 1.45, 3.0 }, size = 1.05, steep = 2.1, base = 0.2 }
-- FORK: cs16 -- CustomCodeDoc/change-sets/cs16-ship-turning.md -- a ship that turns this much faster gets behind the other one, which then hits
-- half as often. Beginners do not know how. The first number is TURNS_FASTER in src/ShipAICmd.cpp
M.NIMBLE = { ratio = 1.3, hits = 0.5 }

local function hits(shooter, target, targetKnows)
	if targetKnows and shooter.turn and target.turn and shooter.turn > M.NIMBLE.ratio * target.turn then return M.NIMBLE.hits end
	return 1
end

local function winWith(me, enemies, level)
	local order = {}
	for i, e in ipairs(enemies) do order[i] = e end
	table.sort(order, function(a, b) return a.hp < b.hp end)
	local clock, loss = 0, 0
	for _, e in ipairs(order) do
		clock = clock + e.hp / (me.power * hits(me, e, level > 1) * (e.size / 11) ^ M.FIT.size)
		loss = loss + clock * e.power * hits(e, me, true) * M.FIT.pilot[level] * (me.size / 11) ^ M.FIT.size
	end
	if loss <= 0 then return 1 end
	return 1 / (1 + math.exp(-(M.FIT.base + M.FIT.steep * math.log(math.max(me.hp, 0.1) / loss))))
end

-- known: a list of reports, seen: what each pilot has shown, in the same order. Returns the chance, and its range
-- count: for a pirate who asks how a group of ships like its own would do
function M.chance(ship, reports, seen, count)
	local me = { hp = ShipDef[ship.shipId].hullMass * ship:GetHullPercent() / 100 + (ship['shield_cap'] or 0) * SHIELD_T * (ship:GetShieldsPercent() or 0) / 100,
		power = gunPower(ship), size = ship:GetPhysicalRadius(), turn = ship:GetTurnTime() }
	if count and count > 1 then -- they fire together at first, and fewer of them later
		me.hp, me.power = me.hp * count, me.power * (count + 1) / 2
	end
	if me.power <= 0 then return 0, 0, 0 end
	local enemies, sure, p, doubt = {}, 1, { 0, 0, 0, 0 }, false
	for i, k in ipairs(reports) do
		enemies[i] = { hp = math.max(0.5, k.hull_t.value * k.hull_percent.value / 100 + k.shield_t.value * k.shields_percent.value / 100),
			power = k.gun_power.value, size = k.size_m.value, turn = k.turn_s and k.turn_s.value }
		if k.mask == 'suspected' then -- the other way round it would be a ship of its type that is much stronger, or much weaker, than reported
			local guns, shields = usual(k.type.value)
			local weak = k.gun_power.value < guns
			enemies[i].other = { hp = k.hull_t.value + (weak and 1.5 * shields or 0), power = guns * (weak and 1.5 or 0.5), size = k.size_m.value, turn = enemies[i].turn }
		end
		sure = math.min(sure, k.gun_power.sure, k.shield_t.sure)
		doubt = doubt or k.mask == 'suspected'
		for level, x in ipairs((M.pilot(seen[i]))) do p[level] = p[level] + x / #reports end
	end
	-- What is only known from the type of ship may be off by this much, both ways. Each case counts by how likely it is
	local off, cases, sum = 1 + (1 - sure) * 0.6, {}, 0
	for level, weight in ipairs(p) do
		for _, way in ipairs(doubt and { { 1, 1 - OTHER }, { 1, OTHER, true } } or { { off, 0.25 }, { 1, 0.5 }, { 1 / off, 0.25 } }) do
			local seenAs = {}
			for i, e in ipairs(enemies) do e = way[3] and e.other or e; seenAs[i] = { hp = e.hp * way[1], power = e.power * way[1], size = e.size, turn = e.turn } end
			local win = winWith(me, seenAs, level)
			cases[#cases + 1] = { win, weight * way[2] }
			sum = sum + win * weight * way[2]
		end
	end
	-- the range leaves out the unlikely fifth at each end
	table.sort(cases, function(a, b) return a[1] < b[1] end)
	local low, high, passed = nil, nil, 0
	for _, c in ipairs(cases) do
		passed = passed + c[2]
		if not low and passed >= 0.2 then low = c[1] end
		if not high and passed >= 0.8 then high = c[1] end
	end
	return sum, math.min(low or sum, sum), math.max(high or sum, sum)
end

return M

--====================================================================================\
-- Change Log (oldest first; add new entries at the end)
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
-- 2026-12-26 - cs08: First version: what the ship knows about another ship, and the chance of winning.
-- 2026-12-28 - cs14: A mask can deceive a scan.
-- 2026-12-28 - cs16: A scan tells how fast a ship turns, and the chance of winning counts it.
-- 2026-12-28 - cs22: A mining cannon counts as a gun, and a ship that poses as stronger is seen as strong.
--------------------------------------------------------------------------------------/
