-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs95 -- CustomCodeDoc/change-sets/cs95-radio-and-notices.md
--
-- The radio and the notices of the ship, as two more kinds of entries in the Log Book. They are not copied into the flight log: that one
-- keeps 3,000 entries of all kinds together, and many messages would push out old missions and travel. The game keeps the messages
-- itself, and this file mixes them in, by date, when somebody asks for them.

local FlightLog = require 'modules.FlightLog.FlightLog'
local FlightLogEntry = require 'modules.FlightLog.FlightLogEntries'
local Game = require 'Game'
local Lang = require 'Lang'
local MessageList = require 'pigui.modules.message-list'
local utils = require 'utils'

local l = Lang.GetResource('module-logbook')
local lc = Lang.GetResource('ui-core')

---@class LogBook.Message : FlightLogEntry.Base
local Message = utils.class('LogBook.Message', FlightLogEntry.Base)

function Message:Constructor(line)
	FlightLogEntry.Base.Constructor(self, line.time)
	self.line, self.group = line, MessageList.isNotice(line) and 'Notice' or 'Comms'
end

function Message:GetType() return self.group end
function Message:GetLocalizedName() return self.group == 'Notice' and l.NOTICES or l.COMMS end
function Message:CanHaveEntry() return false end

function Message:GetDataPairs()
	if self.pairs then return self.pairs end -- the page asks in every frame
	local line, out = self.line, {}
	out[1] = { lc.DATE, self.formatDate(line.time) }
	if line.place then out[#out + 1] = { l.PLACE, line.place } end
	if (line.sender or '') ~= '' then out[#out + 1] = { l.FROM, line.sender } end
	out[#out + 1] = { l.WORDS, line.text, wrap = true }
	self.pairs = out
	return out
end

local entries = setmetatable({}, { __mode = 'k' }) -- the entry of each message
local kept, kept_of, kept_count -- which messages are kept changes only when a new one comes

local function messages(types)
	local lines = Game.GetCommsLines()
	if kept_of ~= lines or kept_count ~= #lines then kept, kept_of, kept_count = MessageList.keep(lines), lines, #lines end
	local out = {}
	for _, line in ipairs(kept) do
		if not MessageList.isTarget(line) then
			local entry = entries[line]
			if not entry then entry = Message.New(line) entries[line] = entry end
			if types[entry.group] then out[#out + 1] = entry end
		end
	end
	return out -- the oldest first
end

local getLogEntries = FlightLog.GetLogEntries
function FlightLog:GetLogEntries(types, maximum, earliest_first)
	if not types or not (types.Comms or types.Notice) then return getLogEntries(self, types, maximum, earliest_first) end
	local nextEntry, list = getLogEntries(self, types, nil, earliest_first), messages(types)
	local entry, i, step, count = nextEntry(), earliest_first and 1 or #list, earliest_first and 1 or -1, 0
	return function()
		if maximum and count >= maximum then return nil end
		count = count + 1
		local message = list[i]
		if message and (not entry or earliest_first and message.sort_date < entry.sort_date or not earliest_first and message.sort_date > entry.sort_date) then
			i = i + step
			return message
		end
		local out = entry
		if entry then entry = nextEntry() end
		return out
	end
end

-- Change log (oldest first)
-- 2027-01-01 - cs95: First version, for B-387.
