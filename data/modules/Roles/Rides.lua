-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs92 -- CustomCodeDoc/change-sets/cs92-driver.md
--
-- The work of a driver: short rides inside one star system. While the player is on duty, passengers wait in the list "People here"
-- (Here.lua, cs91), and from the second rank on some call by radio. Each has at most one wish, and says it before the ride.
-- The numbers are in data/roles/numbers.json.

local Character = require 'Character'
local Comms = require 'Comms'
local Engine = require 'Engine'
local Event = require 'Event'
local Format = require 'Format'
local Game = require 'Game'
local Lang = require 'Lang'
local Mission = require 'Mission'
local MissionUtils = require 'modules.MissionUtils'
local Passengers = require 'Passengers'
local PlayerState = require 'PlayerState'
local Practice = require 'modules.AIBridge.Practice'
local Rand = require 'Rand'
local Roles = require 'modules.Roles.Roles'
local Serializer = require 'Serializer'
local Space = require 'Space'
local Timer = require 'Timer'
local utils = require 'utils'

local l = Lang.GetResource('module-roles')
local N = Roles.numbers.driver

local M = {}

local HOUR = 3600
local MIN_M, MAX_M = 1000, 20 * 1.496e11 -- between two stations, as for errands
local BUMP = 1                         -- so many percent of the hull may be lost on a gentle ride
local WISHES = { 'quiet', 'gentle', 'direct', 'hurry' }
local SAYS = 4                         -- how many first sentences there are

-- guests: who waits for a ride. looked: when passengers last came to a station. regulars: who was delighted
local function fresh() return { guests = {}, looked = {}, regulars = {}, radioAt = 0 } end
local S, loaded = fresh(), nil

