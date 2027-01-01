-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs91 -- CustomCodeDoc/change-sets/cs91-people-here.md
--
-- Who is at a station: people of a search, people who remember the player, and strangers. The list stands in the lobby.
-- Strangers are worked out from the station and the week, so they stay for a while, and nothing of them is saved.

local Character = require 'Character'
local CommodityType = require 'CommodityType'
local Game = require 'Game'
local Lang = require 'Lang'
local People = require 'modules.People.People'
local Rand = require 'Rand'
local Rides = require 'modules.Roles.Rides' -- cs92
local Search = require 'modules.People.Search'

local l = Lang.GetResource('module-people')

local M = {}

local WEEK = 7 * 86400
local MOST = 8              -- at most so many in the list
local FULL = 5              -- with so many, no stranger comes
local STRANGERS = { 2, 3 }  -- so many at a station, when there is room
local JOBS, TALKS = 10, 10  -- how many texts there are
local CHEAP = 0.9           -- a price below this part of the usual one is worth a word

-- The goods that are cheapest here compared with their usual price, or nil
local function bargain(station)
	local best, ratio
	for _, c in pairs(CommodityType.registry) do
		if c.purchasable and c.price > 0 and Game.system:IsCommodityLegal(c.name) and (station:GetCommodityStock(c) or 0) > 0 then
			local r = station:GetCommodityPrice(c) / c.price
			if r < CHEAP and (not ratio or r < ratio) then best, ratio = c, r end
		end
	end
	return best
end

local cache = {}
local function strangers(station)
	local week = math.floor(Game.time / WEEK)
	if cache.path == station.path and cache.week == week then return cache.list end
	local rand = Rand.New(station.seed .. '-people-' .. week)
	local list, used = {}, {}
	for i = 1, rand:Integer(STRANGERS[1], STRANGERS[2]) do
		local talk
		repeat talk = rand:Integer(1, TALKS) until not used[talk]
		used[talk] = true
		local char = Character.New({ title = l['JOB_' .. rand:Integer(1, JOBS)] }, rand)
		list[i] = { char = char, note = l.NOTE_STRANGER, talk = function(form, _, option)
			form:Clear()
			form:SetFace(char)
			local goods = i == 1 and bargain(station)
			if option == 1 then form:SetMessage(Search.stranger() or l['TALK_' .. talk])
			elseif goods then form:SetMessage(string.interp(l.STRANGER_PRICE, { goods = goods:GetName() }))
			else form:SetMessage(l['TALK_' .. talk]) end
			if option == 0 and Search.stranger() then form:AddOption(string.interp(l.ASK_FOR, { person = Search.current().person.name }), 1) end
		end }
	end
	cache = { path = station.path, week = week, list = list }
	return list
end

local function known(p)
	return { char = p.char, note = People.words(p), talk = function(form)
		form:Clear()
		form:SetFace(p.char)
		form:SetMessage(People.greeting(p))
	end }
end

-- { { char, note, talk } }, the most important first
function M.list(station)
	local out, used = {}, {}
	local function add(who)
		if #out < MOST and not used[who.char.name] then out[#out + 1] = who; used[who.char.name] = true end
	end
	for _, who in ipairs(Search.here(station)) do add(who) end
	for _, who in ipairs(Rides.here(station)) do add(who) end
	local friends = People.at(station.path)
	table.sort(friends, function(a, b)
		local x, y = math.abs(People.value(a)), math.abs(People.value(b))
		if x ~= y then return x > y end
		return a.char.name < b.char.name
	end)
	for _, p in ipairs(friends) do add(known(p)) end
	for _, who in ipairs(strangers(station)) do if #out < FULL then add(who) end end
	return out
end

return M
