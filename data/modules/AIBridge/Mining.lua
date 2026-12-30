-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs32 -- CustomCodeDoc/change-sets/cs32-ai-mining.md
--
-- Mining an asteroid: what to do next, and when to stop. The flying is in two commands of the game, which know nothing of this:
-- Ship:AIShootGround(asteroid) fires once at the ground below, Ship:AICatch(piece) flies gently into a piece, so that the scoop takes it,
-- and Ship:AIBreak(rock) shoots a big rock into smaller ones (cs52).

local Commodities = require 'Commodities'
local Game = require 'Game'
local Rocks = require 'Rocks' -- cs52
local Sites = require 'modules.AIBridge.Sites' -- cs61
local Space = require 'Space'

local Mining = {}

local REACH = 10e3       -- metres: a piece farther away is not worth the fuel
local PATIENCE_S = 120   -- after so many seconds of game time a piece is given up
local LONE_S = 900       -- the same for one piece that the AI has chosen, which can be far away
local DRY_SHOTS = 6      -- so many shots without a piece in a row, and something is wrong
local CLEAN_REACH = 2e3  -- cs52: metres. Rubbish farther away stays, because the flight there costs more time than it is worth
local CLEAN_S = 45       -- so many seconds for one piece of rubbish
local LAST_CLEAN_S = 180 -- and so many for all that is left when the hold is full
local LAW = 60e3         -- metres to a station: weapons are a crime within 50 km
Mining.STOP_FUEL = 25    -- percent. AICmdFlyTo keeps a quarter back too

local function hold() return Game.player:GetComponent('CargoManager') end

function Mining.isAsteroid(body)
	local sbody = body:GetSystemBody()
	return sbody ~= nil and sbody.type == 'PLANET_ASTEROID'
end

-- Weapons near a station are a crime
local function stationNear(body)
	for _, s in ipairs(Space.GetBodies('SpaceStation')) do
		if body:DistanceTo(s) < LAW + (body == Game.player and 0 or body:GetPhysicalRadius()) then return s.label end
	end
end

-- Why this ship cannot mine there now, or nil
function Mining.why(body)
	local P = Game.player
	if not Mining.isAsteroid(body) then return body.label .. " is not an asteroid. Only the ground of an asteroid breaks: look for 'asteroid' in pioneer_nearby" end
	if #P:GetComponent('EquipSet'):GetInstalledOfType('weapon.mining') == 0 then return "this ship has no mining cannon. Some stations sell one, and it takes the place of a laser of size 2 or 4" end
	if (P['cargo_scoop_cap'] or 0) == 0 then return 'this ship has no cargo scoop, so it cannot catch the pieces. Some stations sell one' end
	if hold():GetFreeSpace() < 1 then return 'the hold is full' end
	if P.fuel <= Mining.STOP_FUEL then return string.format('there is only %d%% fuel, and mining stops at %d%%', math.floor(P.fuel), Mining.STOP_FUEL) end
	local station = stationNear(body)
	if station then return body.label .. ' is too near to ' .. station .. ', where weapons are a crime. Choose another asteroid' end
end

-- cs52: "metal_ore, precious_metals" as a set, or nil for all but rubbish. The second value says what is wrong
function Mining.kinds(text)
	if not text then return end
	local set = {}
	for part in text:gmatch('[^,]+') do -- cs61: "precious metals" is the same as "precious_metals"
		local name = part:lower():match('^%s*(.-)%s*$'):gsub('%s+', '_')
		if not Commodities[name] then return nil, "there are no goods '" .. name .. "'. Mining gives metal_ore, carbon_ore, precious_metals, metal_alloys and rubbish" end
		set[name] = true
	end
	if next(set) then return set end
end

function Mining.start(p)
	p.mined = p.mined or { tons = 0, goods = {}, shots = 0, missed = 0, broken = 0, rubbish_left = 0, other_goods_left = 0, cleaning_shots = 0, cleaned_t = 0 }
	p.left, p.dry, p.piece = {}, 0, nil
	p.turn = p.floating == false and 'best' or Sites.turn(p.target, p.keep) -- cs61
	Sites.start(p.target, p.turn)
	Mining.site(p)
	Game.player:AIShootGround(p.target)
end

-- cs61: the tons that the ship left at this asteroid, or nil
function Mining.floating(body)
	local tons = Sites.floating(body)
	return tons > 0 and tons or nil
end

-- cs61: for the AI: whose turn it is, and what still floats there
function Mining.site(p)
	local tons, worth, goods = Sites.floating(p.target)
	p.mined.turn = p.keep and (p.turn == 'ore' and 'the ore that floats here' or 'only what you keep') or nil
	p.mined.floating = tons > 0 and { tons = tons, worth_about = math.floor(worth), goods = goods } or nil
