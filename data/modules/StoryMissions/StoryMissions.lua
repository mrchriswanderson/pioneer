-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs07 -- CustomCodeDoc/change-sets/cs07-story-missions.md
--
-- Errands: missions with a story, one to three stops at stations, one of them perhaps in another star system (cs20). The words come from files in
-- data/missions/errands or from an AI (Bridge.lua). The places, the pay and the deadline come from here.

local Character = require 'Character'
local Comms = require 'Comms'
local CommodityType = require 'CommodityType'
local Engine = require 'Engine'
local Event = require 'Event'
local FileSystem = require 'FileSystem'
local Format = require 'Format'
local Game = require 'Game'
local Json = require 'Json'
local Lang = require 'Lang'
local Mission = require 'Mission'
local MissionUtils = require 'modules.MissionUtils'
local Passengers = require 'Passengers'
local Deeds = require 'modules.Deeds.Deeds' -- FORK: cs89
local People = require 'modules.People.People' -- FORK: cs90
local CombatPilots = require 'modules.CombatPilots.CombatPilots'
local PirateTypes = require 'modules.PirateTypes.PirateTypes'
local PlayerState = require 'PlayerState'
local Serializer = require 'Serializer'
local Space = require 'Space'
local SpaceStation = require 'SpaceStation'
local Timer = require 'Timer'
local utils = require 'utils'
local Check = require 'modules.StoryMissions.Check'
local ShipBuilder = require 'modules.MissionUtils.ShipBuilder'
local Standing = require 'modules.Standing.Standing' -- FORK: cs18
local TollTakers = require 'modules.TollTakers.TollTakers'

local l = Lang.GetResource('module-storymissions')

local M = { MAX_STOCK = 6, MAX_ON_BOARD = 3 }

local FOLDER = 'missions/errands'
local AU = 1.4960e11
local MIN_M, MAX_M = 1000, 20 * AU   -- between two stops, as for local parcels in DeliverPackage.lua
local NEAREST = 5                    -- 'station:other' takes one of this many nearest stations
local REPUTATION = 0.5
local KEEP_ENDINGS = 12
local NEXT_CHAPTER = 3 * 86400       -- so long after a mission the one that follows it can hang on a board (cs90)

-- FORK: cs11 -- dangerous errands. The words come from the file or the AI, all of this from the game.
-- 'of': how many of 100 dangerous errands are like this. 'pirate': how often one really waits. 'threat': the game's own number for a ship.
-- 'best': no better pilot comes, so that a low danger is a low one (cs22)
local DANGER = {
	low = { of = 40, pirate = 0.35, threat = { 10, 18 }, best = 'regular', pay = 1.5, extra = 100, tons = 1 },
	middle = { of = 35, pirate = 0.6, threat = { 20, 32 }, pay = 2, extra = 250, tons = 2 },
	high = { of = 25, pirate = 0.85, threat = { 35, 55 }, pay = 3, extra = 500, tons = 4 },
}
M.DANGER = DANGER -- cs22: for measure-fights.sh
local LONG_LEG = 1e9           -- a dangerous errand has a leg of at least this, so that there is open space for the pirate
local FROM_START = { 3e6, 2e7 } -- the pirate comes this far from the station where the leg begins
local STATION_NEAR = 1e5       -- and never this near a station

-- FORK: cs20 -- CustomCodeDoc/change-sets/cs20-new-story-missions.md
-- Who waits on a dangerous way, of 100. 'shoot' only wants to shoot. A scavenger and raiders look at the ship first, so a mask can keep them away
local WHO = {
	low = { { 'toll', 50 }, { 'scavenger', 30 }, { 'shoot', 20 } },
	middle = { { 'toll', 35 }, { 'scavenger', 10 }, { 'raider', 20 }, { 'shoot', 35 } },
	high = { { 'toll', 20 }, { 'raider', 40 }, { 'shoot', 40 } },
}
local START_KM = { toll = { 20, 28 }, scavenger = { 60, 90 }, raider = { 60, 90 }, shoot = { 4, 7 } }
local FAR_LY = 15                      -- another star is at most this far, and one of the nearest
local FAR_PAY, FAR_MOST_LY = 750, 30   -- as for parcels to other stars in DeliverPackage.lua
local AFTER_JUMP = { 120, 900 }        -- seconds after the arrival until the pirate comes
local CARGO = { small = { tons = 2, pay = 1.1 }, medium = { tons = 8, pay = 1.3 }, large = { tons = 20, pay = 1.7 } }
local PER_TON = 10
local PASSENGER = { pay = 1.5, extra = 75 }
local FOR_PIRATES = 1.25               -- they pay more, because the law must not know

