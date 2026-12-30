-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs19 -- CustomCodeDoc/change-sets/cs19-log-book.md
--
-- The saved games of the AI copilot, those on the way (cs27), and which game "Continue" in the main menu loads.

local Game = require 'Game'

local M = {}

-- Two that take turns: a crash in the middle of saving can spoil only one
local SLOTS = { '_copilot1', '_copilot2' }

-- cs27: the last half hour of a flight. A ship may already be lost in the newest one, for instance when it falls into a planet
M.TIMED = { '_timed1', '_timed2', '_timed3', '_timed4', '_timed5', '_timed6' }

local function times()
	local out, ok, files = {}, pcall(Game.ListSaves)
	for _, f in ipairs(ok and files or {}) do out[f.name] = f.mtime.timestamp end
	return out
end

-- The newest game that was saved without a name from the player
function M.newest()
	local best, at
	for name, t in pairs(times()) do
		if (name == '_exit' or name == '_quicksave' or name:find('^_autosave%d+$') or name:find('^_copilot%d$') or name:find('^_timed%d$')) and (not at or t > at) then best, at = name, t end
	end
	return best
end

-- Saves over the oldest of these saved games, or of the AI copilot's. Returns the name, or raises the game's reason why not
function M.save(slots)
	local t = times() -- counted from the year 3200, so the times of today are below 0
	local name, at
	for _, slot in ipairs(slots or SLOTS) do
		local was = t[slot] or -math.huge
		if not name or was < at then name, at = slot, was end
	end
	Game.SaveGame(name)
	return name
end

return M

--====================================================================================\
-- Change Log (oldest first; add new entries at the end)
--++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++|
-- 2026-12-28 - cs19: First version: the saved games of the AI copilot, and the one that Continue loads.
-- 2026-12-28 - cs19: The two saved games of the AI take turns.
-- 2026-12-29 - cs27: The saved games on the way.
--------------------------------------------------------------------------------------/
