-- Copyright (c) 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- cs28 -- CustomCodeDoc/change-sets/cs28-ship-computer.md
--
-- Not a part of the game: a script puts it into a copy of the data. It does what a player does in combat practice: opens it,
-- switches the ship computer on, and starts one fight after the other. The log then has every decision and every result.

local Engine = require 'Engine'
local Plan = require 'modules.FlyShipComputer.Plan' -- { fights = { scenario, ... }, computer = true or false, limit_s = 300 }
-- Also: parts = { ... }, other speeds. program = 'name', another file of data/programs. take = 'button' or 'autopilot', when it attacks, 20 seconds into the fight at the earliest
local Practice = require 'modules.AIBridge.Practice'
local ShipComputer = require 'modules.ShipComputer.ShipComputer'
local Game = require 'Game'
local Space = require 'Space'
local ui = require 'pigui'

local WAIT_S = 30        -- a new practice game begins by itself after one fight. Only when it does not, the menu is used again

local at, opened, asked, since, told = 1, nil, nil, nil, 0

for name, value in pairs(Plan.parts or {}) do ShipComputer.parts[name] = value end

if Plan.program then ShipComputer.programs[1].id = Plan.program end

local function say(text) print('[FLY] ' .. text) end

-- The next fight, when this one has a result
local function count()
	if at > 0 and #Practice.results >= at then at, asked, since = at + 1, nil, nil end
	if at > #Plan.fights then say('END'); at = -1 end
	return at > 0
end

ui.registerModule('mainMenu', { id = 'fly-ship-computer', draw = function()
	if not count() then return end
	if not opened or not asked or Engine.nowTime - opened > WAIT_S then opened = Engine.nowTime; asked = nil; Practice.open() end
end })

ui.registerModule('game', { id = 'fly-ship-computer', draw = function()
	if at < 0 or not Practice.active or not count() then return end
	if Engine.nowTime - told > 5 then -- when a fight does not go on, this says why
		told = Engine.nowTime
		local P, near = Game.player, {}
		for _, s in ipairs(Space.GetBodies('Ship')) do if s ~= P then near[#near + 1] = s end end
		table.sort(near, function(a, b) return P:DistanceTo(a) < P:DistanceTo(b) end)
		for i, s in ipairs(near) do near[i] = string.format('%s %.1f km', s.label, P:DistanceTo(s) / 1000) end
		say(string.format('STATUS time %s (asked %s), fighting %s, shields %.0f, hull %.0f, computer %s, autopilot %s, %s', Game.GetTimeAcceleration(), Game.GetRequestedTimeAcceleration(), tostring(Practice.fighting()),
			P:GetShieldsPercent() or -1, P:GetHullPercent(), ShipComputer.isOn() and 'on' or 'off', tostring(P:GetCurrentAICommand()), table.concat(near, ', ', 1, math.min(#near, 4))))
	end
	if not asked then
		if Plan.computer and not ShipComputer.isOn() and not ShipComputer.on() then say('ERROR the ship computer does not switch on') end
		asked, opened = true, Engine.nowTime
		say('BEGIN ' .. Plan.fights[at])
		Practice.start(Plan.fights[at])
	elseif not Practice.fighting() then
		-- The fight waits for full shields, about half a minute. That is not what is measured here
		for _, s in ipairs(Space.GetBodies('Ship')) do if s == Game.player or s.label:find('^PIRATE') then s:SetShieldsPercent(100) end end
	else
		since = since or Game.time
		if Plan.take and Game.time - since > 20 then
			if ShipComputer.isOn() and Game.player:GetCurrentAICommand() then
				say('TAKE ' .. Plan.take)
				if Plan.take == 'button' then ShipComputer.takeControls() else Game.player:CancelAI() end
			end
		elseif Plan.computer and not ShipComputer.isOn() then say('ERROR the ship computer is off in this fight') end
		if Game.time - since > Plan.limit_s then
			say('OPEN ' .. Plan.fights[at])
			Practice.results[at] = { scenario = Plan.fights[at], result = 'open', seconds = Plan.limit_s, hull_percent = Game.player:GetHullPercent() }
			Game.EndGame()
		end
	end
end })
