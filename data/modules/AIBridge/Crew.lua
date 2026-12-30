-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs70 -- CustomCodeDoc/change-sets/cs70-ai-hires-crew.md
--
-- The crew: who is on board, who can be hired at the station, and the orders that test, haggle, hire and dismiss. The rules are those of
-- the player's own buttons, in CrewContracts.lua and, for work that takes time (cs73), CrewWork.lua. The AI knows what the player sees, and no more: a candidate's skills only from a test.

local CrewWork = require 'modules.CrewWork.CrewWork' -- cs73
local Event = require 'Event'
local Format = require 'Format'
local Game = require 'Game'
local Hiring = require 'modules.CrewContracts.CrewContracts'
local HullRepair = require 'modules.CrewWork.HullRepair' -- cs73
local PartFit = require 'modules.CrewWork.PartFit' -- cs67
local PartMend = require 'modules.CrewWork.PartMend' -- cs75
local Parts = require 'modules.AIBridge.Parts' -- cs67
local PlayerState = require 'PlayerState'
local ShipDef = require 'ShipDef'

local Crew = {}

local SKILLS = { 'engineering', 'piloting', 'navigation', 'sensors' }
local FEW_WEEKS = 8  -- with money for fewer weeks of wages than this, the question says so

local function round(x) return math.floor(x + 0.5) end
local function money(x) return Format.Money(x, true) end
local function no(text) error(text .. '. Nothing was done.', 0) end

-- ---------------------------------------------------------------------------------------------------------------------
-- Handles. One belongs to the person, and stays theirs when they come on board

local handles, count = setmetatable({}, { __mode = 'k' }), 0

local function handleOf(c)
	if not handles[c] then count = count + 1; handles[c] = 'person:' .. count end
	return handles[c]
end

-- What was said to each candidate on this visit: { tested, haggled, wage, refused }. An AI could ask until it hears yes, so it
-- gets one test and one try at a lower wage, and after a no only a higher wage counts as a new offer
local talks = setmetatable({}, { __mode = 'k' })
local function talk(c) talks[c] = talks[c] or {}; return talks[c] end
local function forget() talks = setmetatable({}, { __mode = 'k' }) end
Event.Register('onShipUndocked', function(ship) if ship:IsPlayer() then forget() end end)
Event.Register('onGameEnd', forget)

local function asks(c) return talk(c).wage or c.estimatedWage end

-- ---------------------------------------------------------------------------------------------------------------------

-- Seats and cabins together, and how many of them are seats (cs71)
local function freePlaces() return Game.player:GetFreeCrewPlaces() end

local function wages()
	local week, owed = 0, 0
	for c in Game.player:EachCrewMember() do
		if c.contract then week, owed = week + c.contract.wage, owed + c.contract.outstanding end
	end
	return week, owed
end

local function called(c) return c.name .. (c.title and ', ' .. c.title or '') end

local function candidate(station, handle)
	if not handle then no "'person' is needed: a handle from 'candidates'" end
	for _, c in ipairs(Hiring.peopleAt(station)) do if handles[c] == handle then return c end end
	no("there is nobody '" .. handle .. "' for hire here. 'candidates' lists them")
end

local function member(handle)
	if not handle then no "'person' is needed: a handle from 'list'" end
	for c in Game.player:EachCrewMember() do
		if handles[c] == handle then
			if c.player then no 'that is the player' end
			return c
		end
	end
	no("there is nobody '" .. handle .. "' on board. 'list' shows the crew")
end

-- ---------------------------------------------------------------------------------------------------------------------
-- What the AI can read

-- The work that runs (cs73)
local function work(tools)
	local out = tools.array()
	for i, job in ipairs(CrewWork.jobs()) do
		local left = CrewWork.hoursLeft(job)
		out[i] = { job = CrewWork.label(job), people = CrewWork.names(job.people), done_percent = math.floor(job.done * 100), hours_left = left and round(left * 10) / 10 or nil, waits_because = CrewWork.waits(job) }
	end
	return out