end

local function shoot(p)
	p.piece, p.step, p.done = nil, 'shooting', nil
	Game.player:SetFlightControlState('CONTROL_AUTOPILOT')
	Game.player:AIShootGround(p.target)
end

-- After the mining the bow may point at the ground, a few seconds above it, so the ship must not hold its speed but stop
function Mining.hover()
	local P = Game.player
	P:SetFlightControlState('CONTROL_FIXSPEED')
	P:ChangeCruiseSpeed(-P:GetCruiseSpeed())
	return true
end

-- cs52: is this kind worth catching? A piece whose kind the ship does not know (Rocks.kindOf) is worth a look
local function wanted(p, piece)
	local kind = Rocks.kindOf(piece)
	if not kind then return true end
	if p.keep and p.turn ~= 'ore' then return p.keep[kind.name] == true end -- cs61: turns
	return kind ~= Commodities.rubbish
end

-- cs52: the heaviest piece that is caught whole
-- cs61: seconds. p.holding: the program itself holds the ship without the autopilot, so nobody has switched it off
local BRAKE_S = 20

local function limit(p) return math.min(hold():GetFreeSpace(), p.max_tons or math.huge) end

-- The nearest piece that is worth catching. One that must be broken first counts as farther away than all that fit.
-- When there is none: the nearest rubbish, to clean it up (Chris). The second value says that it is rubbish. p.clean == false leaves it
local function choose(p)
	local P, best, distance = Game.player, nil, 2 * REACH
	local rubbish, near
	for _, c in ipairs(Space.GetBodiesNear(P, REACH, 'CargoBody')) do
		if c:exists() and not p.left[c] then
			local d = P:DistanceTo(c)
			if p.clean ~= false and c:IsRock() and Rocks.isRubbish(c) and not wanted(p, c) then
				if d < CLEAN_REACH and (not near or d < near) then rubbish, near = c, d end -- cs61: one that is farther away can come nearer
			elseif not wanted(p, c) then
				p.left[c] = true
				local what = Rocks.isRubbish(c) and 'rubbish_left' or 'other_goods_left' -- cs61: each piece counts once
				p.mined[what] = p.mined[what] + 1
			elseif not p.ended then
				if c:GetTons() > limit(p) then d = d + REACH end
				if d < distance then best, distance = c, d end
			end
		end
	end
	return best or rubbish, not best and rubbish ~= nil
end

-- cs52: catches a piece, or breaks it when it is too big for the hold or for the AI's limit
local function take(p, piece, rubbish)
	local P, tons = Game.player, piece:GetTons()
	if rubbish then
		p.dry, p.piece, p.step, p.caught, p.done, p.until_s = 0, piece, 'cleaning', nil, nil, Game.time + CLEAN_S
		p.dust_t = piece:TurnsToDust() and tons or 0
		P:SetFlightControlState('CONTROL_AUTOPILOT')
		P:AIBreak(piece)
		p.mined.cleaning_shots = p.mined.cleaning_shots + 1 -- cs61
		return true
	end
	local break_it = tons > limit(p) and tons > 1
	if break_it and not piece:IsRock() then return false end -- a box does not break
	p.dry, p.piece, p.step, p.caught, p.done, p.until_s = 0, piece, break_it and 'breaking' or 'catching', nil, nil, Game.time + PATIENCE_S
	P:SetFlightControlState('CONTROL_AUTOPILOT')
	if break_it then P:AIBreak(piece) else P:AICatch(piece) end
	return true
end

-- cs52: all good pieces of a shot come first, then its rubbish, and then the next shot. When the hold is full, only the rubbish
-- cs61: before a new shot come the rocks that the ship left here on another visit, a few at a time
local function goOn(p)
	p.holding = nil
	local piece, rubbish = choose(p)
	if (not piece or rubbish) and not p.ended and p.floating ~= false then
		local keep = nil
		if p.turn ~= 'ore' then keep = p.keep end
		if Sites.place(p.target, keep, limit(p)) > 0 then
			p.piece, p.done, p.step, p.wait_until = nil, nil, 'collecting', Game.time + 1 -- the game finds new rocks one step later
			p.holding = true
			Mining.hover() -- or the autopilot fires in this second
			Mining.site(p)
			return true
		end
		if p.turn == 'ore' and p.keep and not piece then -- the ore is on board, and there is room left
			p.turn = 'best'
			Sites.drained(p.target)
			Mining.site(p)
		end
	end
	while piece and not take(p, piece, rubbish) do
		p.left[piece] = true
		piece, rubbish = choose(p)
	end
	if piece then return true end
	if p.ended then p.clean_until = 0 else shoot(p) end
