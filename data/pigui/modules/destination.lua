-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs57 -- CustomCodeDoc/change-sets/cs57-destination.md
-- Where the ship is going, and who flies it: the autopilot or the AI copilot. Also who chose the navigation target.
-- The colors are those of time-info.lua. system-view-ui.lua and flight-ui/indicators.lua draw with it.

local Engine = require 'Engine'
local Game = require 'Game'
local ShipData = require 'ShipData' -- cs97
local ui = require 'pigui'
local TimeInfo = require 'pigui.modules.time-info'

local colors = ui.theme.colors
local THING = Engine.GetEnumValue('ProjectableTypes', 'OBJECT') -- an icon of a body, not of a point on an orbit

local Destination = {
	-- AIBridge.lua sets this: the program that the AI copilot flies now, or nil
	aiProgram = function() end
}

local ai_target -- the navigation target that the AI copilot chose last

function Destination.setByAI(body) ai_target = body end

-- The body that the ship flies to by itself, and the entry of TimeInfo.who that flies. Nil when nobody does, or when it goes to no place
function Destination.flight()
	local player = Game.player
	if not player or Game.InHyperspace() then return end
	local program = Destination.aiProgram()
	-- the player may pick another target during the flight, so never take the navigation target for it
	local body
	if program then body = program.target else body = player:GetAIDestination() end
	if not body or not body:exists() or program and program.action == 'attack' then return end
	return body, program and TimeInfo.who.ai or TimeInfo.who.autopilot
end

-- The color of the frame around the navigation target: who flies there, or else who chose it
function Destination.targetColor(target)
	local body, who = Destination.flight()
	if body == target and who then return who.color end
	return Destination.chosenBy(target).color
end

-- FORK: cs72 -- CustomCodeDoc/change-sets/cs72-clear-target.md
-- The entry of TimeInfo.who that chose this navigation target
function Destination.chosenBy(target) return ai_target == target and TimeInfo.who.ai or TimeInfo.who.player end

-- No color is clear on black space and on a bright planet, so icons and names of a target get a black edge.
-- Both take the same arguments as those of ui
local edge = { Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1) }
function Destination.addIcon(pos, icon, color, ...)
	for _, shift in ipairs(edge) do ui.addIcon(pos + shift, icon, colors.black, ...) end
	return ui.addIcon(pos, icon, color, ...)
end
function Destination.addStyledText(pos, horizontal, vertical, text, color, ...)
	for _, shift in ipairs(edge) do ui.addStyledText(pos + shift, horizontal, vertical, text, colors.black, ...) end
	return ui.addStyledText(pos, horizontal, vertical, text, color, ...)
end

-- The icons of the flight screen: the navigation target and the destination get 'target_color', and come last, so that
-- they are drawn above the others
function Destination.markGroups(groups)
	local to, who = Destination.flight()
	local others, targets = {}, {}
	for _, group in ipairs(groups) do
		local flies_there = false
		for _, body in ipairs(to and group.bodies or {}) do flies_there = flies_there or body == to end
		if flies_there then
			group.mainBody, group.target_color = to, who.color -- its name, when several share the icon
		elseif group.hasNavTarget then
			group.target_color = Destination.targetColor(group.mainBody)
		end
		table.insert(group.target_color and targets or others, group)
	end
	for _, group in ipairs(targets) do table.insert(others, group) end
	return others
end

local target_lines = { '^ targets ', '^ has targeted ' }
local step_lines = { '^ begins to ', '^ has reached ' } -- FORK: cs87 -- those of autopilot-log.lua

-- FORK: cs87 -- the name of a pilot on the radio, after the name of the ship: "VD-2135 autopilot"
local radio_name = { [TimeInfo.who.ai] = 'AI copilot', [TimeInfo.who.autopilot] = 'autopilot' }
function Destination.radioName(ship_label, name)
	return ship_label .. ' ' .. (name == TimeInfo.who.ai.name and radio_name[TimeInfo.who.ai] or radio_name[TimeInfo.who.autopilot])
end

