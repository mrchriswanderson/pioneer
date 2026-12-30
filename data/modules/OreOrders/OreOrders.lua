-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs50 -- CustomCodeDoc/change-sets/cs50-ore-orders.md
--
-- Orders for ore on the Bulletin Board: a station asks for an amount by a date, at a fixed price for a ton. The ore may come in parts.
-- Each time the ship docks there, the client takes what is on board and pays for it at once.

local Character = require 'Character'
local Comms = require 'Comms'
local Commodities = require 'Commodities'
local Engine = require 'Engine'
local Event = require 'Event'
local Format = require 'Format'
local Game = require 'Game'
local Lang = require 'Lang'
local Mission = require 'Mission'
local PlayerState = require 'PlayerState'
local Serializer = require 'Serializer'
local Space = require 'Space'
local Timer = require 'Timer'
local utils = require 'utils'

local l = Lang.GetResource 'module-oreorders'

local M = {}

local GOODS = { 'metal_ore', 'metal_ore', 'carbon_ore' }  -- metal ore is asked for more often
local FLAVOURS = 3
local CHANCE, CHANCE_HOUR = 0.35, 0.01  -- of an order when the board is made, and then every hour
local PAYS = { 1.5, 2.2 }               -- times the price of the market, or the usual price if that is higher
local HOLDS = { 0.5, 3 }                -- the amount, in holds of the player's ship
local LEAST_T, MOST_T = 5, 150
local DAY = 24 * 60 * 60
local BASE_DAYS, TRIP_DAYS, MOST_DAYS = 5, 4, 45  -- the time: a base, and more for each hold that is needed
local REPUTATION = 1
local CLEAR_M = 100000                  -- an asteroid that is named must be this far from the station: weapons are a crime near it

local ads, missions = {}, {}
local loaded

local function hold() return Game.player:GetComponent('CargoManager') end
local function money(x) return Format.Money(x, false) end

local function words(key, e)
	return string.interp(l[key], {
		client = e.client.name, station = e.station_name, system = e.system_name, goods = Commodities[e.goods]:GetName():lower(), tons = e.amount, left = e.left or e.amount,
		price = money(e.price), total = money(e.price * e.amount), deadline = Format.Date(e.due), asteroid = e.asteroid,
	})
end

-- The nearest asteroid where weapons are allowed, or nil
local function nearestAsteroid(station)
	local best, least
	for _, b in ipairs(Space.GetBodies('Planet')) do
		local sbody = b:GetSystemBody()
		if sbody and sbody.type == 'PLANET_ASTEROID' then
			local d = b:DistanceTo(station)
			if d > CLEAR_M and (not least or d < least) then best, least = b, d end
		end
	end
	return best
end

-- ---------------------------------------------------------------------------------------------------------------------
-- An accepted order

local function indexOf(m)
	for i, other in ipairs(missions) do if other == m then return i end end
end

local function close(m, change)
	local player = Character.persistent.player
	local old = player.reputation
	player.reputation = old + change
	Event.Queue('onReputationChanged', old, player.killcount, player.reputation, player.killcount)
	table.remove(missions, indexOf(m))
	m:Remove()
end

local function tooLate(m)
	Comms.ImportantMessage(words(m.left < m.amount and 'TOO_LATE_PART' or 'TOO_LATE', m), m.client.name)
	close(m, -REPUTATION * m.left / m.amount)
end

local function watchDate(m)
	if m.due > Game.time then Timer:CallAt(m.due, function() if indexOf(m) then tooLate(m) end end) end
end

-- The client takes what is on board, and pays for it
local function deliver(m)
	local goods = Commodities[m.goods]
	local tons = math.min(hold():CountCommodity(goods), m.left)
	if tons < 1 then return end
	tons = hold():RemoveCommodity(goods, tons)
	m.left = m.left - tons
	m.reward = m.price * m.left
	PlayerState.AddMoney(tons * m.price)
	Comms.ImportantMessage(string.interp(l[m.left > 0 and 'TOOK_PART' or 'TOOK_ALL'],
		{ tons = tons, goods = goods:GetName():lower(), cash = money(tons * m.price), left = m.left, deadline = Format.Date(m.due) }), m.client.name)
	if m.left < 1 then close(m, REPUTATION) end
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The board

