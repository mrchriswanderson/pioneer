-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs93 -- CustomCodeDoc/change-sets/cs93-split-ai-bridge.md
--
-- What all files of the AI copilot share: the state of the flight, the chat, the events, the line to the AI, and how numbers are written.
-- This file needs none of the others, and every other one may need it.

local Engine = require 'Engine'
local Format = require 'Format'
local Game = require 'Game'
local ShipData = require 'ShipData'
local Destination = require 'pigui.modules.destination'
local Radio = require 'modules.AIBridge.Radio'

local QUIET_S = 20       -- after this long without a call the AI counts as idle
local CLIENT_S = 120    -- after this long without a call another AI may take over
local KEEP = 60          -- chat lines and events kept

-- One table for the whole run of the program, because every file keeps it. It is empty while no game runs, so 'S.game' says if there is one.
-- A new game or a loaded game starts it anew, so nothing of the AI's carries over by accident.
local S = {}

-- The line to the AI. It stays when a game ends
local Link = {
	client = nil,   -- the AI that is connected
	lastCall = nil, -- and the real time of its last call
	waits = {},     -- the calls of 'wait' that are still open
}

Destination.aiProgram = function() return S.program end -- cs57
ShipData.program = function() if S.program then return S.program.action, S.program.target end end -- cs74

local function newState()
	return {
		game = string.format('%x-%x', math.floor(Engine.nowTime * 1000), Engine.rand:Integer(0, 0x7fffffff)),
		allowed = false,  -- may the AI fly? Only the player's button sets it
		program = nil,    -- what the autopilot does for the AI
		last = nil,       -- how the AI's last program ended
		chat = {},        -- {id, from, text}
		messages = {},    -- the player's lines
		events = {},
		radio = Radio.before(), -- B-381: what others say to the ship
		seen = 0,         -- the AI has every line and event up to this id
		nextId = 1,
		input = "",
		saved = false,
		handles = {},     -- the ships that the sensors have shown, and their handles
		shipCount = 0,
		attackers = {},   -- the ships that have hit the player's
		known = {},       -- what the sensors have found out about each ship (Scan.lua)
		met = {},         -- the ships that the watch has reported already (B-092)
		slowed = nil,     -- the watch went down to 1x for a ship, and the AI has not answered yet
		shown = {},       -- how each attacker has fought: seconds within gun range, and how many of them had a hit
		fight = nil,      -- the fight that runs now, for the log
		react = nil,      -- a new attacker, for the standing order
		orders = { if_attacked = 'escape', run_below_hull = 40 },
		agreed = { if_attacked = 'escape', run_below_hull = 40 }, -- the riskiest order that the player has said Yes to (B-085)
		offer = nil,      -- the deal that waits for the player's Yes or No
		before = nil,     -- the AI's last flight, from the saved game (cs19)
		told = nil,       -- the AI that has had the memory
		unread = nil,     -- the AI has written, and the window did not show it yet (cs55)
		sleepy = nil,     -- the player wants to stop: since when the AI has been asked to write its memory
	}
end

-- No game any more
local function stop() for k in pairs(S) do S[k] = nil end end

local function start()
	local new = newState()
	stop()
	for k, v in pairs(new) do S[k] = v end
end

local function push(list, item)
	item.id = S.nextId; S.nextId = S.nextId + 1
	list[#list + 1] = item
	if #list > KEEP then table.remove(list, 1) end
end

local function chatLine(from, text) push(S.chat, { from = from, text = text }); S.scroll = true end
-- 'wake' ends the AI's wait at once and says why; other events only ride along with the next answer
local function event(text, wake)
	local prev = S.events[#S.events]
	if prev and prev.text == text and Game.time - prev.game_time < 10 then return end
	if wake == true then wake = 'something happened' end
	push(S.events, { text = text, wake = wake or false, game_time = Game.time })
end

local function round(x, n) local m = 10 ^ (n or 0); return math.floor(x * m + 0.5) / m end
local function km(m) return round(m / 1000, m < 1e7 and 1 or 0) end

local function money(x) return Format.Money(x, true) end

return {
	S = S, Link = Link, QUIET_S = QUIET_S, CLIENT_S = CLIENT_S, start = start, stop = stop, push = push, chatLine = chatLine,
	event = event, round = round, km = km, money = money,
}

-- Change log (oldest first)
-- 2027-01-01 - cs93: First version. The code comes from AIBridge.lua, and does the same as before (B-333).
