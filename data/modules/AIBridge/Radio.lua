-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs03 -- CustomCodeDoc/change-sets/cs03-ai-bridge.md
--
-- The messages at the left of the flight screen, for the AI copilot: stations, other ships, and what the ship itself reports (B-381).
-- AIBridge.lua gives each one to the AI once, as one line of text with the game's time and the sender.

local Destination = require 'pigui.modules.destination'
local Format = require 'Format'
local Game = require 'Game'

local M = {}

local BEFORE = 4          -- how many older messages pioneer_status shows
local LIST = 10           -- and the list, when the AI does not say how many
local LONGEST = 400       -- letters
local AGAIN_S = 10        -- the same words again within this time are no news

-- AIBridge.lua sets this. It gets each new message
M.hear = function(_message) end

-- What the ship targets is in the AI's status already
local function onlyTarget(line)
	return Destination.logColor(line) ~= nil or (line.sender or '') == '' and line.text:find('^You target ') ~= nil
end

local function isText(line) return type(line) == 'table' and type(line.text) == 'string' and type(line.time) == 'number' end
local function important(line) return type(line.priority) == 'number' and line.priority > 0 end
local function same(a, b) return a.text == b.text and (a.sender or '') == (b.sender or '') end

-- Where our ship is now
local function here()
	local P = Game.player
	if not P then return nil end
	if not Game.system or Game.InHyperspace() then return 'hyperspace' end
	local dock, by = P:GetDockedWith(), P.frameBody
	return Game.system.name .. (dock and ', docked at ' .. dock.label or by and (P:GetFlightState() == 'LANDED' and ', landed on ' or ', near ') .. by.label or '')
end

local function words(line)
	local sender, text = tostring(line.sender or ''), line.text
	if #text > LONGEST then text = text:sub(1, LONGEST):gsub('[\192-\255][\128-\191]*$', '') .. '...' end
	return (important(line) and '(important) ' or '') .. (sender ~= '' and sender .. ': ' or '') .. text
end

-- With the date, the time and the place. Messages from before B-381 have no place
local function full(line, times)
	return Format.Date(line.time) .. (line.place and ' [' .. line.place .. '] ' or ' ') .. words(line) .. (times and times > 1 and ' x ' .. times or '')
end

-- For a new message: the time, and the date and the place only when they are others than in the message before
local date, place
local function short(line)
	local day, minutes = Format.DateOnly(line.time), math.floor(line.time / 60) % 1440
	local out = string.format('%s%02d:%02d ', day ~= date and day .. ' ' or '', math.floor(minutes / 60), minutes % 60)
		.. (line.place and line.place ~= place and '[' .. line.place .. '] ' or '') .. words(line)
	date, place = day, line.place
	return out
end

-- The place is kept in the line itself, so the game saves it with the messages
local add = Game.AddCommsLogLine
local last
Game.AddCommsLogLine = function(text, sender, priority)
	add(text, sender, priority)
	local lines = Game.GetCommsLines()
	local line = lines[#lines]
	if not isText(line) then return end
	local ok, where = pcall(here)
	line.place = ok and where or nil
	if onlyTarget(line) then return end
	local again = last and same(last, line) and line.time >= last.time and line.time - last.time < AGAIN_S
	last = line
	if not again then M.hear({ line = line, text = short(line), important = important(line) }) end
end

-- The last messages of a game that was just loaded. The AI has not to be told of them, but it can look
function M.before()
	date, place, last = nil, nil, nil
	local out, lines = {}, Game.GetCommsLines()
	for i = #lines, 1, -1 do
		if #out == BEFORE then break end
		if isText(lines[i]) and not onlyTarget(lines[i]) then table.insert(out, 1, { id = 0, line = lines[i] }) end
	end
	return out
end

-- The messages that the AI has not had. 'seen' is the last id that it has, and 'out' an empty list
function M.new(list, seen, out)
	for _, m in ipairs(list) do if m.id > seen then out[#out + 1] = { id = m.id, text = m.text } end end
	return out
end

-- An important one among them ends the AI's wait
function M.wakes(list, seen)
	for _, m in ipairs(list) do if m.id > seen and m.important then return 'an important radio message' end end
end

-- The last ones that the AI has had already
function M.heard(list, seen)
	local out = {}
	for i = #list, 1, -1 do
		if #out == BEFORE then break end
		if list[i].id <= seen then table.insert(out, 1, full(list[i].line)) end
	end
	return out
end

-- The list on the screen, newest first. The same words several times in a row are one entry
function M.list(args, out)
	local lines, entries = Game.GetCommsLines(), {}
	for i = #lines, 1, -1 do
		local line, newest = lines[i], entries[#entries]
		if isText(line) and (args.show == 'radio_all' or not onlyTarget(line)) then
			if newest and same(newest.line, line) then newest.times = newest.times + 1
			else entries[#entries + 1] = { line = line, times = 1 } end
		end
	end
	local skip = args.skip or 0
	for i = skip + 1, math.min(#entries, skip + (args.limit or LIST)) do out[#out + 1] = full(entries[i].line, entries[i].times) end
	return { radio = out, older = math.max(0, #entries - skip - #out) }
end

return M

-- Change log (oldest first)
-- 2026-12-31 - First version, for B-381 (Chris: "Do we have a way for AI to get message sent?").
