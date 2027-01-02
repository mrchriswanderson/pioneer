-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs94 -- CustomCodeDoc/change-sets/cs94-message-list.md
-- What the list of messages (comms.lua) shows beside the words: the date, the time, where the ship was, and how many are not read yet.
-- The place and the mark for 'not read' are kept in the message itself, so the game saves them with it.

local Event = require 'Event'
local Game = require 'Game'
local ui = require 'pigui'
local Destination = require 'pigui.modules.destination'

local Format = require 'Format'

local colors = ui.theme.colors
local MOST = 99 -- the number on the button has two digits

local MessageList = {}

-- Where our ship is now: "Sol, docked at Kaliurip"
local function here()
	local P = Game.player
	if not P then return nil end
	if not Game.system or Game.InHyperspace() then return 'hyperspace' end
	local dock, by = P:GetDockedWith(), P.frameBody
	return Game.system.name .. (dock and ', docked at ' .. dock.label or by and (P:GetFlightState() == 'LANDED' and ', landed on ' or ', near ') .. by.label or '')
end

-- Somebody talks to the player. What the ship reports has no sender, and what our own pilots say has a color of its own
local function isForPlayer(line) return (line.sender or '') ~= '' and not Destination.logColor(line) end

local unread -- counted again after a start or a load
Event.Register('onGameStart', function() unread = nil end)
Event.Register('onGameEnd', function() unread = nil end)

function MessageList.unread()
	if not unread then
		unread = 0
		for _, line in ipairs(Game.GetCommsLines()) do if line.unread then unread = unread + 1 end end
	end
	return unread
end

function MessageList.readAll()
	if MessageList.unread() == 0 then return end
	for _, line in ipairs(Game.GetCommsLines()) do line.unread = nil end
	unread = 0
end

local add = Game.AddCommsLogLine
Game.AddCommsLogLine = function(text, sender, priority)
	add(text, sender, priority)
	local lines = Game.GetCommsLines()
	local line = lines[#lines]
	local ok, place = pcall(here) -- a message must never be lost because of its place
	line.place = ok and place or nil
	if isForPlayer(line) then
		local before = MessageList.unread()
		line.unread, unread = true, before + 1
	end
end

-- "14:05"
function MessageList.clock(time)
	local minutes = math.floor(time / 60) % 1440
	return string.format('%02d:%02d', math.floor(minutes / 60), minutes % 60)
end

-- What stands above the messages of one day and place. Messages from r3.1 and before have no place
function MessageList.headingOf(item)
	return Format.DateOnly(item.time) .. (item.place and ', ' .. item.place or '')
end

-- Draws the heading when it is another one than above the message before. Returns it, for the next message
function MessageList.heading(item, before)
	local heading = MessageList.headingOf(item)
	if heading ~= before then
		if before then ui.spacing() end
		ui.withFont(ui.fonts.pionillium.details, function() ui.textColored(colors.fontDim, heading) end)
	end
	return heading
end

-- Draws the time. The words follow in the same line
function MessageList.time(item)
	ui.textColored(colors.fontDim, MessageList.clock(item.time))
	ui.sameLine()
end

-- Draws the number of unread messages on the corner of the button. pos, size: of the button
function MessageList.badge(pos, size)
	local count = MessageList.unread()
	if count == 0 then return end
	local radius = size.x / 4
	local center = pos + Vector2(size.x - radius, radius)
	ui.addCircleFilled(center, radius, colors.black, 24)
	ui.addCircleFilled(center, radius * 0.88, colors.alertYellow, 24)
	ui.addStyledText(center, ui.anchor.center, ui.anchor.center, tostring(math.min(count, MOST)), colors.black, ui.fonts.pionillium.details)
end

return MessageList

-- Change log (oldest first)
-- 2027-01-01 - cs94: First version, for B-383 and B-268. here() comes from Radio.lua.
