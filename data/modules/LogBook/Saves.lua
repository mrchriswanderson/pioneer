-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs19 -- CustomCodeDoc/change-sets/cs19-log-book.md
--
-- The saved games of the AI copilot, and which game "Continue" in the main menu loads.

local Game = require 'Game'

local M = {}

-- Two that take turns: a crash in the middle of saving can spoil only one
local SLOTS = { '_copilot1', '_copilot2' }

local function times()
	local out, ok, files = {}, pcall(Game.ListSaves)
	for _, f in ipairs(ok and files or {}) do out[f.name] = f.mtime.timestamp end
	return out
end

-- The newest game that was saved without a name from the player
function M.newest()
	local best, at
	for name, t in pairs(times()) do
		if (name == '_exit' or name == '_quicksave' or name:find('^_autosave%d+$') or name:find('^_copilot%d$')) and (not at or t > at) then best, at = name, t end
	end
	return best
end

-- Returns the name, or raises the game's reason why not
function M.save()
	local t = times() -- counted from the year 3200, so the times of today are below 0
	local name = (t[SLOTS[1]] or -math.huge) <= (t[SLOTS[2]] or -math.huge) and SLOTS[1] or SLOTS[2]
	Game.SaveGame(name)
	return name
end

return M