local function onChat(form, ref, option)
	local ad = ads[ref]
	form:Clear()
	if option == -1 or not ad then return form:Close() end
	form:SetTitle(words('TITLE', ad))
	form:SetFace(ad.client)
	if option == 0 then
		form:SetMessage(words('REQUEST_' .. ad.flavour, ad) .. '\n\n' .. words('TERMS', ad))
	elseif option == 1 then
		form:SetMessage(words('DEADLINE_ANSWER', ad))
	elseif option == 2 then
		form:SetMessage(words('PARTS_ANSWER', ad))
	elseif option == 4 then
		form:SetMessage(words('WHERE_ANSWER', ad))
	elseif option == 3 then
		ads[ref] = nil
		form:RemoveAdvertOnClose()
		local m = Mission.New {
			type = 'OreOrder', client = ad.client, flavour = ad.flavour, goods = ad.goods, amount = ad.amount, left = ad.amount, price = ad.price, reward = ad.price * ad.amount,
			due = ad.due, location = ad.station.path, destination = ad.station.path, station_name = ad.station_name, system_name = ad.system_name, asteroid = ad.asteroid,
		}
		table.insert(missions, m)
		watchDate(m)
		form:SetMessage(words('AGREED', ad))
		return deliver(m) -- it may be on board already
	end
	form:AddOption(l.HOW_SOON_MUST_IT_BE_DELIVERED, 1)
	form:AddOption(l.CAN_IT_COME_IN_PARTS, 2)
	form:AddOption(l.WHERE_DO_I_FIND_IT, 4)
	form:AddOption(l.COULD_YOU_REPEAT_THE_REQUEST, 0)
	form:AddOption(l.OK_AGREED, 3)
end

local function place(ad)
	local ref = ad.station:AddAdvert {
		title = words('TITLE', ad), description = words('ADVERT', ad), icon = 'haul', due = ad.due, reward = ad.price * ad.amount, location = ad.station.path,
		onChat = onChat, onDelete = function(r) ads[r] = nil end, isEnabled = function(r) return ads[r] ~= nil end,
	}
	ads[ref] = ad
	return ref
end

local function hasOrder(station)
	for _, ad in pairs(ads) do if ad.station == station then return true end end
	for _, m in ipairs(missions) do if m.location == station.path then return true end end
	return false
end

-- Puts an order on the board of this station. Returns the number of the advert, or nil and the reason
function M.offer(station)
	if hasOrder(station) then return nil, 'this station has an order already' end
	local asteroid = nearestAsteroid(station)
	if not asteroid then return nil, 'there is no asteroid to mine in this star system' end
	local goods = Commodities[GOODS[Engine.rand:Integer(1, #GOODS)]]
	if not Game.system:IsCommodityLegal(goods.name) then return nil, 'the ore is illegal here' end

	local space = math.max(hold():GetTotalSpace(), 1)
	local amount = utils.round(space * Engine.rand:Number(HOLDS[1], HOLDS[2]), 5)
	amount = math.floor(math.max(LEAST_T, math.min(amount, MOST_T)))
	-- Nobody pays more for what lies in the market next door
	if station:GetCommodityStock(goods) > amount / 4 then return nil, 'the market here has enough of it' end

	local price = math.ceil(math.max(goods.price, station:GetCommodityPrice(goods)) * Engine.rand:Number(PAYS[1], PAYS[2]))
	local days = math.min(BASE_DAYS + TRIP_DAYS * math.ceil(amount / space), MOST_DAYS) * Engine.rand:Number(0.9, 1.2)
	return place {
		station = station, station_name = station.label, system_name = Game.system.name, client = Character.New(), flavour = Engine.rand:Integer(1, FLAVOURS), goods = goods.name,
		amount = amount, price = price, due = utils.round(Game.time + days * DAY, 3600), timeout = Game.time + days * DAY / 3, asteroid = asteroid.label,
	}
end

Event.Register('onCreateBB', function(station)
	if Engine.rand:Number(1) < CHANCE then M.offer(station) end
end)

Event.Register('onUpdateBB', function(station)
	for ref, ad in pairs(ads) do
		if ad.station == station and ad.timeout < Game.time then station:RemoveAdvert(ref) end
	end
	if Engine.rand:Number(1) < CHANCE_HOUR then M.offer(station) end
end)

Event.Register('onPlayerDocked', function(_, station)
	for i = #missions, 1, -1 do
		local m = missions[i]
		if m.location == station.path then
			if Game.time > m.due then tooLate(m) else deliver(m) end
		end
	end
end)

Event.Register('onGameStart', function()
	ads, missions = {}, loaded and loaded.missions or {}
	for _, ad in pairs(loaded and loaded.ads or {}) do place(ad) end
	for _, m in ipairs(missions) do watchDate(m) end
	loaded = nil
end)
Event.Register('onGameEnd', function() ads, missions = {}, {} end)

Mission.RegisterType('OreOrder', l.ORE_ORDER, function(m)
	return {
		description = words('REQUEST_' .. m.flavour, m) .. '\n\n' .. words('TERMS', m), location = m.location, client = m.client,
		details = {
			{ l.STATION, m.station_name },
			{ l.SYSTEM, m.system_name },
			{ l.GOODS, Commodities[m.goods]:GetName() },
			{ l.STILL_TO_DELIVER, words('LEFT_OF', m) },
			{ l.PRICE_PER_TON, money(m.price) },
			{ l.DEADLINE, Format.Date(m.due) },
		},
	}
end)

Serializer:Register('OreOrders', function() return { ads = ads, missions = missions } end, function(data) loaded = data end)

return M
