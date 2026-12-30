-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

local Game		= require 'Game'
local Lang		= require 'Lang'
local InfoView	= require 'pigui.views.info-view'
local PiGuiFace = require 'pigui.libs.face'
local Hiring = require 'modules.CrewContracts.CrewContracts' -- FORK: cs70
local CrewWork = require 'modules.CrewWork.CrewWork' -- FORK: cs73 -- CustomCodeDoc/change-sets/cs73-hull-repair-takes-time.md
local HullRepair = require 'modules.CrewWork.HullRepair' -- FORK: cs73
local PartHealth = require 'PartHealth' -- FORK: cs75 -- CustomCodeDoc/change-sets/cs75-repair-parts.md
local PartMend = require 'modules.CrewWork.PartMend' -- FORK: cs75
local PartFit = require 'modules.CrewWork.PartFit' -- FORK: cs67 -- CustomCodeDoc/change-sets/cs67-fit-in-flight.md

local ui = require 'pigui'
local textTable = require 'pigui.libs.text-table'

local l = Lang.GetResource("ui-core")
local lcrew = Lang.GetResource("module-crewcontracts")
local lwork = Lang.GetResource("module-crewwork") -- FORK: cs73
local lparts = Lang.GetResource("module-spareparts") -- FORK: cs67
local lage = Lang.GetResource("module-age") -- FORK: cs30 -- CustomCodeDoc/change-sets/cs30-age.md
local pionillium = ui.fonts.pionillium
local orbiteer = ui.fonts.orbiteer
local colors = ui.theme.colors

local itemSpacing = ui.rescaleUI(Vector2(6, 12), Vector2(1600, 900))

-- Anti-abuse feature - this locks out the piloting commands based on a timer.
-- It knows when the crew were last checked for a piloting skill, and prevents
-- the player drumming the button until it works.
local pilotLockoutTimer = 0
local pilotLockoutTimeout = 30 -- Half a minute (in seconds)

-- Cached state about the UI screen
local lastTaskResult = ""
local cachedCrewList = nil
local inspectingCrewMember = nil

local checkPilotLockout = function ()
	return Game.time > pilotLockoutTimer + pilotLockoutTimeout
end

local pilotLockout = function ()
	pilotLockoutTimer = Game.time
end

-- Very local function used by functions in crewTasks
local testCrewMember = function (attribute,playerOK)
	for crewMember in Game.player:EachCrewMember() do
		local result = crewMember:TestRoll(attribute)
		if (playerOK or not crewMember.player) and result then
			return crewMember,result
		end
	end
	return false
end

-- A table of task functions, keyed by their description, which will set feedback.
-- They take no arguments, and are connected to buttons.
local crewTasks = {
	-- FORK: cs73 -- the hull repair takes time now, and has its own lines on this page: drawWork
	DESTROY_ENEMY_SHIP = function ()
		local crewMember = checkPilotLockout() and testCrewMember('piloting')
		if not crewMember then
			pilotLockout()
			return (l.THERE_IS_NOBODY_ELSE_ON_BOARD_ABLE_TO_FLY_THIS_SHIP)
		end
		if Game.player.flightState ~= 'FLYING'
		then
			return (({
				DOCKED = l.YOU_MUST_REQUEST_LAUNCH_CLEARANCE_FIRST_COMMANDER,
				LANDED = l.YOU_MUST_LAUNCH_FIRST_COMMANDER,
				JUMPING = l.WE_ARE_IN_HYPERSPACE_COMMANDER,
				HYPERSPACE = l.WE_ARE_IN_HYPERSPACE_COMMANDER,
				DOCKING = l.THE_SHIP_IS_UNDER_STATION_CONTROL_COMMANDER,
				UNDOCKING = l.THE_SHIP_IS_UNDER_STATION_CONTROL_COMMANDER,
			})[Game.player.flightState])
		elseif not Game.player:GetCombatTarget() then
			return (l.YOU_MUST_FIRST_SELECT_A_COMBAT_TARGET_COMMANDER)
		else
			Game.player:AIKill(Game.player:GetCombatTarget())
			return (l.PILOT_SEAT_IS_NOW_OCCUPIED_BY_NAME:interp({name = crewMember.name}))
		end
	end,

	DOCK_AT_CURRENT_TARGET = function ()
		local crewMember = checkPilotLockout() and testCrewMember('piloting')
		if not crewMember then
			pilotLockout()
			return (l.THERE_IS_NOBODY_ELSE_ON_BOARD_ABLE_TO_FLY_THIS_SHIP)
		end
		local target = Game.player:GetNavTarget()
		if Game.player.flightState ~= 'FLYING'
		then
			return (({
				DOCKED = l.YOU_MUST_REQUEST_LAUNCH_CLEARANCE_FIRST_COMMANDER,
				LANDED = l.YOU_MUST_LAUNCH_FIRST_COMMANDER,
				JUMPING = l.WE_ARE_IN_HYPERSPACE_COMMANDER,
				HYPERSPACE = l.WE_ARE_IN_HYPERSPACE_COMMANDER,
				DOCKING = l.THE_SHIP_IS_UNDER_STATION_CONTROL_COMMANDER,
				UNDOCKING = l.THE_SHIP_IS_UNDER_STATION_CONTROL_COMMANDER
			})[Game.player.flightState])
		elseif not (target and target:isa('SpaceStation')) then
			return (l.YOU_MUST_FIRST_SELECT_A_SUITABLE_NAVIGATION_TARGET_COMMANDER)
		else
			Game.player:AIDockWith(target)
			return (l.PILOT_SEAT_IS_NOW_OCCUPIED_BY_NAME:interp({name = crewMember.name}))
		end
	end
}

