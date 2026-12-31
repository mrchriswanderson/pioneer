-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs03 -- CustomCodeDoc/change-sets/cs03-ai-bridge.md
--
-- The messages at the left of the flight screen, for the AI copilot: stations, other ships, and what the ship itself reports (B-381).
-- AIBridge.lua gives each one to the AI once, as one line of text with the game's time and the sender.

local Destination = require 'pigui.modules.destination'
local Game = require 'Game'

local M = {}

local BEFORE = 4          -- how many older messages pioneer_status shows
local LONGEST = 400       -- letters
local AGAIN_S = 10        -- the same words again within this time are no news

-- AIBridge.lua sets this. It gets each new message
M.hear = function(_message) end

-- What the ship targets is in the AI's status already
local function onlyTarget(line)
	return Destination.logColor(line) ~= nil or (line.sender or '') == '' and line.text:find('^You target ') ~= nil
end

local function message(line)
	local sender, text = line.sender or '', line.text
	if type(sender) ~= 'string' then sender = sender.label or '' end
	if #text > LONGEST then text = text:sub(1, LONGEST):gsub('[\192-\255][\128-\191]*$', '') .. '...' end
	local important = type(line.priority) == 'number' and line.priority > 0
	local clock = math.floor(line.time / 60) % 1440
	return { time = line.time, important = important,
		text = string.format('%02d:%02d %s%s%s', math.floor(clock / 60), clock % 60, important and '(important) ' or '', sender ~= '' and sender .. ': ' or '', text) }
end

local function isText(line) return type(line) == 'table' and type(line.text) == 'string' and type(line.time) == 'number' end

local add = Game.AddCommsLogLine
local last
Game.AddCommsLogLine = function(text, sender, priority)
	add(text, sender, priority)
	local lines = Game.GetCommsLines()
	local line = lines[#lines]
	if not isText(line) or onlyTarget(line) then return end
	local same = last and last.text == line.text and last.sender == line.sender and line.time >= last.time and line.time - last.time < AGAIN_S
	last = line
	if not same then M.hear(message(line)) end
end

-- The last messages of a game that was just loaded. The AI has not to be told of them, but it can look
function M.before()
	local out, lines = {}, Game.GetCommsLines()
	for i = #lines, 1, -1 do
		if #out == BEFORE then break end
		if isText(lines[i]) and not onlyTarget(lines[i]) then
			local m = message(lines[i])
			m.id = 0
			table.insert(out, 1, m)
		end
	end
	return out
end

-- The last messages that the AI has had already ('seen' is the last id that it has), as text
function M.heard(list, seen)
	local out = {}
	for i = #list, 1, -1 do
		if #out == BEFORE then break end
		if list[i].id <= seen then table.insert(out, 1, list[i].text) end
	end
	return out
end

return M

-- Change log (oldest first)
-- 2026-12-31 - First version, for B-381 (Chris: "Do we have a way for AI to get message sent?").