local function pilotOf(item, patterns)
	if item.sender and item.sender ~= '' then return end
	for _, who in ipairs({ TimeInfo.who.ai, TimeInfo.who.autopilot }) do
		local rest = item.text:sub(1, #who.name) == who.name and item.text:sub(#who.name + 1) or ''
		for _, pattern in ipairs(patterns) do if rest:find(pattern) then return who end end
	end
end

-- The color of a line of target-log.lua or autopilot-log.lua in the comms log, or nil for any other line
function Destination.logColor(item)
	-- FORK: cs87 -- what a pilot says on the radio
	for _, who in ipairs({ TimeInfo.who.ai, TimeInfo.who.autopilot }) do
		if (item.sender or ''):sub(-#radio_name[who] - 1) == ' ' .. radio_name[who] then return who.color end
	end
	local who = pilotOf(item, target_lines) or pilotOf(item, step_lines)
	return who and who.color
end

-- FORK: cs87 -- the AI copilot is told of the lines in the comms log, but not of these: what was targeted, also by the player,
-- and that its own flight has arrived. It has both from its status
function Destination.knownToAI(item)
	if Destination.isTargetLine(item) then return true end
	return (item.sender or '') == '' and item.text:find('^' .. TimeInfo.who.ai.name .. ' has reached ') ~= nil
end

-- FORK: cs95 -- what was targeted, by a pilot or by the player
function Destination.isTargetLine(item)
	return pilotOf(item, target_lines) ~= nil or (item.sender or '') == '' and (item.text:find('^You target ') or item.text:find('^You have targeted ')) ~= nil
end

function Destination.distance(body)
	return ui.Format.Distance(math.max(Game.player:GetAltitudeRelTo(body), 0))
end

-- FORK: cs63 -- CustomCodeDoc/change-sets/cs63-closing-speed.md
-- How fast the distance to a body shrinks, in m/s, seen from the body. Below zero when it grows
function Destination.closingSpeed(body)
	local player = Game.player
	return -player:GetPositionRelTo(body):normalized():dot(player:GetVelocityRelTo(body))
end

-- The distance, and in flight how fast it shrinks: "410 m, 2 m/s". A word says when it grows
local function distanceAndSpeed(body)
	local text = Destination.distance(body)
	if Game.player.flightState ~= 'FLYING' then return text end
	local closing = Destination.closingSpeed(body)
	return string.format('%s, %s%s', text, closing <= -1 and 'moving away at ' or '', ui.Format.Speed(math.abs(closing)))
end

-- FORK: cs97 -- CustomCodeDoc/change-sets/cs97-calm-map.md
-- Game time in two parts at most: "40 s", "12 min", "1 h 20 min", "3 d 4 h"
function Destination.duration(seconds)
	local minutes = math.floor(seconds / 60 + 0.5)
	if seconds < 59.5 then return string.format('%d s', math.floor(seconds + 0.5)) end
	if minutes < 60 then return minutes .. ' min' end
	local hours = math.floor(minutes / 60)
	if hours < 24 then return string.format('%d h %d min', hours, minutes % 60) end
	hours = math.floor(minutes / 60 + 0.5)
	return string.format('%d d %d h', math.floor(hours / 24), hours % 24)
end

-- ", there in 1 h 20 min", or nothing when the autopilot cannot say it well
local function arrival()
	local left = ShipData.timeLeft()
	return left and ', there in ' .. Destination.duration(left) or ''
end

-- What stands at a body: one line, its color. Nil when the ship does not go there and it is no target
function Destination.describe(body)
	local to, who = Destination.flight()
	if body == to then return string.format('%s to %s, %s%s', who.name, body.label, distanceAndSpeed(body), arrival()), who.color end
	if body ~= Game.player:GetNavTarget() then return end
	local whose = ai_target == body and "AI copilot's target" or 'Your target'
	return string.format('%s: %s, %s', whose, body.label, distanceAndSpeed(body)), Destination.targetColor(body)
end

local function drawText(pos, text, color)
	local font = ui.fonts.pionillium.medium
	Destination.addStyledText(pos, ui.anchor.center, ui.anchor.top, text, color, font) -- FORK: cs72
end
Destination.drawText = drawText

-- Does this icon of a map stand for the body? 'objects' are all things that share the icon.
-- The atlas draws a port on the ground at its planet.
-- The ends of a body's orbit have icons with the same 'ref': they are not the body
function Destination.isIn(body, mainObject, objects, atlas)
	local system_body = body:GetSystemBody()
	if atlas and system_body and system_body.type == 'STARPORT_SURFACE' then system_body = system_body.parent end
	for _, object in ipairs(objects or { mainObject }) do
		if object.type == THING and (object.ref == body or system_body and object.ref == system_body) then return true end
	end
	return false
end

-- Both maps: the lines below an icon. radius: how large the icon is, in pixels.
-- Two when the destination and another target share the icon, as moons do on a map of the whole star system
function Destination.drawOnMap(center, radius, bodies)
	local pos = center + Vector2(0, radius + ui.rescaleUI(6))
	for _, body in ipairs(bodies) do
		local text, color = Destination.describe(body)
		if text then
			drawText(pos, text, color)
			pos = pos + Vector2(0, ui.fonts.pionillium.medium.size * 1.2)
		end
	end
end

return Destination
