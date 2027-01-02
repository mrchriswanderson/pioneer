-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs94 -- CustomCodeDoc/change-sets/cs94-message-list.md, and cs95 -- CustomCodeDoc/change-sets/cs95-radio-and-notices.md
-- What the list of messages (comms.lua) shows beside the words: the date, the time, where the ship was, and how many are not read yet.
-- The place and the mark for 'not read' are kept in the message itself, so the game saves them with it.
-- And which message is radio and which one is a notice of the ship (cs95).

local Event = require 'Event'
local Game = require 'Game'
local Lang = require 'Lang'
local ui = require 'pigui'
local Destination = require 'pigui.modules.destination'

local Format = require 'Format'

local colors = ui.theme.colors
local MOST = 99 -- the number on the button has two digits

-- cs95: how many messages of each kind are saved with the game
local KEEP = { radio = 500, notice = 200, target = 50 }
-- cs95: these senders are parts of our ship
local ship_parts = {
	[Lang.GetResource('module-aiwarning').AUTOPILOT] = true, -- why the autopilot gave up
	[Lang.GetResource('module-scout').COMPUTER] = true,      -- the computer that maps a planet
}

local MessageList = {
	-- cs95: notices.lua sets this. It gets each new notice
	onNotice = function(_line) end
}

-- cs95: only what somebody says is radio, and that has a sender. What has none, the ship reports itself.
-- It looks at the sender and not at a mark, so it is right for the messages of old saved games too
function MessageList.isNotice(line) return (line.sender or '') == '' or ship_parts[line.sender] == true end

-- cs95: a line that only says what was targeted (cs72)
function MessageList.isTarget(line) return (line.sender or '') == '' and Destination.isTargetLine(line) end

-- cs95: the messages that are saved, and that the Log Book shows: the newest of each kind, in their order
function MessageList.keep(lines)
	local count, out = { radio = 0, notice = 0, target = 0 }, {}
	for i = #lines, 1, -1 do
		local line = lines[i]
		local kind = MessageList.isTarget(line) and 'target' or MessageList.isNotice(line) and 'notice' or 'radio'
		count[kind] = count[kind] + 1
		if count[kind] <= KEEP[kind] then out[#out + 1] = line end
	end
	for i = 1, math.floor(#out / 2) do out[i], out[#out + 1 - i] = out[#out + 1 - i], out[i] end
	return out
end
Game.CommsLinesToSave = function() return MessageList.keep(Game.GetCommsLines()) end

-- Where our ship is now: "Sol, docked at Kaliurip"
local function here()
	local P = Game.player
	if not P then return nil end
	if not Game.system or Game.InHyperspace() then return 'hyperspace' end
	local dock, by = P:GetDockedWith(), P.frameBody
	return Game.system.name .. (dock and ', docked at ' .. dock.label or by and (P:GetFlightState() == 'LANDED' and ', landed on ' or ', near ') .. by.label or '')
end

-- Somebody talks to the player. What our own pilots say has a color of its own
local function isForPlayer(line) return not MessageList.isNotice(line) and not Destination.logColor(line) end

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
	if MessageList.isNotice(line) then MessageList.onNotice(line) end -- cs95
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
-- 2027-01-01 - cs95: What is radio and what is a notice, and how many messages are saved.
