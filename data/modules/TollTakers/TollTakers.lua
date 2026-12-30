-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs11 -- CustomCodeDoc/change-sets/cs11-danger-on-the-way.md
--
-- A pirate who talks before shooting. The ship comes near, names a part of the cargo and gives two minutes. When that much has been
-- dropped, it leaves the player alone for good. When the time is up, or the player runs or shoots, it attacks.

local Chase = require 'modules.Sensors.Chase' -- cs46
local Comms = require 'Comms'
local CommodityType = require 'CommodityType'
local Engine = require 'Engine'
local Event = require 'Event'
local Game = require 'Game'
local GoneShips = require 'GoneShips' -- cs47
local Lang = require 'Lang'
local Serializer = require 'Serializer'
local Space = require 'Space'
local Standing = require 'modules.Standing.Standing' -- cs15
local Timer = require 'Timer'

local l = Lang.GetResource('module-tolltakers')

local CALL_M = 3e4       -- it calls from this near
local RUN_M = 1.5e5      -- farther away than this counts as running
local WAIT_S = 120
local CHANCE = 0.35      -- how many of the pirates that lie in wait are toll takers
local LIFE_S = 1800      -- how long dropped cargo floats in space, as in the game's own cargo screen

local M = {}

-- toll: the one that comes or waits: { ship, state = 'coming' or 'waiting', id, tons, had, due }
-- paid: ships that have their toll. met: has one come since the arrival in this system?
-- hunting: ships that attack. They give up when the player docks, or they would wait outside the station forever
local S = { paid = {}, hunting = {} }
local loaded

-- The copilot listens here. 'wake' ends the AI's wait
M.news = function(text, wake) end
Chase.news = function(text, wake) M.news(text, wake) end

local function hold() return Game.player:GetComponent('CargoManager') end

local function say(ship, text) Comms.ImportantMessage(text, ship.label) end

-- The part of the hold that is worth the most. Rubbish is no toll, and illegal goods in space would be a crime.
local function pickGoods()
	local best, worth
	for name, count in hold():Commodities() do
		local goods = CommodityType.GetCommodity(name)
		if goods and goods.price > 0 and Game.system:IsCommodityLegal(name) and (not worth or goods.price * count > worth) then best, worth = goods, goods.price * count end
	end
	return best
end

-- Flies away from the player. The game's own "enter orbit" ends at once for a ship that is in orbit already, and then it would only
-- drift beside the player. So the ship flies to the planet, moon or star that lies best on the other side.
function M.leave(ship)
	Chase.drop(ship)
	ship:CancelAI()
	if ship:GetFlightState() ~= 'FLYING' then return end
	local toPlayer = Game.player:GetPositionRelTo(ship):normalized()
	local best, away
	for _, class in ipairs { 'Planet', 'Star' } do
		for _, body in ipairs(Space.GetBodies(class)) do
			local far = body ~= ship.frameBody and -toPlayer:dot(body:GetPositionRelTo(ship):normalized())
			if far and (not away or far > away) then best, away = body, far end
		end
	end
	if best then ship:AIFlyTo(best) end
end

-- Sends a pirate after the player, until the player docks
function M.hunt(ship)
	S.hunting[ship] = true
	Chase.attack(ship)
end

local function refused(text, news)
	local ship = S.toll.ship
	S.toll = nil
	say(ship, text)
	M.hunt(ship)
	M.news(ship.label .. ' attacks: ' .. news, 'a pirate attacks')
end

local function gone(news)
	local ship = S.toll.ship
	S.toll = nil
	if ship:exists() then M.leave(ship) end
	if news then M.news(news) end
end

local function call(t)
	local goods = pickGoods()
	if not goods then
		say(t.ship, l.NOTHING)
		S.paid[t.ship] = true
		return gone(t.ship.label .. ', a pirate, found nothing worth taking and leaves')
	end
	local share, most = Standing.toll(t.ship) -- by what its band thinks of the player
	t.had = hold():CountCommodity(goods)
	t.id, t.tons = goods.name, math.min(math.ceil(t.had * share), most)
	t.state, t.due = 'waiting', Game.time + WAIT_S
	Game.SetTimeAcceleration('1x')
	say(t.ship, string.interp(l['DEMAND_' .. Engine.rand:Integer(1, 3)], { tons = t.tons, goods = goods:GetName():lower() }))
	Comms.Message(l.HOW, t.ship.label)
	M.news(string.format('%s, a pirate%s, demands %d t of %s within %d s, or it attacks', t.ship.label,
		Standing.of(t.ship) and ' of ' .. Standing.name(Standing.of(t.ship)) or '', t.tons, goods:GetName():lower(), WAIT_S), 'a pirate demands cargo')