local function nameOf(path) return path:GetSystemBody().name end
local function dice(percent) return Engine.rand:Integer(1, 100) <= percent end
local function byRank(list) return list[math.min(Roles.rank('driver') + 1, #list)] end

local function rides()
	local out = {}
	for _, m in ipairs(Character.persistent.player.missions) do if m.type == 'Ride' then out[#out + 1] = m end end
	return out
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Passengers who wait

-- Forgets who has waited too long
local function tidy()
	for i = #S.guests, 1, -1 do if S.guests[i].till < Game.time then table.remove(S.guests, i) end end
	for i = #S.looked, 1, -1 do if Game.time - S.looked[i].at > N.new_guests_after_hours * HOUR then table.remove(S.looked, i) end end
end

local function somebody()
	if Roles.rank('driver') >= 2 and #S.regulars > 0 and dice(N.regular_of_100) then
		local char = S.regulars[Engine.rand:Integer(1, #S.regulars)]
		local busy = false
		for _, g in ipairs(S.guests) do busy = busy or g.char == char end
		for _, m in ipairs(rides()) do busy = busy or m.client == char end
		if not busy then return char, true end
	end
	return Character.New { title = l['JOB_' .. Engine.rand:Integer(1, 8)] }, false
end

local function wishOf()
	if Engine.rand:Number(1) < byRank(N.no_wish) then return nil end
	return Roles.rank('driver') == 0 and 'hurry' or WISHES[Engine.rand:Integer(1, #WISHES)]
end

local function invite(station, hours)
	local near = {}
	for _, s in ipairs(Space.GetBodies('SpaceStation')) do
		local d = station:DistanceTo(s)
		if s ~= station and d >= MIN_M and d <= MAX_M then near[#near + 1] = { s.path, d } end
	end
	if #near == 0 then return nil end
	table.sort(near, function(a, b) return a[2] < b[2] end)
	local to = near[Engine.rand:Integer(1, math.min(#near, byRank(N.places)))]
	local char, again = somebody()
	local wish = wishOf()
	local more = Roles.rank('driver') >= 2 and dice(N.group_of_100) and Engine.rand:Integer(1, N.group_most - 1) or 0
	local hurry = wish == 'hurry'
	local pay = (N.pay.base + math.sqrt(to[2]) / 15000 * N.pay.distance) * (hurry and N.pay.hurry or 1) * (1 + more * N.pay.each_more)
	local time = (N.time.base_hours * HOUR + MissionUtils.TravelTimeLocal(to[2]) * N.time.travel) * (hurry and N.time.hurry or 1)
	local g = { char = char, again = again, at = station.path, to = to[1], far = to[2] >= N.far_away_m or nil, wish = wish, more = more,
		pay = utils.round(pay, 5), time = time, till = Game.time + hours * HOUR, says = Engine.rand:Integer(1, SAYS) }
	S.guests[#S.guests + 1] = g
	return g
end

local function look(station)
	tidy()
	for _, x in ipairs(S.looked) do if x.path == station.path then return end end
	S.looked[#S.looked + 1] = { path = station.path, at = Game.time }
	local R, rating = Roles.numbers.rating, Roles.rating('driver')
	local most = N.guests[rating and (rating < R.low and 'low' or rating > R.high and 'high') or 'usual']
	for _ = 1, Engine.rand:Integer(1, most) do invite(station, N.guest_waits_hours) end
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The talks, as functions of the window of the adverts (Here.lua)

local function wishWords(wish) return wish and l['WISH_' .. wish:upper()] or l.WISH_NONE end

-- To the quarter of an hour, in the words of the passenger and in the mission
local function dueOf(g) return utils.round(Game.time + g.time, 900) end

local function take(g)
	local due = dueOf(g)
	local group = { g.char }
	for i = 1, g.more do group[i + 1] = Character.New() end
	for _, c in ipairs(group) do Passengers.EmbarkPassenger(Game.player, c) end
	utils.remove_elem(S.guests, g)
	return Mission.New { type = 'Ride', client = g.char, start = g.at, location = g.to, destination = g.to, reward = g.pay, due = due,
		wish = g.wish, group = group, far = g.far, urgent = g.wish == 'hurry' or nil, hull = Game.player:GetHullPercent() }
end

local function guestTalk(g)
	local taken
	return function(form, _, option)
		form:Clear()
		form:SetFace(g.char)
		form:AddNavButton(g.to)
		if option == 1 and not taken then
			if Passengers.CountFreeBerths(Game.player) < 1 + g.more then return form:SetMessage(l.NO_CABIN) end
			taken = take(g)
		end
		if taken then return form:SetMessage(string.interp(l.GETS_IN, { station = nameOf(g.to) })) end
		local text = { g.again and l.AGAIN or l['SAYS_' .. g.says], string.interp(l.RIDE_TO, { station = nameOf(g.to), pay = Format.Money(g.pay, false),
			deadline = Format.Date(dueOf(g)) }) }
		if g.more > 0 then text[#text + 1] = string.interp(l.MORE_PEOPLE, { count = g.more + 1 }) end
		text[#text + 1] = wishWords(g.wish)
		form:SetMessage(table.concat(text, '\n\n'))
		form:AddOption(l.GET_IN, 1)
	end
end

local clerks = {}
local function clerk(station)
	if clerks.path ~= station.path then
		clerks = { path = station.path, char = Character.New({ title = l.OFFICE }, Rand.New(station.seed .. '-office')) }
	end
	return { char = clerks.char, note = Roles.onDuty('driver') and l.NOTE_ON_DUTY or l.NOTE_OFF_DUTY, talk = function(form, _, option)
		form:Clear()
		form:SetFace(clerks.char)
		if option == 1 then
			if (Game.player['cabin_cap'] or 0) < 1 then return form:SetMessage(l.NEEDS_CABIN) end
			Roles.setDuty('driver', true)
			look(station)
		elseif option == 2 then
			Roles.setDuty('driver', false)
		end
		local on = Roles.onDuty('driver')
		form:SetMessage(table.concat({ on and l.CLERK_ON or l.CLERK_OFF,
			Roles.rankName('driver') .. ': ' .. Roles.pointsLine('driver') .. '. ' .. Roles.ratingLine('driver') .. '.' }, '\n\n'))
		form:AddOption(on and l.GO_OFF_DUTY or l.GO_ON_DUTY, on and 2 or 1)
	end }
end

-- For Here.lua: who belongs to the work of a driver, as { char, note, talk }
function M.here(station)
	local out = { clerk(station) }
	if not Roles.onDuty('driver') then return out end
	look(station)
	for _, g in ipairs(S.guests) do
		if g.at == station.path then
			out[#out + 1] = { char = g.char, note = string.interp(l.NOTE_RIDE, { station = nameOf(g.to), pay = Format.Money(g.pay, false) }), talk = guestTalk(g) }
		end
	end
	return out
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The ride

local function wishKept(m)
	if m.wish == 'quiet' then return not m.attacked end
	if m.wish == 'gentle' then return Game.player:GetHullPercent() >= m.hull - BUMP end
	if m.wish == 'direct' then return not m.detour end
	return true -- who is in a hurry is happy to be there in time
end

local function leave(m, outcome, text)
	for _, c in ipairs(m.group) do Passengers.DisembarkPassenger(Game.player, c) end
	m.outcome = outcome
	if text then Comms.ImportantMessage(text, m.client.name) end
	m:Remove()
end

local function arrive(m)
	if Passengers.CheckEmbarked(Game.player, m.group) < #m.group then return leave(m, 'passenger_lost', l.LOST) end
	if Game.time > m.due then
		PlayerState.AddMoney(utils.round(m.reward * N.pay.late, 5))
		return leave(m, 'late', l.LATE)
	end
	local kept = wishKept(m)
	m.mood = m.wish and (kept and { 1, 'wish_kept' } or { -2, 'broke_' .. m.wish }) or { 0 }
	PlayerState.AddMoney(m.reward)
	leave(m, 'done', m.wish and (kept and l.THANKS_WISH or l['BROKE_' .. m.wish:upper()]) or l.THANKS)
	if m.deed and m.deed.happy == 5 and not utils.contains(S.regulars, m.client) then
		table.insert(S.regulars, m.client)
		if #S.regulars > N.regulars_most then table.remove(S.regulars, 1) end
	end
end

Event.Register('onPlayerDocked', function(_, station)
	if Practice.active then return end
	for _, m in ipairs(rides()) do
		if m.location == station.path then arrive(m)
		elseif Game.time > m.due then leave(m, 'failed', l.GAVE_UP) -- somewhere else, and too late: they find their own way
		else m.detour = true end
	end
end)

Event.Register('onPlayerShipLost', function()
	for _, m in ipairs(rides()) do leave(m, 'ship_lost') end
end)

-- Passengers of another star system do not wait for the player
Event.Register('onLeaveSystem', function(ship) if ship:IsPlayer() then S.guests, S.looked = {}, {} end end)

-- Somebody calls while the player flies: one call at a time
local function radio()
	if not Game.player or not Game.system or Practice.active or Game.player:GetFlightState() ~= 'FLYING' then return end
	local R = N.radio
	if not Roles.onDuty('driver') or Roles.rank('driver') < R.from_rank or Game.time - S.radioAt < R.every_hours * HOUR then return end
	tidy()
	for _, g in ipairs(S.guests) do if g.called then return end end
	local stations = Space.GetBodies('SpaceStation')
	if #stations < 2 then return end
	local station = stations[Engine.rand:Integer(1, #stations)]
	local g = invite(station, R.waits_hours)
	if not g then return end
	g.called, S.radioAt = true, Game.time
	Comms.ImportantMessage(string.interp(l.RADIO, { from = nameOf(g.at), to = nameOf(g.to), pay = Format.Money(g.pay, false) }), g.char.name)
end
M.radio = radio

Mission.RegisterType('Ride', l.RIDE, function(m)
	return { description = string.interp(l.RIDE_TEXT, { client = m.client.name, start = nameOf(m.start), station = nameOf(m.location) }) .. '\n\n' .. wishWords(m.wish),
		location = m.location, client = m.client, details = {
			{ l.TO, nameOf(m.location) }, { l.PASSENGERS, tostring(#m.group) }, { l.DEADLINE, Format.Date(m.due) }, { l.FARE, Format.Money(m.reward, false) } } }
end)

Event.Register('onGameStart', function()
	S, clerks = loaded and loaded.guests and loaded or fresh(), {} -- an older saved game gives an empty table (B-107)
	loaded = nil
	Timer:CallEvery(1800, radio)
end)
Event.Register('onGameEnd', function() S, clerks = fresh(), {} end)

Serializer:Register('Rides', function() return S end, function(data) loaded = data end)

return M
