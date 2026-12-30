-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs18 -- CustomCodeDoc/change-sets/cs18-alliances.md
--
-- Deals with a band of pirates. A deal has terms that the game checks, an end date, and a price for breaking it:
--   passage  They leave the player alone. The player pays for it.
--   help     They come when the player is attacked. The player comes when they call.
--   enemy    They pay for each destroyed ship of their rivals. The player pays no toll to those rivals.
-- What a band thinks of the player is in Standing.lua.

local CombatPilots = require 'modules.CombatPilots.CombatPilots'
local Comms = require 'Comms'
local Engine = require 'Engine'
local Event = require 'Event'
local Format = require 'Format'
local Game = require 'Game'
local GoneShips = require 'GoneShips' -- cs47
local Lang = require 'Lang'
local MissionUtils = require 'modules.MissionUtils'
local PirateTypes = require 'modules.PirateTypes.PirateTypes'
local PlayerState = require 'PlayerState'
local Serializer = require 'Serializer'
local ShipBuilder = require 'modules.MissionUtils.ShipBuilder'
local Space = require 'Space'
local Standing = require 'modules.Standing.Standing'
local Timer = require 'Timer'
local TollTakers = require 'modules.TollTakers.TollTakers'

local l = Lang.GetResource('module-alliances')

local M = {}

local DAY = 86400
M.kinds = {
	passage = { from = 10, days = 30, price = 500 },  -- from: the standing that it needs
	help = { from = 40, days = 90 },
	enemy = { from = 40, days = 90, bounty = 500 },
}
local ORDER = { 'passage', 'help', 'enemy' }
local RENEW_S = 10 * DAY     -- a deal can be made anew in its last days

-- Their help
local ABROAD = 0.5           -- how often one of theirs is near outside their own area, once for each arrival
local AGAIN_S = DAY          -- they come at most once in this time
local HELP_KM = { 2, 4 }      -- a fight is decided within a minute or two, so help must be there at once (cs26)
local HELP_COUNT = { 2, 3 }   -- a single one hardly changed a fight against three raiders (cs26)
local HELP_THREAT = { 30, 50 }
local HELP_PILOT = 'veteran' -- who comes for a friend is not a beginner
local HELP_HULL = 40         -- percent. A helper leaves below this
M.helper = { threat = HELP_THREAT, pilot = HELP_PILOT, km = HELP_KM, count = HELP_COUNT, leaves = HELP_HULL } -- cs22: for measure-fights.sh
local FAR_M = 2e5            -- an attacker farther away than this is no danger any more
local WITNESS_M = 1e5        -- the law sees who helps, when a station or the police are this near

-- Their call
local CALL = 0.4             -- how often they call, once for each arrival in their area
local CALL_AFTER = { 300, 1200 }
local CALL_KM = { 70, 95 }   -- within the radar
local COME_M = 4e4           -- the player has come when nearer than this
local COME_S = 900
local OPEN_M = 1e5           -- metres to the nearest station

-- deals: band -> kind -> when it ends. foes: ships that hit the player. helpers: ship -> { target }
-- call: { friend, foe, band, due, came }. seen: faction -> when it last saw us with pirates
local function fresh() return { deals = {}, foes = {}, helpers = {}, seen = {} } end
local S, loaded = fresh(), nil

local function news(text, wake) Standing.news(text, wake, true) end -- true: also for the Log Book (cs19)

local function say(ship, key, band) Comms.ImportantMessage(string.interp(l[key], { band = Standing.name(band) }), ship.label) end

local function active(band, kind) return S.deals[band] and (S.deals[band][kind] or 0) > Game.time end

-- Is there any deal with this band?
function M.with(band)
	for _, kind in ipairs(ORDER) do if active(band, kind) then return true end end
	return false
end
Standing.passes = M.with

function M.helps(ship) return S.helpers[ship] ~= nil end
Standing.forgives = M.helps  -- a stray shot at a ship that fights beside the player breaks nothing

-- ---------------------------------------------------------------------------------------------------------------------
-- Making and breaking

function M.terms(kind)
	local k = M.kinds[kind]
	return string.interp(l['TERMS_' .. kind:upper()], { days = k.days, price = Format.Money(k.price or k.bounty or 0, false) }) .. ' ' .. l.BREAKING
