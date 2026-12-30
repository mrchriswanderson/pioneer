-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs49 -- CustomCodeDoc/change-sets/cs49-price-book.md
--
-- The price book: what each good cost at each station where the ship was docked, with the place and the date. It holds plain numbers and
-- names, never a station or a path: those can be gone, and a thing that is gone spoils a saved game (GoneShips.lua).

local Commodities = require 'Commodities'
local Economy = require 'Economy'
local Event = require 'Event'
local Game = require 'Game'
local Practice = require 'modules.AIBridge.Practice'
local Serializer = require 'Serializer'
local SystemPath = require 'SystemPath'

local M = {}

M.STATIONS = 40          -- so many stations are kept. The one that was seen longest ago goes first
local SHOWN = 8          -- the best buyers in an answer
local SELLERS = 3        -- and the cheapest sellers

-- key -> { name, system, at = { sector x, y, z, system, body }, date, goods = { [id] = { sell, buy, stock } } }
local pages = {}
local loaded

local function round(x) return math.floor(x * 100 + 0.5) / 100 end
local function keyOf(at) return table.concat(at, ',') end
local function addressOf(station)
	local p = station.path
	return { p.sectorX, p.sectorY, p.sectorZ, p.systemIndex, p.bodyIndex }
end

local function trim()
	local count, oldest = 0, nil
	for key, page in pairs(pages) do
		count = count + 1
		if not oldest or page.date < pages[oldest].date then oldest = key end
	end
	if count > M.STATIONS then pages[oldest] = nil; return trim() end
end

-- Writes down the market of the station where the ship is docked. The fee of the market is in the prices, as in pioneer_station
function M.write(station)
	if Practice.active or not station or not station:exists() or not Game.system then return end
	local fee, goods = Economy.TradeFeeSplit * 0.01, {}
	for id, item in pairs(Commodities) do
		if item.purchasable and Game.system:IsCommodityLegal(id) then
			local price = station:GetCommodityPrice(item)
			goods[id] = { round(price * (1 - math.sign(price) * fee)), round(price * (1 + math.sign(price) * fee)), math.floor(station:GetCommodityStock(item) or 0) }
		end
	end
	local at = addressOf(station)
	pages[keyOf(at)] = { name = station.label, system = Game.system.name, at = at, date = Game.time, goods = goods }
	trim()
end

local function daysAgo(page) return math.max(0, math.floor((Game.time - page.date) / 8640 + 0.5) / 10) end

-- All pages that know this good, sorted. column 1: what a station pays, best first. 2: what it asks, cheapest first, if it has any
local function sorted(id, column)
	local out = {}
	for key, page in pairs(pages) do
		local g = page.goods[id]
		if g and (column == 1 or g[3] > 0) then out[#out + 1] = { key = key, page = page, price = g[column], stock = g[3] } end
	end
	table.sort(out, function(x, y)
		if x.price ~= y.price then if column == 1 then return x.price > y.price else return x.price < y.price end end
		if x.page.date ~= y.page.date then return x.page.date > y.page.date end
		return x.key < y.key
	end)
	return out
end

-- The best buyer that is known, other than this station, when it pays more. For the list of prices
function M.better(id, station, price)
	local here = keyOf(addressOf(station))
	for _, r in ipairs(sorted(id, 1)) do
		if r.price <= price then return nil end
		if r.key ~= here then return { station = r.page.name, system = r.page.system, sell = r.price, days_ago = daysAgo(r.page) } end
	end
end

local function find(name)
	local want, part = name:lower(), {}
	for _, item in pairs(Commodities) do
		if item.purchasable then
			local label = item:GetName():lower()
			if label == want then return { item } end
			if label:find(want, 1, true) then part[#part + 1] = item end
		end
	end
	return part
end

-- For the AI. With a name: that good, or all with this text in the name. Without: what is in the hold. where(path) tells the place and how far it is
function M.read(a, array, where)
	local goods, hold = {}, Game.player:GetComponent('CargoManager')
	if a.name then goods = find(a.name)
	else for _, item in pairs(Commodities) do if item.purchasable and hold:CountCommodity(item) > 0 then goods[#goods + 1] = item end end end
	table.sort(goods, function(x, y) return x:GetName() < y:GetName() end)

	local known, out = 0, array()
	for _ in pairs(pages) do known = known + 1 end
	local function row(r, column)
		local at = r.page.at
		local ok, path = pcall(function() return SystemPath.New(at[1], at[2], at[3], at[4], at[5]) end)
		local place = ok and where(path) or {}
		return { station = r.page.name, system = r.page.system, [column == 1 and 'sell' or 'buy'] = r.price, stock = column == 2 and r.stock or nil, days_ago = daysAgo(r.page),
			handle = place.handle, distance_km = place.distance_km, star = place.star, distance_light_years = place.distance_light_years }
	end
	for i = 1, math.min(#goods, 6) do
		local item = goods[i]
		local carried, buyers, sellers = hold:CountCommodity(item), array(), array()
		local best, cheap = sorted(item.name, 1), a.name and sorted(item.name, 2) or {}
		for n = 1, math.min(#best, SHOWN) do buyers[n] = row(best[n], 1) end
		for n = 1, math.min(#cheap, SELLERS) do sellers[n] = row(cheap[n], 2) end
		out[i] = { name = item:GetName(), carried = carried > 0 and carried or nil, usual_price = item.price, best_buyers = buyers, cheapest_sellers = a.name and sellers or nil }
	end
	return { goods = out, stations_in_the_book = known, more_goods = #goods > 6 and #goods - 6 or nil,
		note = known == 0 and 'the book is empty: prices are written down at every station where the ship docks'
			or #goods == 0 and (a.name and 'no goods of that name' or 'there is nothing in the hold that can be sold. Ask with the name of a good')
			or 'prices per ton, as they were days_ago: they move, and a big sale lowers them. The fee is taken off. A good that is illegal at a station is not in the book for it' }
end

Event.Register('onPlayerDocked', function(_, station) M.write(station) end)
-- What the player traded has moved the prices
Event.Register('onShipUndocked', function(ship, station) if ship:IsPlayer() then M.write(station) end end)
Event.Register('onGameStart', function()
	pages, loaded = loaded or {}, nil
	trim()
end)
Event.Register('onGameEnd', function() pages = {} end)

Serializer:Register('AIBridgePriceBook', function() return { version = 1, pages = pages } end, function(data) loaded = data.pages end) -- a save from before this script gives an empty table

return M
