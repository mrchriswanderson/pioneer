-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs57 -- CustomCodeDoc/change-sets/cs57-destination.md
-- Where the ship is going, and who flies it: the autopilot or the AI copilot. Also who chose the navigation target.
-- The colors are those of time-info.lua. system-view-ui.lua and flight-ui/indicators.lua draw with it.

local Engine = require 'Engine'
local Game = require 'Game'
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
	return (ai_target == target and TimeInfo.who.ai or TimeInfo.who.player).color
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

-- What stands at a body: one line, its color. Nil when the ship does not go there and it is no target
function Destination.describe(body)
	local to, who = Destination.flight()
	if body == to then return string.format('%s to %s, %s', who.name, body.label, distanceAndSpeed(body)), who.color end
	if body ~= Game.player:GetNavTarget() then return end
	local whose = ai_target == body and "AI copilot's target" or 'Your target'
	return string.format('%s: %s, %s', whose, body.label, distanceAndSpeed(body)), Destination.targetColor(body)
end

local function drawText(pos, text, color)
	local font = ui.fonts.pionillium.medium
	ui.addStyledText(pos + Vector2(1, 1), ui.anchor.center, ui.anchor.top, text, colors.black, font)
	ui.addStyledText(pos, ui.anchor.center, ui.anchor.top, text, color, font)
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