local dismissButton = function(crewMember)
	if Hiring.dismiss(crewMember) then -- FORK: cs70 -- CustomCodeDoc/change-sets/cs70-ai-hires-crew.md
		cachedCrewList = nil
		inspectingCrewMember = nil
	end
end

-- Function that creates the crew list
local function makeCrewList()
	local t = {
		separated = true, headerOnly = true,
		{ l.NAME_PERSON, lage.AGE --[[ FORK: cs30 ]], l.POSITION, l.WAGE, l.OWED, l.NEXT_PAID, "", font = orbiteer.heading }
	}

	local wageTotal = 0
	local owedTotal = 0

	-- Create a row for each crew member
	for crewMember in Game.player:EachCrewMember() do
		local crewWage = (crewMember.contract and crewMember.contract.wage or 0)
		local crewOwed = (crewMember.contract and crewMember.contract.outstanding or 0)
		wageTotal = wageTotal + crewWage
		owedTotal = owedTotal + crewOwed

		table.insert(t, {
			crewMember.name,
			tostring(crewMember:GetAge()), -- FORK: cs30
			crewMember.title or l.GENERAL_CREW,
			{ ui.Format.Money(crewWage), color = colors.econProfit },
			{ ui.Format.Money(crewOwed), color = colors.econLoss },
			crewMember.contract and ui.Format.Date(crewMember.contract.payday) or "",
			function()
				if ui.button(l.MORE_INFO .. '##' .. crewMember.name, Vector2(-1, 0)) then
					inspectingCrewMember = crewMember
				end
			end
		})
	end

	table.insert(t, {
		false,
		false, -- FORK: cs30
		{ l.TOTAL,						color = colors.alertYellow },
		{ ui.Format.Money(wageTotal),	color = colors.econProfit },
		{ ui.Format.Money(owedTotal),	color = colors.econLoss },
		false,
		false
	})

	return t
end

-- FORK: cs73 -- the work that takes time, with its time lines, and the button for the hull repair
local function drawWork()
	ui.withFont(orbiteer.heading, function() ui.text(lwork.WORK .. ":") end)
	local ended
	for i, job in ipairs(CrewWork.jobs()) do
		local why, left = CrewWork.waits(job), CrewWork.hoursLeft(job)
		ui.text(CrewWork.label(job) .. ": " .. (why and lwork.WAITS:interp({ why = why }) or lwork.LEFT:interp({ hours = string.format("%.1f", left), names = CrewWork.names(job.people) })))
		ui.progressBar(job.done, Vector2(ui.getColumnWidth() * 0.5, 0), string.format("%d%%", math.floor(job.done * 100)))
		ui.sameLine()
		if ui.button((job.paused and lwork.GO_ON or lwork.PAUSE) .. "##pause" .. i, Vector2(0, 0)) then CrewWork.pause(job, not job.paused) end
		ui.sameLine()
		if ui.button(lwork.STOP .. "##work" .. i, Vector2(0, 0)) then ended = job end
	end
	if ended then CrewWork.stop(ended) end

	local plan, why = HullRepair.plan()
	if not plan then ui.text(lwork.NO_REPAIR:interp({ why = why }))
	elseif ui.button(lwork.REPAIR_HULL:interp({ tons = plan.data.tons, hours = string.format("%.1f", plan.hours), names = CrewWork.names(plan.people) }), Vector2(0, 0)) then
		CrewWork.start(plan)
	end

	-- FORK: cs67 -- the parts in the hold
	local chosen
	for i, offer in ipairs(PartFit.offers()) do
		local name, fit = offer.part:GetName(), offer.plan
		if fit then
			local text = fit.old and lparts.CREW_FIT_SWAP or lparts.CREW_FIT
			if ui.button(text:interp({ name = name, old = fit.old and fit.old:GetName(), hours = string.format("%.1f", fit.hours), names = CrewWork.names(fit.people) }) .. "##fit" .. i, Vector2(0, 0)) then chosen = fit end
			if fit.may_fail then ui.sameLine(); ui.text(lparts.CREW_MAY_FAIL) end
		else ui.text(lparts.CREW_CANNOT:interp({ name = name, why = offer.why })) end
	end
	-- FORK: cs75 -- the damaged parts
	for i, offer in ipairs(PartMend.offers()) do
		local name, percent, mend = offer.part:GetName(), string.format("%d", PartHealth.of(offer.part) * 100), offer.plan
		if mend then
			if ui.button(lparts.CREW_MEND:interp({ name = name, percent = percent, tons = mend.data.alloys, hours = string.format("%.1f", mend.hours), names = CrewWork.names(mend.people) }) .. "##mend" .. i, Vector2(0, 0)) then chosen = mend end
		else ui.text(lparts.CREW_MEND_CANNOT:interp({ name = name, percent = percent, why = offer.why })) end
	end
	if chosen then CrewWork.start(chosen) end
