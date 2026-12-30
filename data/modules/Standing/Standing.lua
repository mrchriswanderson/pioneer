-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs15 -- CustomCodeDoc/change-sets/cs15-standing.md
--
-- What each group thinks of the player: a number from -100 to 100, with the reasons. Groups are the bands of pirates and the factions.
-- The band remembers, never the single pilot, and a band itself never changes through what the player does.
-- What pirates do because of it is in TollTakers.lua, PirateTypes.lua and Pirates.lua.

local Character = require 'Character'
local Comms = require 'Comms'
local Engine = require 'Engine'
local Event = require 'Event'
local Format = require 'Format'
local Game = require 'Game'
local GoneShips = require 'GoneShips' -- cs47
local Lang = require 'Lang'
local Serializer = require 'Serializer'
local ShipBuilder = require 'modules.MissionUtils.ShipBuilder'
local ShipTemplates = require 'modules.MissionUtils.ShipTemplates'
local Space = require 'Space'
local Timer = require 'Timer'

local l = Lang.GetResource('module-standing')

local M = {}

-- The bands. Druello's Marauders rule where the game's Druello Pirates do. The others share the rest of space.
-- rival: a band that likes what hurts this one
local BANDS = {
	druello = { name = "Druello's Marauders", rival = 'lanterns' },
	lanterns = { name = 'the Grey Lanterns', rival = 'druello' },
	runners = { name = 'the Ash Runners', rival = 'toll' },
	toll = { name = 'the Ninth Toll', rival = 'runners' },
	kestrels = { name = 'the Kestrel Company', rival = 'tide' },
	tide = { name = 'the Cold Tide', rival = 'kestrels' },
}
local ROAMING = { 'lanterns', 'runners', 'toll', 'kestrels', 'tide' }
local HOME_SECTORS = 2     -- a band's area is a cube of this many sectors, about 16 light years

-- What a deed counts
local POINTS = { paid = 2, spared = 5, shot = -15, destroyed = -25, rival = 5, law = 2, failed = -3,
	helped = 10, broken = -40, heard = -5, ignored = -5, seen = -10, errand = 5, dropped = -5 }
local MOST_PAID = 15       -- tolls count up to here. Money alone never makes a friend
local MISSION = { 3, 8 }   -- a finished mission counts this much, by how much the game's own reputation rose

local NEWS_S = 10 * 86400  -- so long the news travels to other star systems
local FADE_S = 30 * 86400  -- one point back toward 0 in this time
local GO_S = 120           -- a pirate that runs and is not shot at for so long was let go
local REASONS = 3          -- how many are kept for each group

local LEVELS = { { -50, 'enemy' }, { -10, 'unwelcome' }, { 9, 'stranger' }, { 39, 'known' }, { 100, 'friend' } }

-- How a toll changes: the share of the goods, and the most tons
local TOLLS = { enemy = { 0.75, 30 }, unwelcome = { 0.75, 30 }, stranger = { 0.5, 20 }, known = { 0.25, 10 }, friend = { 0.25, 10 } }

-- groups: id -> { value, paid, since, why = { { deed, points, at, system } }, news = { { points, system, due } } }
-- hostile: ships that attack the player or did. shot: ships that the player fired at first. runs: ship -> when it began to run
local function fresh() return { groups = {}, hostile = {}, shot = {}, runs = {} } end
local S, loaded = fresh(), nil

-- The copilot listens here
M.news = function(text, wake) end

-- Alliances.lua (cs18) sets these: a deal lets the player pass, a stray shot is forgiven, and each deed is told
M.passes = function(band) return false end
M.forgives = function(ship) return false end
M.deed = function(id, deed) end

local function here() return Game.system and Game.system.path or nil end

local function levelOf(value)
	for _, x in ipairs(LEVELS) do if value <= x[1] then return x[2] end end
	return 'friend'
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The number

-- Old deeds fade, and news that has had its time is known everywhere
local function settle(g)
	for i = #g.news, 1, -1 do
		if Game.time >= g.news[i].due then
			g.value = math.max(-100, math.min(100, g.value + g.news[i].points))
			table.remove(g.news, i)
		end
	end
	local steps = math.floor((Game.time - g.since) / FADE_S)
	if steps > 0 then
		g.since = g.since + steps * FADE_S
		if g.value > 0 then g.value = math.max(0, g.value - steps) else g.value = math.min(0, g.value + steps) end
	end
end

-- What the group thinks in this star system. Elsewhere they may not have heard the latest.
function M.value(id)
	local g = S.groups[id]
	if not g then return 0 end
	settle(g)
	local value, path = g.value, here()
	for _, n in ipairs(g.news) do if path and n.system:IsSameSystem(path) then value = value + n.points end end
	return math.max(-100, math.min(100, value))