end

function M.title(kind) return l[kind:upper()] end

-- Why this deal cannot be made now, or nil
local function obstacle(band, kind)
	if not band or band ~= Standing.band() then return 'a deal is made in the area of that band' end
	if active(band, kind) and S.deals[band][kind] - Game.time > RENEW_S then return 'this deal runs already' end
	if Standing.value(band) < M.kinds[kind].from then return string.format('they do not know us well enough: it needs a standing of %d', M.kinds[kind].from) end
	if active(Standing.rival(band), 'enemy') then return 'we have a deal against them with ' .. Standing.name(Standing.rival(band)) end
	if kind == 'enemy' and M.with(Standing.rival(band)) then return 'we have a deal with their rivals' end
	if PlayerState.GetMoney() < (M.kinds[kind].price or 0) then return 'there is not enough money' end
end

function M.make(band, kind)
	local why = obstacle(band, kind)
	if why then error(why, 0) end
	local k = M.kinds[kind]
	if k.price then PlayerState.AddMoney(-k.price) end
	S.deals[band] = S.deals[band] or {}
	S.deals[band][kind] = math.max(Game.time, S.deals[band][kind] or 0) + k.days * DAY
	news(string.format('Deal with %s: %s, until %s', Standing.name(band), M.title(kind), Format.Date(S.deals[band][kind])))
end

-- All deals with this band end, and the others hear of it
function M.broken(band)
	if not M.with(band) then return end
	S.deals[band] = nil
	for ship, h in pairs(S.helpers) do if h.band == band then S.helpers[ship] = nil; if ship:exists() then TollTakers.leave(ship) end end end
	news('We broke our word to ' .. Standing.name(band) .. '. All deals with them are over', 'a deal is broken')
	Standing.change(band, 'broken')
	for _, other in ipairs(Standing.bands()) do
		if other ~= band and other ~= Standing.rival(band) then Standing.change(other, 'heard', true) end
	end
end

Standing.deed = function(id, deed)
	if deed == 'shot' or deed == 'destroyed' then M.broken(id) end
	local rival = Standing.rival(id)
	if not rival or not active(rival, 'enemy') then return end
	if deed == 'paid' then M.broken(rival)
	elseif deed == 'destroyed' then
		PlayerState.AddMoney(M.kinds.enemy.bounty)
		news(string.format('%s pay %s for a destroyed ship of %s', Standing.title(rival), Format.Money(M.kinds.enemy.bounty, false), Standing.name(id)))
	end
end