end

local function drawCrewList(crewList)
	textTable.drawTable(7, nil, crewList) -- FORK: cs30, 6 without the age

	ui.newLine()
	ui.withFont(orbiteer.heading, function() ui.text(l.GIVE_ORDERS_TO_CREW .. ":") end)
	for label, task in pairs(crewTasks) do
		if ui.button(l[label], Vector2(0, 0)) then lastTaskResult = task() end
		ui.sameLine()
	end
	ui.newLine()
	ui.text(lastTaskResult)
	ui.newLine()
	drawWork() -- FORK: cs73
end

local crewFace = nil
local function drawCrewInfo(crew)
	if not crewFace or crewFace.character ~= crew then
		crewFace = PiGuiFace.New(crew)
	end

	local spacing = InfoView.windowPadding.x * 2.0
	local info_column_width = (ui.getColumnWidth() - spacing) / 2
	ui.child("PlayerInfoDetails", Vector2(info_column_width, 0), function()
		ui.withFont(orbiteer.heading, function() ui.text(crew.name) end)
		ui.newLine()

		-- FORK: cs30
		textTable.draw({
			{ lage.AGE .. ":",	tostring(crew:GetAge()) },
			{ lage.BORN .. ":",	crew:GetBirthday() },
		})
		ui.newLine()

		textTable.withHeading(l.QUALIFICATION_SCORES, orbiteer.body, {
			{ l.ENGINEERING,	crew.engineering },
			{ l.PILOTING,		crew.piloting },
			{ l.NAVIGATION,		crew.navigation },
			{ l.SENSORS,		crew.sensors },
		})
		ui.newLine()
		textTable.withHeading(l.REPUTATION, orbiteer.body, {
			{ l.RATING,			l[crew:GetCombatRating()] },
			{ l.KILLS,			ui.Format.Number(crew.killcount) },
			{ l.REPUTATION..":",l[crew:GetReputationRating()] },
		})

		if not crew.player then
			ui.newLine()
			ui.withFont(orbiteer.body, function() ui.text(l.EMPLOYMENT) end)

			if Game.player.flightState == 'DOCKED' then
				if ui.button(l.DISMISS, Vector2(0, 0)) then dismissButton(crew) end
			end

			if false then -- TODO: implement me!
				ui.sameLine()
				if ui.button(l.NEGOTIATE, Vector2(0, 0)) then openNegotiateWindow() end
			end
		end

		ui.newLine()
		if ui.button(lcrew.GO_BACK, Vector2(0, 0)) then inspectingCrewMember = nil end
	end)

	ui.sameLine(0, spacing)

	ui.child("PlayerView", Vector2(info_column_width, 0), function()
		crewFace:render()
	end)
end

require 'Event'.Register('onGameEnd', function()
	cachedCrewList = nil
	inspectingCrewMember = nil
	lastTaskResult = ""
end)

-- FORK: cs70. The AI can hire and dismiss while this page is open
require 'Event'.Register('onJoinCrew', function() cachedCrewList = nil end)
require 'Event'.Register('onLeaveCrew', function(_, crewMember)
	cachedCrewList = nil
	if inspectingCrewMember == crewMember then inspectingCrewMember = nil end
end)

InfoView:registerView({
    id = "crew",
    name = l.CREW_ROSTER,
    icon = ui.theme.icons.roster,
    showView = true,
	draw = function()
		ui.withStyleVars({ItemSpacing = itemSpacing}, function()
			ui.withFont(pionillium.body, function()
				if inspectingCrewMember then
					drawCrewInfo(inspectingCrewMember)
				else
					cachedCrewList = cachedCrewList or makeCrewList()
					drawCrewList(cachedCrewList)
				end
			end)
		end)
	end,
	refresh = function()
		cachedCrewList = makeCrewList()
		inspectingCrewMember = nil
		lastTaskResult = ""
	end,
	debugReload = function()
		package.reimport()
	end
})