end

local function list(_, tools)
	local people, def = tools.array(), ShipDef[Game.player.shipId]
	for c in Game.player:EachCrewMember() do
		local skills, contract = {}, c.contract
		for _, s in ipairs(SKILLS) do skills[s] = c[s] end
		people[#people + 1] = {
			person = handleOf(c), is_the_player = c.player or nil, name = c.name, title = c.title, age = c:GetAge(), skills = skills,
			engineering_level = CrewWork.level(c), works_on = CrewWork.jobOf(c) and CrewWork.label(CrewWork.jobOf(c)) or nil,
			wage_per_week = contract and round(contract.wage) or nil, we_owe = contract and contract.outstanding > 0 and round(contract.outstanding) or nil,
			next_pay_in_days = contract and round((contract.payday - Game.time) / 8640) / 10 or nil,
		}
	end
	local week, owed = wages()
	local places, seats = freePlaces()
	return { crew = people, work = work(tools), free_places = places, free_seats = seats, crew_in_passenger_cabins = Game.player:GetCrewInCabins(), needed_to_launch = def.minCrew, wages_per_week = round(week), we_owe = owed > 0 and round(owed) or nil, money = round(PlayerState.GetMoney()),
		note = 'a skill of 34 is average, 45 is very good. The player has 15 at the start' }
end