end

local function clean()
	GoneShips.drop(S.paid, S.hunting)
	if S.toll and not GoneShips.there(S.toll.ship) then S.toll = nil end
end

local function update()
	clean()
	local t, P = S.toll, Game.player
	if not t or not P or not Game.system then return end
	if P:GetDockedWith() then return gone(t.state == 'waiting' and 'the pirate gave up, because the ship is docked' or nil) end
	local d = P:DistanceTo(t.ship)
	if t.state == 'coming' then
		if d < CALL_M and P:GetFlightState() == 'FLYING' then call(t) end
	elseif t.had - hold():CountCommodity(CommodityType.GetCommodity(t.id)) >= t.tons then
		S.paid[t.ship] = true
		Standing.paid(t.ship)
		say(t.ship, l.PAID)
		gone(t.ship.label .. ' has its toll and leaves the ship alone')
	elseif d > RUN_M then refused(l.RUNNING, 'the ship ran')
	elseif Game.time >= t.due then refused(l.TIME_UP, 'the time was up') end
end

-- Makes this ship a toll taker. It flies to the player by itself.
function M.send(ship)
	if S.toll then return false end
	S.toll = { ship = ship, state = 'coming' }
	S.met = true
	Chase.follow(ship)
	return true
end

-- Pirates.lua asks this before a pirate attacks. True: the ship is a toll taker, or has its toll, so it does not attack.
function M.meets(ship)
	if S.paid[ship] or S.toll and S.toll.ship == ship then return true end
	if Standing.with(ship) == 'enemy' or S.met or S.toll or not pickGoods() or Engine.rand:Number(1) > CHANCE then return false end
	return M.send(ship)
end

-- Is one on its way, or waiting for its toll?
function M.busy() return S.toll ~= nil end

function M.hasPaid(ship) return S.paid[ship] == true end

-- What is demanded now, or nil
function M.demand()
	local t = S.toll
	if not t or t.state ~= 'waiting' or not t.ship:exists() then return nil end
	local goods = CommodityType.GetCommodity(t.id)
	return { ship = t.ship, id = t.id, goods = goods:GetName():lower(), tons = math.max(0, t.tons - (t.had - hold():CountCommodity(goods))), seconds_left = math.max(0, math.floor(t.due - Game.time)) }
end

-- Drops what is still demanded
function M.pay()
	local d = M.demand()
	if not d then error('nobody demands cargo now', 0) end
	if Game.player:GetFlightState() ~= 'FLYING' then error('the ship is not in open space', 0) end
	Game.player:Jettison(CommodityType.GetCommodity(d.id), d.tons, LIFE_S)
	return d
end

-- cs46: it cannot find the player any more
Chase.onGiveUp[#Chase.onGiveUp + 1] = function(ship)
	if S.toll and S.toll.ship == ship then gone()
	elseif S.hunting[ship] then S.hunting[ship] = nil; M.leave(ship) end
end

Event.Register('onShipHit', function(ship, by)
	if not by or not by:exists() or not by:isa('Ship') or not by:IsPlayer() then return end
	if S.toll and S.toll.ship == ship then refused(l.SHOT_AT, 'we shot at it')
	elseif S.paid[ship] then S.paid[ship] = nil; M.hunt(ship) end
end)
Event.Register('onPlayerDocked', function()
	for ship in pairs(S.hunting) do if ship:exists() then M.leave(ship) end end
	S.hunting = {}
end)
-- cs29: there is nothing left to take
Event.Register('onPlayerShipLost', function()
	if S.toll then gone() end
	for ship in pairs(S.hunting) do if ship:exists() then M.leave(ship) end end
	S.hunting = {}
end)
Event.Register('onShipDestroyed', function(ship)
	S.paid[ship], S.hunting[ship] = nil, nil
	if S.toll and S.toll.ship == ship then S.toll = nil end
end)
local function forget() S = { paid = {}, hunting = {} } end
Event.Register('onLeaveSystem', function(ship) if ship:IsPlayer() then forget() end end)
Event.Register('onGameStart', function()
	if loaded then S = loaded end
	loaded = nil
	clean()
	Timer:CallEvery(1, function() update() end)
end)
Event.Register('onGameEnd', forget)

Serializer:Register('TollTakers', function() clean() return S end, function(data) loaded = next(data) and data or nil end) -- a save from before this script gives an empty table

return M
