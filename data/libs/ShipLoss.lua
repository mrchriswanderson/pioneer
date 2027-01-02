-- Copyright © 2008-2026 Pioneer Developers. See AUTHORS.txt for details
-- Licensed under the terms of the GPL v3. See licenses/GPL-3.txt

-- FORK: cs98 -- CustomCodeDoc/change-sets/cs98-abandon-and-black-box.md
--
-- Which missions end when the player's ship is gone: those with something of the mission on board. Each mission script says it for its own
-- kind. It uses the same function when the ship is lost, so the question "Abandon ship?" and what happens then cannot differ.

local Character = require 'Character'

local M = {}

local rules = {}

-- 'onBoard' gets a mission of this type, and says if it would end. Gives the function back
function M.rule(type, onBoard)
	rules[type] = onBoard
	return onBoard
end

-- The titles of the player's missions that would end now
function M.missions()
	local out = {}
	for _, m in ipairs(Character.persistent.player.missions or {}) do
		if rules[m.type] and rules[m.type](m) then out[#out + 1] = m.title or m:GetTypeDescription() end
	end
	return out
end

return M

-- Change log (oldest first)
-- 2027-01-01 - cs98: First version, for B-304.