end

-- The scoop has taken something, or could not because it does not fit
function Mining.scooped(p, success, goods, tons)
	if not success then p.refused = true; return end
	local name, m = goods:GetName(), p.mined
	m.tons, m.goods[name] = m.tons + tons, (m.goods[name] or 0) + tons
	p.caught = true
	if p.turn then Sites.caught(p.target) end -- cs61: not for a single catch
end

-- cs52: what was in the rubbish did not turn into dust
function Mining.found(p, piece)
	if p.step == 'cleaning' and p.dust_t > 0 then p.dust_t = math.max(0, p.dust_t - piece:GetTons()) end
	p.mined.found = (p.mined.found or 0) + 1
end

-- cs52: one piece for the AI's list of what is on the radar
function Mining.describe(piece, handle, d)
	local P, rock, kind = Game.player, piece:IsRock(), Rocks.kindOf(piece)
	local away, round = piece:GetPositionRelTo(P), function(x) return math.floor(x * 10 + 0.5) / 10 end
	return { kind = 'cargo', handle = handle, name = kind and piece.label or 'unknown', goods = kind and kind.name, rock = rock or nil,
		tons = round(piece:GetTons()), size_m = rock and round(piece:GetDiameter()) or nil, distance_km = round(d / 100) / 10,
		relative_speed_m_s = round(piece:GetVelocityRelTo(P):length()), closing_speed_m_s = round(-away:dot(piece:GetVelocityRelTo(P)) / math.max(away:length(), 1)),
		too_big_for_the_hold = piece:GetTons() > hold():GetFreeSpace() or nil }
end

-- cs52: why this piece cannot be caught or broken now, or nil
function Mining.whyNot(piece, action)
	local P = Game.player
	if P:GetFlightState() ~= 'FLYING' then return 'the ship is not in open space' end
	if P.fuel <= Mining.STOP_FUEL then return string.format('there is only %d%% fuel, and this stops at %d%%', math.floor(P.fuel), Mining.STOP_FUEL) end
	if action == 'catch' then
		if (P['cargo_scoop_cap'] or 0) == 0 then return 'this ship has no cargo scoop. Some stations sell one' end
		if piece:GetTons() > hold():GetFreeSpace() then
			return string.format('it has %d t, and the hold has room for %d t', piece:GetTons(), hold():GetFreeSpace()) .. (piece:IsRock() and piece:GetTons() > 1 and ". 'break' makes smaller rocks of it" or '')
		end
		return
	end
	if #P:GetComponent('EquipSet'):GetInstalledOfType('weapon.mining') == 0 then return 'this ship has no mining cannon' end
	if not piece:IsRock() then return 'it is a box, and does not break' end
	if piece:GetTons() < 2 and not Rocks.isRubbish(piece) then return 'a rock of 1 t would be destroyed' end
	local station = stationNear(P)
	if station then return station .. ' is too near, where weapons are a crime' end
end

-- The rocks near the ship, and after a break the new ones of that kind: a shot at the ground makes rocks too, so the AI is told which are parts
local function rocksNear()
	local out = {}
	for _, c in ipairs(Space.GetBodiesNear(Game.player, REACH, 'CargoBody')) do out[c] = true end
	return out