-- The deals that run, and those that the band of this place would make now
function M.list()
	local running, open = {}, {}
	for _, band in ipairs(Standing.bands()) do
		for _, kind in ipairs(ORDER) do
			if active(band, kind) then
				running[#running + 1] = { group = Standing.name(band), band = band, deal = kind, title = M.title(kind), terms = M.terms(kind), ends = Format.Date(S.deals[band][kind]),
					days_left = math.floor((S.deals[band][kind] - Game.time) / DAY) }
			end
			if not obstacle(band, kind) then open[#open + 1] = { group = Standing.name(band), band = band, deal = kind, title = M.title(kind), terms = M.terms(kind) } end
		end
	end
	return running, open
end

-- The band with this name, or the one of this place
function M.find(name)
	if not name then return Standing.band() end
	for _, band in ipairs(Standing.bands()) do
		if Standing.name(band):lower():gsub('^the ', '') == name:lower():gsub('^the ', '') then return band end
	end
	error("no band has the name '" .. name .. "'", 0)
end

function M.why(band, kind) return obstacle(band, kind) end

-- ---------------------------------------------------------------------------------------------------------------------
-- They help the player

local function police() return Game.system.faction and Game.system.faction.policeName or Lang.GetResource('ui-core').POLICE end

-- A deal with pirates is a secret, not a crime. But the law does not like what it sees
local function witnessed()
	local f = Game.system.faction
	if not f or f.name == 'Independent' or Game.time - (S.seen[f.name] or -DAY) < DAY then return end
	local near = false
	for _, s in ipairs(Space.GetBodies('SpaceStation')) do near = near or Game.player:DistanceTo(s) < WITNESS_M end
	for _, s in ipairs(Space.GetBodies('Ship')) do near = near or s.label == police() and Game.player:DistanceTo(s) < WITNESS_M end
	if not near then return end
	S.seen[f.name] = Game.time
	Standing.change(f.name, 'seen')
end

local function sendHelp(foe)
	local own = Standing.band()
	if S.abroad == nil then S.abroad = Engine.rand:Number(1) < ABROAD end
	for _, band in ipairs(Standing.bands()) do
		if active(band, 'help') and own ~= Standing.rival(band) and (own == band or S.abroad) and Game.time - (S.helped or -AGAIN_S) >= AGAIN_S then
			S.helped = Game.time
			local first
			local came = {}
			for _ = 1, Engine.rand:Integer(HELP_COUNT[1], HELP_COUNT[2]) do
				local ship = ShipBuilder.MakeShipNear(Game.player, MissionUtils.ShipTemplates.GenericPirate, Engine.rand:Number(HELP_THREAT[1], HELP_THREAT[2]), HELP_KM[1], HELP_KM[2])
				ship:setprop('band', band)
				CombatPilots.assign(CombatPilots.ready(ship), HELP_PILOT)
				S.helpers[ship] = { band = band, target = foe }
				ship:AIKill(foe)
				first = first or ship
				came[#came + 1] = ship
			end
			PirateTypes.helpCame(came)
			say(first, 'HELP_COMES', band)
			local n = 0
			for _ in pairs(S.helpers) do n = n + 1 end
			news(string.format('%s of %s %s to help us', n == 1 and 'a ship' or n .. ' ships', Standing.name(band), n == 1 and 'comes' or 'come'), 'allies come')
			return witnessed()
		end
	end
end

local function nextFoe()
	local best, distance
	for foe in pairs(S.foes) do
		if not foe:exists() or Game.player:DistanceTo(foe) > FAR_M then S.foes[foe] = nil
		else
			local d = Game.player:DistanceTo(foe)
			if not distance or d < distance then best, distance = foe, d end
		end
	end
	return best
end

local function guideHelpers()
	if not next(S.helpers) then return end
	local foe, said = nextFoe(), false
	for ship, h in pairs(S.helpers) do
		if not ship:exists() then S.helpers[ship] = nil
		elseif not foe or ship:GetHullPercent() < HELP_HULL then
			S.helpers[ship] = nil
			if not foe and not said then said = true; say(ship, 'HELP_DONE', h.band) end
			TollTakers.leave(ship)
		elseif h.target ~= foe and not (GoneShips.there(h.target) and S.foes[h.target]) then
			h.target = foe
			ship:AIKill(foe)
		end
	end
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The player helps them

local function open()
	if Game.player:GetFlightState() ~= 'FLYING' then return false end
	for _, s in ipairs(Space.GetBodies('SpaceStation')) do if Game.player:DistanceTo(s) < OPEN_M then return false end end
	return true
end

-- A ship of theirs is chased by a rival. The two wait for the player, so that coming always makes a difference
function M.startCall(band)
	local friend = ShipBuilder.MakeShipNear(Game.player, MissionUtils.ShipTemplates.GenericPirate, Engine.rand:Number(10, 25), CALL_KM[1], CALL_KM[2])
	local foe = ShipBuilder.MakeShipNear(friend, MissionUtils.ShipTemplates.GenericPirate, Engine.rand:Number(10, 25), 4, 8)
	CombatPilots.ready(friend); CombatPilots.ready(foe)
	friend:setprop('band', band)
	foe:setprop('band', Standing.rival(band))
	friend:SetHullPercent(60)
	S.call = { friend = friend, foe = foe, band = band, due = Game.time + COME_S }
	Game.SetTimeAcceleration('1x')
	say(friend, 'CALL_' .. Engine.rand:Integer(1, 2), band)
	news(string.format('%s, of %s, calls for help against %s, a ship of %s, %d km away. Come nearer than %d km within %d minutes, or the deal of mutual help ends', friend.label,
		Standing.name(band), foe.label, Standing.name(Standing.rival(band)), math.floor(Game.player:DistanceTo(friend) / 1000), COME_M / 1000, COME_S / 60), 'an ally calls for help')
end

local function endCall(thanks)
	local c = S.call
	S.call = nil
	if GoneShips.there(c.friend) then
		if thanks then say(c.friend, 'THANKS', c.band) end
		TollTakers.leave(c.friend)
	end
	if GoneShips.there(c.foe) and not S.foes[c.foe] then TollTakers.leave(c.foe) end
end

local function updateCall()
	local c = S.call
	if not c then
		local band = Standing.band()
		if S.callAt or not active(band, 'help') then
			if S.callAt and Game.time >= S.callAt and active(band, 'help') and open() and not next(S.foes) and not TollTakers.busy() then
				S.callAt = math.huge
				M.startCall(band)
			end
			return
		end
		S.callAt = Engine.rand:Number(1) < CALL and Game.time + Engine.rand:Number(CALL_AFTER[1], CALL_AFTER[2]) or math.huge
		return
	end
	if not GoneShips.there(c.friend) or not GoneShips.there(c.foe) then
		if c.came then Standing.change(c.band, 'helped') end
		return endCall(c.came)
	end
	if c.came then
		if c.foe:GetHullPercent() < HELP_HULL then
			Standing.change(c.band, 'helped')
			endCall(true)
		end
	elseif Game.player:DistanceTo(c.friend) < COME_M then
		c.came = true
		c.friend:AIKill(c.foe); c.foe:AIKill(c.friend)
		news('we are there in time, and ' .. c.friend.label .. ' fights back', 'the ally fights')
	elseif Game.time > c.due then
		c.foe:AIKill(c.friend)
		S.call = nil
		S.deals[c.band].help = nil
		news('We did not come. The deal of mutual help with ' .. Standing.name(c.band) .. ' is over', 'a deal ends')
		Standing.change(c.band, 'ignored')
	end
end

-- ---------------------------------------------------------------------------------------------------------------------

-- The ships of a call and the targets of the helpers may be missing after this. guideHelpers and updateCall know that
local function clean()
	GoneShips.drop(S.foes, S.helpers)
	for _, h in pairs(S.helpers) do if not GoneShips.there(h.target) then h.target = nil end end
	local c = S.call
	if not c then return end
	if not GoneShips.there(c.friend) then c.friend = nil end
	if not GoneShips.there(c.foe) then c.foe = nil end
end

local function update()
	if not Game.player or not Game.system then return end
	clean()
	for band, deals in pairs(S.deals) do
		for kind, due in pairs(deals) do
			if Game.time >= due then
				deals[kind] = nil
				news(string.format('The deal with %s has run out: %s', Standing.name(band), M.title(kind)), 'a deal ends')
			end
		end
	end
	if Game.player:GetDockedWith() then S.foes = {} end
	guideHelpers()
	updateCall()
end

Event.Register('onShipHit', function(ship, by)
	if not ship:IsPlayer() or not by or not by:exists() or not by:isa('Ship') or by == ship or M.helps(by) or by.label == police() then return end
	local new = not S.foes[by]
	S.foes[by] = true
	if new and not next(S.helpers) then sendHelp(by) end
end)
Event.Register('onShipDestroyed', function(ship) S.foes[ship], S.helpers[ship] = nil, nil end)
Event.Register('onLeaveSystem', function(ship)
	if ship:IsPlayer() then S.foes, S.helpers, S.call, S.callAt, S.abroad = {}, {}, nil, nil, nil end
end)
Event.Register('onGameStart', function()
	S, loaded = loaded or fresh(), nil
	Timer:CallEvery(1, function() update() end)
end)
Event.Register('onGameEnd', function() S = fresh() end)

Serializer:Register('Alliances', function() clean() return S end, function(data) loaded = next(data) and data or nil end) -- a save from before this script gives an empty table

return M

--====================================================================================\
-- Change Log (oldest first; add new entries at the end)
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
-- 2026-12-28 - cs18: First version: deals with a band of pirates.
-- 2026-12-28 - cs18: Helpers start 15 to 25 km away.
-- 2026-12-28 - B-106: A game saved before this script existed loads.
-- 2026-12-28 - cs19: Deals go into the Log Book.
-- 2026-12-28 - cs22: Stronger helpers, with full shields.
-- 2026-12-28 - cs22: Helpers start nearer to the fight.
-- 2026-12-28 - cs26: Two or three helpers, stronger and nearer.
-- 2026-12-29 - cs47: Ships that are gone are taken off the lists, and are not saved.
--------------------------------------------------------------------------------------/