local function candidates(_, tools)
	local station = tools.station()
	local people = tools.array()
	for _, c in ipairs(Hiring.peopleAt(station)) do
		local t = talk(c)
		people[#people + 1] = { person = handleOf(c), name = c.name, title = c.title, age = c:GetAge(), experience = Hiring.experience(c), asks_per_week = round(asks(c)),
			test = t.tested, may_be_asked_for_less = not t.haggled, said_no_to = t.refused and round(t.refused) or nil }
	end
	local week = wages()
	local places, seats = freePlaces()
	return { station = station.label, candidates = people, free_places = places, free_seats = seats, wages_per_week_now = round(week), money = round(PlayerState.GetMoney()),
		note = #people == 0 and 'nobody is for hire here now' or "the wage counts all four skills, also those we do not need. 'test' shows them, roughly. " .. (places == 0 and 'THERE IS NO FREE PLACE for one more on this ship: no seat and no free passenger cabin' or seats == 0 and "All seats are taken, so one more would live in a passenger cabin. 'hire' asks the player" or "'hire' asks the player") }
end

-- ---------------------------------------------------------------------------------------------------------------------
-- The orders

local function test(a, tools)
	tools.mayFly()
	local c = candidate(tools.station(), a.person)
	local t = talk(c)
	if t.tested then no(c.name .. " has already done a test on this visit: 'candidates' has the result") end
	t.tested = Hiring.test(c)
	return { person = a.person, name = c.name, test = t.tested, asks_per_week = round(asks(c)), note = 'percent of ten tries in each skill, so it is rough. Candidates do not like a test' }
end

local function haggle(a, tools)
	tools.mayFly()
	local c = candidate(tools.station(), a.person)
	local t, by = talk(c), a.lower_by or 5
	if by ~= 5 and by ~= 10 then no "'lower_by' is 5 or 10" end
	if t.haggled then no(c.name .. ' has already heard a lower offer on this visit') end
	t.haggled = true
	local lower = Hiring.lower(c, asks(c), by)
	t.wage = lower or t.wage
	return { person = a.person, name = c.name, agreed = lower ~= nil, asks_per_week = round(asks(c)) }
end

local function hire(a, tools)
	local station = tools.station()
	local c = candidate(station, a.person)
	local t, wage = talk(c), a.wage or asks(c)
	if wage ~= wage or wage < asks(c) then no(c.name .. ' asks for ' .. money(asks(c)) .. " a week. For less, use 'haggle' first") end
	if wage > asks(c) + 100 then no 'that is more than $100 above what they ask' end
	if t.refused and wage <= t.refused then no(c.name .. ' said no to ' .. money(t.refused) .. ' a week. Only a higher wage is a new offer') end
	if freePlaces() == 0 then no 'there is no free place on this ship for one more: no seat and no free passenger cabin' end
	local _, seats = freePlaces()

	local week = wages() + wage
	local text = string.format('Hire %s, age %d, for %s a week%s', called(c), c:GetAge(), money(wage), week > wage and '. All wages are then ' .. money(week) .. ' a week' or '')
	if seats == 0 then text = text .. '. There is no free seat, so ' .. c.name .. ' lives in a passenger cabin, and that place is not free for passengers' end
	local weeks = math.floor(PlayerState.GetMoney() / week)
	if weeks < FEW_WEEKS then text = text .. string.format('. CAREFUL: our money pays that for %d week%s', weeks, weeks == 1 and '' or 's') end

	return tools.ask(text, function()
		if Game.player:GetDockedWith() ~= station then error('the ship has left the station', 0) end
		if candidate(station, a.person) ~= c or asks(c) > wage then error(c.name .. ' now asks for more', 0) end
		local places, seatsNow = freePlaces()
		if places == 0 then error('there is no free place any more', 0) end
		if seats > 0 and seatsNow == 0 then error('the last seat is taken now, and only a cabin is free', 0) end
		if wage > asks(c) then Hiring.raise(c, asks(c), wage - asks(c)); t.wage = nil end
		local answer = Hiring.signOn(station, c, wage)
		if answer == 'refused' then
			t.refused = wage
			error(c.name .. ' does not take the offer. A higher wage may help', 0)
		elseif answer ~= 'hired' then error('there is no place for ' .. c.name, 0) end
		talks[c] = nil
		return c.name .. ' is on board.'
	end)
end

local function dismiss(a, tools)
	local station = tools.station()
	local c = member(a.person)
	local def, owed = ShipDef[Game.player.shipId], c.contract and c.contract.outstanding or 0
	local text = 'Dismiss ' .. called(c)
	if owed > 0 then text = text .. '. We still owe ' .. money(owed) .. ', and that is lost to them' .. (owed > Hiring.FRAUD and ', which is a CRIME' or '') end
	if Game.player:CrewNumber() - 1 < def.minCrew then text = text .. string.format('. The ship cannot launch then: it needs a crew of %d', def.minCrew) end
	-- Nobody is asked in full autonomy, so the AI has to say it again on purpose, as with the parts of the ship (cs40)
	if tools.fullAutonomy() and not a.sure then no(text .. '? This ends the contract. If you still want it, repeat the order with sure: true, and tell the player why') end
	return tools.ask(text, function()
		if Game.player:GetDockedWith() ~= station then error('the ship has left the station', 0) end
		if not Hiring.dismiss(member(a.person)) then error(c.name .. ' could not be dismissed', 0) end
	end)
end

-- The AI has no hands: it asks people. The captain is always asked, also in full autonomy. The crew then say yes by themselves
local function named(a)
	if not a.person then return nil end
	for c in Game.player:EachCrewMember() do if handles[c] == a.person then return { c } end end
	no("there is nobody '" .. a.person .. "' on board. 'list' shows the crew")
end

local function withCaptain(people)
	for _, c in ipairs(people) do if c.player then return true end end
	return false
end

local function repair(a, tools)
	local who = named(a)
	if who then -- the one with this name
	elseif tools.fullAutonomy() and HullRepair.plan('crew') then who = 'crew' end
	local plan, why = HullRepair.plan(who)
	if not plan then no(why) end
	local text = string.format('Repair the hull from %d%% to %d%% with %d t of our metal alloys: %s, about %.1f hours. Work waits while the engines burn', plan.from, plan.to, plan.data.tons, CrewWork.names(plan.people), plan.hours)
	return tools.ask(text, function()
		local now, reason = HullRepair.plan(plan.people)
		if not now then error(reason, 0) end
		if now.data.tons > plan.data.tons then now.data.tons = plan.data.tons end
		local job, problem = CrewWork.start(now)
		if not job then error(problem, 0) end
		return 'The work has started.'
	end, false, withCaptain(plan.people))
end

-- cs67: people on board fit a part from the hold. The same rule: somebody has to say yes
local function fitPart(a, tools)
	if not a.part then no "'part' is needed: a spare from pioneer_station 'installed'" end
	local part, old, who = Parts.findSpare(a.part), a.instead_of and Parts.find(a.instead_of) or nil, named(a)
	if not who and tools.fullAutonomy() and PartFit.plan(part, old, 'crew') then who = 'crew' end
	local plan, why = PartFit.plan(part, old, who)
	if not plan then no(why) end
	old = plan.old
	local text = string.format('Fit %s from the hold%s: %s, about %.1f hours. Work waits while the engines burn%s', part:GetName(), old and ', and put ' .. old:GetName() .. ' into the hold' or '',
		CrewWork.names(plan.people), plan.hours, plan.may_fail and '. CAREFUL: it is hard for them, and in 1 of 4 tries the part is damaged' or '')
	return tools.ask(text, function()
		local now, reason = PartFit.plan(part, old, plan.people)
		if not now then error(reason, 0) end
		if now.old ~= old then error('its place is taken now', 0) end
		local job, problem = CrewWork.start(now)
		if not job then error(problem, 0) end
		return 'The work has started.'
	end, false, withCaptain(plan.people))
end

local function stopWork(a)
	local all, job = CrewWork.jobs(), nil
	if #all == 0 then no 'nobody works on anything' end
	if a.person then
		for c in Game.player:EachCrewMember() do if handles[c] == a.person then job = CrewWork.jobOf(c) end end
		if not job then no "this person does not work on anything. 'list' shows the work" end
	elseif #all == 1 then job = all[1]
	else no "there is more than one job: name a 'person' who works on it" end
	local label = CrewWork.label(job)
	CrewWork.stop(job)
	return { stopped = label, note = 'what is finished stays' }
end

-- cs75: people on board repair a damaged part. Again somebody has to say yes
local function repairPart(a, tools)
	if not a.part then no "'part' is needed: a damaged part from pioneer_station 'installed'" end
	local part, who = Parts.findAny(a.part), named(a)
	if not who and tools.fullAutonomy() and PartMend.plan(part, 'crew') then who = 'crew' end
	local plan, why = PartMend.plan(part, who)
	if not plan then no(why) end
	local text = string.format('Repair %s with %d t of metal alloys: %s, about %.1f hours. Work waits while the engines burn%s', part:GetName(), plan.data.alloys, CrewWork.names(plan.people), plan.hours,
		plan.may_fail and '. CAREFUL: it is hard for them, and in 1 of 4 tries only the alloys are gone' or '')
	return tools.ask(text, function()
		local now, reason = PartMend.plan(part, plan.people)
		if not now then error(reason, 0) end
		local job, problem = CrewWork.start(now)
		if not job then error(problem, 0) end
		return 'The work has started.'
	end, false, withCaptain(plan.people))
end

local actions = { repair_part = repairPart, repair_hull = repair, fit_part = fitPart, stop_work = stopWork, list = list, candidates = candidates, test = test, haggle = haggle, hire = hire, dismiss = dismiss }

-- 'tools' are the functions of AIBridge.lua that this file needs: array, station, ask, mayFly, fullAutonomy
function Crew.run(a, tools)
	local action = actions[a.action]
	if not action then no "'action' must be list, candidates, test, haggle, hire, dismiss, repair_hull, fit_part, repair_part or stop_work" end
	if tools.practice() and action ~= list then no 'not in a practice game' end
	return action(a, tools)
end

-- For the check before a launch: the money does not reach the next pay day. Or nil
function Crew.warning()
	local week, owed = wages()
	if week + owed > 0 and PlayerState.GetMoney() < week + owed then
		return string.format('the crew costs %s a week%s, and we have %s', money(week), owed > 0 and ', and we owe them ' .. money(owed) or '', money(PlayerState.GetMoney()))
	end
end

return Crew