end

function M.level(id) return levelOf(M.value(id)) end

-- A band has its name here, a faction has it from the game
function M.name(id) return BANDS[id] and BANDS[id].name or id end

local function title(id) return (M.name(id):gsub('^%l', string.upper)) end

local function change(id, deed, points, quiet)
	if not id or not here() then return end
	M.deed(id, deed)
	local g = S.groups[id]
	if not g then
		g = { value = 0, paid = 0, since = Game.time, why = {}, news = {} }
		S.groups[id] = g
	end
	if deed == 'paid' then
		points = math.min(points, MOST_PAID - g.paid)
		if points <= 0 then return end
		g.paid = g.paid + points
	end
	local before = M.value(id)
	if not next(g.news) and g.value == 0 then g.since = Game.time end
	g.news[#g.news + 1] = { points = points, system = here(), due = Game.time + NEWS_S }
	table.insert(g.why, 1, { deed = deed, points = points, at = Game.time, system = Game.system.name })
	g.why[REASONS + 1] = nil
	local after = M.value(id)
	if quiet and levelOf(before) == levelOf(after) then return end
	M.news(string.format('%s: %s. They think of us now as: %s (%d, before %d)', title(id), l['WHY_' .. deed:upper()], l[levelOf(after):upper()], after, before),
		levelOf(before) ~= levelOf(after) and 'a group thinks differently of us' or nil)
end

function M.change(id, deed, quiet) change(id, deed, POINTS[deed], quiet) end
M.title = title

function M.rival(id) return BANDS[id] and BANDS[id].rival end

function M.bands()
	local out = {}
	for id in pairs(BANDS) do out[#out + 1] = id end
	table.sort(out)
	return out
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Who belongs to whom

-- The band of this star system
function M.band()
	local path = here()
	if not path then return nil end
	if Game.system.faction and Game.system.faction.name == 'Druello Pirates' then return 'druello' end
	local x, y, z = math.floor(path.sectorX / HOME_SECTORS), math.floor(path.sectorY / HOME_SECTORS), math.floor(path.sectorZ / HOME_SECTORS)
	return ROAMING[(x * 7 + y * 13 + z * 29) % #ROAMING + 1]
end

-- The faction that rules here. Independent worlds have no common opinion
local function faction()
	local f = Game.system and Game.system.faction
	return f and f.name ~= 'Independent' and f.name or nil
end

local function isPolice(ship)
	local f = Game.system and Game.system.faction
	return f and f.policeName and ship.label == f.policeName
end

-- The band of a ship, or nil
function M.of(ship) return ship:hasprop('band') and BANDS[ship.band] and ship.band or nil end

-- Every ship made from the game's plain pirate template belongs to the band of the place, also those of errands. Wrapped as in CombatPilots.lua
for name, at in pairs { MakeShipNear = 2, MakeShipOrbit = 2, MakeShipLanded = 2, MakeShipDocked = 2, MakeShipAroundStar = 1 } do
	local make = ShipBuilder[name]
	ShipBuilder[name] = function(...)
		local ship, args = make(...), { ... }
		local band = ship and args[at] == ShipTemplates.GenericPirate and M.band()
		if band then ship:setprop('band', band) end
		return ship
	end
end

-- ---------------------------------------------------------------------------------------------------------------------
-- What pirates ask

-- 'enemy' to 'friend', and 'stranger' for a ship without a band
function M.with(ship)
	local band = M.of(ship)
	return band and (M.passes(band) and 'friend' or M.level(band)) or 'stranger'
end

-- The share of the goods and the most tons that this ship asks for
function M.toll(ship) return table.unpack(TOLLS[M.with(ship)]) end

-- Does this pirate attack on sight, whatever is in the hold?
function M.hunts(ship) return M.with(ship) == 'enemy' and Game.player:GetFlightState() == 'FLYING' end

-- A friend says hello, once for each arrival in a star system
function M.greet(ship, always)
	if S.greeted and not always then return end
	S.greeted = true
	Comms.ImportantMessage(string.interp(l['HELLO_' .. Engine.rand:Integer(1, 2)], { band = M.name(M.of(ship)) }), ship.label)
	M.news(string.format('%s, of %s, knows us and lets us pass', ship.label, M.name(M.of(ship))), 'a friend calls')
end

-- They have what they asked for, and there is peace between this ship and the player
function M.paid(ship)
	S.hostile[ship] = nil
	change(M.of(ship), 'paid', POINTS.paid)
end

-- This one runs from a fight. When it gets away, that counts for the player
function M.runs(ship) if M.of(ship) and not S.shot[ship] then S.runs[ship] = Game.time end end

-- ---------------------------------------------------------------------------------------------------------------------
-- For the AI and the screen

local function entry(id, why)
	local g, out = S.groups[id], { group = M.name(id), standing = M.value(id), they_think = M.level(id) }
	if why and g then
		out.because = {}
		for i, w in ipairs(g.why) do out.because[i] = string.format('%s, %s: %s (%+d)', Format.Date(w.at), w.system, l['WHY_' .. w.deed:upper()], w.points) end
		if #g.news > 0 then out.news_travels = 'the latest is not known in other star systems yet' end
	end
	return out
end

-- The band and the faction of this place
function M.here()
	local out = {}
	if M.band() then out.pirates = entry(M.band()) end
	if faction() then out.law = entry(faction()) end
	return out
end

-- All groups that have an opinion
function M.all()
	local out = {}
	for id in pairs(S.groups) do out[#out + 1] = entry(id, true) end
	table.sort(out, function(a, b) return a.group < b.group end)
	return out
end

-- The same as lines of text
function M.lines()
	local out, seen = {}, {}
	local function add(id)
		if not id or seen[id] then return end
		seen[id] = true
		local e = entry(id, true)
		out[#out + 1] = { id = id, text = string.format('%s: %s (%d)', title(id), l[e.they_think:upper()], e.standing), because = e.because or {} }
	end
	add(M.band()); add(faction())
	local ids = {}
	for id in pairs(S.groups) do ids[#ids + 1] = id end
	table.sort(ids)
	for _, id in ipairs(ids) do add(id) end
	return out
end

M.heading = l.TITLE

-- ---------------------------------------------------------------------------------------------------------------------
-- What the player does

local function byPlayer(by) return by and by:exists() and by:isa('Ship') and by:IsPlayer() end

Event.Register('onShipHit', function(ship, by)
	if ship:IsPlayer() then
		if by and by:exists() and by:isa('Ship') then S.hostile[by] = true end
		return
	end
	if not byPlayer(by) then return end
	S.runs[ship] = nil
	if S.hostile[ship] or S.shot[ship] or M.forgives(ship) then return end
	local id = M.of(ship) or isPolice(ship) and faction()
	if not id then return end
	S.shot[ship] = true
	change(id, 'shot', POINTS.shot)
end)

Event.Register('onShipDestroyed', function(ship, by)
	S.hostile[ship], S.shot[ship], S.runs[ship] = nil, nil, nil
	if not byPlayer(by) then return end
	local band = M.of(ship)
	if band then
		change(band, 'destroyed', POINTS.destroyed)
		change(BANDS[band].rival, 'rival', POINTS.rival, true)
		if band ~= 'druello' then change(faction(), 'law', POINTS.law, true) end
	elseif isPolice(ship) then change(faction(), 'destroyed', POINTS.destroyed) end
end)

local function clean() GoneShips.drop(S.hostile, S.shot, S.runs) end

local function update()
	if not Game.player or not Game.system then return end
	clean()
	for _, ship in ipairs(Space.GetBodies('Ship')) do
		if M.of(ship) and ship:GetCurrentAICommand() == 'CMD_KILL' then S.hostile[ship] = true end
	end
	for ship, at in pairs(S.runs) do
		if Game.time - at > GO_S then
			S.runs[ship] = nil
			change(M.of(ship), 'spared', POINTS.spared)
		end
	end
	-- Every mission script moves the game's one reputation, so this sees all of them
	local now = Character.persistent.player.reputation
	local d = now - (S.reputation or now)
	S.reputation = now
	if d > 0 then change(faction(), 'mission', math.floor(math.max(MISSION[1], math.min(MISSION[2], 2 + d))), true)
	elseif d < 0 then change(faction(), 'failed', POINTS.failed, true) end
end

Event.Register('onLeaveSystem', function(ship)
	if ship:IsPlayer() then S.hostile, S.shot, S.runs, S.greeted = {}, {}, {}, nil end
end)
Event.Register('onGameStart', function()
	S, loaded = loaded or fresh(), nil
	Timer:CallEvery(1, function() update() end)
end)
Event.Register('onGameEnd', function() S = fresh() end)

Serializer:Register('Standing', function() clean() return S end, function(data) loaded = next(data) and data or nil end) -- a save from before this script gives an empty table

return M

--====================================================================================\
-- Change Log (oldest first; add new entries at the end)
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
-- 2026-12-28 - cs15: First version: what each group thinks of the player.
-- 2026-12-28 - cs18: What deals change: helping, breaking a deal, and passing freely.
-- 2026-12-28 - cs19: A game saved before this script existed loads.
-- 2026-12-28 - B-106: A game saved before this script existed loads.
-- 2026-12-28 - cs20: An errand for a band counts, and so does a dropped one.
-- 2026-12-29 - cs47: Ships that are gone are taken off the lists, and are not saved.
--------------------------------------------------------------------------------------/