local crates = CommodityType.RegisterCommodity('sealed_crates', { l10n_key = 'SEALED_CRATES', l10n_resource = 'module-storymissions', price = 150, mass = 1, purchasable = false })

-- ---------------------------------------------------------------------------------------------------------------------
-- The files. They are read once, when the game starts. A bad one is named in the log and left out.

local catalog = {}

local function readFiles()
	local ids = {}
	for _, file in ipairs(FileSystem.ReadDirectory('data://' .. FOLDER)) do
		if file.name:match('%.json$') then
			local ok, def = pcall(Json.LoadJson, FOLDER .. '/' .. file.name)
			local problems = ok and Check.problems(def, true) or { 'it is not valid JSON' }
			if #problems == 0 and ids[def.id] then problems = { "its id '" .. def.id .. "' is used by another file" } end
			if #problems == 0 then
				ids[def.id] = true
				catalog[#catalog + 1] = def
			else
				logWarning('Story missions: ' .. file.name .. ' is left out: ' .. table.concat(problems, '; '))
			end
		end
	end
	table.sort(catalog, function(a, b) return a.id < b.id end)
end
readFiles()

-- ---------------------------------------------------------------------------------------------------------------------
-- State. All of it is saved with the game.

local S
local ads = {}      -- by the advert's number
local loaded

local function newState()
	return {
		genre = 'any',   -- one of Check.GENRES, 'any' or 'off'. The player's choice
		stock = {},      -- the AI's errands that wait for a board: { def, number }
		missions = {},   -- accepted
		seen = {},       -- ids of catalog errands that have been on a board
		endings = {},    -- { title, by, result }, newest last
		nextNumber = 1,
	}
end

-- Bridge.lua listens here. 'wake' is a reason to end the AI's wait
M.news = function(text, wake) end
-- The copilot hears what the clients say
M.heard = function(text) end

local function ended(title, by, result)
	table.insert(S.endings, { title = title, by = by, result = result })
	if #S.endings > KEEP_ENDINGS then table.remove(S.endings, 1) end
	if by == 'ai' then M.news("'" .. title .. "': " .. result, 'a mission ended') end
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Places, pay and deadline: the facts

local function stations() return Space.GetBodies('SpaceStation') end
local function handleOf(station) return 'body:' .. station.path.bodyIndex end

local function inReach(from, to)
	local d = from:DistanceTo(to)
	return d >= MIN_M and d <= MAX_M, d
end

-- The range is 0 with an empty tank, but a tank can be filled. So this looks for the engine
local function canJump() return #Game.player:GetComponent('EquipSet'):GetInstalledOfType('hyperdrive') > 0 end

-- The stations of the nearest inhabited stars: { path, ly }
local near = {}
local function otherStars()
	if near.of == Game.system.path then return near.list end
	local systems, list = {}, {}
	for _, s in ipairs(Game.system:GetNearbySystems(FAR_LY, function(s) return s.numberOfStations > 0 and s.population > 0 end)) do
		systems[#systems + 1] = { s, s:DistanceTo(Game.system) }
	end
	table.sort(systems, function(a, b) return a[2] < b[2] end)
	for i = 1, math.min(#systems, NEAREST) do
		for _, path in ipairs(systems[i][1]:GetStationPaths()) do list[#list + 1] = { path = path, ly = systems[i][2] } end
	end
	near = { of = Game.system.path, list = list }
	return list
end

-- Picks the stations for an errand whose advert hangs at 'start'. Returns the list, or nil and the reason.
local function findStops(def, start, before)
	local out, used, from, away = {}, { [start] = true }, start, nil
	for i, stop in ipairs(def.stops) do
		local to
		if stop.place == 'star:near' then
			if not canJump() then return nil, 'this ship cannot jump to another star' end
			local list = otherStars()
			if #list == 0 then return nil, 'no inhabited star is near enough' end
			away = list[Engine.rand:Integer(1, #list)]
			out[i] = { path = away.path, message = stop.message, ly = away.ly }
			goto continue
		elseif away then -- back from there. Check.lua allows nothing else
			out[i] = { path = start.path, message = stop.message, ly = away.ly }
			from, away = start, nil
			goto continue
		end
		if stop.place == 'station:before' then -- where the mission ended that this one follows (cs90)
			for _, s in ipairs(stations()) do if before and s.path == before.place then to = s end end
			if not to or to == start then return nil, 'the place of the mission before is not here' end
		elseif stop.place == 'station:start' then
			to = start
		elseif stop.place:find('^body:') then
			for _, s in ipairs(stations()) do if handleOf(s) == stop.place then to = s end end
			if not to then return nil, string.format("stop %d: there is no station '%s' in this star system", i, stop.place) end
			if i == 1 and to == start then return nil, 'stop 1 is the station where the advert hangs', true end
		else
			local found = {}
			for _, s in ipairs(stations()) do
				local ok, d = inReach(from, s)
				local ground = s:IsGroundStation()
				if ok and not used[s] and (not def.dangerous or i > 1 or d >= LONG_LEG) and (stop.place == 'station:other' or ground == (stop.place == 'station:ground')) then
					found[#found + 1] = { s, d }
				end
			end
			if #found == 0 then return nil, string.format("stop %d: no '%s' is in reach", i, stop.place) end
			table.sort(found, function(a, b) return a[2] < b[2] end)
			to = found[Engine.rand:Integer(1, math.min(#found, NEAREST))][1]
		end
		if to == from then return nil, string.format('stop %d is the same station as the one before', i) end
		local ok, d = inReach(from, to)
		if not ok then return nil, string.format('stop %d is %.3f AU from the one before. It must be between 1 km and 20 AU', i, d / AU) end
		out[i] = { path = to.path, message = stop.message, distance = d }
		used[to], from = true, to
		::continue::
	end
	if def.dangerous then
		local longest = 0
		for _, stop in ipairs(out) do longest = math.max(longest, stop.ly and math.huge or stop.distance) end
		if longest < LONG_LEG then return nil, 'the stops are too near each other for a dangerous mission. One way must be longer than a million km', true end
	end
	return out
end

-- The sums of local parcels in DeliverPackage.lua, stop by stop, without their dice
local function payAndTime(def, stops)
	local urgency = Check.URGENCY[def.urgency or 'normal']
	local pay, time = 0, 0
	for _, stop in ipairs(stops) do
		if stop.ly then
			pay = pay + 25 + stop.ly / FAR_MOST_LY * FAR_PAY * (1.5 + urgency)
			time = time + MissionUtils.TravelTime(stop.ly, stop.path) * (1.5 - urgency)
		else
			pay = pay + 25 + math.max(math.sqrt(stop.distance) / 15000, 8) * (1.5 + urgency)
			time = time + (18 * 60 * 60 + MissionUtils.TravelTimeLocal(stop.distance)) * (1.5 - urgency)
		end
	end
	if def.cargo then pay = pay * CARGO[def.cargo].pay + CARGO[def.cargo].tons * PER_TON end
	if def.passenger then pay = pay * PASSENGER.pay + PASSENGER.extra end
	if def.pirates then pay = pay * FOR_PIRATES end
	return utils.round(pay, 5), time
end

local function pickDanger()
	local roll = Engine.rand:Integer(1, 100)
	for _, name in ipairs { 'low', 'middle', 'high' } do
		roll = roll - DANGER[name].of
		if roll <= 0 then return name end
	end
	return 'low'
end

-- Where the pirate comes, or nil when none does. It is on the longest way, or after a jump.
local function pickAmbush(danger, stops)
	local d = DANGER[danger]
	if Engine.rand:Number(1) > d.pirate then return nil end
	local leg = 1
	local function long(stop) return stop.ly and math.huge or stop.distance end
	for i, stop in ipairs(stops) do if long(stop) > long(stops[leg]) then leg = i end end
	local kind, roll = 'shoot', Engine.rand:Integer(1, 100)
	for _, w in ipairs(WHO[danger]) do
		roll = roll - w[2]
		if roll <= 0 then kind = w[1]; break end
	end
	return { leg = leg, jump = stops[leg].ly and true or nil, after = Engine.rand:Number(FROM_START[1], FROM_START[2]), threat = Engine.rand:Number(d.threat[1], d.threat[2]), kind = kind }
end

-- The tons of an advert or a mission. Missions of r2 have no 'tons'
local function tonsOf(e) return e.tons or e.amount or e.danger and DANGER[e.danger].tons end

local function dangerWords(e, key)
	return string.interp(l[key], { danger = e.danger and l['DANGER_' .. e.danger:upper()], tons = tonsOf(e), goods = crates:GetName():lower() })
end

local function hold() return Game.player:GetComponent('CargoManager') end

local function nameOf(path) return path:GetSystemBody().name end

-- Fills the gaps of a text with the facts of an advert or a mission
local function fill(text, e)
	local gaps = { client = e.client.name, start = nameOf(e.start), system = e.start:GetStarSystem().name,
		pay = Format.Money(e.reward, false), deadline = Format.Date(e.due) }
	for i, stop in ipairs(e.stops) do
		gaps['stop' .. i] = nameOf(stop.path)
		if stop.ly and not stop.path:IsSameSystem(e.start) then gaps.star = stop.path:GetStarSystem().name end
	end
	if e.band then gaps.band, gaps.rival = Standing.name(e.band), Standing.name(Standing.rival(e.band)) end
	return (text:gsub('{(%w+)}', gaps))
end

local function requestOf(e)
	local out = fill(e.request, e)
	if e.passenger then out = out .. '\n\n' .. l.PASSENGER_REQUEST end
	if e.danger then out = out .. '\n\n' .. dangerWords(e, 'DANGER_REQUEST')
	elseif tonsOf(e) then out = out .. '\n\n' .. dangerWords(e, 'CARGO_REQUEST') end
	return out
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The board

local function onBoard(station)
	local n = 0
	for _, ad in pairs(ads) do if ad.station == station then n = n + 1 end end
	return n
end

local function titleTaken(title)
	local want = title:lower()
	local function same(x) return x.title:lower() == want end
	for _, item in ipairs(S.stock) do if same(item.def) then return true end end
	for _, ad in pairs(ads) do if same(ad) then return true end end
	for _, m in pairs(S.missions) do if same(m) then return true end end
	for _, e in ipairs(S.endings) do if same(e) then return true end end
	return false
end

local onChat = function(form, ref, option)
	local ad = ads[ref]
	form:Clear()
	if option == -1 or not ad then return form:Close() end
	form:SetTitle(ad.title)
	form:SetFace(ad.client)
	local known = not ad.after and People.known(ad.client.name)
	form:AddNavButton(ad.stops[1].path)
	if option == 0 then
		form:SetMessage((known and People.greeting(known) .. '\n\n' or '') .. requestOf(ad))
	elseif option == 1 then
		form:SetMessage(string.interp(l.DEADLINE_ANSWER, { deadline = Format.Date(ad.due) }))
	elseif option == 2 then
		form:SetMessage(#ad.stops == 1 and l.ONE_STOP or string.interp(l.SEVERAL_STOPS, { count = #ad.stops }))
	elseif option == 4 then
		form:SetMessage(ad.danger and l['DANGER_ANSWER_' .. ad.danger:upper()] or l.NO_DANGER)
	elseif option == 3 and tonsOf(ad) and hold():GetFreeSpace() < tonsOf(ad) then
		form:SetMessage(dangerWords(ad, 'NO_ROOM'))
	elseif option == 3 and ad.passenger and Passengers.CountFreeBerths(Game.player) < 1 then
		form:SetMessage(l.NO_CABIN)
	elseif option == 3 then
		ads[ref] = nil -- first: the copilot's way removes the advert at once, and onDelete would say that nobody took it
		form:RemoveAdvertOnClose()
		-- all of the text goes along, so that the mission still works when its file is changed or gone
		local mission = Mission.New {
			type = 'Errand', client = ad.client, title = ad.title, request = ad.request, late = ad.late, by = ad.by,
			start = ad.start, stops = ad.stops, at = 1, location = ad.stops[1].path, destination = ad.stops[1].path, reward = ad.reward, due = ad.due,
			danger = ad.danger, ambush = ad.danger and pickAmbush(ad.danger, ad.stops),
			passenger = ad.passenger, talk = ad.talk, band = ad.band, story = ad.story, urgent = ad.urgent,
		}
		if tonsOf(ad) then
			mission.cargotype, mission.amount = crates, tonsOf(ad)
			hold():AddCommodity(crates, mission.amount)
		end
		if ad.passenger then Passengers.EmbarkPassenger(Game.player, ad.client) end
		table.insert(S.missions, mission)
		MissionUtils.SetupOverdueTimer(mission)
		if ad.by == 'ai' then M.news("the player accepted '" .. ad.title .. "'") end
		return form:SetMessage(string.interp(l.AGREED, { station = nameOf(ad.stops[1].path) }))
	end
	form:AddOption(l.HOW_SOON_MUST_IT_BE_DONE, 1)
	form:AddOption(l.HOW_MANY_STOPS, 2)
	form:AddOption(l.WILL_I_BE_IN_ANY_DANGER, 4)
	form:AddOption(l.COULD_YOU_REPEAT_THE_REQUEST, 0)
	form:AddOption(l.OK_AGREED, 3)
end

local function place(ad)
	local ref = ad.station:AddAdvert {
		title = ad.title, description = fill(ad.advert, ad) .. (ad.passenger and ' ' .. l.PASSENGER_ADVERT or '') .. (tonsOf(ad) and ' ' .. dangerWords(ad, 'CARGO_ADVERT') or '')
			.. (ad.danger and ' ' .. dangerWords(ad, 'DANGER_ADVERT') or ''), danger = ad.danger, band = ad.band, icon = ad.urgent and 'delivery_urgent' or 'delivery', due = ad.due, reward = ad.reward,
		location = ad.stops[1].path, onChat = onChat, isEnabled = function(r) return ads[r] ~= nil end,
		onDelete = function(r)
			local gone = ads[r]
			ads[r] = nil
			if gone and S then ended(gone.title, gone.by, 'nobody took it') end
		end,
	}
	ads[ref] = ad
	return ref
end

local function makeClient(c)
	local known = People.known(c.name) -- cs90: the same person, with the same face
	if known then return known.char end
	local female
	if c.gender then female = c.gender == 'female' end
	local first, rest = c.name:match('^(%S+)%s*(.*)$')
	local out = Character.New { firstname = first, surname = rest, culture = '', female = female, title = c.job }
	out.name = c.name
	return out
end

-- Why the band of this place gives the player no errands, or nil
local KNOWN = 10
local function strangers()
	local band = Standing.band()
	if not band then return 'no band of pirates rules this place' end
	if Standing.value(band) < KNOWN then return 'the pirates here do not know the pilot well enough to send word' end
end

-- Puts an errand on a board. Returns true, or nil, the reason, and whether another board may still work.
-- 'before' is the deed of the mission that this one follows (cs90)
local function advertise(def, by, station, before)
	local unknown = def.pirates and strangers()
	if unknown then return nil, unknown end
	local stops, why, elsewhere = findStops(def, station, before)
	if not stops then return nil, why, elsewhere end
	local reward, time = payAndTime(def, stops)
	local danger = def.dangerous and pickDanger() or nil
	local request = before and (before.result == 'ship_lost' and def.if_lost or (before.happy or 4) < 4 and def.if_unhappy) or def.request
	if danger then reward = utils.round(reward * DANGER[danger].pay + DANGER[danger].extra, 5) end
	place {
		danger = danger, tons = def.cargo and CARGO[def.cargo].tons or danger and DANGER[danger].tons or nil, passenger = def.passenger or nil, talk = def.on_the_way,
		band = def.pirates and Standing.band() or nil, story = by == 'catalog' and def.id or nil,
		title = def.title, advert = def.advert, request = request, late = def.late, by = by, after = def.after, urgent = def.urgency == 'high',
		client = makeClient(def.client), station = station, start = station.path, stops = stops, reward = reward,
		due = utils.round(Game.time + time, 900), timeout = Game.time + time / 2,
	}
	return true
end

-- The AI's errands first. What does not fit this station waits for another one.
local function fromStock(station)
	local i = 1
	while S.stock[i] and onBoard(station) < M.MAX_ON_BOARD do
		if advertise(S.stock[i].def, 'ai', station) then table.remove(S.stock, i) else i = i + 1 end
	end
end

local function stockNews()
	if #S.stock <= 2 then M.news(string.format('%d missions are left in the stock', #S.stock), 'the stock is low') end
end

-- Missions that follow another one hang where their client lives, once the time has come (cs90)
local function chapters(station)
	for _, def in ipairs(catalog) do
		if def.after and onBoard(station) < M.MAX_ON_BOARD and not titleTaken(def.title) and not Deeds.find({ story = def.id }, 1)[1] then
			local before = Deeds.find({ story = def.after }, 1)[1]
			local p = before and before.result ~= 'ended' and Game.time - before.at > NEXT_CHAPTER and People.known(def.client.name)
			if p and p.home == station.path then advertise(def, 'catalog', station, before) end
		end
	end
end

local function fromCatalog(station, most)
	local fresh, wanted = {}, {}
	for _, def in ipairs(catalog) do
		if not def.after and not S.seen[def.id] and not titleTaken(def.title) then
			table.insert(S.genre == def.genre and wanted or fresh, def)
		end
	end
	if #wanted + #fresh == 0 then S.seen = {}; return end  -- all have been offered: they may come again on another board
	local placed = false
	while most > 0 and #wanted + #fresh > 0 and onBoard(station) < M.MAX_ON_BOARD do
		local from = #wanted > 0 and wanted or fresh
		local def = table.remove(from, Engine.rand:Integer(1, #from))
		if advertise(def, 'catalog', station) then S.seen[def.id] = true; most, placed = most - 1, true end
	end
	if not placed and onBoard(station) < M.MAX_ON_BOARD then S.seen = {} end  -- those that are left do not fit here
end

local onCreateBB = function(station)
	if S.genre == 'off' then return end
	local before = #S.stock
	fromStock(station)
	chapters(station)
	fromCatalog(station, Engine.rand:Integer(1, 2))
	if #S.stock < before then stockNews() end
end

local onUpdateBB = function(station)
	for ref, ad in pairs(ads) do
		if ad.station == station and ad.timeout < Game.time then station:RemoveAdvert(ref) end
	end
	if S.genre == 'off' then return end
	local before = #S.stock
	fromStock(station)
	chapters(station)
	if #S.stock < before then stockNews() end
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The errand on its way

local function tell(m, text)
	Comms.ImportantMessage(text, m.client.name)
	M.heard(m.client.name .. ': ' .. text)
end

-- The client remembers it (cs90). Somebody who was brought to a place stays there
local function remember(m)
	if not m.deed then return end -- combat practice has none
	local moved = m.passenger and m.outcome == 'done'
	People.remember(m.client, moved and m.stops[#m.stops].path or m.start, m.deed)
end

-- 'outcome' is for Deeds.lua (cs89): how it ended, in one of its words
local function close(m, i, change, outcome)
	m.outcome = outcome
	if m.amount then hold():RemoveCommodity(crates, m.amount) end
	if m.passenger then Passengers.DisembarkPassenger(Game.player, m.client) end
	if m.band then -- the law does not hear of it, but they do
		Standing.change(m.band, change > 0 and 'errand' or 'dropped')
	else
		local old = Character.persistent.player.reputation
		Character.persistent.player.reputation = old + change
		Event.Queue('onReputationChanged', old, Character.persistent.player.killcount, old + change, Character.persistent.player.killcount)
	end
	m:Remove()
	remember(m)
	table.remove(S.missions, i)
end

local onPlayerDocked = function(_, station)
	for i = #S.missions, 1, -1 do
		local m = S.missions[i]
		if m.stops[m.at].path == station.path then
			if Game.time > m.due then
				tell(m, m.late and fill(m.late, m) or l.TOO_LATE)
				close(m, i, -REPUTATION, 'late')
				ended(m.title, m.by, 'the player came too late')
			elseif m.passenger and Passengers.CheckEmbarked(Game.player, { m.client }) < 1 then
				tell(m, l.LEFT_BEHIND)
				close(m, i, -REPUTATION, 'passenger_lost')
				ended(m.title, m.by, 'the passenger was not on board')
			elseif m.amount and m.at == #m.stops and hold():CountCommodity(crates) < m.amount then
				tell(m, l.LOST_CARGO)
				close(m, i, -REPUTATION, 'cargo_lost')
				ended(m.title, m.by, 'a part of the cargo was lost on the way')
			else
				m.last = m.stops[m.at].message
				tell(m, fill(m.last, m))
				if m.at == #m.stops then
					PlayerState.AddMoney(m.reward)
					Comms.Message(string.interp(l.PAID, { cash = Format.Money(m.reward, false) }), m.client.name)
					close(m, i, REPUTATION, 'done')
					ended(m.title, m.by, 'finished in time')
				else
					m.at = m.at + 1
					m.location, m.destination = m.stops[m.at].path, m.stops[m.at].path
					Comms.Message(string.interp(l.NEXT_STOP, { station = nameOf(m.location) }), m.client.name)
				end
			end
		end
	end
end

local function openSpace()
	for _, s in ipairs(stations()) do if Game.player:DistanceTo(s) < STATION_NEAR then return false end end
	return true
end

-- What a passenger says on the way, once
local function talks()
	if not S or not Game.player or not Game.system or Game.player:GetFlightState() ~= 'FLYING' then return end
	for _, m in ipairs(S.missions) do
		if m.talk and openSpace() then
			tell(m, fill(m.talk, m))
			m.talk = nil
		end
	end
end

-- The pirate of a dangerous errand (cs11): it comes near the ship, in open space, on the way that was chosen when the errand was accepted
local function ambushes()
	local P = Game.player
	if not S or not P or not Game.system or P:GetFlightState() ~= 'FLYING' then return end
	for _, m in ipairs(S.missions) do
		local a = m.ambush
		if a and m.at == a.leg and m.location:IsSameSystem(Game.system.path) then
			local from = a.leg == 1 and m.start or m.stops[a.leg - 1].path
			local start, open = nil, openSpace()
			for _, s in ipairs(stations()) do if s.path == from then start = s end end
			if a.jump and not a.due then a.due = Game.time + Engine.rand:Number(AFTER_JUMP[1], AFTER_JUMP[2]) end
			if open and (a.due and Game.time > a.due or not a.jump and start and P:DistanceTo(start) > a.after) then
				m.ambush = nil
				Game.SetTimeAcceleration('1x')
				-- One that only wants to shoot must come near at once: from 20 km a ship under full thrust leaves it behind without a shot
				local kind = a.kind or a.toll and 'toll' or 'shoot' -- 'toll' is from r2
				local pirate = ShipBuilder.MakeShipNear(P, MissionUtils.ShipTemplates.GenericPirate, a.threat, START_KM[kind][1], START_KM[kind][2])
				CombatPilots.ready(pirate)
				local best = m.danger and DANGER[m.danger].best
				if best then CombatPilots.atMost(pirate, best) end
				if m.band then pirate:setprop('band', Standing.rival(m.band)) end
				if Standing.passes(Standing.of(pirate)) then -- FORK: cs18: a deal with their band holds here too
					Standing.greet(pirate, true)
					TollTakers.leave(pirate)
				elseif not (kind == 'toll' and TollTakers.send(pirate) or START_KM[kind][1] == 60 and PirateTypes.send(kind, { pirate })) then
					Comms.ImportantMessage(l.AMBUSH, pirate.label)
					TollTakers.news(pirate.label .. ', a pirate, attacks. The mission was dangerous', 'a pirate attacks')
					TollTakers.hunt(pirate)
				end
			end
		end
	end
end

Mission.RegisterType('Errand', l.ERRAND, function(m)
	local text = requestOf(m)
	if m.last then text = text .. '\n\n' .. fill(m.last, m) end
	local details = {
		{ l.MISSION, m.title },
		{ l.NEXT_STOP_LABEL, nameOf(m.location) },
		{ l.STOPS_LEFT, tostring(#m.stops - m.at + 1) },
		{ l.DEADLINE, Format.Date(m.due) },
	}
	if m.passenger then details[#details + 1] = { l.PASSENGER, m.client.name } end
	if m.band then details[#details + 1] = { l.FOR, Standing.title(m.band) } end
	if m.amount then details[#details + 1] = { l.CARGO, dangerWords(m, 'CARGO_TONS') } end
	if m.danger then
		details[#details + 1] = { l.DANGER, l['DANGER_' .. m.danger:upper()] }
	end
	return { description = text, location = m.location, client = m.client, details = details }
end)

local onLeaveSystem = function()
	-- the places in the stock are of the system that the ship leaves
	if #S.stock > 0 then
		S.stock = {}
		M.news('the ship left the star system, so the stock is empty now')
	end
end

local onEnterSystem = function(ship)
	if ship:IsPlayer() then M.news('the ship arrived in ' .. Game.system.name, 'a new star system') end
end

Event.Register('onCreateBB', onCreateBB)
Event.Register('onUpdateBB', onUpdateBB)
Event.Register('onPlayerDocked', onPlayerDocked)
-- cs29: the ship is lost, and with it the cargo or the passenger. Nobody blames the player
Event.Register('onPlayerShipLost', function()
	for i = #S.missions, 1, -1 do
		local m = S.missions[i]
		if m.amount or m.passenger then
			if m.passenger then Passengers.DisembarkPassenger(Game.player, m.client) end
			m.outcome = 'ship_lost'
			m:Remove()
			remember(m)
			table.remove(S.missions, i)
			ended(m.title, m.by, "the player's ship was lost on the way")
		end
	end
end)
Event.Register('onLeaveSystem', function(ship) if ship:IsPlayer() then onLeaveSystem() end end)
Event.Register('onEnterSystem', onEnterSystem)

Event.Register('onGameStart', function()
	S, ads = loaded and loaded.state or newState(), {}
	for _, ad in pairs(loaded and loaded.ads or {}) do place(ad) end
	for _, m in ipairs(S.missions) do MissionUtils.SetupOverdueTimer(m) end
	loaded = nil
	Timer:CallEvery(2, function() talks(); ambushes() end)
end)
Event.Register('onGameEnd', function() S, ads = nil, {} end)

Serializer:Register('StoryMissions', function() return { state = S, ads = ads } end, function(data) loaded = data end)

-- ---------------------------------------------------------------------------------------------------------------------
-- For Bridge.lua, which gives it to the AI

function M.running() return S ~= nil end

function M.genre(new)
	if new and new ~= S.genre then
		S.genre = new
		M.news(new == 'off' and 'the player switched story missions off' or "the player wants the genre '" .. new .. "'", 'the genre changed')
	end
	return S.genre
end

function M.stock() return S.stock end
function M.endings() return S.endings end

function M.adverts()
	local out = {}
	for _, ad in pairs(ads) do if ad.by == 'ai' then out[#out + 1] = { title = ad.title, station = ad.station.label } end end
	return out
end

function M.accepted()
	local out = {}
	for _, m in ipairs(S.missions) do if m.by == 'ai' then out[#out + 1] = { title = m.title, stop = m.at, stops = #m.stops, late = Game.time > m.due } end end
	return out
end

-- What the game itself has to check: names of places and of the powers that be
local function worldProblems(def)
	local out = {}
	local texts, isStop = Check.texts(def), {}
	for _, stop in ipairs(def.stops) do isStop[stop.place] = true end
	for _, s in ipairs(stations()) do
		local name = s.label:lower()
		for where, text in pairs(texts) do
			local from, to = text:lower():find(name, 1, true)
			if #name > 3 and from and not text:sub(from - 1, from - 1):find('%w') and not text:sub(to + 1, to + 1):find('%w') then
				out[#out + 1] = string.format("'%s' names the station %s. %s", where, s.label,
					isStop[handleOf(s)] and 'Write {stop1}, {stop2} or {stop3}' or 'It is not a stop, so the pilot would fly to the wrong place')
			end
		end
	end
	local faction, client = Game.system.faction, def.client.name:lower()
	for _, name in ipairs { faction.name, faction.policeName, faction.militaryName, Lang.GetResource('ui-core').POLICE } do
		if name and #name > 3 and client:find(name:lower(), 1, true) then out[#out + 1] = "'client.name' may not be the name of the police or of a power: " .. name end
	end
	if titleTaken(def.title) then out[#out + 1] = 'a mission with this title exists already, or ended a short time ago' end
	return out
end

-- Where the advert would hang: this board, or for a ship in space the nearest station
local function likelyStart()
	local dock = Game.player:GetDockedWith()
	if dock then return dock end
	local best
	for _, s in ipairs(stations()) do if not best or Game.player:DistanceTo(s) < Game.player:DistanceTo(best) then best = s end end
	return best
end

-- Returns { problems } or { pay, deadline, at }. Nothing is changed.
function M.check(def)
	local problems = Check.problems(def, false)
	if #problems > 0 then return { problems = problems } end
	problems = worldProblems(def)
	local start = likelyStart()
	local far = false
	for _, stop in ipairs(def.stops) do far = far or stop.place == 'star:near' end
	if not start or #stations() < 2 and not far then
		problems[#problems + 1] = 'this star system has fewer than two stations, so only errands to another star (star:near) are possible here'
		return { problems = problems }
	end
	local unknown = def.pirates and strangers()
	if unknown then problems[#problems + 1] = unknown end
	local stops, why, elsewhere = findStops(def, start)
	if not stops and elsewhere then
		-- it cannot hang here, but on another board. Try them all
		for _, s in ipairs(stations()) do
			if not stops then stops = findStops(def, s); if stops then start = s end end
		end
		if not stops then why = 'there is no station where this advert could hang' end
	end
	if not stops then problems[#problems + 1] = why end
	if #problems > 0 then return { problems = problems } end
	local pay, time = payAndTime(def, stops)
	return { pay = pay, days = time / 86400, from = start.label, danger = def.dangerous and 'the game picks low, middle or high for each advert. It then pays more than this, and a pirate may wait on the way' or nil }
end

-- Checks again and takes it. When the ship is docked, it goes to that board at once if there is room.
function M.offer(def)
	if S.genre == 'off' then return { problems = { 'the player has switched story missions off' } } end
	if #S.stock >= M.MAX_STOCK then return { problems = { 'the stock is full. Use story_wait' } } end
	local result = M.check(def)
	if result.problems then return result end
	local dock = Game.player:GetDockedWith()
	if dock and SpaceStation.adverts[dock] and onBoard(dock) < M.MAX_ON_BOARD and advertise(def, 'ai', dock) then
		result.where = 'on the board of ' .. dock.label
	else
		table.insert(S.stock, { def = def, number = S.nextNumber })
		result.where, result.number = 'in the stock', 'mission:' .. S.nextNumber
		S.nextNumber = S.nextNumber + 1
	end
	return result
end

function M.withdraw(title)
	local want = title:lower()
	for i, item in ipairs(S.stock) do
		if item.def.title:lower() == want then table.remove(S.stock, i); return true end
	end
	for ref, ad in pairs(ads) do
		if ad.by == 'ai' and ad.title:lower() == want then
			if SpaceStation.lockedAdvert == ref then error('the player is reading it now. Nothing was done.', 0) end
			ads[ref] = nil  -- first, so that it does not count as an ending
			ad.station:RemoveAdvert(ref)
			return true
		end
	end
	return false
end

-- For the storyteller: what is possible here
function M.possible()
	local band = Standing.band()
	return { other_stars = canJump() and #otherStars() > 0, free_cabins = Passengers.CountFreeBerths(Game.player), free_hold_t = hold():GetFreeSpace(),
		pirates = band and { band = Standing.name(band), rival = Standing.name(Standing.rival(band)), would_hire = not strangers() } or nil }
end

M.stations, M.handleOf, M.catalogSize = stations, handleOf, #catalog

return M