end
local function parts(p)
	local tons = {}
	for c in pairs(rocksNear()) do
		if not p.before[c] and c:exists() and c.label == p.label then tons[#tons + 1] = c:GetTons() .. ' t' end
	end
	table.sort(tons)
	return #tons > 0 and ' into ' .. #tons .. ': ' .. table.concat(tons, ', ') or ''
end

function Mining.startOne(p)
	p.mined, p.until_s, p.idle = { tons = 0, goods = {} }, Game.time + LONE_S, 0
	p.before, p.label = rocksNear(), p.target.label
	p.dust = p.action == 'break' and p.target:TurnsToDust()
	Game.player:SetFlightControlState('CONTROL_AUTOPILOT')
	if p.action == 'catch' then Game.player:AICatch(p.target) else Game.player:AIBreak(p.target) end
end

-- At more than 1x a step is longer than a ship, and the pieces fly through it
local function slow(near)
	if near and Game.GetRequestedTimeAcceleration() ~= '1x' and not Game.paused then Game.SetTimeAcceleration('1x') end
end

-- cs52: runs in every frame while one chosen piece is caught or broken. Returns how it ended and why, or nothing
function Mining.updateOne(p)
	local P = Game.player
	if P:GetFlightState() ~= 'FLYING' then return 'stopped', 'the ship is not in open space any more' end
	if p.caught then return 'reached', 'it is on board' end
	if not p.target:exists() then
		if p.action == 'break' then return 'reached', p.dust and 'it is dust now' or 'the rock is broken' .. parts(p) end
		p.gone = (p.gone or 0) + 1 -- the event of the scoop can come a frame later
		if p.gone > 3 then return 'failed', 'the piece is gone' end
		return
	end
	if p.action == 'break' then p.before, p.label = rocksNear(), p.target.label end
	if p.refused then return 'failed', 'it does not fit into the hold' end
	if P.fuel <= Mining.STOP_FUEL then return 'stopped', 'the fuel is low' end
	if P:GetAlertState() == 'ship-firing' then return 'stopped', 'there is shooting near the ship' end
	if Game.time > p.until_s then return 'failed', 'it took too long' end
	slow(P:DistanceTo(p.target) < REACH)
	p.idle = not P:GetCurrentAICommand() and not Game.paused and p.idle + 1 or 0
	if p.idle > 10 then return 'stopped', 'the piece is too near to the ground, or the autopilot was switched off in the game' end
end

-- Runs in every frame. Returns how it ended and why, or nothing while it goes on
function Mining.update(p)
	local P = Game.player
	local working = P.frameBody == p.target and P:GetAltitudeRelTo(p.target) < 6e3
	slow(working)

	local ended = p.ended or hold():GetFreeSpace() < 1 and 'the hold is full' or p.tons and p.mined.tons >= p.tons and 'enough is mined' or nil
	if ended and p.clean == false then return 'reached', ended end
	if ended and not p.ended then -- the last rubbish, and then it is done
		p.ended, p.caught, p.clean_until = ended, nil, Game.time + LAST_CLEAN_S
		goOn(p)
	end
	if ended and Game.time > p.clean_until then return 'reached', ended end
	if P.fuel <= Mining.STOP_FUEL then return ended and 'reached' or 'stopped', ended or 'the fuel is low' end
	if P:GetAlertState() == 'ship-firing' then return ended and 'reached' or 'stopped', (ended and ended .. ', and ' or '') .. 'there is shooting near the ship' end
	local station = working and stationNear(P)
	if station then return 'stopped', station .. ' is near, where weapons are a crime' end

	-- cs61: collect first. The autopilot fires while the ship still comes down, so the ship stops before that
	if working and not p.arrived and P:GetAltitudeRelTo(p.target) < 1500 then
		local keep = nil
		if p.turn ~= 'ore' then keep = p.keep end
		if p.floating == false or Sites.floating(p.target, keep) == 0 then
			p.arrived = true
		else
			if not p.brake_until then
				p.brake_until, p.step, p.holding = Game.time + BRAKE_S, 'slowing down', true
				Mining.hover()
			end
			if P:GetVelocityRelTo(p.target):length() >= 20 and Game.time < p.brake_until then return end
			p.arrived = true
			goOn(p)
			return
		end
	end
	if p.wait_until then
		if Game.time < p.wait_until then return end
		p.wait_until = nil
		goOn(p)
		return
	end

	if p.piece then
		if p.caught then p.caught = nil; goOn(p); return end
		local there = p.piece:exists()
		if not there and p.step == 'breaking' then -- its parts are there in this frame
			p.mined.broken = p.mined.broken + 1
			goOn(p)
			return
		end
		if p.step == 'cleaning' then
			if not there then
				p.mined.cleaned_t = p.mined.cleaned_t + p.dust_t
				goOn(p)
			elseif p.done or Game.time > p.until_s then
				p.left[p.piece], p.mined.rubbish_left = true, p.mined.rubbish_left + 1
				goOn(p)
			end
			return
		end
		-- done: the piece is too low, and falls. The event of a catch can come in the frame after the piece is gone
		p.gone = not there and (p.gone or 0) + 1 or 0
		if p.gone > 3 or there and (p.refused or p.done or Game.time > p.until_s or P:DistanceTo(p.piece) > 2 * REACH or not wanted(p, p.piece)) then
			if there then p.left[p.piece] = true end
			p.gone, p.refused = 0, nil
			p.mined.missed = p.mined.missed + 1
			goOn(p)
		end
		return
	end
	if not p.done then return end
	if p.done ~= 'NONE' then return 'failed', 'the autopilot gave up: ' .. p.done end
	p.mined.shots, p.done = p.mined.shots + 1, nil
	local left = p.mined.rubbish_left + p.mined.other_goods_left
	if goOn(p) then return end
	p.dry = p.mined.rubbish_left + p.mined.other_goods_left > left and 0 or p.dry + 1
	if p.dry >= DRY_SHOTS then return 'failed', 'the shots break nothing out of the ground here' end
end

return Mining
